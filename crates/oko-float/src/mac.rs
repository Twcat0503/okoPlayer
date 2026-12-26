//! The Mac app draws the floating windows itself: what to show goes to it as
//! JSON, and its presses and the mini window's size come back.

use crate::{DENSITY, ID, Line, Look, Lyrics, MiniSize, Route, TextEffect, Theme};
use serde_json::{Value, json};
use std::collections::VecDeque;
use std::panic::{AssertUnwindSafe, catch_unwind};
use std::sync::{Arc, Mutex, MutexGuard};

/// Takes one message; the bytes live only during the call.
pub type OkoFloatListener = unsafe extern "C" fn(json: *const u8, len: usize);

type Hearer = Arc<dyn Fn(MiniSize) + Send + Sync>;

/// The controls of the lyrics the app may tell of.
const CONTROLS: [&str; 7] = ["previous", "toggle", "next", "translation", "style", "lock", "close"];

struct State {
    listener: Option<OkoFloatListener>,
    /// The latest messages, told again to who starts to listen.
    look: Option<Vec<u8>>,
    mini_size: Option<Vec<u8>>,
    lyrics: Option<Vec<u8>>,
    /// Messages on their way, the earliest first.
    waiting: VecDeque<(OkoFloatListener, Vec<u8>)>,
    /// A thread is telling them.
    telling: bool,
    hearer: Option<Hearer>,
}

impl State {
    fn tell(&mut self, message: Vec<u8>) {
        if let Some(listener) = self.listener {
            self.waiting.push_back((listener, message));
        }
    }
}

fn state() -> MutexGuard<'static, State> {
    static STATE: Mutex<State> = Mutex::new(State {
        listener: None,
        look: None,
        mini_size: None,
        lyrics: None,
        waiting: VecDeque::new(),
        telling: false,
        hearer: None,
    });
    STATE.lock().unwrap_or_else(|e| e.into_inner())
}

/// Change the state and tell what that queued, without the lock. Only one
/// thread tells at a time, so messages arrive in the order they were queued;
/// another one, or the listener calling back, only adds to the queue.
fn change(change: impl FnOnce(&mut State)) {
    let mut now = state();
    change(&mut now);
    if now.telling {
        return;
    }
    now.telling = true;
    while let Some((listener, message)) = now.waiting.pop_front() {
        drop(now);
        // SAFETY: the bytes are alive and as long as told during the call.
        unsafe { listener(message.as_ptr(), message.len()) };
        now = state();
    }
    now.telling = false;
}

pub fn show(lyrics: &Lyrics) {
    let message = encode(&json!({ "kind": "show", "lyrics": lyrics_json(lyrics) }));
    change(|state| {
        state.lyrics = Some(message.clone());
        state.tell(message);
    });
}

pub fn hide() {
    let message = encode(&json!({ "kind": "hide" }));
    change(|state| {
        state.lyrics = None;
        state.tell(message);
    });
}

pub fn dress(look: &Look) {
    let message = encode(&json!({ "kind": "look", "look": look_json(look) }));
    change(|state| {
        if state.look.as_ref() != Some(&message) {
            state.look = Some(message.clone());
            state.tell(message);
        }
    });
}

pub fn size_mini(size: MiniSize) {
    let size = match size {
        MiniSize::Small => "small",
        MiniSize::Medium => "medium",
        MiniSize::Large => "large",
    };
    let message = encode(&json!({ "kind": "mini_size", "size": size }));
    change(|state| {
        if state.mini_size.as_ref() != Some(&message) {
            state.mini_size = Some(message.clone());
            state.tell(message);
        }
    });
}

pub fn on_mini_sized(hear: Hearer) {
    state().hearer = Some(hear);
}

/// Hear every message from now on, the latest ones at once.
#[unsafe(no_mangle)]
pub extern "C" fn oko_float_listen(listener: Option<OkoFloatListener>) {
    let Some(listener) = listener else { return };
    let _ = catch_unwind(|| {
        change(|state| {
            state.listener = Some(listener);
            let latest = [&state.look, &state.mini_size, &state.lyrics];
            for message in latest.map(Clone::clone).into_iter().flatten() {
                state.tell(message);
            }
        })
    });
}

/// A control of the lyrics was pressed.
///
/// # Safety
/// `id` must point to `len` readable bytes or be null.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn oko_float_press(id: *const u8, len: usize) {
    // Anything longer than every control is none of them.
    if id.is_null() || len > 16 {
        return;
    }
    // SAFETY: the caller's promise.
    let id = unsafe { std::slice::from_raw_parts(id, len) };
    if let Some(control) = CONTROLS.iter().find(|control| control.as_bytes() == id) {
        let _ = catch_unwind(|| bern::overlay::press(ID, control));
    }
}

/// The person dragged the mini window to this size.
#[unsafe(no_mangle)]
pub extern "C" fn oko_float_mini_sized(size: u8) {
    let size = match size {
        0 => MiniSize::Small,
        1 => MiniSize::Medium,
        2 => MiniSize::Large,
        _ => return,
    };
    let _ = catch_unwind(AssertUnwindSafe(|| {
        let hearer = state().hearer.clone();
        if let Some(hear) = hearer {
            hear(size);
        }
    }));
}

fn encode(message: &Value) -> Vec<u8> {
    message.to_string().into_bytes()
}

/// JSON has no infinity or NaN, and `null` means something else.
fn finite(number: f64) -> f64 {
    if number.is_finite() { number } else { 0.0 }
}

fn lyrics_json(lyrics: &Lyrics) -> Value {
    let lines = |lines: &[Line]| lines.iter().map(line_json).collect::<Vec<_>>();
    let then = lyrics
        .then
        .as_ref()
        .filter(|(at, _)| at.is_finite())
        .map(|(at, then)| json!({ "at": at, "lines": lines(then) }));
    let away = lyrics
        .away
        .filter(|(from, to)| from.is_finite() && (to.is_finite() || *to == f64::INFINITY))
        .map(|(from, to)| json!({ "from": from, "to": to.is_finite().then_some(to) }));
    let names = &lyrics.names;
    json!({
        "song": lyrics.song,
        "lines": lines(&lyrics.lines),
        "then": then,
        "away": away,
        "clock": finite(lyrics.clock),
        "since": finite(lyrics.since),
        "locked": lyrics.locked,
        "playing": lyrics.playing,
        "translated": lyrics.translated,
        "look": look_json(&lyrics.look),
        "names": {
            "window": names.window,
            "previous": names.previous,
            "play": names.play,
            "pause": names.pause,
            "next": names.next,
            "translation": names.translation,
            "style": names.style,
            "lock": names.lock,
            "unlock": names.unlock,
            "close": names.close,
        },
    })
}

fn line_json(line: &Line) -> Value {
    let ruby: Vec<Value> = line
        .ruby_spans()
        .into_iter()
        .map(|(start, end, text)| json!({ "start": start, "end": end, "text": text }))
        .collect();
    json!({
        "text": line.text,
        "ruby": ruby,
        "size": finite(line.size),
        "bold": line.bold,
        "color": line.color,
        "route": line.route.as_ref().map(route_json),
    })
}

fn route_json(route: &Route) -> Value {
    let points: Vec<[f64; 2]> = route
        .points
        .iter()
        .filter(|(second, place)| second.is_finite() && place.is_finite())
        .map(|&(second, place)| [second, place])
        .collect();
    json!({ "points": points, "clock": finite(route.clock), "since": finite(route.since) })
}

fn look_json(look: &Look) -> Value {
    let theme = match look.theme {
        Theme::System => "system",
        Theme::Light => "light",
        Theme::Dark => "dark",
        Theme::Oko => "oko",
    };
    let own = look.own.map(|effect| match effect {
        TextEffect::None => "none",
        TextEffect::Shadow => "shadow",
        TextEffect::Outline => "outline",
    });
    let density = if look.density.is_finite() { look.density.clamp(0.0, 100.0) } else { DENSITY };
    let font_files: Vec<_> = look.font_files.iter().map(|file| file.to_string_lossy()).collect();
    json!({
        "theme": theme,
        "density": density,
        "bare": finite(f64::from(look.bare())),
        "own": own,
        "font_family": look.font_family,
        "font_files": font_files,
        "traditional": look.traditional,
        "japanese": look.japanese,
        "glow": look.glow,
        "low_power": look.low_power,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::Names;

    fn line(text: &str) -> Line {
        Line { text: text.into(), ruby: String::new(), size: 28.0, bold: true, color: [255; 4], lit: None, route: None }
    }

    #[test]
    fn lyrics_are_told_as_the_app_reads_them() {
        let sung = Line {
            ruby: r#"[[0,1,"きみ"]]"#.into(),
            route: Some(Route { points: vec![(1.0, 0.0), (2.0, 2.0)], clock: 1.5, since: 100.0 }),
            ..line("君の")
        };
        let below = Line { size: 16.0, bold: false, color: [1, 2, 3, 215], ..line("yours") };
        let lyrics = Lyrics {
            song: 7,
            lines: vec![sung, below],
            then: Some((20.0, vec![line("after")])),
            away: Some((10.0, f64::INFINITY)),
            clock: 1.5,
            since: 100.0,
            locked: true,
            playing: true,
            translated: false,
            look: Look {
                theme: Theme::Oko,
                own: Some(TextEffect::Outline),
                font_family: Some("LXGW WenKai".into()),
                font_files: vec!["/fonts/a.ttf".into()],
                japanese: [true, false],
                glow: vec![[10, 20, 30]],
                ..Look::default()
            },
            names: Names {
                window: "w".into(),
                previous: "p".into(),
                play: "y".into(),
                pause: "a".into(),
                next: "n".into(),
                translation: "t".into(),
                style: "s".into(),
                lock: "l".into(),
                unlock: "u".into(),
                close: "c".into(),
            },
        };
        let expected = json!({
            "song": 7,
            "lines": [
                {
                    "text": "君の", "ruby": [{ "start": 0, "end": 1, "text": "きみ" }], "size": 28.0, "bold": true,
                    "color": [255, 255, 255, 255],
                    "route": { "points": [[1.0, 0.0], [2.0, 2.0]], "clock": 1.5, "since": 100.0 },
                },
                { "text": "yours", "ruby": [], "size": 16.0, "bold": false, "color": [1, 2, 3, 215], "route": null },
            ],
            "then": { "at": 20.0, "lines": [
                { "text": "after", "ruby": [], "size": 28.0, "bold": true, "color": [255, 255, 255, 255], "route": null },
            ] },
            "away": { "from": 10.0, "to": null },
            "clock": 1.5,
            "since": 100.0,
            "locked": true,
            "playing": true,
            "translated": false,
            "look": {
                "theme": "oko", "density": 62.0, "bare": 0.0, "own": "outline", "font_family": "LXGW WenKai",
                "font_files": ["/fonts/a.ttf"], "traditional": false, "japanese": [true, false],
                "glow": [[10, 20, 30]], "low_power": false,
            },
            "names": {
                "window": "w", "previous": "p", "play": "y", "pause": "a", "next": "n",
                "translation": "t", "style": "s", "lock": "l", "unlock": "u", "close": "c",
            },
        });
        assert_eq!(lyrics_json(&lyrics), expected);
    }

    #[test]
    fn numbers_json_cannot_say_are_never_told() {
        let lyrics = Lyrics {
            lines: vec![Line { size: f64::NAN, ..line("a") }],
            then: Some((f64::INFINITY, Vec::new())),
            away: Some((f64::NAN, 4.0)),
            clock: f64::NAN,
            look: Look { density: f64::NAN, ..Look::default() },
            ..Lyrics::default()
        };
        let told = lyrics_json(&lyrics);
        assert_eq!((&told["then"], &told["away"]), (&Value::Null, &Value::Null));
        assert_eq!((told["clock"].as_f64(), told["lines"][0]["size"].as_f64()), (Some(0.0), Some(0.0)));
        assert_eq!((told["look"]["density"].as_f64(), told["look"]["bare"].as_f64()), (Some(DENSITY), Some(0.0)));
    }

    static HEARD: Mutex<Vec<Value>> = Mutex::new(Vec::new());
    static SIZED: Mutex<Vec<MiniSize>> = Mutex::new(Vec::new());

    unsafe extern "C" fn hear(json: *const u8, len: usize) {
        // SAFETY: as `change` calls it.
        let bytes = unsafe { std::slice::from_raw_parts(json, len) };
        let message = serde_json::from_slice(bytes).unwrap();
        HEARD.lock().unwrap().push(message);
        // The lock is not held while telling.
        drop(state());
    }

    fn heard() -> Vec<String> {
        let messages = std::mem::take(&mut *HEARD.lock().unwrap());
        messages.iter().map(|message| message["kind"].as_str().unwrap().to_owned()).collect()
    }

    /// The only test of what is kept: it is one for the whole process.
    #[test]
    fn a_listener_is_told_the_latest_and_bad_input_is_ignored() {
        show(&Lyrics::default());
        size_mini(MiniSize::Large);
        dress(&Look::default());
        oko_float_listen(None);
        oko_float_listen(Some(hear));
        assert_eq!(heard(), ["look", "mini_size", "show"]);

        dress(&Look::default());
        size_mini(MiniSize::Large);
        assert!(heard().is_empty());
        show(&Lyrics::default());
        show(&Lyrics::default());
        hide();
        dress(&Look { low_power: true, ..Look::default() });
        size_mini(MiniSize::Small);
        assert_eq!(heard(), ["show", "show", "hide", "look", "mini_size"]);
        oko_float_listen(Some(hear));
        assert_eq!(heard(), ["look", "mini_size"]);

        let press = |id: &[u8]| unsafe { oko_float_press(id.as_ptr(), id.len()) };
        press(b"quit");
        press(b"");
        press(&[0xff, 0xfe]);
        press(&[b'a'; 100]);
        unsafe { oko_float_press(std::ptr::null(), 4) };
        press(b"lock");
        assert_eq!(bern::overlay::take_presses(), [(ID.to_owned(), "lock".to_owned())]);

        oko_float_mini_sized(1);
        on_mini_sized(Arc::new(|size| SIZED.lock().unwrap().push(size)));
        for size in [0, 3, 2, 255] {
            oko_float_mini_sized(size);
        }
        assert_eq!(*SIZED.lock().unwrap(), [MiniSize::Small, MiniSize::Large]);
    }
}
