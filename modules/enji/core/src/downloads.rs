//! Songs from NetEase kept on this device: the full song in the chosen
//! quality, its name, singers, album and cover written into the file, and
//! its lyrics beside it as an LRC (a translation as a second line at the
//! same moment), in a folder the library reads. NetEase gives only a
//! preview of a song for members to those who are not; such a song is not
//! downloaded. Which NetEase song each downloaded file is, is kept, so the
//! library knows it without searching.

use crate::{local, lyrics, store};
use enji_kit::downloads::{Folders, Naming};
use enji_protocol::enji::Song;
use lofty::{
    config::WriteOptions,
    picture::{MimeType, Picture, PictureType},
    prelude::*,
    tag::Tag,
};
use ncm_api_rs::ApiClient;
use serde_json::{json, Value};
use std::{
    collections::HashMap,
    fs,
    io::{self, Write},
    path::{Component, Path, PathBuf},
};

/// Where downloads go: the Music folder's `Enji` on a computer, the
/// `Downloads` folder among the music the Files app shows on an iPhone,
/// the app's own folder on Android, Apple Watch and Apple TV.
pub fn dir() -> PathBuf {
    #[cfg(target_os = "ios")]
    {
        store::phone_music_dir().unwrap_or_else(store::dir).join("Downloads")
    }
    #[cfg(any(target_os = "android", target_os = "tvos", target_os = "watchos"))]
    {
        store::dir().join("Downloads")
    }
    #[cfg(all(test, not(any(target_os = "ios", target_os = "android", target_os = "tvos", target_os = "watchos"))))]
    {
        store::dir().join("Downloads")
    }
    #[cfg(all(not(test), not(any(target_os = "ios", target_os = "android", target_os = "tvos", target_os = "watchos"))))]
    {
        dirs::audio_dir().map(|music| music.join(enji_kit::profile::current().data_folder)).unwrap_or_else(|| store::dir().join("Downloads"))
    }
}

/// Whether the file at `url` is one Enji downloaded: it is in the
/// downloads folder.
pub fn holds(url: &str) -> bool {
    static FOLDER_PREFIX: std::sync::OnceLock<String> = std::sync::OnceLock::new();
    let folder = FOLDER_PREFIX.get_or_init(|| local::file_url(&dir()).trim_end_matches('/').to_string());
    url.strip_prefix(folder.as_str()).is_some_and(|rest| rest.starts_with('/'))
}

/// The NetEase song of a downloaded file: its id, album and first singer.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Origin {
    pub id: i64,
    pub album: i64,
    pub artist: i64,
}

/// The NetEase songs of the downloaded files, by the files' URLs.
#[derive(Default)]
pub struct Index(HashMap<String, Origin>);

fn index_path() -> PathBuf {
    store::dir().join("downloads.json")
}

impl Index {
    pub fn load() -> Index {
        let value: Value = fs::read(index_path()).ok().and_then(|bytes| serde_json::from_slice(&bytes).ok()).unwrap_or_default();
        let read = |entry: &Value, key: &str| entry[key].as_i64().unwrap_or(0);
        Index(
            value
                .as_object()
                .map(|entries| {
                    entries
                        .iter()
                        .map(|(url, entry)| {
                            (url.clone(), Origin { id: read(entry, "id"), album: read(entry, "album"), artist: read(entry, "artist") })
                        })
                        .filter(|(_, origin)| origin.id > 0)
                        .collect()
                })
                .unwrap_or_default(),
        )
    }

    fn save(&self) {
        let entries: serde_json::Map<String, Value> = self
            .0
            .iter()
            .map(|(url, origin)| (url.clone(), json!({ "id": origin.id, "album": origin.album, "artist": origin.artist })))
            .collect();
        let _ = fs::create_dir_all(store::dir());
        let _ = fs::write(index_path(), Value::Object(entries).to_string());
    }

    pub fn insert(&mut self, url: String, origin: Origin) {
        self.0.insert(url, origin);
        self.save();
    }

    pub fn remove(&mut self, url: &str) -> bool {
        let removed = self.0.remove(url).is_some();
        if removed {
            self.save();
        }
        removed
    }

    pub fn get(&self, url: &str) -> Option<Origin> {
        self.0.get(url).copied()
    }
}

/// Remove a file, ignoring `NotFound`. On Windows, retries briefly on sharing
/// violations (`ERROR_SHARING_VIOLATION = 32` / `ERROR_ACCESS_DENIED = 5`) in
/// case a short-lived metadata/artwork/scan thread is still closing its handle.
fn remove_file_safely(path: &Path) -> io::Result<()> {
    #[cfg(windows)]
    {
        for attempt in 0..10 {
            match fs::remove_file(path) {
                Ok(()) => return Ok(()),
                Err(e) if e.kind() == io::ErrorKind::NotFound => return Ok(()),
                Err(e) if attempt < 9 && matches!(e.raw_os_error(), Some(32) | Some(5)) => {
                    std::thread::sleep(std::time::Duration::from_millis(50));
                }
                Err(e) => return Err(e),
            }
        }
        Ok(())
    }
    #[cfg(not(windows))]
    {
        match fs::remove_file(path) {
            Ok(()) => Ok(()),
            Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(()),
            Err(e) => Err(e),
        }
    }
}

/// Delete a downloaded audio file managed by Enji, its sibling `.lrc` file (if
/// present), its entry in `downloads.json`, and the artist and album folders
/// it leaves empty. Refuses any URL outside Enji's downloads folder.
pub fn remove_download(index: &mut Index, url: &str) -> Result<(), String> {
    if !holds(url) {
        return Err("只能删除 Enji 下载的本地文件".into());
    }
    let Some(path) = bern::files::file_path(url) else {
        return Err("无法解析本地文件路径".into());
    };
    let root = dir();
    if path.components().any(|c| matches!(c, Component::ParentDir)) || !path.starts_with(&root) {
        return Err("只能删除 Enji 下载目录中的文件".into());
    }
    remove_files(&root, &path).map_err(|e| format!("删除本地文件失败：{e}"))?;
    index.remove(url);
    Ok(())
}

/// Delete the music at `path`, the `.lrc` beside it, and the folders under
/// `root` this empties.
fn remove_files(root: &Path, path: &Path) -> io::Result<()> {
    remove_file_safely(path)?;
    let lrc_path = path.with_extension("lrc");
    if lrc_path != path {
        let _ = remove_file_safely(&lrc_path);
    }
    if let Some(folder) = path.parent() {
        remove_empty_folders(root, folder);
    }
    Ok(())
}

/// Remove `folder` and then those above it while they are empty and below
/// `root`; `root` itself stays.
fn remove_empty_folders(root: &Path, mut folder: &Path) {
    // `remove_dir` refuses a folder that has something in it.
    while folder != root && folder.starts_with(root) && fs::remove_dir(folder).is_ok() {
        let Some(above) = folder.parent() else { break };
        folder = above;
    }
}

/// The longest a file or folder name made here is: in characters, and in
/// bytes, which leaves room for a number and an extension within the 255
/// file systems allow.
const NAME_CHARS: usize = 120;
const NAME_BYTES: usize = 200;

/// `name` as a single file or folder name: without the characters file
/// systems refuse, dots and spaces at either end, or too great a length.
/// Empty when nothing is left.
fn clean_name(name: &str) -> String {
    let edge = |c: char| c == '.' || c.is_whitespace();
    let mut clean = String::new();
    let replaced = name
        .chars()
        .map(|c| if matches!(c, '/' | '\\' | ':' | '*' | '?' | '"' | '<' | '>' | '|') || c.is_control() { '_' } else { c });
    for c in replaced.skip_while(|&c| edge(c)).take(NAME_CHARS) {
        if clean.len() + c.len_utf8() > NAME_BYTES {
            break;
        }
        clean.push(c);
    }
    clean.trim_end_matches(edge).to_string()
}

/// A file name for `song`, as `naming` puts its singers and name.
fn file_stem(song: &Song, naming: Naming) -> String {
    // Singers NetEase lists as `A / B` read `A, B` in a name.
    let artists = song.artists.replace(" / ", ", ");
    let name = match naming {
        _ if artists.is_empty() => song.name.clone(),
        Naming::ArtistTitle => format!("{artists} - {}", song.name),
        Naming::TitleArtist => format!("{} - {artists}", song.name),
        Naming::Title => song.name.clone(),
    };
    let clean = clean_name(&name);
    if clean.is_empty() { song.id.to_string() } else { clean }
}

/// The folder under `root` that `song` is downloaded into, by its first
/// singer and its album as `folders` sorts them.
fn folder_for(root: &Path, song: &Song, folders: Folders) -> PathBuf {
    let named = |name: &str, unknown: &str| {
        let clean = clean_name(name);
        if clean.is_empty() { unknown.to_string() } else { clean }
    };
    let artist = || named(song.artists.split(" / ").next().unwrap_or(""), "未知歌手");
    match folders {
        Folders::Flat => root.to_path_buf(),
        Folders::Artist => root.join(artist()),
        Folders::ArtistAlbum => root.join(artist()).join(named(&song.album, "未知專輯")),
    }
}

/// `stem.extension` in `folder`, or `stem (2).extension` and so on when a
/// file of that name is there already.
fn free_path(folder: &Path, stem: &str, extension: &str) -> PathBuf {
    let first = folder.join(format!("{stem}.{extension}"));
    if !first.exists() {
        return first;
    }
    (2..)
        .map(|n| folder.join(format!("{stem} ({n}).{extension}")))
        .find(|path| !path.exists())
        .expect("a free name")
}

/// Lyrics as an LRC: each line at its moment, a translation as a second
/// line at the same moment.
fn lrc(lines: &[lyrics::Line]) -> String {
    let stamp = |time: f64| {
        let centis = (time.max(0.0) * 100.0).round() as i64;
        format!("[{:02}:{:02}.{:02}]", centis / 6000, centis / 100 % 60, centis % 100)
    };
    let mut text = String::new();
    for line in lines {
        text.push_str(&format!("{}{}\n", stamp(line.time), line.text));
        if let Some(translation) = line.translation.as_deref().filter(|t| !t.trim().is_empty()) {
            text.push_str(&format!("{}{}\n", stamp(line.time), translation));
        }
    }
    text
}

/// Write `song`'s name, singers, album and `cover` into the file at
/// `path`. A file lofty cannot tag keeps the music as it is.
fn tag(path: &Path, song: &Song, cover: Option<Vec<u8>>) {
    let Ok(mut file) = lofty::read_from_path(path) else { return };
    if file.primary_tag().is_none() {
        let kind = file.primary_tag_type();
        file.insert_tag(Tag::new(kind));
    }
    let Some(tag) = file.primary_tag_mut() else { return };
    tag.set_title(song.name.clone());
    tag.set_artist(song.artists.clone());
    if !song.album.is_empty() {
        tag.set_album(song.album.clone());
    }
    if let Some(data) = cover {
        let mime = if data.starts_with(&[0x89, b'P', b'N', b'G']) { MimeType::Png } else { MimeType::Jpeg };
        tag.push_picture(Picture::unchecked(data).pic_type(PictureType::CoverFront).mime_type(mime).build());
    }
    let _ = tag.save_to_path(path, WriteOptions::default());
}

/// Download `song` at `level` into the downloads folder, calling
/// `progress` with the part done as the music comes; the file's path, or
/// why it could not be downloaded.
pub async fn fetch(
    client: &ApiClient,
    http: &reqwest::Client,
    song: &Song,
    level: &str,
    progress: impl Fn(f64),
) -> Result<PathBuf, String> {
    let id = song.id.to_string();
    let response = crate::net::song_url(client, &song.name, &id, level).await?;
    let data = &response.body["data"][0];
    let url = data["url"].as_str().filter(|url| !url.is_empty()).ok_or_else(|| format!("《{}》暂时不能下载", song.name))?;
    if !data["freeTrialInfo"].is_null() {
        return Err(format!("《{}》需要黑胶会员，只能试听，不能下载完整版", song.name));
    }
    let extension = match data["type"].as_str().unwrap_or("mp3").to_lowercase().as_str() {
        "" => "mp3".to_string(),
        kind => kind.to_string(),
    };
    let lines = client
        .lyric_new(&enji_kit::query().param("id", &id))
        .await
        .map(|r| {
            lyrics::parse(r.body["lrc"]["lyric"].as_str().unwrap_or(""), r.body["tlyric"]["lyric"].as_str().unwrap_or(""))
        })
        .unwrap_or_default();
    let cover = match song.artwork.url.starts_with("http") {
        true => match http.get(&song.artwork.url).send().await.and_then(|r| r.error_for_status()) {
            Ok(response) => response.bytes().await.ok().map(|bytes| bytes.to_vec()),
            Err(_) => None,
        },
        false => None,
    };

    let choices = enji_kit::downloads::choices();
    let root = dir();
    let folder = folder_for(&root, song, choices.folders);
    let stem = file_stem(song, choices.naming);
    let partial = folder.join(format!(".{stem}.{extension}.part"));
    let mut response = http
        .get(url)
        .send()
        .await
        .and_then(|r| r.error_for_status())
        .map_err(|e| format!("下载《{}》失败：{e}", song.name))?;
    // NetEase says the size too, for a response that does not.
    let length = response.content_length().filter(|&n| n > 0).or(data["size"].as_u64()).unwrap_or(0);
    // Made only now: deleting another download removes a folder left empty.
    fs::create_dir_all(&folder).map_err(|e| format!("建不了下载文件夹 {}：{e}", folder.display()))?;
    let mut file = fs::File::create(&partial).map_err(|e| format!("写不了 {}：{e}", partial.display()))?;
    let discard = || {
        let _ = fs::remove_file(&partial);
        remove_empty_folders(&root, &folder);
    };
    let mut written = 0u64;
    loop {
        match response.chunk().await {
            Ok(Some(chunk)) => {
                if let Err(e) = file.write_all(&chunk) {
                    discard();
                    return Err(format!("写不了 {}：{e}", partial.display()));
                }
                written += chunk.len() as u64;
                if length > 0 {
                    progress(written as f64 / length as f64);
                }
            }
            Ok(None) => break,
            Err(e) => {
                discard();
                return Err(format!("下载《{}》时中断：{e}", song.name));
            }
        }
    }
    drop(file);
    if length > 0 && written < length {
        discard();
        return Err(format!("下载《{}》时中断", song.name));
    }
    let path = free_path(&folder, &stem, &extension);
    fs::rename(&partial, &path).map_err(|e| format!("存不了 {}：{e}", path.display()))?;
    // Tagged under its own name: lofty knows a file's kind by its extension.
    tag(&path, song, cover);
    if !lines.is_empty() {
        let _ = fs::write(path.with_extension("lrc"), lrc(&lines));
    }
    Ok(path)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lyrics_keep_their_translation_as_a_second_line() {
        let lines = lyrics::parse("[00:01.50]你好\n[01:02.25]再见\n", "[00:01.50]Hello\n");
        let text = lrc(&lines);
        assert_eq!(text, "[00:01.50]你好\n[00:01.50]Hello\n[01:02.25]再见\n");
        // Read back, it is the same lyrics.
        let again = lyrics::parse(&text, "");
        assert_eq!(again.len(), 2);
        assert_eq!(again[0].translation.as_deref(), Some("Hello"));
    }

    #[test]
    fn file_names_drop_what_file_systems_refuse() {
        assert_eq!(file_stem(&song("A/B: C?", &["X"], ""), Naming::ArtistTitle), "X - A_B_ C_");
        assert_eq!(file_stem(&song("", &[""], ""), Naming::ArtistTitle), "7");
    }

    fn song(name: &str, artists: &[&str], album: &str) -> Song {
        let artists: Vec<Value> = artists.iter().map(|name| json!({ "name": name })).collect();
        enji_kit::convert::song(&json!({ "id": 7, "name": name, "ar": artists, "al": { "name": album } }), 0, None)
    }

    #[test]
    fn every_naming_puts_the_singers_and_name_its_way() {
        let both = song("歌", &["甲", "乙"], "");
        assert_eq!(file_stem(&both, Naming::ArtistTitle), "甲, 乙 - 歌");
        assert_eq!(file_stem(&both, Naming::TitleArtist), "歌 - 甲, 乙");
        assert_eq!(file_stem(&both, Naming::Title), "歌");
        let alone = song("歌", &[], "");
        for naming in [Naming::ArtistTitle, Naming::TitleArtist, Naming::Title] {
            assert_eq!(file_stem(&alone, naming), "歌");
        }
    }

    #[test]
    fn every_folder_choice_sorts_by_the_first_singer_and_the_album() {
        let root = Path::new("/music");
        let both = song("歌", &["甲", "乙"], "專");
        assert_eq!(folder_for(root, &both, Folders::Flat), root);
        assert_eq!(folder_for(root, &both, Folders::Artist), root.join("甲"));
        assert_eq!(folder_for(root, &both, Folders::ArtistAlbum), root.join("甲").join("專"));
        let nameless = song("歌", &[], "");
        assert_eq!(folder_for(root, &nameless, Folders::ArtistAlbum), root.join("未知歌手").join("未知專輯"));
    }

    #[test]
    fn hostile_names_stay_one_folder_each_inside_downloads() {
        let root = Path::new("/music");
        let long_ascii = "a".repeat(300);
        let long_wide = "長".repeat(300);
        for name in ["../x", "..", "/", "\\", ".", "", "   ", " . .x. . ", "a/../../b", "\0", &long_ascii, &long_wide] {
            let hostile = song(name, &[name], name);
            let folder = folder_for(root, &hostile, Folders::ArtistAlbum);
            let inside: Vec<_> = folder.strip_prefix(root).unwrap().components().collect();
            assert_eq!(inside.len(), 2, "{name:?}");
            let stem = file_stem(&hostile, Naming::Title);
            for part in inside.iter().map(|part| part.as_os_str().to_str().unwrap()).chain([stem.as_str()]) {
                assert!(matches!(Path::new(part).components().next(), Some(Component::Normal(_))), "{name:?}");
                assert!(!part.contains(['/', '\\', '\0']), "{name:?}");
                assert!(!part.starts_with(['.', ' ']) && !part.ends_with(['.', ' ']), "{name:?}");
                assert!(part.chars().count() <= NAME_CHARS && part.len() <= NAME_BYTES, "{name:?}");
            }
        }
        assert_eq!(folder_for(root, &song("歌", &["."], ".."), Folders::ArtistAlbum), root.join("未知歌手").join("未知專輯"));
    }

    #[test]
    fn removing_a_download_takes_the_folders_it_empties() {
        let root = std::env::temp_dir().join(format!("enji-downloads-test-{}", std::process::id()));
        let album = root.join("甲").join("專");
        let other = root.join("甲").join("別");
        fs::create_dir_all(&album).unwrap();
        fs::create_dir_all(&other).unwrap();
        for file in [album.join("歌.mp3"), album.join("歌.lrc"), other.join("歌.mp3")] {
            fs::write(file, b"x").unwrap();
        }
        remove_files(&root, &album.join("歌.mp3")).unwrap();
        assert!(!album.exists());
        assert!(other.join("歌.mp3").exists());
        remove_files(&root, &other.join("歌.mp3")).unwrap();
        assert!(!root.join("甲").exists());
        assert!(root.exists());
        // A file right in the folder leaves it, though empty.
        fs::write(root.join("歌.mp3"), b"x").unwrap();
        remove_files(&root, &root.join("歌.mp3")).unwrap();
        assert!(root.exists());
        fs::remove_dir(&root).unwrap();
    }

    #[test]
    fn files_in_subfolders_are_downloads_too() {
        assert!(holds(&local::file_url(&dir().join("甲").join("專").join("歌.mp3"))));
        assert!(!holds(&local::file_url(&std::env::temp_dir().join("甲").join("歌.mp3"))));
    }

    #[test]
    fn remove_download_refuses_files_outside_downloads_dir() {
        let mut index = Index::default();
        let outside = local::file_url(&std::env::temp_dir().join("enji-outside.mp3"));
        assert!(remove_download(&mut index, &outside).is_err());
    }
}
