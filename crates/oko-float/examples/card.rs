//! Puts a plain window on a mist, to look at the mist below the app's own
//! windows without the app: `cargo run -p oko-float --example card`.

#[cfg(windows)]
fn main() {
    use windows::Win32::UI::WindowsAndMessaging::*;
    use windows::core::w;

    unsafe extern "C" {
        fn oko_float_stand(hwnd: isize, id: *const u8, len: usize) -> u8;
    }
    // Links the crate the function is in.
    oko_float::hide();
    // SAFETY: a window of this thread and its message loop.
    unsafe {
        let style = WS_POPUP | WS_VISIBLE;
        let hwnd =
            CreateWindowExW(WS_EX_TOPMOST | WS_EX_TOOLWINDOW, w!("STATIC"), w!(""), style, 700, 400, 288, 304, None, None, None, None)
                .unwrap();
        println!("on a mist: {}", oko_float_stand(hwnd.0 as isize, std::ptr::null(), 0));
        SetTimer(None, 1, 3000, None);
        let mut message = MSG::default();
        while GetMessageW(&mut message, None, 0, 0).as_bool() && message.message != WM_TIMER {
            DispatchMessageW(&message);
        }
        let _ = DestroyWindow(hwnd);
    }
}

#[cfg(not(windows))]
fn main() {}
