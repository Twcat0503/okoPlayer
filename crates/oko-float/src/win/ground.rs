//! A mist below one of the app's own windows, whose controls are the
//! system's and which is see-through where it has none. The window's thread
//! makes the mist; Windows keeps it right below, since it owns the window.
//!
//! The card with the lyrics' style also stands by the lyrics: they tell each
//! other where they are.

use super::mist::{EDGE, Matter, Mist};
use super::paint::System;
use super::{WM_CARD, mist_proc, post, window};
use crate::{DENSITY, Look, Theme};
use std::cell::RefCell;
use std::collections::HashMap;
use std::sync::{Mutex, OnceLock};
use windows::Win32::Foundation::{HWND, LPARAM, LRESULT, POINT, RECT, WPARAM};
use windows::Win32::Graphics::Dwm::{
    DWM_BB_BLURREGION, DWM_BB_ENABLE, DWM_BLURBEHIND, DWMWA_BORDER_COLOR, DWMWA_COLOR_NONE,
    DWMWA_WINDOW_CORNER_PREFERENCE, DWMWCP_DONOTROUND, DwmEnableBlurBehindWindow, DwmExtendFrameIntoClientArea,
    DwmSetWindowAttribute,
};
use windows::Win32::Graphics::Gdi::{
    BLACK_BRUSH, CreateRectRgn, DeleteObject, FillRect, GetMonitorInfoW, GetStockObject, HBRUSH, HDC,
    MONITOR_DEFAULTTONEAREST, MONITORINFO, MonitorFromRect,
};
use windows::Win32::UI::Controls::MARGINS;
use windows::Win32::UI::HiDpi::GetDpiForWindow;
use windows::Win32::UI::Shell::{DefSubclassProc, RemoveWindowSubclass, SetWindowSubclass};
use windows::Win32::UI::WindowsAndMessaging::{
    DestroyWindow, GWLP_HWNDPARENT, GetClientRect, GetWindowRect, IsWindowVisible, PostMessageW,
    RegisterWindowMessageW, SWP_ASYNCWINDOWPOS, SWP_NOACTIVATE, SWP_NOMOVE, SWP_NOOWNERZORDER, SWP_NOSIZE,
    SWP_NOZORDER, SWP_SHOWWINDOW, SetWindowLongPtrW, SetWindowPos, WINDOWPOS, WM_DESTROY, WM_ERASEBKGND,
    WM_SETTINGCHANGE, WM_SYSCOLORCHANGE, WM_THEMECHANGED, WM_WINDOWPOSCHANGED, WM_WINDOWPOSCHANGING,
    WS_EX_NOREDIRECTIONBITMAP, WS_EX_TRANSPARENT,
};
use windows::core::{Result, w};

/// Between the lyrics and the card, in points: room for both soft edges and
/// for the twig to show.
const GAP: f32 = 84.0;

struct Shared {
    look: Option<Look>,
    /// Every window that stands on a mist.
    standing: Vec<isize>,
    /// The lyrics on the screen, their controls with them.
    lyrics: Option<RECT>,
    /// The card by the lyrics.
    card: Option<(isize, Option<RECT>)>,
}

static SHARED: Mutex<Shared> = Mutex::new(Shared { look: None, standing: Vec::new(), lyrics: None, card: None });

fn shared<T>(act: impl FnOnce(&mut Shared) -> T) -> T {
    act(&mut SHARED.lock().unwrap_or_else(|e| e.into_inner()))
}

struct Ground {
    mist: Mist,
    system: System,
    size: (i32, i32),
    by_lyrics: bool,
    /// It was given its place by the lyrics.
    placed: bool,
}

thread_local! {
    static GROUNDS: RefCell<HashMap<isize, Ground>> = RefCell::new(HashMap::new());
}

fn on_ground<T>(hwnd: HWND, act: impl FnOnce(&mut Ground) -> T) -> Option<T> {
    GROUNDS.with(|grounds| Some(act(grounds.try_borrow_mut().ok()?.get_mut(&(hwnd.0 as isize))?)))
}

/// Tells a window on a mist that the mist looks different.
fn look_message() -> u32 {
    static MESSAGE: OnceLock<u32> = OnceLock::new();
    // SAFETY: only names a message.
    *MESSAGE.get_or_init(|| unsafe { RegisterWindowMessageW(w!("OkoFloatLook")) })
}

/// What the mists below the app's windows look like from now on.
pub fn dress(look: &Look) {
    let told = shared(|shared| {
        if shared.look.as_ref() == Some(look) {
            return Vec::new();
        }
        shared.look = Some(look.clone());
        shared.standing.clone()
    });
    for hwnd in told {
        // SAFETY: only posts.
        let _ = unsafe { PostMessageW(Some(HWND(hwnd as *mut _)), look_message(), WPARAM(0), LPARAM(0)) };
    }
}

/// The lyrics are at `rect` now, or gone.
pub fn lyrics_at(rect: Option<RECT>) {
    shared(|shared| shared.lyrics = rect);
}

/// The card by the lyrics is there, though it may not show yet.
pub fn carded() -> bool {
    shared(|shared| shared.card.is_some())
}

/// Where the card by the lyrics is, once it shows.
pub fn card() -> Option<RECT> {
    shared(|shared| shared.card.and_then(|(_, rect)| rect))
}

/// Move the card along with the lyrics, or to a new place by them when it
/// would leave its screen or lie over them.
pub fn nudge(x: i32, y: i32, settle: bool) {
    let Some((hwnd, Some(rect), lyrics)) = shared(|s| s.card.map(|(hwnd, rect)| (hwnd, rect, s.lyrics))) else {
        return;
    };
    let mut to = RECT { left: rect.left + x, top: rect.top + y, right: rect.right + x, bottom: rect.bottom + y };
    if settle && let Some(lyrics) = lyrics {
        let work = work_of(&lyrics);
        let out = to.left < work.left || to.top < work.top || to.right > work.right || to.bottom > work.bottom;
        if out || meet(&to, &lyrics) {
            let (w, h) = (rect.right - rect.left, rect.bottom - rect.top);
            let at = beside(&lyrics, (w, h), &work, gap_of(HWND(hwnd as *mut _)));
            (to.left, to.top) = (at.x, at.y);
        }
    }
    if (to.left, to.top) != (rect.left, rect.top) {
        let flags = SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_NOACTIVATE | SWP_ASYNCWINDOWPOS;
        // SAFETY: another thread's window, asked and not waited for.
        let _ = unsafe { SetWindowPos(HWND(hwnd as *mut _), None, to.left, to.top, 0, 0, flags) };
    }
}

fn meet(a: &RECT, b: &RECT) -> bool {
    a.left < b.right && b.left < a.right && a.top < b.bottom && b.top < a.bottom
}

fn work_of(rect: &RECT) -> RECT {
    let mut info = MONITORINFO { cbSize: size_of::<MONITORINFO>() as u32, ..Default::default() };
    // SAFETY: fills the local.
    let _ = unsafe { GetMonitorInfoW(MonitorFromRect(rect, MONITOR_DEFAULTTONEAREST), &mut info) };
    info.rcWork
}

fn scale_of(hwnd: HWND) -> f32 {
    // SAFETY: only reads.
    unsafe { GetDpiForWindow(hwnd) }.max(96) as f32 / 96.0
}

fn gap_of(hwnd: HWND) -> i32 {
    (GAP * scale_of(hwnd)).round() as i32
}

/// Where a card of `size` stands by the lyrics: over them, under them or at a
/// side, wherever it is whole on the screen first.
fn beside(lyrics: &RECT, (w, h): (i32, i32), work: &RECT, gap: i32) -> POINT {
    let across = |x: i32| x.min(work.right - w).max(work.left);
    let down = |y: i32| y.min(work.bottom - h).max(work.top);
    let middle = across((lyrics.left + lyrics.right - w) / 2);
    let level = down((lyrics.top + lyrics.bottom - h) / 2);
    let (over, under) = (lyrics.top - gap - h, lyrics.bottom + gap);
    let (left, right) = (lyrics.left - gap - w, lyrics.right + gap);
    if over >= work.top {
        POINT { x: middle, y: over }
    } else if under + h <= work.bottom {
        POINT { x: middle, y: under }
    } else if right + w <= work.right {
        POINT { x: right, y: level }
    } else if left >= work.left {
        POINT { x: left, y: level }
    } else {
        POINT { x: middle, y: down(over) }
    }
}

/// Let the ground of `hwnd` be clear: no frame, no corners, nothing below
/// what the window draws itself.
fn clear(hwnd: HWND) -> Result<()> {
    let (corner, border) = (DWMWCP_DONOTROUND, DWMWA_COLOR_NONE);
    // SAFETY: a window of this thread, and locals that outlive the calls.
    unsafe {
        // Windows 10 knows neither of the two.
        let _ = DwmSetWindowAttribute(hwnd, DWMWA_WINDOW_CORNER_PREFERENCE, (&raw const corner).cast(), 4);
        let _ = DwmSetWindowAttribute(hwnd, DWMWA_BORDER_COLOR, (&raw const border).cast(), 4);
        DwmExtendFrameIntoClientArea(hwnd, &MARGINS::default())?;
        let nowhere = CreateRectRgn(-2, -2, -1, -1);
        let blur = DWM_BLURBEHIND {
            dwFlags: DWM_BB_ENABLE | DWM_BB_BLURREGION,
            fEnable: true.into(),
            hRgnBlur: nowhere,
            ..Default::default()
        };
        let done = DwmEnableBlurBehindWindow(hwnd, &blur);
        let _ = DeleteObject(nowhere.into());
        done
    }
}

impl Ground {
    fn dress(&mut self, scale: f32) -> Result<()> {
        let look = shared(|shared| shared.look.clone()).unwrap_or_default();
        let palette = self.system.palette(look.theme);
        let opaque = self.system.opaque || palette.contrast || look.low_power;
        let glow = if look.theme == Theme::Oko { look.glow.as_slice() } else { &[] };
        // Controls are read on it: never thinner than designed.
        self.mist.make_of(Matter::new(&palette, look.density.max(DENSITY), opaque, glow, scale))?;
        self.size = (0, 0);
        Ok(())
    }

    /// Bring the mist to where its window is.
    fn follow(&mut self, hwnd: HWND) {
        let mut rect = RECT::default();
        // SAFETY: a window of this thread.
        let shown = unsafe { GetWindowRect(hwnd, &mut rect).is_ok() && IsWindowVisible(hwnd).as_bool() };
        let edge = (EDGE * scale_of(hwnd)).round() as i32;
        let around = RECT {
            left: rect.left - edge,
            top: rect.top - edge,
            right: rect.right + edge,
            bottom: rect.bottom + edge,
        };
        self.mist.place(around);
        let size = (around.right - around.left, around.bottom - around.top);
        if size != self.size {
            self.size = size;
            if let Err(error) = self.mist.lay(0.0, 0.0, size.0 as f32, size.1 as f32, 1.0) {
                bern::logs::warn!("the lyrics float: laying a mist failed: {error}");
            }
        }
        self.mist.show(shown);
        if self.by_lyrics {
            shared(|shared| shared.card = Some((hwnd.0 as isize, shown.then_some(rect))));
            post(WM_CARD);
        }
    }

    fn dress_again(&mut self, hwnd: HWND) {
        if let Err(error) = self.dress(scale_of(hwnd)) {
            bern::logs::warn!("the lyrics float: no mist: {error}");
        }
        self.follow(hwnd);
    }
}

/// Put a mist below `hwnd`, a window of this thread; `by_lyrics` puts the
/// window itself by the lyrics. Nothing changes when this fails.
fn stand(hwnd: HWND, by_lyrics: bool) -> Result<()> {
    if on_ground(hwnd, |_| ()).is_some() {
        return Ok(());
    }
    let below = window(w!("OkoMist"), mist_proc, WS_EX_TRANSPARENT | WS_EX_NOREDIRECTIONBITMAP, None)?;
    let made = Mist::new(below).and_then(|mist| {
        let mut ground = Ground { mist, system: System::now(), size: (0, 0), by_lyrics, placed: false };
        ground.dress(scale_of(hwnd))?;
        clear(hwnd)?;
        // SAFETY: windows of this thread.
        unsafe {
            SetWindowSubclass(hwnd, Some(ground_proc), 1, 0).ok()?;
            SetWindowLongPtrW(hwnd, GWLP_HWNDPARENT, below.0 as isize);
        }
        Ok(ground)
    });
    let ground = made.inspect_err(|_| {
        // SAFETY: made above, and nothing holds it.
        let _ = unsafe { DestroyWindow(below) };
    })?;
    let key = hwnd.0 as isize;
    GROUNDS.with(|grounds| grounds.borrow_mut().insert(key, ground));
    shared(|shared| {
        shared.standing.push(key);
        if by_lyrics {
            shared.card = Some((key, None));
        }
    });
    on_ground(hwnd, |ground| ground.follow(hwnd));
    Ok(())
}

fn leave(hwnd: HWND) {
    let key = hwnd.0 as isize;
    let Some(ground) = GROUNDS.with(|grounds| grounds.borrow_mut().remove(&key)) else { return };
    let below = ground.mist.hwnd;
    shared(|shared| {
        shared.standing.retain(|one| *one != key);
        if ground.by_lyrics {
            shared.card = None;
        }
    });
    if ground.by_lyrics {
        post(WM_CARD);
    }
    drop(ground);
    // SAFETY: windows of this thread. The mist owns the window, which would
    // go with it a second time.
    unsafe {
        let _ = RemoveWindowSubclass(hwnd, Some(ground_proc), 1);
        SetWindowLongPtrW(hwnd, GWLP_HWNDPARENT, 0);
        let _ = DestroyWindow(below);
    }
}

/// Give the card its place by the lyrics, the moment it is to show.
fn place(ground: &mut Ground, hwnd: HWND, position: &mut WINDOWPOS) {
    if !ground.by_lyrics || ground.placed || !position.flags.contains(SWP_SHOWWINDOW) {
        return;
    }
    let Some(lyrics) = shared(|shared| shared.lyrics) else { return };
    let mut size = (position.cx, position.cy);
    if position.flags.contains(SWP_NOSIZE) {
        let mut rect = RECT::default();
        // SAFETY: a window of this thread.
        if unsafe { GetWindowRect(hwnd, &mut rect) }.is_err() {
            return;
        }
        size = (rect.right - rect.left, rect.bottom - rect.top);
    }
    let at = beside(&lyrics, size, &work_of(&lyrics), gap_of(hwnd));
    (position.x, position.y) = (at.x, at.y);
    position.flags &= !SWP_NOMOVE;
    ground.placed = true;
}

extern "system" fn ground_proc(
    hwnd: HWND,
    message: u32,
    wparam: WPARAM,
    lparam: LPARAM,
    _: usize,
    _: usize,
) -> LRESULT {
    match message {
        WM_ERASEBKGND => {
            let mut rect = RECT::default();
            // Black without alpha: clear, to the compositor.
            // SAFETY: paints a window of this thread with a stock brush.
            unsafe {
                let _ = GetClientRect(hwnd, &mut rect);
                FillRect(HDC(wparam.0 as *mut _), &rect, HBRUSH(GetStockObject(BLACK_BRUSH).0));
            }
            return LRESULT(1);
        }
        WM_WINDOWPOSCHANGING => {
            // SAFETY: the message carries this struct, to be changed.
            let position = unsafe { &mut *(lparam.0 as *mut WINDOWPOS) };
            on_ground(hwnd, |ground| place(ground, hwnd, position));
        }
        WM_DESTROY => {
            // SAFETY: the rest of the chain, before this link goes.
            let answer = unsafe { DefSubclassProc(hwnd, message, wparam, lparam) };
            leave(hwnd);
            return answer;
        }
        _ => {}
    }
    // SAFETY: the rest of the chain.
    let answer = unsafe { DefSubclassProc(hwnd, message, wparam, lparam) };
    match message {
        WM_WINDOWPOSCHANGED => drop(on_ground(hwnd, |ground| ground.follow(hwnd))),
        WM_SETTINGCHANGE | WM_SYSCOLORCHANGE | WM_THEMECHANGED => {
            on_ground(hwnd, |ground| {
                ground.system = System::now();
                ground.dress_again(hwnd);
            });
        }
        _ if message == look_message() => drop(on_ground(hwnd, |ground| ground.dress_again(hwnd))),
        _ => {}
    }
    answer
}

/// Put a mist below the window `hwnd`, a window of the calling thread, by the
/// lyrics when `by_lyrics` is not zero. Zero when there is no mist to be had:
/// the window then needs a ground of its own.
#[unsafe(no_mangle)]
pub extern "C" fn oko_float_stand(hwnd: isize, by_lyrics: u8) -> u8 {
    match stand(HWND(hwnd as *mut _), by_lyrics != 0) {
        Ok(()) => 1,
        Err(error) => {
            bern::logs::warn!("the lyrics float: no mist below a window: {error}");
            0
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const WORK: RECT = RECT { left: 0, top: 0, right: 1920, bottom: 1032 };

    fn at(left: i32, top: i32) -> RECT {
        RECT { left, top, right: left + 600, bottom: top + 120 }
    }

    #[test]
    fn a_card_stands_over_the_lyrics_or_where_there_is_room() {
        let size = (288, 330);
        let place = |lyrics: RECT, work: &RECT| {
            let POINT { x, y } = beside(&lyrics, size, work, 84);
            let card = RECT { left: x, top: y, right: x + size.0, bottom: y + size.1 };
            assert!(card.left >= work.left && card.right <= work.right, "{card:?}");
            assert!(card.top >= work.top && card.bottom <= work.bottom, "{card:?}");
            (x, y, meet(&card, &lyrics))
        };
        assert_eq!(place(at(660, 850), &WORK), (816, 436, false));
        assert_eq!(place(at(660, 20), &WORK), (816, 224, false));
        // Near a side it stays whole.
        assert_eq!(place(at(-250, 850), &WORK).0, 0);
        // A low screen leaves only the sides.
        let low = RECT { bottom: 500, ..WORK };
        assert_eq!(place(at(300, 200), &low), (984, 95, false));
        assert_eq!(place(at(1200, 200), &low), (828, 95, false));
    }
}
