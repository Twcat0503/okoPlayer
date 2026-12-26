//! The desktop lyrics that float on a mist: which lines show when, and when
//! they dissolve because nothing is sung. `oko_float` draws them.

use super::{desktop_style, fonts};
use crate::lyrics::Line;
use enji_kit::floating::{self, MiniSize, SecondLine};
use enji_protocol::enji::{DesktopLyricEffect, LowPowerMode, State, Theme};
use oko_float::{Look, Lyrics, Names, Route, TextEffect};
use std::sync::Mutex;

/// A break shorter than this is part of the song, in seconds.
const BREAK: f64 = 5.0;
/// How long before it is sung a line gathers after a break.
const LEAD: f64 = 1.0;
/// How long the last word stays before a break takes it.
const TAIL: f64 = 0.6;
/// How long the song's name stays, or the last line.
const STAY: f64 = 4.0;
/// How long a line is taken to be sung when nothing tells.
const LONG_LINE: f64 = 8.0;

/// What shows around a line.
#[derive(Debug, PartialEq)]
struct Course {
    /// The line sung now or last; none before the first, or without lyrics.
    now: Option<usize>,
    /// The line that gathers by itself, and when.
    then: Option<(f64, usize)>,
    away: Option<(f64, f64)>,
}

fn worded(line: &Line) -> bool {
    !line.text.trim().is_empty()
}

fn next_of(lines: &[Line], from: usize) -> Option<usize> {
    (from..lines.len()).find(|&i| worded(&lines[i]))
}

/// The second the line `at` is sung to its end.
fn end_of(lines: &[Line], at: usize, next: Option<usize>) -> f64 {
    let line = &lines[at];
    if let Some(word) = line.words.last() {
        return word.time + word.length;
    }
    // A line without words marks where the one before it ends.
    if let Some(blank) = lines.get(at + 1).filter(|line| !worded(line)) {
        return blank.time;
    }
    let long = line.time + LONG_LINE;
    next.map_or(long, |next| lines[next].time.min(long))
}

/// What shows at `second`, where `line` is the line the core is at.
fn course(lines: &[Line], line: usize, second: f64, breaks: bool) -> Course {
    let first = next_of(lines, 0);
    // The core is at the first line even before it.
    let begun = lines.get(line).is_some_and(|line| second + 0.5 >= line.time);
    let now = if begun { (0..=line.min(lines.len() - 1)).rev().find(|&i| worded(&lines[i])) } else { None };
    let next = now.map_or(first, |now| next_of(lines, now + 1));
    let gathers = next.map(|next| ((lines[next].time - LEAD).max(0.0), next));
    let from = match now {
        Some(now) if next.is_some() => end_of(lines, now, next) + TAIL,
        Some(now) => end_of(lines, now, None) + STAY,
        None => STAY,
    };
    let away = match gathers {
        Some((to, next)) => {
            let sung = if now.is_some() { from - TAIL } else { from };
            (lines[next].time - sung > BREAK && to > from).then_some((from, to))
        }
        None => Some((from, f64::INFINITY)),
    };
    Course {
        now,
        // The core tells of each line as it is sung; before the first, and
        // after a break, the next one gathers sooner.
        then: gathers.filter(|_| now.is_none() || away.is_some()),
        away: away.filter(|_| breaks),
    }
}

fn kana(text: &str) -> bool {
    text.chars().any(|c| matches!(c, '\u{3041}'..='\u{30ff}'))
}

/// The mist itself, below the lyrics and the app's own windows alike.
pub(super) fn mist(s: &State, glow: Vec<[u8; 3]>) -> Look {
    Look {
        theme: match s.theme {
            Theme::System => oko_float::Theme::System,
            Theme::Light => oko_float::Theme::Light,
            Theme::Dark => oko_float::Theme::Dark,
            Theme::Oko => oko_float::Theme::Oko,
        },
        density: floating::choices().density,
        glow,
        low_power: matches!(s.low_power, LowPowerMode::On),
        ..Look::default()
    }
}

/// The size chosen for the mini window.
pub(super) fn mini_size() -> oko_float::MiniSize {
    match floating::choices().mini {
        MiniSize::Small => oko_float::MiniSize::Small,
        MiniSize::Medium => oko_float::MiniSize::Medium,
        MiniSize::Large => oko_float::MiniSize::Large,
    }
}

/// Keep the size the mini window is dragged to.
pub(super) fn keep_mini_size() {
    oko_float::on_mini_sized(|size| {
        floating::choose(|choices| {
            choices.mini = match size {
                oko_float::MiniSize::Small => MiniSize::Small,
                oko_float::MiniSize::Medium => MiniSize::Medium,
                oko_float::MiniSize::Large => MiniSize::Large,
            }
        });
    });
}

/// What the desktop lyrics show of `s`; nothing when they are off or no song
/// is on.
pub(super) fn lyrics(s: &State, lines: &[Line], mist: Look) -> Option<Lyrics> {
    let song = s.current.as_ref().filter(|_| s.desktop_lyrics)?;
    let choices = floating::choices();
    let (clock, since) = enji_kit::live::read(|live| (live.clock, live.since));
    let second = Route { points: Vec::new(), clock, since }.second();
    let course = course(lines, s.line.max(0) as usize, second, choices.breaks);
    let style = &s.desktop_style;
    let line = |text: &str, ruby: String, first: bool, route: Option<Route>| oko_float::Line {
        text: text.to_owned(),
        ruby: if s.show_furigana { ruby } else { String::new() },
        size: if first { style.primary_size } else { style.secondary_size },
        bold: first,
        color: desktop_style::color(style, first),
        lit: None,
        route,
    };
    let translated = lines.iter().any(|line| line.translation.as_deref().is_some_and(|text| !text.is_empty()));
    let translates = choices.second == SecondLine::Translation && translated;
    let pair = |at: usize| {
        let sung = &lines[at];
        let route = (choices.by_word && s.word_lyrics && !sung.words.is_empty())
            .then(|| Route::new(&sung.path(), clock, since));
        let below = match choices.second {
            _ if translates => line(sung.translation.as_deref().unwrap_or(""), String::new(), false, None),
            SecondLine::None => line("", String::new(), false, None),
            _ => match next_of(lines, at + 1).map(|next| &lines[next]) {
                Some(next) => line(&next.text, next.ruby(), false, None),
                None => line("", String::new(), false, None),
            },
        };
        vec![line(&sung.text, sung.ruby(), true, route), below]
    };
    let shown = match course.now {
        Some(now) => pair(now),
        None => vec![
            line(&song.name, String::new(), true, None),
            line(&song.artists, String::new(), false, None),
        ],
    };
    let japanese = lines.iter().any(|line| kana(&line.text));
    Some(Lyrics {
        song: song.id,
        lines: shown,
        then: course.then.map(|(at, next)| (at, pair(next))),
        away: course.away,
        clock,
        since,
        locked: s.desktop_lyrics_locked,
        playing: s.playing,
        translated: choices.second == SecondLine::Translation,
        look: Look {
            own: choices.own_look.then_some(match style.effect {
                DesktopLyricEffect::None => TextEffect::None,
                DesktopLyricEffect::Shadow => TextEffect::Shadow,
                DesktopLyricEffect::Outline => TextEffect::Outline,
            }),
            font_family: fonts::effective_lyric_font(&s.lyric_font, &s.ui_font),
            font_files: s.custom_fonts.iter().map(|font| crate::store::fonts_dir().join(&font.file)).collect(),
            traditional: enji_kit::texts::traditional(),
            japanese: [japanese, japanese && !translates],
            ..mist
        },
        names: names(),
    })
}

fn names() -> Names {
    let english = bern::platform::ui_language().trim().to_ascii_lowercase().starts_with("en");
    let name = |chinese: &str, other: &str| {
        if english { other.to_owned() } else { enji_kit::texts::shown(chinese) }
    };
    Names {
        window: name("桌面歌词", "Desktop Lyrics"),
        previous: name("上一首", "Previous"),
        play: name("播放", "Play"),
        pause: name("暂停", "Pause"),
        next: name("下一首", "Next"),
        translation: name("翻译", "Translation"),
        style: name("歌词样式", "Lyrics Style"),
        lock: name("锁定", "Lock"),
        unlock: name("解除锁定", "Unlock"),
        close: name("关闭桌面歌词", "Close Desktop Lyrics"),
    }
}

/// The colours across the middle of a cover, worked out once for each `id`.
pub(super) fn glow(id: u64, bytes: &[u8]) -> Vec<[u8; 3]> {
    static LAST: Mutex<Option<(u64, Vec<[u8; 3]>)>> = Mutex::new(None);
    let mut last = LAST.lock().unwrap_or_else(|e| e.into_inner());
    if let Some((was, colors)) = last.as_ref()
        && *was == id
    {
        return colors.clone();
    }
    let colors = image::load_from_memory(bytes).map(|cover| across(&cover.to_rgb8())).unwrap_or_default();
    *last = Some((id, colors.clone()));
    colors
}

fn across(cover: &image::RgbImage) -> Vec<[u8; 3]> {
    const COLORS: u32 = 5;
    let small = image::imageops::thumbnail(cover, COLORS, COLORS);
    (0..COLORS)
        .map(|x| {
            let part = |i: usize| (1..4).map(|y| u32::from(small.get_pixel(x, y)[i])).sum::<u32>() / 3;
            let [r, g, b] = [part(0), part(1), part(2)].map(|part| part as f32);
            // A mean of colours is dull.
            let grey = (r + g + b) / 3.0;
            [r, g, b].map(|part| (grey + (part - grey) * 1.5).clamp(0.0, 255.0) as u8)
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::lyrics::Word;

    fn line(time: f64, text: &str) -> Line {
        Line { time, text: text.into(), translation: None, ruby: Vec::new(), words: Vec::new() }
    }

    fn timed(time: f64, text: &str, end: f64) -> Line {
        let words = vec![Word { time, length: end - time, end: text.chars().count() }];
        Line { words, ..line(time, text) }
    }

    #[test]
    fn a_song_without_lyrics_shows_its_name_for_a_moment() {
        let shown = course(&[], 0, 30.0, true);
        assert_eq!(shown, Course { now: None, then: None, away: Some((4.0, f64::INFINITY)) });
        assert_eq!(course(&[], 0, 30.0, false).away, None);
    }

    #[test]
    fn a_long_opening_dissolves_and_a_short_one_does_not() {
        let long = [line(20.0, "one"), line(24.0, "two")];
        let shown = course(&long, 0, 1.0, true);
        assert_eq!(shown, Course { now: None, then: Some((19.0, 0)), away: Some((4.0, 19.0)) });
        let short = [line(6.0, "one"), line(9.0, "two")];
        assert_eq!(course(&short, 0, 1.0, true), Course { now: None, then: Some((5.0, 0)), away: None });
        // Once it is sung, the first line shows.
        assert_eq!(course(&long, 0, 20.0, true).now, Some(0));
    }

    #[test]
    fn a_break_is_told_by_the_last_word() {
        let lines = [timed(10.0, "one", 13.0), timed(17.0, "two", 19.0), timed(40.0, "three", 42.0)];
        assert_eq!(course(&lines, 0, 11.0, true), Course { now: Some(0), then: None, away: None });
        let shown = course(&lines, 1, 18.0, true);
        assert_eq!(shown, Course { now: Some(1), then: Some((39.0, 2)), away: Some((19.6, 39.0)) });
        let last = course(&lines, 2, 41.0, true);
        assert_eq!(last, Course { now: Some(2), then: None, away: Some((46.0, f64::INFINITY)) });
    }

    #[test]
    fn a_blank_line_ends_the_one_before_it_and_keeps_it() {
        let lines = [line(10.0, "one"), line(14.0, " "), line(30.0, "two")];
        let shown = Course { now: Some(0), then: Some((29.0, 2)), away: Some((14.6, 29.0)) };
        assert_eq!(course(&lines, 0, 11.0, true), shown);
        assert_eq!(course(&lines, 1, 15.0, true), shown);
        // Kept whole, the next line still gathers a moment sooner.
        assert_eq!(course(&lines, 1, 15.0, false), Course { away: None, ..shown });
    }

    #[test]
    fn a_line_timed_as_a_whole_is_not_cut_short() {
        // Eight seconds may well be one long line.
        let lines = [line(10.0, "one"), line(19.0, "two"), line(60.0, "three")];
        assert_eq!(course(&lines, 0, 11.0, true).away, None);
        assert_eq!(course(&lines, 1, 20.0, true).away, Some((27.6, 59.0)));
    }

    #[test]
    fn the_colours_of_a_cover_run_from_left_to_right() {
        let cover = image::RgbImage::from_fn(50, 50, |x, _| image::Rgb(if x < 25 { [200, 20, 20] } else { [20, 20, 200] }));
        let colors = across(&cover);
        assert_eq!(colors.len(), 5);
        assert!(colors[0][0] > 150 && colors[0][2] < 60);
        assert!(colors[4][2] > 150 && colors[4][0] < 60);
    }
}
