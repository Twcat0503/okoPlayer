//! Covers kept on this device ahead of need. The engine guesses the songs
//! likely to play soon (the next ones in play order, the one before, the
//! first of a list just opened) and fetches their covers while the music
//! plays, so a song's cover shows the moment it starts instead of after a
//! download. The newest few hundred are kept.

use enji_protocol::enji::Song;
use sha1::{Digest, Sha1};
use std::{
    collections::HashSet,
    path::PathBuf,
    sync::{Mutex, OnceLock},
};

/// How many covers are kept; the oldest go first.
const KEPT: usize = 300;

/// Beside the local songs' covers, which a scan tidies away unless a song
/// uses them.
fn dir() -> PathBuf {
    crate::store::dir().join("song-covers")
}

pub(crate) fn path_of(url: &str) -> PathBuf {
    let name: String = Sha1::digest(url.as_bytes()).iter().map(|byte| format!("{byte:02x}")).collect();
    dir().join(format!("{name}.jpg"))
}

/// `song` with each cover fetched already read from this device, to show
/// now: the address it returns does not outlive the cache.
pub fn localized(mut song: Song) -> Song {
    for picture in [&mut song.cover, &mut song.artwork] {
        let path = path_of(&picture.url);
        if picture.url.starts_with("http") && path.is_file() {
            picture.url = crate::local::file_url(&path);
        }
    }
    drop_missing(&mut song);
    song
}

/// The file in this cache that `url` reads, whether it is still there or not.
fn cached_file(url: &str) -> Option<PathBuf> {
    if !url.starts_with("file:") {
        return None;
    }
    bern::files::file_path(url).filter(|path| path.parent() == Some(dir().as_path()))
}

/// Whether `url` is a path into this cache.
pub fn is_cached(url: &str) -> bool {
    cached_file(url).is_some()
}

/// Whether a saved song of NetEase holds a path into this cache in place of a
/// cover's web address, as earlier versions wrote it.
pub fn stale(song: &Song) -> bool {
    song.id > 0 && (is_cached(&song.cover.url) || is_cached(&song.artwork.url))
}

/// No cover, rather than a path into the cache whose file is gone.
pub fn drop_missing(song: &mut Song) {
    for picture in [&mut song.cover, &mut song.artwork] {
        if cached_file(&picture.url).is_some_and(|path| !path.is_file()) {
            picture.url.clear();
        }
    }
}

/// Put the web addresses of `web` where `song` holds paths into this cache;
/// whether any was.
pub fn heal(song: &mut Song, web: &Song) -> bool {
    let mut healed = false;
    for (picture, web) in [(&mut song.cover, &web.cover), (&mut song.artwork, &web.artwork)] {
        if web.url.starts_with("http") && is_cached(&picture.url) {
            *picture = web.clone();
            healed = true;
        }
    }
    healed
}

/// Give `song` back the addresses `kept` has where it reads from this cache.
pub fn unlocalize(song: &mut Song, kept: &Song) {
    for (picture, kept) in [(&mut song.cover, &kept.cover), (&mut song.artwork, &kept.artwork)] {
        if is_cached(&picture.url) && !is_cached(&kept.url) {
            *picture = kept.clone();
        }
    }
}

/// The covers being fetched now.
fn fetching() -> &'static Mutex<HashSet<String>> {
    static FETCHING: OnceLock<Mutex<HashSet<String>>> = OnceLock::new();
    FETCHING.get_or_init(Mutex::default)
}

/// Fetch the covers of `songs` this device does not keep yet, one after
/// another, away from the worker.
pub fn prefetch(http: &reqwest::Client, songs: &[Song]) {
    let mut wanted = Vec::new();
    {
        let mut fetching = fetching().lock().unwrap_or_else(|e| e.into_inner());
        for song in songs {
            for url in [&song.artwork.url, &song.cover.url] {
                if url.starts_with("http") && !path_of(url).is_file() && fetching.insert(url.clone()) {
                    wanted.push(url.clone());
                }
            }
        }
    }
    if wanted.is_empty() {
        return;
    }
    let http = http.clone();
    tokio::spawn(async move {
        for url in wanted {
            let got = async { http.get(&url).send().await?.error_for_status()?.bytes().await };
            if let Ok(bytes) = got.await
                && !bytes.is_empty()
            {
                let path = path_of(&url);
                let partial = path.with_extension("part");
                let _ = std::fs::create_dir_all(dir());
                // Whole or not at all: a cover is read only once it is in place.
                if std::fs::write(&partial, &bytes).is_ok() {
                    let _ = std::fs::rename(&partial, &path);
                }
            }
            fetching().lock().unwrap_or_else(|e| e.into_inner()).remove(&url);
        }
        tidy();
        enji_kit::cache::trim_current();
    });
}

/// Keep the newest covers only.
fn tidy() {
    let Ok(entries) = std::fs::read_dir(dir()) else { return };
    let mut kept: Vec<(std::time::SystemTime, PathBuf)> = entries
        .flatten()
        .filter(|entry| entry.path().extension().is_some_and(|extension| extension == "jpg"))
        .filter_map(|entry| Some((entry.metadata().ok()?.modified().ok()?, entry.path())))
        .collect();
    if kept.len() <= KEPT {
        return;
    }
    kept.sort_by(|a, b| b.0.cmp(&a.0));
    for (_, path) in kept.drain(KEPT..) {
        let _ = std::fs::remove_file(path);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use bern::media::MediaSource;

    fn song(id: i64, cover: &str, artwork: &str) -> Song {
        let value = serde_json::json!({ "id": id, "cover": cover, "artwork": artwork });
        enji_kit::convert::song_from_json(&value, 0)
    }

    /// A path into the cache; the file is not made.
    fn saved(url: &str) -> String {
        crate::local::file_url(&path_of(url))
    }

    #[test]
    fn paths_into_the_cache_are_told_from_local_songs_covers() {
        let path = saved("https://p1.music.126.net/a.jpg");
        assert!(is_cached(&path));
        assert!(stale(&song(5, &path, "")));
        assert!(stale(&song(5, "", &path)));
        assert!(!stale(&song(-5, &path, &path)), "a local song is never healed");
        let local = crate::local::file_url(&crate::store::dir().join("covers").join("a.jpg"));
        for url in [local.as_str(), "https://p1.music.126.net/a.jpg", ""] {
            assert!(!is_cached(url), "{url}");
        }
        let mut shown = song(5, &path, &local);
        drop_missing(&mut shown);
        assert_eq!((shown.cover.url.as_str(), shown.artwork.url.as_str()), ("", local.as_str()));
    }

    #[test]
    fn healing_replaces_both_addresses() {
        let web = song(5, "https://p1.music.126.net/b.jpg?param=200y200", "https://p1.music.126.net/b.jpg?param=800y800");
        let mut old = song(5, &saved("https://p1.music.126.net/a.jpg"), &saved("https://p1.music.126.net/c.jpg"));
        assert!(heal(&mut old, &web));
        assert_eq!((&old.cover.url, &old.artwork.url), (&web.cover.url, &web.artwork.url));
        assert!(!heal(&mut old, &web));
        old.cover = MediaSource::new("file:///C:/Music/cover.jpg");
        assert!(!heal(&mut old, &web));
    }

    #[test]
    fn each_cover_has_a_file_of_its_own() {
        let small = path_of("https://p1.music.126.net/a.jpg?param=200y200");
        let large = path_of("https://p1.music.126.net/a.jpg?param=800y800");
        assert_ne!(small, large);
        assert_eq!(small, path_of("https://p1.music.126.net/a.jpg?param=200y200"));
        assert_eq!(small.extension().unwrap(), "jpg");
    }
}
