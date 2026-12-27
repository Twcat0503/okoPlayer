//! Installing a newer version on Windows: a hidden command prompt waits for
//! the app to quit, runs the .msi and starts the app again.

use std::{
    ffi::{OsStr, OsString},
    fs::{self, File, OpenOptions},
    os::windows::{ffi::OsStrExt, fs::OpenOptionsExt},
    path::{Path, PathBuf},
    ptr::{null, null_mut},
};
use windows_sys::Win32::{
    Foundation::{CloseHandle, HANDLE},
    Storage::FileSystem::FILE_SHARE_READ,
    System::{
        Registry::{HKEY_CURRENT_USER, RRF_RT_REG_SZ, RegGetValueW},
        Threading::{
            CREATE_NO_WINDOW, CREATE_UNICODE_ENVIRONMENT, CreateProcessW, PROCESS_INFORMATION,
            STARTUPINFOW,
        },
    },
};

/// The app's bundle id in Bern.toml, which the installer files its key under.
const BUNDLE_ID: &str = "io.github.twcat0503.okoplayer";

/// A verified download made ready to be installed.
pub struct Prepared {
    path: PathBuf,
    version: String,
    /// Nothing can rewrite or delete the file while the app runs.
    _held: File,
}

fn wide(text: impl AsRef<OsStr>) -> Vec<u16> {
    text.as_ref().encode_wide().chain([0]).collect()
}

/// Only a copy the .msi put here can be updated by one.
pub fn can_install() -> bool {
    let (Some(installed), Ok(exe)) = (install_location(), std::env::current_exe()) else {
        return false;
    };
    exe.parent().is_some_and(|folder| same_folder(&installed, &folder.to_string_lossy()))
}

fn install_location() -> Option<String> {
    let key = wide(format!("Software\\{BUNDLE_ID}\\Install"));
    let name = wide("InstallLocation");
    let mut value = [0u16; 1024];
    let mut bytes = size_of_val(&value) as u32;
    // SAFETY: the strings end in zero and `bytes` is the size of `value`.
    let status = unsafe {
        RegGetValueW(
            HKEY_CURRENT_USER,
            key.as_ptr(),
            name.as_ptr(),
            RRF_RT_REG_SZ,
            null_mut(),
            value.as_mut_ptr().cast(),
            &mut bytes,
        )
    };
    let length = value.iter().position(|&c| c == 0)?;
    (status == 0).then(|| String::from_utf16_lossy(&value[..length]))
}

fn same_folder(a: &str, b: &str) -> bool {
    let plain = |path: &str| path.trim_end_matches('\\').to_lowercase();
    !plain(a).is_empty() && plain(a) == plain(b)
}

/// Keep the download at `file` from changing; the caller then checks it.
pub fn prepare(file: &Path, version: &str) -> Result<Prepared, String> {
    let held = OpenOptions::new()
        .read(true)
        .share_mode(FILE_SHARE_READ)
        .open(file)
        .map_err(|e| e.to_string())?;
    Ok(Prepared { path: file.into(), version: version.into(), _held: held })
}

/// What the helper is started with. Paths reach it through its environment
/// only, so none of them is read as a command.
struct Helper {
    program: PathBuf,
    command_line: String,
    environment: Vec<(&'static str, OsString)>,
    directory: PathBuf,
}

const INSTALL: &str = r#"start "" /wait "%SystemRoot%\System32\msiexec.exe" /i "%OKO_UPDATE_MSI%" /passive /norestart"#;
const START_AGAIN: &str = r#"start "" /d "%OKO_UPDATE_DIR%" "%OKO_UPDATE_EXE%""#;

fn helper(system_root: &Path, msi: &Path, exe: &Path, lock: &Path) -> Helper {
    let system = system_root.join("System32");
    let program = system.join("cmd.exe");
    // The app holds the lock until it has ended: deleting it works from then on.
    let wait = r#"(for /l %i in (1,1,20) do @if exist "%OKO_UPDATE_LOCK%" (del /q "%OKO_UPDATE_LOCK%" >nul 2>&1 & if exist "%OKO_UPDATE_LOCK%" "%SystemRoot%\System32\ping.exe" -n 2 127.0.0.1 >nul))"#;
    // The line is filled in before this runs, so the app can still be started.
    let clear = r#"set "OKO_UPDATE_MSI=" & set "OKO_UPDATE_LOCK=" & set "OKO_UPDATE_EXE=" & set "OKO_UPDATE_DIR=""#;
    let script = [wait, INSTALL, clear, START_AGAIN].join(" & ");
    Helper {
        command_line: format!(r#""{}" /d /v:off /c "{script}""#, program.display()),
        program,
        environment: vec![
            ("OKO_UPDATE_MSI", msi.into()),
            ("OKO_UPDATE_EXE", exe.into()),
            ("OKO_UPDATE_DIR", exe.parent().unwrap_or(exe).into()),
            ("OKO_UPDATE_LOCK", lock.into()),
        ],
        directory: system,
    }
}

/// This process's environment with `extra` added.
fn environment_block(extra: &[(&str, OsString)]) -> Vec<u16> {
    let mut all: Vec<(OsString, OsString)> = std::env::vars_os()
        .filter(|(name, _)| !extra.iter().any(|(ours, _)| name.eq_ignore_ascii_case(ours)))
        .chain(extra.iter().map(|(name, value)| (name.into(), value.clone())))
        .collect();
    all.sort_by_key(|(name, _)| name.to_ascii_uppercase());
    let mut block = Vec::new();
    for (mut entry, value) in all {
        entry.push("=");
        entry.push(value);
        block.extend(wide(entry));
    }
    block.push(0);
    block
}

/// Start the helper without a window and without any handle of this process,
/// and answer its process.
fn start(helper: &Helper) -> Result<HANDLE, String> {
    let program = wide(&helper.program);
    let mut command_line = wide(&helper.command_line);
    let environment = environment_block(&helper.environment);
    let directory = wide(&helper.directory);
    let startup = STARTUPINFOW { cb: size_of::<STARTUPINFOW>() as u32, ..Default::default() };
    let mut process = PROCESS_INFORMATION::default();
    // SAFETY: every string ends in zero, the environment block in two, and
    // all of them outlive the call.
    let started = unsafe {
        CreateProcessW(
            program.as_ptr(),
            command_line.as_mut_ptr(),
            null(),
            null(),
            0,
            CREATE_NO_WINDOW | CREATE_UNICODE_ENVIRONMENT,
            environment.as_ptr().cast(),
            directory.as_ptr(),
            &startup,
            &mut process,
        )
    };
    if started == 0 {
        return Err(std::io::Error::last_os_error().to_string());
    }
    // SAFETY: the thread's handle is ours and unused.
    unsafe { CloseHandle(process.hThread) };
    Ok(process.hProcess)
}

/// Start the helper that installs `prepared` once the app has ended.
pub fn restart(prepared: &Prepared) -> Result<(), String> {
    let exe = std::env::current_exe().map_err(|e| e.to_string())?;
    let system_root = std::env::var_os("SystemRoot").ok_or("SystemRoot is not set")?;
    let pending = prepared.path.with_file_name("pending");
    let lock = prepared.path.with_file_name("running");
    fs::write(&pending, &prepared.version).map_err(|e| e.to_string())?;
    let started = OpenOptions::new()
        .write(true)
        .create(true)
        .truncate(true)
        .share_mode(0)
        .open(&lock)
        .map_err(|e| e.to_string())
        .and_then(|held| {
            let helper = helper(Path::new(&system_root), &prepared.path, &exe, &lock);
            Ok((start(&helper)?, held))
        });
    match started {
        Ok((process, held)) => {
            // Open until the process ends: that is what the helper waits for.
            std::mem::forget(held);
            // SAFETY: the handle is ours.
            unsafe { CloseHandle(process) };
            Ok(())
        }
        Err(error) => {
            let _ = fs::remove_file(pending);
            let _ = fs::remove_file(lock);
            Err(error)
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::{Duration, Instant};
    use windows_sys::Win32::System::Threading::{TerminateProcess, WaitForSingleObject};

    #[test]
    fn folders_compare_without_case_or_a_last_backslash() {
        assert!(same_folder(r"C:\Apps\okoPlayer\", r"c:\apps\OKOPLAYER"));
        assert!(!same_folder(r"C:\Apps\okoPlayer", r"C:\Apps\okoPlayer 2"));
        assert!(!same_folder("", ""));
    }

    #[test]
    fn the_key_is_the_apps_own() {
        let manifest = include_str!("../../../../../Bern.toml");
        assert!(manifest.contains(&format!("bundle_id = \"{BUNDLE_ID}\"")));
    }

    #[test]
    fn paths_are_in_the_environment_and_not_in_the_command() {
        let msi = Path::new(r"C:\Users\A & B\100%\a.msi");
        let exe = Path::new(r"C:\Users\A & B\100%\okoplayer.exe");
        let lock = Path::new(r"C:\Users\A & B\100%\running");
        let helper = helper(Path::new(r"C:\Windows"), msi, exe, lock);
        assert_eq!(helper.program, Path::new(r"C:\Windows\System32\cmd.exe"));
        assert_eq!(helper.directory, Path::new(r"C:\Windows\System32"));
        assert!(helper.command_line.starts_with(r#""C:\Windows\System32\cmd.exe" /d /v:off /c ""#));
        assert!(helper.command_line.contains(INSTALL));
        assert!(helper.command_line.ends_with(&format!("{START_AGAIN}\"")));
        assert!(!helper.command_line.contains("Users"));
        assert_eq!(
            helper.environment,
            [
                ("OKO_UPDATE_MSI", msi.into()),
                ("OKO_UPDATE_EXE", exe.into()),
                ("OKO_UPDATE_DIR", r"C:\Users\A & B\100%".into()),
                ("OKO_UPDATE_LOCK", lock.into()),
            ]
        );
    }

    /// The real command in a real command prompt, with the installer and the
    /// app replaced by lines that write down what they were given.
    #[test]
    fn the_helper_waits_and_keeps_odd_paths_whole() {
        let base = std::env::temp_dir().join(format!("oko-helper-{}", std::process::id()));
        let folder = base.join("A & B ^ (1) 100% !x!");
        fs::create_dir_all(&folder).unwrap();
        let (msi, exe) = (folder.join("a.msi"), folder.join("okoplayer.exe"));
        let lock = folder.join("running");
        let out = folder.join("out.txt");
        let held = OpenOptions::new()
            .write(true)
            .create(true)
            .truncate(true)
            .share_mode(0)
            .open(&lock)
            .unwrap();
        let root = std::env::var_os("SystemRoot").unwrap();
        let mut helper = helper(Path::new(&root), &msi, &exe, &lock);
        let stand_ins = [
            (INSTALL, r#"echo "%OKO_UPDATE_MSI%">>"%OKO_OUT%""#),
            (START_AGAIN, r#"echo "%OKO_UPDATE_EXE%">>"%OKO_OUT%" & set OKO_>>"%OKO_OUT%""#),
        ];
        for (real, stand_in) in stand_ins {
            assert!(helper.command_line.contains(real));
            helper.command_line = helper.command_line.replace(real, stand_in);
        }
        helper.environment.push(("OKO_OUT", out.clone().into()));

        let process = start(&helper).unwrap();
        std::thread::sleep(Duration::from_millis(2500));
        assert!(!out.exists(), "it did not wait");
        let ended = Instant::now();
        drop(held);
        // SAFETY: the handle is the helper's, ours to wait on and close.
        unsafe {
            if WaitForSingleObject(process, 30_000) != 0 {
                TerminateProcess(process, 1);
                panic!("the helper did not end");
            }
            CloseHandle(process);
        }
        assert!(ended.elapsed() < Duration::from_secs(8), "it kept waiting");
        let said = fs::read(&out).unwrap();
        let said = String::from_utf8_lossy(&said);
        let lines: Vec<&str> = said.lines().map(str::trim_end).collect();
        let quoted = |path: &Path| format!("\"{}\"", path.display());
        assert_eq!(lines[..2], [quoted(&msi), quoted(&exe)], "{said}");
        // Only the variable the test added is left for the restarted app.
        assert_eq!(lines.len(), 3, "{said}");
        assert!(lines[2].starts_with("OKO_OUT="), "{said}");
        assert!(!lock.exists());
        fs::remove_dir_all(base).unwrap();
    }
}
