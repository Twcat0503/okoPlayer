//! Getting a release's installer into the folder of downloads, whole and
//! unchanged.

use super::Asset;
use sha2::{Digest, Sha256};
use std::{
    fs::{self, File},
    io::{Read, Write},
    path::{Path, PathBuf},
    time::Duration,
};

/// How long to wait to connect, or for more of the file, before giving up.
const STALL: Duration = Duration::from_secs(30);

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Failure {
    /// It did not arrive, or could not be written.
    Incomplete,
    /// What arrived is not what was released.
    Mismatch,
}

/// The file being received, counted and hashed as it comes.
struct Incoming {
    file: File,
    part: PathBuf,
    hash: Sha256,
    received: u64,
}

impl Incoming {
    fn create(part: PathBuf) -> Result<Self, Failure> {
        let file = File::create(&part).map_err(|_| Failure::Incomplete)?;
        Ok(Self { file, part, hash: Sha256::new(), received: 0 })
    }

    /// Add `bytes`, and answer how much of the file is here, in percent.
    fn take(&mut self, bytes: &[u8], asset: &Asset) -> Result<u64, Failure> {
        self.received += bytes.len() as u64;
        if self.received > asset.size {
            return Err(Failure::Mismatch);
        }
        self.file.write_all(bytes).map_err(|_| Failure::Incomplete)?;
        self.hash.update(bytes);
        Ok(self.received * 100 / asset.size)
    }

    fn finish(mut self, asset: &Asset, to: &Path) -> Result<(), Failure> {
        if self.received != asset.size || self.hash.finalize()[..] != asset.sha256 {
            return Err(Failure::Mismatch);
        }
        self.file.flush().map_err(|_| Failure::Incomplete)?;
        drop(self.file);
        fs::rename(&self.part, to).map_err(|_| Failure::Incomplete)
    }
}

/// Whether `file` is all of `asset`.
fn matches(file: &mut File, asset: &Asset) -> bool {
    if file.metadata().map_or(true, |m| m.len() != asset.size) {
        return false;
    }
    let mut hash = Sha256::new();
    let mut buffer = vec![0; 64 * 1024];
    loop {
        match file.read(&mut buffer) {
            Ok(0) => return hash.finalize()[..] == asset.sha256,
            Ok(read) => hash.update(&buffer[..read]),
            Err(_) => return false,
        }
    }
}

pub fn verified(path: &Path, asset: &Asset) -> bool {
    File::open(path).is_ok_and(|mut file| matches(&mut file, asset))
}

/// Where `asset` is received before it is checked.
fn part_of(folder: &Path, asset: &Asset) -> PathBuf {
    folder.join(format!("{}.part", asset.name))
}

/// Delete what a cancelled download left.
pub fn remove_part(folder: &Path, asset: &Asset) {
    let _ = fs::remove_file(part_of(folder, asset));
}

/// GitHub sends a download on to its file host; nowhere else is followed.
fn may_follow(url: &reqwest::Url) -> bool {
    url.scheme() == "https"
        && url.host_str().is_some_and(|host| {
            host == "github.com" || host.ends_with(".githubusercontent.com")
        })
}

/// The installer in `folder`, downloaded unless it is already there. `progress`
/// hears each new percent.
pub async fn download(
    asset: Asset,
    folder: PathBuf,
    progress: impl Fn(u64),
) -> Result<PathBuf, Failure> {
    let path = folder.join(&asset.name);
    let (there, wanted) = (path.clone(), asset.clone());
    if tokio::task::spawn_blocking(move || verified(&there, &wanted)).await.unwrap_or(false) {
        return Ok(path);
    }
    fs::create_dir_all(&folder).map_err(|_| Failure::Incomplete)?;
    let part = part_of(&folder, &asset);
    let result = receive(&asset, &part, &path, progress).await;
    if result.is_err() {
        let _ = fs::remove_file(&part);
    }
    result.map(|()| path)
}

async fn receive(
    asset: &Asset,
    part: &Path,
    path: &Path,
    progress: impl Fn(u64),
) -> Result<(), Failure> {
    let incomplete = |_| Failure::Incomplete;
    let redirects = reqwest::redirect::Policy::custom(|attempt| {
        if attempt.previous().len() < 5 && may_follow(attempt.url()) {
            attempt.follow()
        } else {
            attempt.error("redirected somewhere else")
        }
    });
    let client = reqwest::Client::builder()
        .user_agent(concat!("okoPlayer/", env!("CARGO_PKG_VERSION")))
        .https_only(true)
        .redirect(redirects)
        .connect_timeout(STALL)
        .read_timeout(STALL)
        .build()
        .map_err(incomplete)?;
    let mut response = client
        .get(&asset.url)
        .send()
        .await
        .and_then(reqwest::Response::error_for_status)
        .map_err(incomplete)?;
    let mut incoming = Incoming::create(part.to_path_buf())?;
    let mut told = 0;
    while let Some(chunk) = response.chunk().await.map_err(incomplete)? {
        let percent = incoming.take(&chunk, asset)?;
        if percent > told {
            told = percent;
            progress(percent);
        }
    }
    incoming.finish(asset, path)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// An asset holding "abc".
    fn abc() -> Asset {
        Asset {
            name: "a.msi".into(),
            url: String::new(),
            sha256: Sha256::digest(b"abc").into(),
            size: 3,
        }
    }

    fn take_all(chunks: &[&[u8]], folder: &Path) -> Result<(), Failure> {
        let asset = abc();
        let mut incoming = Incoming::create(part_of(folder, &asset))?;
        for chunk in chunks {
            incoming.take(chunk, &asset)?;
        }
        incoming.finish(&asset, &folder.join(&asset.name))
    }

    #[test]
    fn only_the_released_bytes_are_kept() {
        let folder = std::env::temp_dir().join(format!("oko-download-{}", std::process::id()));
        fs::create_dir_all(&folder).unwrap();
        let path = folder.join("a.msi");
        for wrong in [&[&b"ab"[..]][..], &[b"abcd"], &[b"abd"], &[b"ab", b"cc"]] {
            assert_eq!(take_all(wrong, &folder), Err(Failure::Mismatch), "{wrong:?}");
            assert!(!path.exists());
        }
        assert_eq!(take_all(&[b"a", b"bc"], &folder), Ok(()));
        assert!(verified(&path, &abc()));
        fs::write(&path, b"abd").unwrap();
        assert!(!verified(&path, &abc()));
        fs::remove_dir_all(folder).unwrap();
    }

    #[test]
    fn a_download_is_only_sent_on_within_github() {
        let may = |url: &str| may_follow(&reqwest::Url::parse(url).unwrap());
        assert!(may("https://github.com/a"));
        assert!(may("https://release-assets.githubusercontent.com/a?x=1"));
        assert!(!may("http://release-assets.githubusercontent.com/a"));
        assert!(!may("https://githubusercontent.com.example.com/a"));
        assert!(!may("https://evilgithubusercontent.com/a"));
        assert!(!may("https://example.com/a"));
    }
}
