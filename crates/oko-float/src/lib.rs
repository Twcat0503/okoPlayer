//! okoPlayer's desktop lyrics on Windows and macOS: the sung line and a second
//! one over a mist, blurred like glass, whose edge fades into the desktop. The
//! core tells what to show. On Windows the windows, the lighting of the words
//! and the coming and going between the sung parts run here on a thread of
//! their own; on macOS the Swift app does all that, and is told in JSON.
//!
//! The app's own windows stand on the same mist: the card with the lyrics'
//! style, the mini window and the queue by it.
//!
//! Presses of the controls come back through `bern::overlay::take_presses`,
//! as those of Bern's own overlays do.

pub use bern::overlay::{Line, Route, TextEffect};
use std::path::PathBuf;

#[cfg(target_os = "macos")]
mod mac;
#[cfg(windows)]
mod win;

/// The overlay's name, for its presses and where it was left.
pub const ID: &str = "lyrics";

/// The mist as designed, out of 100.
pub const DENSITY: f64 = 62.0;

/// How long something new stays before it may dissolve, in seconds.
#[cfg(any(windows, test))]
const LINGER: f64 = 4.0;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Theme {
    #[default]
    System,
    Light,
    Dark,
    Oko,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Look {
    pub theme: Theme,
    /// How thick the mist is, from 0 to 100.
    pub density: f64,
    /// The colours and effect the person chose, instead of the theme's.
    pub own: Option<TextEffect>,
    pub font_family: Option<String>,
    /// The fonts the person added.
    pub font_files: Vec<PathBuf>,
    /// Chinese is written the traditional way in the interface.
    pub traditional: bool,
    /// Which of the two lines are Japanese.
    pub japanese: [bool; 2],
    /// The cover's colours from the left to the right, for `Theme::Oko`.
    pub glow: Vec<[u8; 3]>,
    /// No blur and no motion.
    pub low_power: bool,
}

impl Look {
    /// How much what stands on the mist must bring a ground of its own, from 0
    /// to 1: the mist is thinner than designed.
    #[cfg(any(windows, target_os = "macos", test))]
    fn bare(&self) -> f32 {
        if self.low_power {
            return 0.0;
        }
        ((1.0 - self.density / DENSITY) * 2.5).clamp(0.0, 1.0) as f32
    }
}

impl Default for Look {
    fn default() -> Self {
        Self {
            theme: Theme::System,
            density: DENSITY,
            own: None,
            font_family: None,
            font_files: Vec::new(),
            traditional: false,
            japanese: [false; 2],
            glow: Vec::new(),
            low_power: false,
        }
    }
}

/// What the controls are called.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Names {
    pub window: String,
    pub previous: String,
    pub play: String,
    pub pause: String,
    pub next: String,
    pub translation: String,
    pub style: String,
    pub lock: String,
    pub unlock: String,
    pub close: String,
}

#[derive(Clone, Debug, Default, PartialEq)]
pub struct Lyrics {
    /// The song: another one stays a moment even where nothing is sung.
    pub song: i64,
    pub lines: Vec<Line>,
    /// The lines to come, and the second they gather at.
    pub then: Option<(f64, Vec<Line>)>,
    /// From and to which second of the song nothing shows.
    pub away: Option<(f64, f64)>,
    /// The second of the song at `since`, in seconds since the Unix epoch;
    /// `since` is zero while it stands still.
    pub clock: f64,
    pub since: f64,
    pub locked: bool,
    pub playing: bool,
    /// The second line is the translation.
    pub translated: bool,
    pub look: Look,
    pub names: Names,
}

impl Lyrics {
    /// The second of the song it is now.
    pub fn second(&self) -> f64 {
        Route { points: Vec::new(), clock: self.clock, since: self.since }.second()
    }

    /// The lines that show at `second`.
    #[cfg(any(windows, test))]
    fn lines_at(&self, second: f64) -> &[Line] {
        match &self.then {
            Some((at, lines)) if second >= *at => lines,
            _ => &self.lines,
        }
    }

    #[cfg(any(windows, test))]
    fn gone_at(&self, second: f64) -> bool {
        self.away.is_some_and(|(from, to)| second >= from && second < to)
    }

    /// The next second after `second` at which something changes by itself.
    #[cfg(any(windows, test))]
    fn turn_after(&self, second: f64) -> Option<f64> {
        if self.since <= 0.0 {
            return None;
        }
        let away = self.away.into_iter().flat_map(|(from, to)| [from, to]);
        let then = self.then.iter().map(|(at, _)| *at);
        away.chain(then).filter(|at| *at > second && at.is_finite()).min_by(f64::total_cmp)
    }
}

/// Show `lyrics`, putting the windows up when they are not.
pub fn show(lyrics: Lyrics) {
    #[cfg(windows)]
    win::send(win::Message::Show(Box::new(lyrics)));
    #[cfg(target_os = "macos")]
    mac::show(&lyrics);
    #[cfg(not(any(windows, target_os = "macos")))]
    let _ = lyrics;
}

/// The sizes of the mini window.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum MiniSize {
    Small,
    #[default]
    Medium,
    Large,
}

impl MiniSize {
    /// How wide and how high.
    pub fn points(self) -> (f32, f32) {
        match self {
            Self::Small => (256.0, 72.0),
            Self::Medium => (320.0, 144.0),
            Self::Large => (288.0, 432.0),
        }
    }
}

/// The size the mini window has from now on, open or not.
pub fn size_mini(size: MiniSize) {
    #[cfg(windows)]
    win::ground::size_mini(size);
    #[cfg(target_os = "macos")]
    mac::size_mini(size);
    #[cfg(not(any(windows, target_os = "macos")))]
    let _ = size;
}

/// Hear of the size the person drags the mini window to.
pub fn on_mini_sized(hear: impl Fn(MiniSize) + Send + Sync + 'static) {
    #[cfg(windows)]
    win::ground::on_mini_sized(Box::new(hear));
    #[cfg(target_os = "macos")]
    mac::on_mini_sized(std::sync::Arc::new(hear));
    #[cfg(not(any(windows, target_os = "macos")))]
    let _ = hear;
}

/// What the mist below the app's own windows looks like from now on.
pub fn dress(look: &Look) {
    #[cfg(windows)]
    win::ground::dress(look);
    #[cfg(target_os = "macos")]
    mac::dress(look);
    #[cfg(not(any(windows, target_os = "macos")))]
    let _ = look;
}

pub fn hide() {
    #[cfg(windows)]
    win::send(win::Message::Hide);
    #[cfg(target_os = "macos")]
    mac::hide();
}

/// Where to look for the pointer instead of asking the system, for trying
/// things out without moving the person's own.
#[cfg(all(windows, debug_assertions))]
#[doc(hidden)]
pub static POINTER: std::sync::Mutex<Option<(i32, i32)>> = std::sync::Mutex::new(None);

/// Something that moves from one value to another in a fixed time, fast at
/// first.
#[cfg(any(windows, test))]
#[derive(Clone, Copy, Debug)]
struct Ease {
    from: f32,
    to: f32,
    start: std::time::Instant,
    span: f32,
}

#[cfg(any(windows, test))]
impl Ease {
    fn still(value: f32) -> Self {
        Self { from: value, to: value, start: std::time::Instant::now(), span: 0.0 }
    }

    fn value(&self) -> f32 {
        let part = if self.span > 0.0 { self.start.elapsed().as_secs_f32() / self.span } else { 1.0 };
        let left = 1.0 - part.clamp(0.0, 1.0);
        self.to + (self.from - self.to) * left * left * left
    }

    fn moving(&self) -> bool {
        self.from != self.to && self.start.elapsed().as_secs_f32() < self.span
    }

    /// Go to `to` in `span` seconds, from wherever it is.
    fn go(&mut self, to: f32, span: f32) {
        if self.to != to {
            *self = Self { from: self.value(), to, start: std::time::Instant::now(), span };
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn line(text: &str) -> Line {
        Line { text: text.into(), ruby: String::new(), size: 28.0, bold: true, color: [255; 4], lit: None, route: None }
    }

    #[test]
    fn a_break_dissolves_and_gathers_with_the_next_line() {
        let lyrics = Lyrics {
            lines: vec![line("before")],
            then: Some((20.0, vec![line("after")])),
            away: Some((10.0, 20.0)),
            since: 1.0,
            ..Lyrics::default()
        };
        assert!(!lyrics.gone_at(9.9) && lyrics.gone_at(10.0) && lyrics.gone_at(19.9) && !lyrics.gone_at(20.0));
        assert_eq!(lyrics.lines_at(19.9)[0].text, "before");
        assert_eq!(lyrics.lines_at(20.0)[0].text, "after");
        assert_eq!(lyrics.turn_after(3.0), Some(10.0));
        assert_eq!(lyrics.turn_after(10.0), Some(20.0));
        assert_eq!(lyrics.turn_after(20.0), None);
    }

    #[test]
    fn nothing_turns_while_the_song_stands_still_or_never_comes_back() {
        let mut lyrics = Lyrics { away: Some((4.0, f64::INFINITY)), since: 1.0, ..Lyrics::default() };
        assert_eq!(lyrics.turn_after(0.0), Some(4.0));
        assert_eq!(lyrics.turn_after(5.0), None);
        lyrics.since = 0.0;
        assert_eq!(lyrics.turn_after(0.0), None);
        assert!(lyrics.gone_at(LINGER));
    }

    #[test]
    fn a_thin_mist_leaves_the_lines_a_ground_of_their_own() {
        let bare = |density| Look { density, ..Look::default() }.bare();
        assert_eq!((bare(DENSITY), bare(100.0), bare(0.0)), (0.0, 0.0, 1.0));
        assert!(bare(50.0) > 0.0 && bare(50.0) < bare(40.0));
    }

    #[test]
    fn an_ease_turns_around_where_it_is() {
        let mut ease = Ease::still(0.0);
        ease.go(1.0, 0.0);
        assert_eq!((ease.value(), ease.moving()), (1.0, false));
        ease.go(0.0, 60.0);
        assert!(ease.moving() && ease.value() > 0.9);
        let start = ease.start;
        ease.go(0.0, 60.0);
        assert_eq!(ease.start, start);
    }
}
