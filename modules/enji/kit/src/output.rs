//! The sound output the person chose on a computer, by its name: the only
//! thing the audio library tells apart. None follows the system's default.
//! Kept in `output.json`, a file of its own, since the core writes
//! `settings.json` as a whole.

use crate::store;
#[cfg(any(target_os = "macos", target_os = "windows", target_os = "linux"))]
use rodio::cpal::{
    self,
    traits::{DeviceTrait, HostTrait},
};
use serde_json::{Value, json};
use std::sync::{Mutex, MutexGuard};

const FILE: &str = "output.json";

/// Whether this system lets an app choose its output.
pub const SUPPORTED: bool = cfg!(any(target_os = "macos", target_os = "windows", target_os = "linux"));

type Listener = Box<dyn Fn() + Send>;

struct Kept {
    /// The file was read.
    read: bool,
    name: Option<String>,
    listener: Option<Listener>,
}

fn from_json(value: &Value) -> Option<String> {
    value["device"].as_str().filter(|name| !name.is_empty()).map(str::to_owned)
}

fn kept() -> MutexGuard<'static, Kept> {
    static KEPT: Mutex<Kept> = Mutex::new(Kept { read: false, name: None, listener: None });
    let mut kept = KEPT.lock().unwrap_or_else(|e| e.into_inner());
    if !kept.read {
        kept.read = true;
        kept.name = from_json(&store::read(FILE));
    }
    kept
}

/// The output chosen, plugged in or not.
pub fn chosen() -> Option<String> {
    kept().name.clone()
}

/// Play on the output called `name` from now on, or on the system's default.
pub fn choose(name: Option<String>) {
    let mut kept = kept();
    let name = name.filter(|name| !name.is_empty());
    if kept.name == name {
        return;
    }
    store::write(FILE, &json!({ "device": name }));
    kept.name = name;
    if let Some(listener) = &kept.listener {
        listener();
    }
}

/// Hear that another output was chosen. There is one listener, the thread
/// that plays.
pub fn listen(listener: Listener) {
    kept().listener = Some(listener);
}

/// Whether `device` plays sound and is there to be used.
#[cfg(any(target_os = "macos", target_os = "windows", target_os = "linux"))]
fn plays(device: &cpal::Device) -> bool {
    device.default_output_config().is_ok()
}

/// The outputs plugged in, each name once. Asking takes a moment.
pub fn names() -> Vec<String> {
    #[cfg_attr(not(any(target_os = "macos", target_os = "windows", target_os = "linux")), allow(unused_mut))]
    let mut names: Vec<String> = Vec::new();
    #[cfg(any(target_os = "macos", target_os = "windows", target_os = "linux"))]
    {
        for device in cpal::default_host().devices().into_iter().flatten() {
            if let Ok(name) = device.name()
                && !names.contains(&name)
                && plays(&device)
            {
                names.push(name);
            }
        }
        names.sort_by_key(|name| name.to_lowercase());
    }
    names
}

/// The output chosen, when it is plugged in.
#[cfg(any(target_os = "macos", target_os = "windows", target_os = "linux"))]
pub fn find() -> Option<cpal::Device> {
    let chosen = chosen()?;
    cpal::default_host()
        .devices()
        .ok()?
        .find(|device| device.name().is_ok_and(|name| name == chosen) && plays(device))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_a_name_is_a_choice() {
        assert_eq!(from_json(&json!({ "device": "USB DAC" })).as_deref(), Some("USB DAC"));
        for other in [Value::Null, json!({ "device": null }), json!({ "device": "" }), json!({ "device": 3 })] {
            assert_eq!(from_json(&other), None);
        }
    }
}
