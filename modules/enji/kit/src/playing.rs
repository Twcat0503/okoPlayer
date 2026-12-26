//! The song that plays, for what shows it outside the app. The core tells
//! it when playback changes, not as time passes.

use enji_protocol::enji::Song;
use std::{
    sync::{Mutex, MutexGuard, OnceLock},
    time::{SystemTime, UNIX_EPOCH},
};

#[derive(Clone, Debug, PartialEq)]
pub struct Playing {
    /// The song on NetEase; negative for one only on this device.
    pub id: i64,
    pub title: String,
    pub artists: String,
    pub album: String,
    /// The cover's web address, or that of its copy on this device.
    pub cover: String,
    pub seconds: f64,
    /// When the song began, had it played on without a stop, in
    /// milliseconds since 1970.
    pub started: i64,
}

impl Playing {
    /// `song` as it plays now, `position` seconds in.
    pub fn at(song: &Song, position: f64) -> Self {
        let now = SystemTime::now().duration_since(UNIX_EPOCH).map_or(0, |since| since.as_millis() as i64);
        Self {
            id: song.id,
            title: song.name.clone(),
            artists: song.artists.clone(),
            album: song.album.clone(),
            cover: song.cover.url.clone(),
            seconds: song.seconds,
            started: now - (position * 1000.0) as i64,
        }
    }
}

type Listener = Box<dyn Fn(Option<Playing>) + Send>;

#[derive(Default)]
struct Told {
    last: Option<Playing>,
    listener: Option<Listener>,
}

fn told() -> MutexGuard<'static, Told> {
    static TOLD: OnceLock<Mutex<Told>> = OnceLock::new();
    TOLD.get_or_init(Mutex::default).lock().unwrap_or_else(|e| e.into_inner())
}

/// What plays now; `None` when nothing does.
pub fn tell(playing: Option<Playing>) {
    let mut told = told();
    if let Some(listener) = &told.listener {
        listener(playing.clone());
    }
    told.last = playing;
}

/// Hear what plays from now on, starting with what plays now. There is one
/// listener; `None` ends it.
pub fn listen(listener: Option<Listener>) {
    let mut told = told();
    if let Some(listener) = &listener {
        listener(told.last.clone());
    }
    told.listener = listener;
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::mpsc;

    #[test]
    fn a_listener_hears_what_plays_until_it_ends() {
        let song = Playing {
            id: 1,
            title: "晴天".into(),
            artists: "周杰伦".into(),
            album: "叶惠美".into(),
            cover: String::new(),
            seconds: 269.0,
            started: 0,
        };
        tell(Some(song.clone()));
        let (tx, rx) = mpsc::channel();
        listen(Some(Box::new(move |playing| tx.send(playing).unwrap())));
        tell(None);
        assert_eq!(rx.recv(), Ok(Some(song.clone())));
        assert_eq!(rx.recv(), Ok(None));
        listen(None);
        tell(Some(song));
        assert!(rx.recv().is_err());
        tell(None);
    }
}
