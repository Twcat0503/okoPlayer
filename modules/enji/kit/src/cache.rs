//! Disk cache management: size, limit and clearing for covers, playlist
//! caches, picture cache and temporary stream buffers. Never touches sign-in
//! credentials or settings.

use crate::store;
use serde_json::json;
use std::{
    fs,
    path::PathBuf,
    sync::{Mutex, MutexGuard},
    time::SystemTime,
};

const FILE: &str = "cache.json";

/// Disk cache limit choices.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Limit {
    Mb128,
    #[default]
    Mb256,
    Mb512,
    Gb1,
}

impl Limit {
    pub const ALL: [Self; 4] = [Self::Mb128, Self::Mb256, Self::Mb512, Self::Gb1];

    pub fn megabytes(self) -> u64 {
        match self {
            Self::Mb128 => 128,
            Self::Mb256 => 256,
            Self::Mb512 => 512,
            Self::Gb1 => 1024,
        }
    }

    pub fn bytes(self) -> u64 {
        self.megabytes() * 1024 * 1024
    }

    pub fn from_mb(mb: u64) -> Option<Self> {
        Self::ALL.into_iter().find(|one| one.megabytes() == mb)
    }
}

fn kept() -> MutexGuard<'static, Option<Limit>> {
    static KEPT: Mutex<Option<Limit>> = Mutex::new(None);
    KEPT.lock().unwrap_or_else(|e| e.into_inner())
}

/// The configured cache limit, or the default (256 MB).
pub fn limit() -> Limit {
    *kept().get_or_insert_with(|| {
        store::read(FILE)["limit_mb"]
            .as_u64()
            .and_then(Limit::from_mb)
            .unwrap_or_default()
    })
}

/// Persist a new cache limit.
pub fn set_limit(next: Limit) {
    *kept() = Some(next);
    store::write(FILE, &json!({ "limit_mb": next.megabytes() }));
}

/// Cache directories managed by okoPlayer.
pub fn dirs() -> Vec<PathBuf> {
    let data = store::dir();
    let mut list = vec![
        data.join("song-covers"),
        data.join("playlists"),
        data.join("stream-cache"),
        spare_stream_dir(),
    ];
    #[cfg(target_os = "windows")]
    list.extend(pictures_dir());
    list
}

/// Where stream files go if the app's folder cannot take them.
pub fn spare_stream_dir() -> PathBuf {
    #[cfg(any(test, feature = "test-data"))]
    {
        // A running app keeps its live stream files in the real one.
        store::dir().join("spare-stream-cache")
    }
    #[cfg(not(any(test, feature = "test-data")))]
    {
        let folder = crate::profile::current().data_folder;
        std::env::temp_dir().join(format!("{}-stream-cache", folder.to_ascii_lowercase()))
    }
}

/// Where the Windows app keeps the pictures it has loaded.
#[cfg(all(target_os = "windows", not(any(test, feature = "test-data"))))]
fn pictures_dir() -> Option<PathBuf> {
    let bundle = match crate::profile::current().data_folder {
        "okoPlayer" => "io.github.twcat0503.okoplayer",
        "okoPlayer-dev" => "com.okoplayer.dev",
        other => other,
    };
    Some(dirs::cache_dir()?.join(bundle).join("Cache").join("pictures"))
}

/// A test that clears the cache must not delete the user's pictures.
#[cfg(all(target_os = "windows", any(test, feature = "test-data")))]
fn pictures_dir() -> Option<PathBuf> {
    Some(store::dir().join("pictures"))
}

/// The name of this run's stream file number `seq`.
pub fn stream_file(seq: u64) -> String {
    format!("stream-{}-{seq}.tmp", std::process::id())
}

/// A stream file of this run is in use while it exists: it goes with the song
/// that holds it, and those of earlier runs go at startup.
fn is_own_stream_file(name: &str) -> bool {
    name.starts_with(&format!("stream-{}-", std::process::id())) && name.ends_with(".tmp")
}

fn collect_files(dirs: &[PathBuf]) -> Vec<(SystemTime, u64, PathBuf)> {
    let mut files = Vec::new();
    for dir in dirs {
        let Ok(entries) = fs::read_dir(dir) else { continue };
        for entry in entries.flatten() {
            let Ok(kind) = entry.file_type() else { continue };
            if !kind.is_file() || entry.file_name().to_str().is_some_and(is_own_stream_file) {
                continue;
            }
            let Ok(meta) = entry.metadata() else { continue };
            let mtime = meta.modified().unwrap_or(SystemTime::UNIX_EPOCH);
            files.push((mtime, meta.len(), entry.path()));
        }
    }
    files
}

/// Total size in bytes of regular files inside `dirs`.
pub fn size_in(dirs: &[PathBuf]) -> u64 {
    collect_files(dirs).iter().map(|(_, len, _)| *len).sum()
}

/// Delete the oldest files inside `dirs` until total size is at most
/// `limit_bytes`. Returns remaining bytes.
pub fn trim_in(dirs: &[PathBuf], limit_bytes: u64) -> u64 {
    let mut files = collect_files(dirs);
    let mut total: u64 = files.iter().map(|(_, len, _)| *len).sum();
    if total <= limit_bytes {
        return total;
    }
    files.sort_by_key(|(mtime, _, _)| *mtime);
    for (_, len, path) in files {
        if total <= limit_bytes {
            break;
        }
        if fs::remove_file(&path).is_ok() {
            total = total.saturating_sub(len);
        }
    }
    total
}

/// Delete all regular files inside `dirs`, ignoring missing or locked files.
/// Returns remaining bytes.
pub fn clear_in(dirs: &[PathBuf]) -> u64 {
    let mut remaining = 0u64;
    for (_, len, path) in collect_files(dirs) {
        match fs::remove_file(&path) {
            Ok(()) => {}
            Err(error) if error.kind() == std::io::ErrorKind::NotFound => {}
            Err(_) => remaining = remaining.saturating_add(len),
        }
    }
    remaining
}

/// Format a byte count for display in settings.
pub fn format_bytes(bytes: u64) -> String {
    if bytes == 0 {
        "0 MB".into()
    } else if bytes < 1024 * 1024 {
        format!("{} KB", bytes.div_ceil(1024))
    } else if bytes < 1024 * 1024 * 1024 {
        format!("{:.1} MB", bytes as f64 / (1024.0 * 1024.0))
    } else {
        format!("{:.2} GB", bytes as f64 / (1024.0 * 1024.0 * 1024.0))
    }
}

pub fn size() -> u64 {
    size_in(&dirs())
}

pub fn trim(limit: Limit) -> u64 {
    trim_in(&dirs(), limit.bytes())
}

pub fn trim_current() -> u64 {
    trim(limit())
}

pub fn clear() -> u64 {
    clear_in(&dirs())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::Duration;

    #[test]
    fn limit_roundtrip_and_default() {
        assert_eq!(Limit::default(), Limit::Mb256);
        for item in Limit::ALL {
            assert_eq!(Limit::from_mb(item.megabytes()), Some(item));
            assert_eq!(item.bytes(), item.megabytes() * 1024 * 1024);
        }
        assert_eq!(Limit::from_mb(999), None);
    }

    #[test]
    fn size_trim_and_clear_only_touch_cache_dirs() {
        let root = std::env::temp_dir().join(format!("enji-cache-test-{}", std::process::id()));
        let _ = fs::remove_dir_all(&root);
        let covers = root.join("song-covers");
        let playlists = root.join("playlists");
        fs::create_dir_all(&covers).unwrap();
        fs::create_dir_all(&playlists).unwrap();

        let protected_cookie = root.join("cookie.dpapi");
        let protected_settings = root.join("settings.json");
        fs::write(&protected_cookie, b"secret").unwrap();
        fs::write(&protected_settings, b"{}").unwrap();

        let old = covers.join("old.jpg");
        let mid = playlists.join("mid.json");
        let new = covers.join("new.jpg");
        fs::write(&old, vec![1u8; 400]).unwrap();
        std::thread::sleep(Duration::from_millis(20));
        fs::write(&mid, vec![2u8; 400]).unwrap();
        std::thread::sleep(Duration::from_millis(20));
        fs::write(&new, vec![3u8; 400]).unwrap();

        let targets = vec![covers.clone(), playlists.clone()];
        assert_eq!(size_in(&targets), 1200);

        let after_trim = trim_in(&targets, 800);
        assert_eq!(after_trim, 800);
        assert!(!old.exists());
        assert!(mid.exists());
        assert!(new.exists());

        assert_eq!(clear_in(&targets), 0);
        assert!(!mid.exists());
        assert!(!new.exists());
        assert!(protected_cookie.exists());
        assert!(protected_settings.exists());
        let _ = fs::remove_dir_all(root);
    }

    #[test]
    fn stream_files_of_this_run_are_left_alone() {
        let root = std::env::temp_dir().join(format!("enji-cache-stream-test-{}", std::process::id()));
        let _ = fs::remove_dir_all(&root);
        fs::create_dir_all(&root).unwrap();
        let own = root.join(stream_file(0));
        let other = root.join(format!("stream-{}-0.tmp", std::process::id().wrapping_add(1)));
        let cached = root.join("cover.jpg");
        let fill = || {
            fs::write(&own, vec![1u8; 100]).unwrap();
            fs::write(&other, vec![2u8; 200]).unwrap();
            fs::write(&cached, vec![3u8; 300]).unwrap();
        };
        let targets = vec![root.clone()];

        fill();
        assert_eq!(size_in(&targets), 500);
        assert_eq!(trim_in(&targets, 0), 0);
        assert!(own.exists());
        assert!(!other.exists());
        assert!(!cached.exists());

        fill();
        assert_eq!(clear_in(&targets), 0);
        assert!(own.exists());
        assert!(!other.exists());
        assert!(!cached.exists());
        let _ = fs::remove_dir_all(root);
    }

    #[test]
    fn format_bytes_formats_readable_sizes() {
        assert_eq!(format_bytes(0), "0 MB");
        assert_eq!(format_bytes(1), "1 KB");
        assert_eq!(format_bytes(2048), "2 KB");
        assert_eq!(format_bytes(3 * 1024 * 1024), "3.0 MB");
        assert_eq!(format_bytes(2 * 1024 * 1024 * 1024), "2.00 GB");
    }
}
