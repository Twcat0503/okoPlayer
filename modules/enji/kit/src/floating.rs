//! How the desktop lyrics and the mini window look and behave beyond the
//! core's own settings, as the person chose: kept in `floating.json`, a file of its own, since the
//! core writes `settings.json` as a whole.

use crate::store;
use serde_json::{Value, json};
use std::sync::{Mutex, MutexGuard};

const FILE: &str = "floating.json";

/// Whether the desktop lyrics and the mini window stand on a mist here.
pub const SUPPORTED: bool = cfg!(any(target_os = "windows", target_os = "macos"));

/// What the line below the sung one says.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SecondLine {
    /// Its translation, or the next line where the song has none.
    #[default]
    Translation,
    Next,
    None,
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum MiniSize {
    Small,
    #[default]
    Medium,
    Large,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Choices {
    pub second: SecondLine,
    /// Words light up as they are sung.
    pub by_word: bool,
    /// The lyrics dissolve where nothing is sung.
    pub breaks: bool,
    /// How thick the mist is, from 0 to 100.
    pub density: f64,
    /// In the person's own colours and effect, not the theme's.
    pub own_look: bool,
    /// The size of the mini window.
    pub mini: MiniSize,
}

impl Default for Choices {
    fn default() -> Self {
        Self {
            second: SecondLine::Translation,
            by_word: true,
            breaks: true,
            density: 62.0,
            own_look: false,
            mini: MiniSize::Medium,
        }
    }
}

impl Choices {
    /// What `value` keeps; anything it does not say stays the default.
    fn from_json(value: &Value) -> Self {
        let was = Self::default();
        let on = |key: &str, fallback| value[key].as_bool().unwrap_or(fallback);
        Self {
            second: match value["second"].as_str() {
                Some("next") => SecondLine::Next,
                Some("none") => SecondLine::None,
                _ => SecondLine::Translation,
            },
            by_word: on("by_word", was.by_word),
            breaks: on("breaks", was.breaks),
            density: value["density"].as_f64().map_or(was.density, |density| density.clamp(0.0, 100.0)),
            own_look: on("own_look", was.own_look),
            mini: match value["mini"].as_str() {
                Some("small") => MiniSize::Small,
                Some("large") => MiniSize::Large,
                _ => MiniSize::Medium,
            },
        }
    }

    fn to_json(self) -> Value {
        let second = match self.second {
            SecondLine::Translation => "translation",
            SecondLine::Next => "next",
            SecondLine::None => "none",
        };
        let mini = match self.mini {
            MiniSize::Small => "small",
            MiniSize::Medium => "medium",
            MiniSize::Large => "large",
        };
        json!({
            "second": second,
            "by_word": self.by_word,
            "breaks": self.breaks,
            "density": self.density,
            "own_look": self.own_look,
            "mini": mini,
        })
    }
}

type Listener = Box<dyn Fn() + Send>;

struct Kept {
    choices: Option<Choices>,
    listeners: Vec<Listener>,
}

fn kept() -> MutexGuard<'static, Kept> {
    static KEPT: Mutex<Kept> = Mutex::new(Kept { choices: None, listeners: Vec::new() });
    KEPT.lock().unwrap_or_else(|e| e.into_inner())
}

/// The choices now.
pub fn choices() -> Choices {
    *kept().choices.get_or_insert_with(|| Choices::from_json(&store::read(FILE)))
}

/// Change the choices and keep them.
pub fn choose(change: impl FnOnce(&mut Choices)) {
    let mut kept = kept();
    let choices = kept.choices.get_or_insert_with(|| Choices::from_json(&store::read(FILE)));
    let was = *choices;
    change(choices);
    if *choices == was {
        return;
    }
    store::write(FILE, &choices.to_json());
    for listener in &kept.listeners {
        listener();
    }
}

/// Hear that the choices changed: the core shows the lyrics by them, and
/// another module the choices themselves. A listener must not ask for them
/// itself, only see to it that they are asked for.
pub fn listen(listener: Listener) {
    kept().listeners.push(listener);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_choice_is_read_back_as_kept() {
        let minis = [MiniSize::Small, MiniSize::Medium, MiniSize::Large];
        for (second, mini) in [SecondLine::Translation, SecondLine::Next, SecondLine::None].into_iter().zip(minis) {
            for on in [false, true] {
                let choices = Choices { second, by_word: on, breaks: !on, density: 40.0, own_look: on, mini };
                assert_eq!(Choices::from_json(&choices.to_json()), choices);
            }
        }
        assert_eq!(Choices::from_json(&Value::Null), Choices::default());
        assert_eq!(Choices::from_json(&json!({ "density": 400 })).density, 100.0);
    }
}
