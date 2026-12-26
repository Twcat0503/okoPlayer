//! The quality of downloads and how they are named and sorted into folders, as
//! the person chose:
//! read once from `oko.json`, a file of its own, since the core writes
//! `settings.json` as a whole.

use crate::store;
use serde_json::{Value, json};
use std::sync::{Mutex, MutexGuard};

const FILE: &str = "oko.json";

/// What a downloaded file is called.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Naming {
    #[default]
    ArtistTitle,
    TitleArtist,
    Title,
}

/// The folders downloads are sorted into.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Folders {
    #[default]
    Flat,
    Artist,
    ArtistAlbum,
}

/// The quality downloads are fetched in, when it is not that of playing.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Quality {
    Standard,
    Higher,
    Exhigh,
    Lossless,
    Hires,
}

impl Quality {
    pub const ALL: [Self; 5] = [Self::Standard, Self::Higher, Self::Exhigh, Self::Lossless, Self::Hires];

    /// What NetEase calls it.
    pub fn level(self) -> &'static str {
        match self {
            Self::Standard => "standard",
            Self::Higher => "higher",
            Self::Exhigh => "exhigh",
            Self::Lossless => "lossless",
            Self::Hires => "hires",
        }
    }
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Choices {
    pub naming: Naming,
    pub folders: Folders,
    /// `None` is the quality songs are played in.
    pub quality: Option<Quality>,
}

impl Choices {
    /// What `value` keeps; anything it does not say stays the default.
    fn from_json(value: &Value) -> Self {
        Self {
            naming: match value["naming"].as_str() {
                Some("title_artist") => Naming::TitleArtist,
                Some("title") => Naming::Title,
                _ => Naming::ArtistTitle,
            },
            folders: match value["folders"].as_str() {
                Some("artist") => Folders::Artist,
                Some("artist_album") => Folders::ArtistAlbum,
                _ => Folders::Flat,
            },
            quality: Quality::ALL.into_iter().find(|quality| value["quality"] == quality.level()),
        }
    }

    fn to_json(self) -> Value {
        let naming = match self.naming {
            Naming::ArtistTitle => "artist_title",
            Naming::TitleArtist => "title_artist",
            Naming::Title => "title",
        };
        let folders = match self.folders {
            Folders::Flat => "flat",
            Folders::Artist => "artist",
            Folders::ArtistAlbum => "artist_album",
        };
        json!({ "naming": naming, "folders": folders, "quality": self.quality.map(Quality::level) })
    }
}

fn kept() -> MutexGuard<'static, Option<Choices>> {
    static KEPT: Mutex<Option<Choices>> = Mutex::new(None);
    KEPT.lock().unwrap_or_else(|e| e.into_inner())
}

/// The choices now.
pub fn choices() -> Choices {
    *kept().get_or_insert_with(|| Choices::from_json(&store::read(FILE)))
}

/// Change the choices and keep them.
pub fn choose(change: impl FnOnce(&mut Choices)) {
    let mut kept = kept();
    let choices = kept.get_or_insert_with(|| Choices::from_json(&store::read(FILE)));
    change(choices);
    store::write(FILE, &choices.to_json());
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_choice_is_read_back_as_kept() {
        for naming in [Naming::ArtistTitle, Naming::TitleArtist, Naming::Title] {
            for folders in [Folders::Flat, Folders::Artist, Folders::ArtistAlbum] {
                for quality in Quality::ALL.map(Some).into_iter().chain([None]) {
                    let choices = Choices { naming, folders, quality };
                    assert_eq!(Choices::from_json(&choices.to_json()), choices);
                }
            }
        }
        assert_eq!(Choices::from_json(&Value::Null), Choices::default());
        assert_eq!(Choices::from_json(&json!({ "naming": 3, "folders": "x", "quality": "jymaster" })), Choices::default());
    }
}
