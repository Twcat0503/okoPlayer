//! The sign-in data: the account's cookie and the saved accounts. Kept in
//! files of the app's folder, or in the login Keychain on macOS when the app's
//! profile names a service.
//!
//! Nothing here logs or puts in an error what is kept.

use std::{
    collections::HashMap,
    io,
    sync::{Mutex, MutexGuard, OnceLock},
};

/// The cookie of the account signed in now.
pub const COOKIE: &str = "cookie";
/// The saved accounts, with their cookies, as JSON.
pub const ACCOUNTS: &str = "accounts";

trait Backend: Send + Sync {
    /// `Ok(None)` when nothing is kept under `name`.
    fn read(&self, name: &str) -> io::Result<Option<String>>;
    fn write(&self, name: &str, value: &str) -> io::Result<()>;
    /// Removing what is not there is not an error.
    fn remove(&self, name: &str) -> io::Result<()>;
}

/// What a backend last answered for a name.
enum Answer {
    /// `None` for nothing kept.
    Kept(Option<String>),
    /// The read failed. Asking again could prompt the user again.
    Failed(io::ErrorKind, String),
}

/// A backend and what it last answered, so that repeated reads stay off it.
struct Cached {
    backend: Box<dyn Backend>,
    answers: Mutex<HashMap<String, Answer>>,
}

impl Cached {
    fn new(backend: impl Backend + 'static) -> Self {
        Self { backend: Box::new(backend), answers: Mutex::default() }
    }

    fn answers(&self) -> MutexGuard<'_, HashMap<String, Answer>> {
        self.answers.lock().unwrap_or_else(|e| e.into_inner())
    }

    fn read(&self, name: &str) -> io::Result<Option<String>> {
        let mut answers = self.answers();
        match answers.get(name) {
            Some(Answer::Kept(value)) => Ok(value.clone()),
            Some(Answer::Failed(kind, message)) => Err(io::Error::new(*kind, message.clone())),
            None => self.ask(&mut answers, name),
        }
    }

    /// Ask the backend, whatever it answered before.
    fn reread(&self, name: &str) -> io::Result<Option<String>> {
        self.ask(&mut self.answers(), name)
    }

    fn ask(&self, answers: &mut HashMap<String, Answer>, name: &str) -> io::Result<Option<String>> {
        match self.backend.read(name) {
            Ok(value) => {
                answers.insert(name.to_string(), Answer::Kept(value.clone()));
                Ok(value)
            }
            Err(error) => {
                // An answer had before still stands; a failure is logged once.
                if !answers.contains_key(name) {
                    eprintln!("credentials: cannot read {name}: {error}");
                    answers.insert(name.to_string(), Answer::Failed(error.kind(), error.to_string()));
                }
                Err(error)
            }
        }
    }

    fn write(&self, name: &str, value: &str) -> io::Result<()> {
        let mut answers = self.answers();
        self.backend
            .write(name, value)
            .inspect_err(|error| eprintln!("credentials: cannot write {name}: {error}"))?;
        answers.insert(name.to_string(), Answer::Kept(Some(value.to_string())));
        Ok(())
    }

    /// Even when it fails, `name` reads as nothing for the rest of the run:
    /// a sign-out must hold.
    fn remove(&self, name: &str) -> io::Result<()> {
        let mut answers = self.answers();
        answers.insert(name.to_string(), Answer::Kept(None));
        self.backend
            .remove(name)
            .inspect_err(|error| eprintln!("credentials: cannot remove {name}: {error}"))
    }
}

/// Files readable only by the user: `cookie.txt` and `accounts.json`.
#[cfg_attr(feature = "memory-credentials", allow(dead_code))]
struct FileBackend {
    dir: std::path::PathBuf,
}

#[cfg_attr(feature = "memory-credentials", allow(dead_code))]
impl FileBackend {
    fn path(&self, name: &str) -> io::Result<std::path::PathBuf> {
        match name {
            COOKIE => Ok(self.dir.join("cookie.txt")),
            ACCOUNTS => Ok(self.dir.join("accounts.json")),
            _ => Err(io::Error::new(io::ErrorKind::InvalidInput, "unknown credential name")),
        }
    }
}

#[cfg_attr(feature = "memory-credentials", allow(dead_code))]
fn owner_only(path: &std::path::Path) -> io::Result<()> {
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        std::fs::set_permissions(path, std::fs::Permissions::from_mode(0o600))?;
    }
    #[cfg(not(unix))]
    let _ = path;
    Ok(())
}

impl Backend for FileBackend {
    fn read(&self, name: &str) -> io::Result<Option<String>> {
        match std::fs::read_to_string(self.path(name)?) {
            Ok(text) => Ok(Some(text)),
            Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(None),
            Err(error) => Err(error),
        }
    }

    fn write(&self, name: &str, value: &str) -> io::Result<()> {
        let path = self.path(name)?;
        std::fs::create_dir_all(&self.dir)?;
        // The saved accounts are replaced in one step.
        if name == ACCOUNTS {
            let tmp = self.dir.join("accounts.json.tmp");
            std::fs::write(&tmp, value)?;
            owner_only(&tmp)?;
            std::fs::rename(&tmp, &path)?;
            let _ = owner_only(&path);
            Ok(())
        } else {
            std::fs::write(&path, value)?;
            owner_only(&path)
        }
    }

    fn remove(&self, name: &str) -> io::Result<()> {
        match std::fs::remove_file(self.path(name)?) {
            Err(error) if error.kind() != io::ErrorKind::NotFound => Err(error),
            _ => Ok(()),
        }
    }
}

/// Generic passwords in the login Keychain, the account being the name.
#[cfg(target_os = "macos")]
#[cfg_attr(feature = "memory-credentials", allow(dead_code))]
struct KeychainBackend {
    service: &'static str,
}

#[cfg(target_os = "macos")]
#[cfg_attr(feature = "memory-credentials", allow(dead_code))]
mod keychain {
    use super::{Backend, KeychainBackend};
    use security_framework::{
        base::Error,
        passwords::{delete_generic_password, get_generic_password, set_generic_password},
    };
    use std::io;

    /// `errSecItemNotFound`.
    const NOT_FOUND: i32 = -25300;

    fn failed(error: Error) -> io::Error {
        io::Error::other(format!("Keychain error {}: {error}", error.code()))
    }

    impl Backend for KeychainBackend {
        fn read(&self, name: &str) -> io::Result<Option<String>> {
            match get_generic_password(self.service, name) {
                // The bytes stay out of the error.
                Ok(bytes) => String::from_utf8(bytes)
                    .map(Some)
                    .map_err(|_| io::Error::new(io::ErrorKind::InvalidData, "Keychain item is not UTF-8")),
                Err(error) if error.code() == NOT_FOUND => Ok(None),
                Err(error) => Err(failed(error)),
            }
        }

        fn write(&self, name: &str, value: &str) -> io::Result<()> {
            set_generic_password(self.service, name, value.as_bytes()).map_err(failed)
        }

        fn remove(&self, name: &str) -> io::Result<()> {
            match delete_generic_password(self.service, name) {
                Err(error) if error.code() != NOT_FOUND => Err(failed(error)),
                _ => Ok(()),
            }
        }
    }
}

/// Keeps nothing beyond the process: what tests run on, so that they never
/// touch the user's Keychain or files.
#[cfg(any(test, feature = "memory-credentials"))]
#[derive(Default)]
struct MemoryBackend(Mutex<HashMap<String, String>>);

#[cfg(any(test, feature = "memory-credentials"))]
impl Backend for MemoryBackend {
    fn read(&self, name: &str) -> io::Result<Option<String>> {
        Ok(self.0.lock().unwrap_or_else(|e| e.into_inner()).get(name).cloned())
    }

    fn write(&self, name: &str, value: &str) -> io::Result<()> {
        self.0.lock().unwrap_or_else(|e| e.into_inner()).insert(name.to_string(), value.to_string());
        Ok(())
    }

    fn remove(&self, name: &str) -> io::Result<()> {
        self.0.lock().unwrap_or_else(|e| e.into_inner()).remove(name);
        Ok(())
    }
}

/// The Keychain service in use, if the Keychain is.
fn keychain_service() -> Option<&'static str> {
    crate::profile::current().keychain_service.filter(|_| cfg!(target_os = "macos"))
}

/// Whether the cookie is kept in a file that can be handed on.
pub fn kept_in_files() -> bool {
    keychain_service().is_none()
}

fn global() -> &'static Cached {
    static GLOBAL: OnceLock<Cached> = OnceLock::new();
    GLOBAL.get_or_init(|| {
        #[cfg(any(test, feature = "memory-credentials"))]
        {
            Cached::new(MemoryBackend::default())
        }
        #[cfg(not(any(test, feature = "memory-credentials")))]
        {
            #[cfg(target_os = "macos")]
            if let Some(service) = keychain_service() {
                return Cached::new(KeychainBackend { service });
            }
            Cached::new(FileBackend { dir: crate::store::dir() })
        }
    })
}

/// What is kept under `name`, `Ok(None)` for nothing. A failure is remembered
/// for the rest of the run, or until a write or a removal.
pub fn read(name: &str) -> io::Result<Option<String>> {
    global().read(name)
}

/// Read past a remembered answer: for what is about to be replaced.
pub fn reread(name: &str) -> io::Result<Option<String>> {
    global().reread(name)
}

pub fn write(name: &str, value: &str) -> io::Result<()> {
    global().write(name, value)
}

/// Remove `name`. It reads as nothing afterwards even when this fails.
pub fn remove(name: &str) -> io::Result<()> {
    global().remove(name)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::{
        Arc,
        atomic::{AtomicBool, AtomicUsize, Ordering},
    };

    /// A memory backend that counts its reads and can be made to fail.
    #[derive(Clone, Default)]
    struct Probe {
        memory: Arc<MemoryBackend>,
        reads: Arc<AtomicUsize>,
        failing: Arc<AtomicBool>,
    }

    impl Probe {
        fn check(&self) -> io::Result<()> {
            if self.failing.load(Ordering::Relaxed) {
                return Err(io::Error::other("locked"));
            }
            Ok(())
        }
    }

    impl Backend for Probe {
        fn read(&self, name: &str) -> io::Result<Option<String>> {
            self.reads.fetch_add(1, Ordering::Relaxed);
            self.check()?;
            self.memory.read(name)
        }

        fn write(&self, name: &str, value: &str) -> io::Result<()> {
            self.check()?;
            self.memory.write(name, value)
        }

        fn remove(&self, name: &str) -> io::Result<()> {
            self.check()?;
            self.memory.remove(name)
        }
    }

    #[test]
    fn reads_are_cached_whether_something_is_kept_or_not() {
        let probe = Probe::default();
        probe.memory.write(COOKIE, "one").unwrap();
        let cached = Cached::new(probe.clone());
        assert_eq!(cached.read(COOKIE).unwrap().as_deref(), Some("one"));
        assert_eq!(cached.read(COOKIE).unwrap().as_deref(), Some("one"));
        assert_eq!(cached.read(ACCOUNTS).unwrap(), None);
        assert_eq!(cached.read(ACCOUNTS).unwrap(), None);
        assert_eq!(probe.reads.load(Ordering::Relaxed), 2);
    }

    #[test]
    fn a_failed_read_is_asked_once_until_reread_or_replaced() {
        let probe = Probe::default();
        probe.memory.write(COOKIE, "one").unwrap();
        probe.failing.store(true, Ordering::Relaxed);
        let cached = Cached::new(probe.clone());
        assert!(cached.read(COOKIE).is_err());
        probe.failing.store(false, Ordering::Relaxed);
        assert!(cached.read(COOKIE).is_err());
        assert_eq!(probe.reads.load(Ordering::Relaxed), 1);

        assert_eq!(cached.reread(COOKIE).unwrap().as_deref(), Some("one"));
        assert_eq!(cached.read(COOKIE).unwrap().as_deref(), Some("one"));
        assert_eq!(probe.reads.load(Ordering::Relaxed), 2);

        // A write clears a remembered failure too.
        probe.failing.store(true, Ordering::Relaxed);
        assert!(cached.read(ACCOUNTS).is_err());
        assert!(cached.reread(ACCOUNTS).is_err());
        probe.failing.store(false, Ordering::Relaxed);
        cached.write(ACCOUNTS, "two").unwrap();
        assert_eq!(cached.read(ACCOUNTS).unwrap().as_deref(), Some("two"));
        assert_eq!(probe.reads.load(Ordering::Relaxed), 4);
    }

    #[test]
    fn a_failed_write_keeps_the_old_value_and_a_failed_remove_reads_as_nothing() {
        let probe = Probe::default();
        let cached = Cached::new(probe.clone());
        cached.write(COOKIE, "one").unwrap();
        probe.failing.store(true, Ordering::Relaxed);
        assert!(cached.write(COOKIE, "two").is_err());
        assert_eq!(cached.read(COOKIE).unwrap().as_deref(), Some("one"));
        assert!(cached.remove(COOKIE).is_err());
        assert_eq!(cached.read(COOKIE).unwrap(), None);
        assert_eq!(probe.memory.read(COOKIE).unwrap().as_deref(), Some("one"));
        probe.failing.store(false, Ordering::Relaxed);
        cached.remove(COOKIE).unwrap();
        cached.remove(COOKIE).unwrap();
        assert_eq!(probe.memory.read(COOKIE).unwrap(), None);
        assert_eq!(probe.reads.load(Ordering::Relaxed), 0);
    }

    #[test]
    fn files_are_private_and_missing_ones_are_nothing() {
        let dir = std::env::temp_dir().join(format!("enji-credentials-test-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        let files = FileBackend { dir: dir.clone() };
        for (name, file) in [(COOKIE, "cookie.txt"), (ACCOUNTS, "accounts.json")] {
            assert_eq!(files.read(name).unwrap(), None);
            files.write(name, "kept").unwrap();
            assert_eq!(files.read(name).unwrap().as_deref(), Some("kept"));
            #[cfg(unix)]
            {
                use std::os::unix::fs::PermissionsExt;
                let mode = std::fs::metadata(dir.join(file)).unwrap().permissions().mode();
                assert_eq!(mode & 0o777, 0o600);
            }
            files.remove(name).unwrap();
            files.remove(name).unwrap();
            assert!(!dir.join(file).exists());
        }
        assert!(!dir.join("accounts.json.tmp").exists());
        let _ = std::fs::remove_dir_all(dir);
    }

    #[cfg(target_os = "macos")]
    #[test]
    #[ignore = "writes to the login Keychain"]
    fn keychain_keeps_and_removes_an_item() {
        let keychain = KeychainBackend { service: "dev.okoplayer.test" };
        keychain.remove("test").unwrap();
        assert_eq!(keychain.read("test").unwrap(), None);
        let written = keychain.write("test", "one").and_then(|()| keychain.write("test", "two"));
        let read = keychain.read("test");
        keychain.remove("test").unwrap();
        written.unwrap();
        assert_eq!(read.unwrap().as_deref(), Some("two"));
        assert_eq!(keychain.read("test").unwrap(), None);
    }
}
