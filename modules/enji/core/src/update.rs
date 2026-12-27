//! Checking GitHub releases for newer versions of okoPlayer, and getting one
//! installed.

mod download;
mod notes;
#[cfg(target_os = "macos")]
mod mac;
#[cfg(windows)]
mod quit;
#[cfg(windows)]
mod windows;

pub use download::{Failure, download, remove_part, verified};
pub use notes::plain_notes;
#[cfg(target_os = "macos")]
pub use mac::{Prepared, can_install, prepare, restart};
#[cfg(not(any(windows, target_os = "macos")))]
pub use other::{Prepared, can_install, prepare, restart};
#[cfg(windows)]
pub use windows::{Prepared, can_install, prepare, restart};

use serde_json::Value;
use std::{
    cmp::Ordering,
    path::{Path, PathBuf},
    sync::Mutex,
    time::Duration,
};
use tokio::task::JoinHandle;

/// Where okoPlayer is released.
pub const GITHUB_RELEASES_API: &str =
    "https://api.github.com/repos/Twcat0503/okoPlayer/releases/latest";
pub const GITHUB_RELEASES_LATEST_URL: &str =
    "https://github.com/Twcat0503/okoPlayer/releases/latest";
/// What every file of a release is downloaded from.
const DOWNLOADS_PREFIX: &str = "https://github.com/Twcat0503/okoPlayer/releases/download/";
/// The project okoPlayer is based on, which its settings link to.
pub const UPSTREAM_REPO_URL: &str = "https://github.com/MCDFsteve/Enji";

const REQUEST_TIMEOUT: Duration = Duration::from_secs(10);
/// No installer of this app comes near it.
const LARGEST_ASSET: u64 = 300 * 1024 * 1024;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Release {
    pub version: String,
    pub notes: String,
    pub url: String,
    pub installer: Installer,
}

/// What a release has for this platform.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Installer {
    /// Nothing: there is no new version here.
    Missing,
    /// A file that cannot be checked: only the release page is offered.
    Untrusted,
    /// The release was found without its list of files.
    Unknown,
    Ready(Asset),
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Asset {
    pub name: String,
    pub url: String,
    pub sha256: [u8; 32],
    pub size: u64,
}

#[derive(Clone, Copy, Debug)]
pub enum Platform {
    WindowsX64,
    MacArm64,
    Other,
}

const PLATFORM: Platform = if cfg!(all(windows, target_arch = "x86_64")) {
    Platform::WindowsX64
} else if cfg!(all(target_os = "macos", target_arch = "aarch64")) {
    Platform::MacArm64
} else {
    Platform::Other
};

/// The installer for `platform` among a release's `assets`.
fn choose_installer(assets: &Value, platform: Platform) -> Installer {
    let suffix = match platform {
        Platform::WindowsX64 => "-windows-x64.msi",
        Platform::MacArm64 => "-macos-arm64.dmg",
        Platform::Other => return Installer::Missing,
    };
    let mut found = Installer::Missing;
    for asset in assets.as_array().into_iter().flatten() {
        if asset["name"].as_str().is_some_and(|name| name.ends_with(suffix)) {
            match trusted(asset) {
                Some(asset) => return Installer::Ready(asset),
                None => found = Installer::Untrusted,
            }
        }
    }
    found
}

fn trusted(asset: &Value) -> Option<Asset> {
    let name = asset["name"].as_str()?;
    let plain = name.bytes().all(|b| b.is_ascii_alphanumeric() || b".-_".contains(&b));
    let url = asset["browser_download_url"].as_str()?;
    let size = asset["size"].as_u64()?;
    let sha256 = parse_sha256(asset["digest"].as_str()?)?;
    (plain && url.starts_with(DOWNLOADS_PREFIX) && (1..=LARGEST_ASSET).contains(&size))
        .then(|| Asset { name: name.into(), url: url.into(), sha256, size })
}

fn parse_sha256(digest: &str) -> Option<[u8; 32]> {
    let hex = digest.strip_prefix("sha256:")?;
    if hex.len() != 64 || !hex.bytes().all(|b| b.is_ascii_hexdigit()) {
        return None;
    }
    let mut out = [0; 32];
    for (byte, pair) in out.iter_mut().zip(hex.as_bytes().chunks(2)) {
        *byte = u8::from_str_radix(std::str::from_utf8(pair).ok()?, 16).ok()?;
    }
    Some(out)
}

/// What a check found, for the version running.
#[derive(Debug, PartialEq, Eq)]
pub enum Offer {
    Newer,
    UpToDate,
    /// Not enough to go by: leave things as they are.
    Unsure,
}

pub fn offer(release: &Release, current: &str, manual: bool) -> Offer {
    if !is_newer(&release.version, current) || release.installer == Installer::Missing {
        Offer::UpToDate
    } else if release.installer == Installer::Unknown && !manual {
        Offer::Unsure
    } else {
        Offer::Newer
    }
}

/// The newer version at hand, from finding it to restarting into it.
#[derive(Default)]
pub struct Session {
    /// The installer of the version offered.
    pub asset: Option<Asset>,
    pub task: Option<JoinHandle<()>>,
    /// Counts the downloads, so that word of a cancelled one is dropped.
    pub generation: u64,
    pub prepared: Option<Prepared>,
}

#[cfg(not(any(windows, target_os = "macos")))]
mod other {
    pub struct Prepared;

    pub fn can_install() -> bool {
        false
    }

    pub fn prepare(_file: &std::path::Path, _version: &str) -> Result<Prepared, String> {
        Err("not supported".into())
    }

    pub fn restart(_prepared: &Prepared) -> Result<(), String> {
        Err("not supported".into())
    }
}

/// Start the installation of what is prepared. On success the caller sets
/// `update_quit` and then calls what is answered, which asks the app to quit
/// where nothing else does.
pub fn begin_restart(prepared: &Prepared) -> Result<impl FnOnce() + use<>, String> {
    #[cfg(windows)]
    let window = quit::window().ok_or("the app cannot be asked to quit")?;
    restart(prepared)?;
    Ok(move || {
        #[cfg(windows)]
        quit::ask(window);
    })
}

/// Fetch the latest GitHub release: prefers the JSON API (with release notes)
/// and falls back to following the `/releases/latest` redirect when rate-limited
/// or unreachable.
pub async fn fetch_latest(http: &reqwest::Client, current_version: &str) -> Result<Release, String> {
    if !enji_kit::profile::current().update_check {
        return Err("此版本不检查更新".to_string());
    }
    let user_agent = format!("okoPlayer/{current_version}");
    if let Some(release) = fetch_via_api(http, &user_agent).await {
        return Ok(release);
    }
    if let Some(release) = fetch_via_redirect(http, &user_agent).await {
        return Ok(release);
    }
    Err("检查更新失败，请稍后重试".to_string())
}

async fn fetch_via_api(http: &reqwest::Client, user_agent: &str) -> Option<Release> {
    let resp = http
        .get(GITHUB_RELEASES_API)
        .header("User-Agent", user_agent)
        .header("Accept", "application/vnd.github+json")
        .timeout(REQUEST_TIMEOUT)
        .send()
        .await
        .ok()?;
    if !resp.status().is_success() {
        return None;
    }
    let text = resp.text().await.ok()?;
    let json: Value = serde_json::from_str(&text).ok()?;
    read_release(&json, PLATFORM)
}

/// A release as the API tells it; drafts and prereleases are not offered.
fn read_release(json: &Value, platform: Platform) -> Option<Release> {
    if json["draft"].as_bool() == Some(true) || json["prerelease"].as_bool() == Some(true) {
        return None;
    }
    let version = normalize_version(json["tag_name"].as_str()?);
    if parse_semver(&version).is_none() {
        return None;
    }
    let notes = json["body"].as_str().unwrap_or("").trim().to_string();
    let url = json["html_url"]
        .as_str()
        .map(str::trim)
        .filter(|url| url.starts_with("https://"))
        .unwrap_or(GITHUB_RELEASES_LATEST_URL)
        .to_string();
    let installer = choose_installer(&json["assets"], platform);
    Some(Release { version, notes, url, installer })
}

async fn fetch_via_redirect(http: &reqwest::Client, user_agent: &str) -> Option<Release> {
    let resp = http
        .get(GITHUB_RELEASES_LATEST_URL)
        .header("User-Agent", user_agent)
        .timeout(REQUEST_TIMEOUT)
        .send()
        .await
        .ok()?;
    if !resp.status().is_success() {
        return None;
    }
    let final_url = resp.url().as_str().to_string();
    let version = parse_tag_from_url(&final_url)?;
    Some(Release {
        version,
        notes: String::new(),
        url: final_url,
        installer: Installer::Unknown,
    })
}

pub fn normalize_version(raw: &str) -> String {
    let trimmed = raw.trim();
    trimmed
        .strip_prefix('v')
        .or_else(|| trimmed.strip_prefix('V'))
        .unwrap_or(trimmed)
        .trim()
        .to_string()
}

/// Extract a normalized semver tag from a GitHub release URL ending in `/tag/vX.Y.Z`.
pub fn parse_tag_from_url(url: &str) -> Option<String> {
    let (_, after_tag) = url.rsplit_once("/tag/")?;
    let segment = after_tag.split(['?', '#', '/']).next()?.trim();
    let version = normalize_version(segment);
    parse_semver(&version)?;
    Some(version)
}

#[derive(Debug, PartialEq, Eq)]
struct SemVer {
    core: Vec<u64>,
    pre: Vec<PreId>,
}

#[derive(Debug, PartialEq, Eq)]
enum PreId {
    Num(u64),
    Text(String),
}

impl Ord for PreId {
    fn cmp(&self, other: &Self) -> Ordering {
        match (self, other) {
            (PreId::Num(a), PreId::Num(b)) => a.cmp(b),
            // SemVer 2.0.0: numeric identifiers always have lower precedence than non-numeric.
            (PreId::Num(_), PreId::Text(_)) => Ordering::Less,
            (PreId::Text(_), PreId::Num(_)) => Ordering::Greater,
            (PreId::Text(a), PreId::Text(b)) => a.cmp(b),
        }
    }
}

impl PartialOrd for PreId {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

fn parse_semver(raw: &str) -> Option<SemVer> {
    let normalized = normalize_version(raw);
    let without_build = normalized.split('+').next()?;
    let (core_str, pre_str) = match without_build.split_once('-') {
        Some((core, pre)) => (core, Some(pre)),
        None => (without_build, None),
    };
    if core_str.is_empty() {
        return None;
    }
    let mut core = Vec::new();
    for part in core_str.split('.') {
        core.push(part.parse::<u64>().ok()?);
    }
    let mut pre = Vec::new();
    if let Some(pre_str) = pre_str {
        if pre_str.is_empty() {
            return None;
        }
        for part in pre_str.split('.') {
            if part.is_empty() {
                return None;
            }
            if part.bytes().all(|b| b.is_ascii_digit()) {
                pre.push(PreId::Num(part.parse::<u64>().ok()?));
            } else {
                pre.push(PreId::Text(part.to_string()));
            }
        }
    }
    Some(SemVer { core, pre })
}

fn cmp_semver(a: &SemVer, b: &SemVer) -> Ordering {
    let len = a.core.len().max(b.core.len());
    for i in 0..len {
        let av = *a.core.get(i).unwrap_or(&0);
        let bv = *b.core.get(i).unwrap_or(&0);
        match av.cmp(&bv) {
            Ordering::Equal => {}
            non_eq => return non_eq,
        }
    }
    match (a.pre.is_empty(), b.pre.is_empty()) {
        (true, true) => Ordering::Equal,
        // Stable release > pre-release of the same core version.
        (true, false) => Ordering::Greater,
        (false, true) => Ordering::Less,
        (false, false) => {
            for (ai, bi) in a.pre.iter().zip(b.pre.iter()) {
                match ai.cmp(bi) {
                    Ordering::Equal => {}
                    non_eq => return non_eq,
                }
            }
            a.pre.len().cmp(&b.pre.len())
        }
    }
}

/// Returns `true` when `remote` is strictly newer than `current` under SemVer ordering.
pub fn is_newer(remote: &str, current: &str) -> bool {
    let (Some(r), Some(c)) = (parse_semver(remote), parse_semver(current)) else {
        return false;
    };
    cmp_semver(&r, &c) == Ordering::Greater
}

/// Where downloads of newer versions are kept.
pub fn folder() -> PathBuf {
    crate::store::dir().join("updates")
}

/// The file naming the version being installed.
const PENDING: &str = "pending";

/// How the installation the app last quit for went.
#[derive(Debug, PartialEq, Eq)]
pub enum Outcome {
    Updated(String),
    Unfinished,
}

fn outcome(pending: &str, current: &str) -> Option<Outcome> {
    let pending = normalize_version(pending);
    if is_newer(&pending, current) {
        Some(Outcome::Unfinished)
    } else {
        (pending == current).then_some(Outcome::Updated(pending))
    }
}

/// At the start of the app: how the last installation went, and the folder of
/// downloads emptied.
#[cfg_attr(test, allow(dead_code))]
pub fn settle(folder: &Path, current: &str) -> Option<Outcome> {
    let pending = std::fs::read_to_string(folder.join(PENDING)).ok();
    for entry in std::fs::read_dir(folder).into_iter().flatten().flatten() {
        let _ = std::fs::remove_file(entry.path());
    }
    #[cfg(target_os = "macos")]
    let _ = mac::clear(folder);
    outcome(&pending?, current)
}

/// The version a toast has told of, kept with the settings.
static TOLD: Mutex<String> = Mutex::new(String::new());
const TOLD_KEY: &str = "update_told";

pub fn load_told(settings: &Value) {
    *TOLD.lock().unwrap_or_else(|e| e.into_inner()) =
        settings[TOLD_KEY].as_str().unwrap_or_default().to_string();
}

/// Put the told version into `settings`, which are written anew each time.
pub fn keep_told(settings: &mut Value) {
    let told = TOLD.lock().unwrap_or_else(|e| e.into_inner());
    if !told.is_empty() {
        settings[TOLD_KEY] = Value::String(told.clone());
    }
}

/// Whether `version` is still to be told of; from now on it is not.
pub fn tell_once(version: &str) -> bool {
    first_time(&mut TOLD.lock().unwrap_or_else(|e| e.into_inner()), version)
}

fn first_time(told: &mut String, version: &str) -> bool {
    let new = told != version;
    if new {
        *told = version.to_string();
    }
    new
}

/// `english` for an English interface; the other is put into Traditional
/// Chinese where it leaves for the interface.
pub fn say(chinese: impl Into<String>, english: impl Into<String>) -> String {
    if bern::platform::ui_language().trim().to_ascii_lowercase().starts_with("en") {
        english.into()
    } else {
        chinese.into()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn semver_comparison_handles_core_and_prerelease() {
        assert!(is_newer("0.4.1", "0.4.0"));
        assert!(is_newer("v0.10.0", "0.9.9"));
        assert!(is_newer("1.0.0", "0.99.99"));
        assert!(!is_newer("0.4.0", "0.4.0"));
        assert!(!is_newer("0.3.9", "0.4.0"));
        assert!(!is_newer("0.4", "0.4.0"));

        assert!(is_newer("0.4.0", "0.4.0-beta.1"));
        assert!(!is_newer("0.4.0-beta.1", "0.4.0"));
        assert!(is_newer("0.4.0-beta.2", "0.4.0-beta.1"));
        assert!(is_newer("0.4.0-beta.10", "0.4.0-beta.2"));
        assert!(is_newer("0.4.0-rc.1", "0.4.0-beta.9"));
        assert!(is_newer("0.4.0-alpha.1", "0.4.0-alpha"));
        assert!(!is_newer("0.4.0-beta.1+build1", "0.4.0-beta.1+build2"));
        assert!(!is_newer("nightly", "0.4.0"));
    }

    fn asset(name: &str) -> Value {
        json!({
            "name": name,
            "browser_download_url": format!("{DOWNLOADS_PREFIX}v1.1.0/{name}"),
            "digest": format!("sha256:{}", "Ab".repeat(32)),
            "size": 1024,
        })
    }

    fn chosen(asset: Value) -> Installer {
        choose_installer(&json!([asset]), Platform::WindowsX64)
    }

    #[test]
    fn a_platform_takes_its_own_installer() {
        let windows = "Okoplayer-1.1.0-windows-x64.msi";
        let mac = "okoPlayer-1.1.0-macos-arm64.dmg";
        let all = json!([asset("okoPlayer-1.1.0-windows-x64.zip"), asset(mac), asset(windows)]);
        let Installer::Ready(picked) = choose_installer(&all, Platform::WindowsX64) else {
            panic!("no installer");
        };
        assert_eq!((picked.name.as_str(), picked.size, picked.sha256), (windows, 1024, [0xab; 32]));
        assert!(matches!(choose_installer(&all, Platform::MacArm64), Installer::Ready(a) if a.name == mac));
        assert_eq!(choose_installer(&all, Platform::Other), Installer::Missing);
        assert_eq!(chosen(asset(mac)), Installer::Missing);
    }

    #[test]
    fn an_asset_that_cannot_be_trusted_is_only_linked_to() {
        let good = || asset("okoPlayer-windows-x64.msi");
        assert!(matches!(chosen(good()), Installer::Ready(_)));
        let with = |key: &str, value: Value| {
            let mut asset = good();
            asset[key] = value;
            chosen(asset)
        };
        let path = "Twcat0503/okoPlayer/releases/download/v1/okoPlayer-windows-x64.msi";
        for url in [
            format!("https://example.com/{path}"),
            format!("http://github.com/{path}"),
            "https://github.com/MCDFsteve/Enji/releases/download/v1/okoPlayer-windows-x64.msi".into(),
        ] {
            assert_eq!(with("browser_download_url", json!(url)), Installer::Untrusted, "{url}");
        }
        for digest in [
            Value::Null,
            json!("ab".repeat(32)),
            json!(format!("sha1:{}", "ab".repeat(20))),
            json!(format!("sha256:{}", "ab".repeat(31))),
            json!(format!("sha256:{}", "zz".repeat(32))),
            json!(format!("sha256:{}", "+a".repeat(32))),
        ] {
            assert_eq!(with("digest", digest.clone()), Installer::Untrusted, "{digest}");
        }
        for name in ["oko Player-windows-x64.msi", "..\\oko-windows-x64.msi", "a&b-windows-x64.msi", "歌-windows-x64.msi"] {
            assert_eq!(chosen(asset(name)), Installer::Untrusted, "{name}");
        }
        assert_eq!(with("size", json!(0)), Installer::Untrusted);
        assert_eq!(with("size", json!(LARGEST_ASSET + 1)), Installer::Untrusted);
        assert!(matches!(with("size", json!(LARGEST_ASSET)), Installer::Ready(_)));
    }

    #[test]
    fn drafts_and_prereleases_are_not_offered() {
        let release = |key: &str| {
            let mut release = json!({ "tag_name": "v1.1.0", "assets": [] });
            release[key] = json!(true);
            read_release(&release, Platform::WindowsX64)
        };
        assert_eq!(release("draft"), None);
        assert_eq!(release("prerelease"), None);
        assert_eq!(release("other").unwrap().installer, Installer::Missing);
    }

    #[test]
    fn a_release_is_offered_when_there_is_something_to_offer() {
        let release = |installer| Release {
            version: "1.1.0".into(),
            notes: String::new(),
            url: String::new(),
            installer,
        };
        for manual in [false, true] {
            assert_eq!(offer(&release(Installer::Missing), "1.0.0", manual), Offer::UpToDate);
            assert_eq!(offer(&release(Installer::Untrusted), "1.0.0", manual), Offer::Newer);
            assert_eq!(offer(&release(Installer::Untrusted), "1.1.0", manual), Offer::UpToDate);
        }
        assert_eq!(offer(&release(Installer::Unknown), "1.0.0", false), Offer::Unsure);
        assert_eq!(offer(&release(Installer::Unknown), "1.0.0", true), Offer::Newer);
    }

    #[test]
    fn the_last_installation_is_told_once_the_app_is_back() {
        assert_eq!(outcome("1.1.0", "1.0.0"), Some(Outcome::Unfinished));
        assert_eq!(outcome("v1.1.0\n", "1.1.0"), Some(Outcome::Updated("1.1.0".into())));
        assert_eq!(outcome("1.1.0", "1.2.0"), None);
        assert_eq!(outcome("", "1.0.0"), None);
    }

    #[test]
    fn a_version_is_told_of_once() {
        let mut told = String::new();
        assert!(first_time(&mut told, "1.1.0"));
        assert!(!first_time(&mut told, "1.1.0"));
        assert!(first_time(&mut told, "1.2.0"));
    }

    #[test]
    fn parses_tag_from_redirect_url() {
        assert_eq!(
            parse_tag_from_url("https://github.com/MCDFsteve/Enji/releases/tag/v0.4.1"),
            Some("0.4.1".into())
        );
        assert_eq!(
            parse_tag_from_url("https://github.com/MCDFsteve/Enji/releases/tag/V0.5.0-beta.1?ref=1"),
            Some("0.5.0-beta.1".into())
        );
        assert_eq!(
            parse_tag_from_url("https://github.com/MCDFsteve/Enji/releases"),
            None
        );
    }
}
