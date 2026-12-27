//! Installing a newer version on macOS: the app in the verified .dmg is copied
//! aside and checked, and a hidden shell script swaps it in once this one has
//! quit, then opens it.

use super::PENDING;
use std::{
    ffi::{CString, OsStr, c_char, c_int},
    fs, io,
    os::unix::{ffi::OsStrExt, process::CommandExt},
    path::{Path, PathBuf},
    process::{Command, Stdio},
};

/// The folder, next to the download, that the new version is made ready in.
const WORK: &str = "install";

/// A verified download made ready to be installed.
pub struct Prepared {
    /// The bundle that is running, to be replaced.
    app: PathBuf,
    /// The checked copy of the new one.
    staged: PathBuf,
    version: String,
    /// The folder of downloads.
    updates: PathBuf,
}

/// The `X.app` that holds `X.app/Contents/MacOS/bin`.
fn bundle_of(exe: &Path) -> Option<PathBuf> {
    let macos = exe.parent().filter(|folder| folder.ends_with("MacOS"))?;
    let contents = macos.parent().filter(|folder| folder.ends_with("Contents"))?;
    let app = contents.parent()?;
    (app.extension() == Some(OsStr::new("app"))).then(|| app.into())
}

/// The bundle of `exe`, unless macOS runs it from a throwaway read-only copy,
/// as it does with a quarantined app that was never moved.
fn lasting_bundle(exe: &Path) -> Option<PathBuf> {
    bundle_of(exe).filter(|app| app.iter().all(|part| part != "AppTranslocation"))
}

fn running_bundle() -> Option<PathBuf> {
    lasting_bundle(&std::env::current_exe().ok()?)
}

/// Whether this user may write at `path`; a read-only volume says no too.
fn writable(path: &Path) -> bool {
    // SAFETY: this is how the C library, which std links, declares it.
    unsafe extern "C" {
        fn access(path: *const c_char, mode: c_int) -> c_int;
    }
    const W_OK: c_int = 2;
    CString::new(path.as_os_str().as_bytes()).is_ok_and(|path| {
        // SAFETY: the string ends in zero, outlives the call and is only read.
        unsafe { access(path.as_ptr(), W_OK) == 0 }
    })
}

/// Whether this copy of the app can install a newer one itself.
pub fn can_install() -> bool {
    running_bundle().is_some_and(|app| {
        !app.is_symlink() && app.parent().is_some_and(writable) && writable(&app)
    })
}

/// Run a system tool and answer what it printed, or how `step` failed.
fn run(step: &str, command: &mut Command) -> Result<String, String> {
    let output =
        command.stdin(Stdio::null()).output().map_err(|e| format!("{step} failed: {e}"))?;
    if output.status.success() {
        return Ok(String::from_utf8_lossy(&output.stdout).trim().to_string());
    }
    let said = String::from_utf8_lossy(&output.stderr);
    Err(match said.trim().lines().next() {
        Some(line) => format!("{step} failed: {line}"),
        None => format!("{step} failed"),
    })
}

fn detach(mount: &Path, force: bool) -> Result<String, String> {
    let mut command = Command::new("/usr/bin/hdiutil");
    command.arg("detach").arg(mount);
    if force {
        command.arg("-force");
    }
    run("unmounting the disk image", &mut command)
}

/// A disk image mounted at this folder, unmounted when dropped.
struct Mounted<'a>(&'a Path);

impl Drop for Mounted<'_> {
    fn drop(&mut self) {
        if detach(self.0, false).is_err() {
            let _ = detach(self.0, true);
        }
    }
}

/// Copy the one app in the disk image at `file` to `to`.
fn copy_out(file: &Path, mount: &Path, to: &Path) -> Result<(), String> {
    run(
        "mounting the disk image",
        Command::new("/usr/bin/hdiutil")
            .args(["attach", "-nobrowse", "-readonly", "-noautoopen", "-mountpoint"])
            .args([mount, file]),
    )?;
    let _mounted = Mounted(mount);
    // The entry's own type: a symlink to a folder does not count.
    let mut apps = fs::read_dir(mount)
        .map_err(|e| format!("reading the disk image failed: {e}"))?
        .flatten()
        .filter(|entry| entry.path().extension() == Some(OsStr::new("app")))
        .filter(|entry| entry.file_type().is_ok_and(|kind| kind.is_dir()));
    let (Some(app), None) = (apps.next(), apps.next()) else {
        return Err("the disk image does not hold exactly one app".into());
    };
    run("copying the app", Command::new("/usr/bin/ditto").arg(app.path()).arg(to))?;
    Ok(())
}

fn plist_value(app: &Path, key: &str) -> Result<String, String> {
    run(
        "reading Info.plist",
        Command::new("/usr/bin/plutil")
            .args(["-extract", key, "raw", "-o", "-"])
            .arg(app.join("Contents/Info.plist")),
    )
}

/// The new version of `app`, copied into `work` and found to be what it says.
fn stage(app: &Path, file: &Path, version: &str, work: &Path) -> Result<PathBuf, String> {
    let (mount, staged) = (work.join("mount"), work.join("new.app"));
    fs::create_dir_all(&mount).map_err(|e| format!("creating the work folder failed: {e}"))?;
    copy_out(file, &mount, &staged)?;
    run(
        "checking the signature",
        Command::new("/usr/bin/codesign").args(["--verify", "--strict", "--deep"]).arg(&staged),
    )?;
    if plist_value(&staged, "CFBundleIdentifier")? != plist_value(app, "CFBundleIdentifier")? {
        return Err("the disk image holds another app".into());
    }
    if plist_value(&staged, "CFBundleShortVersionString")? != version {
        return Err("the disk image holds another version".into());
    }
    Ok(staged)
}

/// Remove what an earlier attempt left among the downloads in `updates`: a copy
/// never restarted into, or a disk image still mounted.
pub fn clear(updates: &Path) -> io::Result<()> {
    let work = updates.join(WORK);
    let mount = work.join("mount");
    if mount.exists() {
        let _ = detach(&mount, true);
    }
    if work.exists() { fs::remove_dir_all(work) } else { Ok(()) }
}

fn prepare_for(app: &Path, file: &Path, version: &str) -> Result<Prepared, String> {
    let updates = file.parent().ok_or("the download has no folder")?;
    let work = updates.join(WORK);
    clear(updates).map_err(|e| format!("clearing the work folder failed: {e}"))?;
    match stage(app, file, version, &work) {
        Ok(staged) => Ok(Prepared {
            app: app.into(),
            staged,
            version: version.into(),
            updates: updates.into(),
        }),
        Err(error) => {
            let _ = fs::remove_dir_all(&work);
            Err(error)
        }
    }
}

/// Make the verified download at `file` ready. May take seconds.
pub fn prepare(file: &Path, version: &str) -> Result<Prepared, String> {
    let app = running_bundle().ok_or("the app cannot be replaced where it is")?;
    prepare_for(&app, file, version)
}

/// Given the app's process id, its bundle, the new copy and the work folder:
/// wait for the app to end, swap the two, clean up and open what is there.
const SCRIPT: &str = r#"
[ -n "$1" ] && [ -n "$2" ] && [ -n "$3" ] && [ -n "$4" ] || exit 1
case "$2" in *.app) ;; *) exit 1 ;; esac

# Ten minutes, after which the app is taken to be staying.
tries=0
while kill -0 "$1" 2>/dev/null; do
    tries=$((tries + 1))
    if [ "$tries" -gt 3000 ]; then /bin/rm -rf -- "$4"; exit 1; fi
    /bin/sleep 0.2
done

old="${2%/*}/.${2##*/}.old"
# Without the app, what an interrupted swap set aside is the only copy.
if [ -e "$2" ]; then /bin/rm -rf -- "$old"; elif [ -e "$old" ]; then /bin/mv -- "$old" "$2"; fi
# Were `old` still there, the app would be moved into it.
if [ ! -e "$old" ] && /bin/mv -- "$2" "$old"; then
    if /bin/mv -- "$3" "$2"; then
        /bin/rm -rf -- "$old"
    else
        /bin/rm -rf -- "$2"
        /bin/mv -- "$old" "$2"
    fi
fi

# Before opening: the new app empties the folder of downloads as it starts.
/bin/rm -rf -- "$4"
for try in 1 2 3 4 5; do
    /usr/bin/open "$2" && exit 0
    /bin/sleep 1
done
exit 1
"#;

/// The script as a process of its own, which outlives this one. Paths reach it
/// as arguments only, so none of them is read as a command.
fn helper(script: &str, pid: u32, app: &Path, staged: &Path, work: &Path) -> Command {
    let mut command = Command::new("/bin/sh");
    command
        .args(["-c", script, "okoplayer-update"])
        .arg(pid.to_string())
        .args([app, staged, work])
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .current_dir("/")
        .process_group(0);
    command
}

/// Start the helper that installs `prepared` once the app has ended.
pub fn restart(prepared: &Prepared) -> Result<(), String> {
    let Prepared { app, staged, version, updates } = prepared;
    if !staged.is_dir() {
        return Err("the prepared copy is gone".into());
    }
    if !app.is_dir() {
        return Err("the app is no longer where it was".into());
    }
    if !app.parent().is_some_and(writable) {
        return Err("the app's folder cannot be written to".into());
    }
    let pending = updates.join(PENDING);
    fs::write(&pending, version).map_err(|e| e.to_string())?;
    // Not waited for: it waits for this process.
    helper(SCRIPT, std::process::id(), app, staged, &updates.join(WORK)).spawn().map(drop).map_err(
        |error| {
            let _ = fs::remove_file(pending);
            error.to_string()
        },
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{
        os::unix::fs::symlink,
        process::Child,
        time::{Duration, Instant},
    };

    const ID: &str = "io.github.twcat0503.okoplayer.test";

    /// A folder of one test, removed when dropped.
    struct Scratch(PathBuf);

    impl Scratch {
        fn new(name: &str) -> Self {
            let id = std::process::id();
            let folder = std::env::temp_dir().join(format!("oko-update-{name}-{id}"));
            let _ = fs::remove_dir_all(&folder);
            fs::create_dir_all(&folder).unwrap();
            Self(folder.canonicalize().unwrap())
        }
    }

    impl Drop for Scratch {
        fn drop(&mut self) {
            let _ = fs::remove_dir_all(&self.0);
        }
    }

    #[test]
    fn only_an_app_bundle_that_stays_put_is_replaced() {
        let of = |exe: &str| bundle_of(Path::new(exe));
        assert_eq!(
            of("/Applications/a b.app/Contents/MacOS/x"),
            Some("/Applications/a b.app".into())
        );
        for exe in [
            "/usr/local/bin/x",
            "/a/target/debug/x",
            "/a/x.app/Contents/x",
            "/a/x.app/MacOS/x",
            "/a/x/Contents/MacOS/x",
            "/a/x.app/Contents/Resources/x",
        ] {
            assert_eq!(of(exe), None, "{exe}");
        }
        let moved = "/private/var/folders/a/T/AppTranslocation/1-2/d/x.app/Contents/MacOS/x";
        assert!(of(moved).is_some());
        assert_eq!(lasting_bundle(Path::new(moved)), None);
        assert!(lasting_bundle(Path::new("/Applications/x.app/Contents/MacOS/x")).is_some());
    }

    /// An installed app and a new one beside the downloads, in a folder whose
    /// name a shell could take for much else.
    struct Swap {
        app: PathBuf,
        staged: PathBuf,
        work: PathBuf,
        old: PathBuf,
        opened: PathBuf,
        _scratch: Scratch,
    }

    impl Swap {
        fn new(name: &str) -> Self {
            let scratch = Scratch::new(name);
            let folder = scratch.0.join(r#"A & B 'q' "d" $HOME 100%"#);
            let app = folder.join("-oko Player.app");
            let work = folder.join("updates").join(WORK);
            let staged = work.join("new.app");
            for (app, holds) in [(&app, "old"), (&staged, "new")] {
                fs::create_dir_all(app).unwrap();
                fs::write(app.join("holds"), holds).unwrap();
            }
            let old = folder.join(".-oko Player.app.old");
            let opened = scratch.0.join("opened");
            Self { app, staged, work, old, opened, _scratch: scratch }
        }

        /// The real script, with `open` replaced by a line that writes down
        /// what it was given, and whether the work folder was still there.
        fn start(&self, pid: u32) -> Child {
            let real = r#"/usr/bin/open "$2""#;
            let stand_in = r#"{ /usr/bin/printf '%s' "$2"; [ ! -e "$4" ] || /usr/bin/printf ' early'; } >"$OKO_OUT""#;
            assert!(SCRIPT.contains(real));
            let script = SCRIPT.replace(real, stand_in);
            let mut command = helper(&script, pid, &self.app, &self.staged, &self.work);
            command.env("OKO_OUT", &self.opened).spawn().unwrap()
        }

        /// Wait for the helper, then check what is left.
        fn ends_with(&self, mut helper: Child, holds: &str) {
            let started = Instant::now();
            while helper.try_wait().unwrap().is_none() {
                if started.elapsed() > Duration::from_secs(20) {
                    helper.kill().unwrap();
                    panic!("the helper did not end");
                }
                std::thread::sleep(Duration::from_millis(50));
            }
            assert!(helper.wait().unwrap().success());
            assert_eq!(fs::read_to_string(self.app.join("holds")).unwrap(), holds);
            assert!(!self.old.exists());
            assert!(!self.work.exists());
            assert_eq!(fs::read_to_string(&self.opened).unwrap(), self.app.to_str().unwrap());
        }
    }

    /// The id of a process that has ended.
    fn ended() -> u32 {
        let mut child = Command::new("/usr/bin/true").spawn().unwrap();
        child.wait().unwrap();
        child.id()
    }

    #[test]
    fn the_helper_waits_then_swaps_cleans_and_opens() {
        let swap = Swap::new("swap");
        // Left by an earlier swap, and in the way of this one.
        fs::create_dir_all(swap.old.join("stale")).unwrap();
        let mut app = Command::new("/bin/sleep").arg("1").spawn().unwrap();
        let helper = swap.start(app.id());
        std::thread::sleep(Duration::from_millis(500));
        assert!(swap.staged.exists() && !swap.opened.exists(), "it did not wait");
        // Reaped, so that `kill -0` stops finding it.
        app.wait().unwrap();
        swap.ends_with(helper, "new");
    }

    #[test]
    fn the_helper_keeps_the_old_app_when_there_is_no_new_one() {
        let swap = Swap::new("restore");
        fs::remove_dir_all(&swap.staged).unwrap();
        swap.ends_with(swap.start(ended()), "old");
    }

    #[test]
    fn the_helper_brings_back_an_app_left_aside() {
        let swap = Swap::new("aside");
        fs::rename(&swap.app, &swap.old).unwrap();
        fs::remove_dir_all(&swap.staged).unwrap();
        swap.ends_with(swap.start(ended()), "old");
    }

    #[test]
    fn the_helper_does_nothing_without_all_it_needs() {
        let swap = Swap::new("empty");
        let empty = Path::new("");
        for (app, staged, work) in [
            (empty, &*swap.staged, &*swap.work),
            (&swap.app, empty, &swap.work),
            (&swap.app, &swap.staged, empty),
            (&swap.work, &swap.staged, &swap.work),
        ] {
            let status = helper(SCRIPT, ended(), app, staged, work).status().unwrap();
            assert!(!status.success());
            assert!(swap.app.exists() && swap.staged.exists());
        }
    }

    fn tool(command: &mut Command) {
        run("the tool", command).unwrap();
    }

    fn fake_app(app: &Path, id: &str, version: &str) {
        let contents = app.join("Contents");
        fs::create_dir_all(contents.join("MacOS")).unwrap();
        fs::create_dir_all(contents.join("Resources")).unwrap();
        fs::write(contents.join("Resources/note.txt"), "sealed").unwrap();
        fs::copy("/usr/bin/true", contents.join("MacOS/oko")).unwrap();
        let plist = format!(
            r#"<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>oko</string>
<key>CFBundleIdentifier</key><string>{id}</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>{version}</string>
</dict></plist>"#
        );
        fs::write(contents.join("Info.plist"), plist).unwrap();
        tool(Command::new("/usr/bin/codesign").args(["-f", "-s", "-"]).arg(app));
    }

    /// A disk image laid out as a release's is, holding what `change` leaves of
    /// a signed app of version 2.0.0.
    fn image(folder: &Path, name: &str, change: impl Fn(&Path)) -> PathBuf {
        let source = folder.join(name);
        let app = source.join("okoPlayer.app");
        fake_app(&app, ID, "2.0.0");
        change(&app);
        symlink("/Applications", source.join("Applications")).unwrap();
        let file = folder.join("updates").join(format!("{name}.dmg"));
        fs::create_dir_all(file.parent().unwrap()).unwrap();
        tool(
            Command::new("/usr/bin/hdiutil")
                .args(["create", "-format", "UDZO", "-volname", "oko-test", "-srcfolder"])
                .args([&source, &file]),
        );
        file
    }

    #[test]
    fn only_a_sound_copy_of_this_app_in_that_version_is_prepared() {
        let scratch = Scratch::new("prepare");
        let folder = &scratch.0;
        let installed = folder.join("installed/okoPlayer.app");
        fake_app(&installed, ID, "1.0.0");
        let other = folder.join("installed/other.app");
        fake_app(&other, "io.example.other", "1.0.0");
        let good = image(folder, "good", |_| {});
        let broken = image(folder, "broken", |app| {
            fs::write(app.join("Contents/Resources/note.txt"), "changed").unwrap();
        });
        let work = folder.join("updates").join(WORK);
        let nothing_mounted = || {
            let info = run("info", Command::new("/usr/bin/hdiutil").arg("info")).unwrap();
            assert!(!info.contains(work.to_str().unwrap()), "{info}");
        };

        let before = fs::read(&good).unwrap();
        let prepared = prepare_for(&installed, &good, "2.0.0").unwrap();
        assert_eq!(prepared.staged, work.join("new.app"));
        assert!(prepared.staged.join("Contents/MacOS/oko").is_file());
        assert_eq!(fs::read(&good).unwrap(), before);
        nothing_mounted();

        for (app, file, version, why) in [
            (&installed, &good, "2.0.1", "another version"),
            (&other, &good, "2.0.0", "another app"),
            (&installed, &broken, "2.0.0", "checking the signature failed: "),
        ] {
            let error = prepare_for(app, file, version).err().unwrap();
            assert!(error.contains(why), "{error}");
            assert!(!work.exists(), "{error}");
            nothing_mounted();
        }

        // A copy never restarted into goes at the next start.
        prepare_for(&installed, &good, "2.0.0").unwrap();
        assert_eq!(crate::update::settle(&folder.join("updates"), "1.0.0"), None);
        assert!(!work.exists() && !good.exists());

        // Nothing is started, or noted, for a copy that is gone.
        assert!(restart(&prepared).is_err());
        assert!(!folder.join("updates").join(PENDING).exists());
    }
}
