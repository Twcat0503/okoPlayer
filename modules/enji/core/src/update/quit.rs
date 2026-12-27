//! Asking the app to quit its usual way, which `patches/bern-app-quit.patch`
//! teaches Bern.

use windows_sys::Win32::{
    Foundation::HWND,
    UI::WindowsAndMessaging::{
        FindWindowExW, GetWindowThreadProcessId, PostMessageW, RegisterWindowMessageW,
    },
};

/// What the patch answers by quitting.
const QUIT_MESSAGE: &str = "io.github.twcat0503.okoplayer.quit";
/// The window of Bern that answers it: the notification area's.
const QUIT_WINDOW: &str = "BernStatusArea";

fn wide(text: &str) -> Vec<u16> {
    text.encode_utf16().chain([0]).collect()
}

/// The window of this process that quits the app when asked.
pub fn window() -> Option<HWND> {
    let class = wide(QUIT_WINDOW);
    let mut window = std::ptr::null_mut();
    loop {
        // SAFETY: the class name ends in zero.
        window = unsafe {
            FindWindowExW(std::ptr::null_mut(), window, class.as_ptr(), std::ptr::null())
        };
        if window.is_null() {
            return None;
        }
        let mut process = 0;
        // SAFETY: writes one number.
        unsafe { GetWindowThreadProcessId(window, &mut process) };
        if process == std::process::id() {
            return Some(window);
        }
    }
}

pub fn ask(window: HWND) {
    // SAFETY: a registered message carries nothing.
    unsafe {
        PostMessageW(window, RegisterWindowMessageW(wide(QUIT_MESSAGE).as_ptr()), 0, 0);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_patch_answers_the_message_sent() {
        let patch = include_str!("../../../../../patches/bern-app-quit.patch");
        assert!(patch.contains(&format!("L\"{QUIT_MESSAGE}\"")));
    }
}
