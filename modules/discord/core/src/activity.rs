//! A song as Discord shows it.

use enji_kit::playing::Playing;
use serde_json::{Value, json};

/// The start of a song may move this much, in milliseconds, before Discord
/// hears of it.
const SLACK: i64 = 1500;

/// Whether Discord already shows `new` when it was given `old`.
pub fn same(old: &Option<Playing>, new: &Option<Playing>) -> bool {
    match (old, new) {
        (None, None) => true,
        (Some(old), Some(new)) => {
            (old.started - new.started).abs() < SLACK && *old == Playing { started: old.started, cover: old.cover.clone(), ..new.clone() }
        }
        _ => false,
    }
}

/// Discord takes 2 to 128 UTF-16 units.
fn text(value: &str) -> Option<String> {
    let mut units = 0;
    let mut short: String = value
        .trim()
        .chars()
        .take_while(|c| {
            units += c.len_utf16();
            units <= 128
        })
        .collect();
    if short.chars().count() == 1 {
        short.push('\u{200b}');
    }
    (!short.is_empty()).then_some(short)
}

/// The activity for `song`, with the web address of its cover and what the
/// button that opens it says.
pub fn activity(song: &Playing, cover: Option<&str>, button: &str) -> Value {
    let mut shown = json!({
        // "Listening to", with the title in the member list in place of the
        // application's name.
        "type": 2,
        "status_display_type": 2,
        "timestamps": { "start": song.started },
    });
    if song.seconds > 0.0 {
        shown["timestamps"]["end"] = json!(song.started + (song.seconds * 1000.0) as i64);
    }
    for (key, value) in [("details", &song.title), ("state", &song.artists)] {
        if let Some(value) = text(value) {
            shown[key] = json!(value);
        }
    }
    // A longer address is refused with the whole activity.
    if let Some(cover) = cover.filter(|url| url.starts_with("https://") && url.len() <= 256) {
        shown["assets"] = json!({ "large_image": cover });
        if let Some(album) = text(&song.album) {
            shown["assets"]["large_text"] = json!(album);
        }
    }
    if song.id > 0 {
        shown["buttons"] = json!([{ "label": button, "url": format!("https://music.163.com/song?id={}", song.id) }]);
    }
    shown
}

#[cfg(test)]
pub fn sample(title: &str) -> Playing {
    Playing {
        id: -1,
        title: title.into(),
        artists: "歌手".into(),
        album: "專輯".into(),
        cover: "https://example.com/cover.jpg".into(),
        seconds: 200.0,
        started: 1_000_000,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_song_becomes_an_activity() {
        let song = Playing { id: 7, ..sample("歌名") };
        let shown = activity(&song, Some(&song.cover), "開啟");
        assert_eq!(shown["type"], 2);
        assert_eq!(shown["details"], "歌名");
        assert_eq!(shown["state"], "歌手");
        assert_eq!(shown["timestamps"], json!({ "start": 1_000_000, "end": 1_200_000 }));
        assert_eq!(shown["assets"], json!({ "large_image": "https://example.com/cover.jpg", "large_text": "專輯" }));
        assert_eq!(shown["buttons"][0]["url"], "https://music.163.com/song?id=7");
    }

    #[test]
    fn what_only_this_device_has_stays_here() {
        let song = Playing { cover: "file:///C:/Music/cover.jpg".into(), ..sample("歌名") };
        let shown = activity(&song, Some(&song.cover), "開啟");
        assert!(shown.get("assets").is_none());
        assert!(shown.get("buttons").is_none());
        assert!(!shown.to_string().contains("file:"));
    }

    #[test]
    fn texts_fit_what_discord_takes() {
        assert_eq!(text("  "), None);
        assert_eq!(text("歌").unwrap(), "歌\u{200b}");
        assert_eq!(text(&"歌".repeat(200)).unwrap().chars().count(), 128);
        assert_eq!(text(&"🌸".repeat(100)).unwrap().encode_utf16().count(), 128);
    }

    #[test]
    fn small_drifts_are_the_same_song() {
        let song = sample("歌名");
        let at = |started| Some(Playing { started, ..song.clone() });
        assert!(same(&at(0), &at(1000)));
        assert!(!same(&at(0), &at(5000)));
        assert!(!same(&at(0), &None));
        assert!(!same(&at(0), &Some(Playing { started: 0, title: "別首".into(), ..song.clone() })));
    }
}
