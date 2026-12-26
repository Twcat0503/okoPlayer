//! What sets one app built on this engine apart from another: where it keeps
//! its private data and which of Enji's online extras it has. Without
//! [`install`] the engine is Enji.

use std::sync::OnceLock;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct AppProfile {
    /// The app's folder among the system's application data, and in Music.
    pub data_folder: &'static str,
    /// On macOS, the Keychain service to keep the sign-in data under; `None`
    /// keeps it in files of the app's folder. Other systems always use files
    /// and ignore this.
    pub keychain_service: Option<&'static str>,
    /// Whether GitHub is asked for newer versions.
    pub update_check: bool,
    /// Whether plugins are loaded, downloaded and installed.
    pub plugins: bool,
}

impl Default for AppProfile {
    fn default() -> Self {
        ENJI
    }
}

const ENJI: AppProfile = AppProfile {
    data_folder: "Enji",
    keychain_service: None,
    update_check: true,
    plugins: true,
};

static PROFILE: OnceLock<AppProfile> = OnceLock::new();

/// Set the app's profile. Call before the engine starts; the first call wins,
/// and a later one gets its profile back.
pub fn install(profile: AppProfile) -> Result<(), AppProfile> {
    PROFILE.set(profile)
}

/// The profile installed, or Enji's.
pub fn current() -> &'static AppProfile {
    PROFILE.get().unwrap_or(&ENJI)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn profile_without_an_install_is_enji() {
        let enji = AppProfile {
            data_folder: "Enji",
            keychain_service: None,
            update_check: true,
            plugins: true,
        };
        assert_eq!(AppProfile::default(), enji);
        assert_eq!(*current(), enji);
    }
}
