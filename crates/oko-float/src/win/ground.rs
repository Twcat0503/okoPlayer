//! A mist below one of the app's own windows, whose controls are the
//! system's and which is see-through where it has none. The window's thread
//! makes the mist; Windows keeps it right below, since it owns the window.
//!
//! The card with the lyrics' style also stands by the lyrics, and the queue
//! by the mini window: each pair knows where the other one is.

use super::mist::{EDGE, Matter, Mist};
use super::paint::{Painter, System};
use super::twig::TwigWindow;
use super::{WM_CARD, mini, mist_proc, post, window};
use crate::{DENSITY, Look, MiniSize, Theme};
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
    RegisterWindowMessageW, SendMessageW, SWP_ASYNCWINDOWPOS, SWP_NOACTIVATE, SWP_NOMOVE, SWP_NOOWNERZORDER, SWP_NOSIZE,
    SWP_NOZORDER, SWP_SHOWWINDOW, SetWindowLongPtrW, SetWindowPos, WINDOWPOS, WM_DESTROY, WM_ERASEBKGND, WM_EXITSIZEMOVE,
    WM_SETTINGCHANGE, WM_SYSCOLORCHANGE, WM_THEMECHANGED, WM_WINDOWPOSCHANGED, WM_WINDOWPOSCHANGING,
    WS_EX_NOREDIRECTIONBITMAP, WS_EX_TRANSPARENT,
};
use windows::core::{Result, w};

/// Between a card and what it stands by, in points: room for both soft edges and
/// for the twig to show.
const GAP: f32 = 84.0;

/// What a window on a mist is to the others.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Part {
    Alone,
    /// The card with the lyrics' style.
    ByLyrics,
    Mini,
    /// The queue.
    ByMini,
}

impl Part {
    /// The shell names its windows.
    fn of(id: &[u8]) -> Self {
        match id {
            b"lyrics_style" => Self::ByLyrics,
            b"mini_card" => Self::Mini,
            b"mini_queue" => Self::ByMini,
            _ => Self::Alone,
        }
    }
}

/// A window, and where it is while it shows.
type Placed = Option<(isize, Option<RECT>)>;

struct Shared {
    look: Option<Look>,
    /// Every window that stands on a mist.
    standing: Vec<isize>,
    /// The lyrics on the screen, their controls with them.
    lyrics: Option<RECT>,
    /// The card by the lyrics.
    card: Placed,
    mini: Placed,
    size: MiniSize,
    queue: Placed,
}

impl Shared {
    fn slot(&mut self, part: Part) -> Option<&mut Placed> {
        match part {
            Part::Alone => None,
            Part::ByLyrics => Some(&mut self.card),
            Part::Mini => Some(&mut self.mini),
            Part::ByMini => Some(&mut self.queue),
        }
    }

    /// The card that stands by something, and what it stands by.
    fn pair(&self, part: Part) -> Option<(HWND, RECT, Option<RECT>)> {
        let (card, by) = match part {
            Part::ByLyrics => (self.card, self.lyrics),
            Part::ByMini => (self.queue, self.mini.and_then(|(_, rect)| rect)),
            Part::Alone | Part::Mini => return None,
        };
        let (hwnd, rect) = card?;
        Some((HWND(hwnd as *mut _), rect?, by))
    }
}

static SHARED: Mutex<Shared> = Mutex::new(Shared {
    look: None,
    standing: Vec::new(),
    lyrics: None,
    card: None,
    mini: None,
    size: MiniSize::Medium,
    queue: None,
});

type Hear = Box<dyn Fn(MiniSize) + Send + Sync>;

/// Who hears of the size the mini window was dragged to.
static HEAR: OnceLock<Hear> = OnceLock::new();

fn shared<T>(act: impl FnOnce(&mut Shared) -> T) -> T {
    act(&mut SHARED.lock().unwrap_or_else(|e| e.into_inner()))
}

struct Ground {
    mist: Mist,
    system: System,
    size: (i32, i32),
    part: Part,
    /// It was given its place by what it stands by.
    placed: bool,
}

thread_local! {
    static GROUNDS: RefCell<HashMap<isize, Ground>> = RefCell::new(HashMap::new());
    /// From the mini window to the queue.
    static TWIG: RefCell<Option<(TwigWindow, Painter)>> = const { RefCell::new(None) };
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

/// Tells the mini window that it has another size.
fn size_message() -> u32 {
    static MESSAGE: OnceLock<u32> = OnceLock::new();
    // SAFETY: only names a message.
    *MESSAGE.get_or_init(|| unsafe { RegisterWindowMessageW(w!("OkoFloatSize")) })
}

fn tell(hwnd: isize, message: u32) {
    // SAFETY: only posts.
    let _ = unsafe { PostMessageW(Some(HWND(hwnd as *mut _)), message, WPARAM(0), LPARAM(0)) };
}

/// What the mists below the app's windows look like from now on.
pub fn dress(look: &Look) {
    let of_mist = |look: &Look| (look.theme, look.density, look.glow.clone(), look.low_power);
    let told = shared(|shared| {
        if shared.look.as_ref().map(of_mist) == Some(of_mist(look)) {
            return Vec::new();
        }
        shared.look = Some(look.clone());
        shared.standing.clone()
    });
    for hwnd in told {
        tell(hwnd, look_message());
    }
}

pub fn size_mini(size: MiniSize) {
    let told = shared(|shared| {
        let was = std::mem::replace(&mut shared.size, size);
        shared.mini.filter(|_| was != size)
    });
    if let Some((hwnd, _)) = told {
        tell(hwnd, size_message());
    }
}

pub fn on_mini_sized(hear: Hear) {
    let _ = HEAR.set(hear);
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
    nudge_part(Part::ByLyrics, x, y, settle);
}

fn nudge_part(part: Part, x: i32, y: i32, settle: bool) {
    let Some((hwnd, rect, by)) = shared(|shared| shared.pair(part)) else { return };
    let to = RECT { left: rect.left + x, top: rect.top + y, right: rect.right + x, bottom: rect.bottom + y };
    if settle && let Some(by) = by {
        let work = work_of(&by);
        let out = to.left < work.left || to.top < work.top || to.right > work.right || to.bottom > work.bottom;
        if out || meet(&to, &by) {
            return settle_part(part);
        }
    }
    move_to(hwnd, &rect, POINT { x: to.left, y: to.top });
}

/// Give a card on the screen a new place by what it stands by.
fn settle_part(part: Part) {
    if let Some((hwnd, rect, Some(by))) = shared(|shared| shared.pair(part)) {
        let size = (rect.right - rect.left, rect.bottom - rect.top);
        move_to(hwnd, &rect, beside(&by, size, &work_of(&by), gap_of(hwnd), part == Part::ByMini));
    }
}

fn move_to(hwnd: HWND, rect: &RECT, to: POINT) {
    if (to.x, to.y) != (rect.left, rect.top) {
        let flags = SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_NOACTIVATE | SWP_ASYNCWINDOWPOS;
        // SAFETY: at most another thread's window, asked and not waited for.
        let _ = unsafe { SetWindowPos(hwnd, None, to.x, to.y, 0, 0, flags) };
    }
}

/// Lay the twig between the mini window and the queue.
fn grow() {
    let (mini, queue) = shared(|shared| (shared.mini, shared.queue));
    let ends = mini.and_then(|(hwnd, rect)| Some((HWND(hwnd as *mut _), rect?))).zip(queue.and_then(|(_, rect)| rect));
    TWIG.with(|twig| {
        let Ok(mut twig) = twig.try_borrow_mut() else { return };
        if twig.is_none() && ends.is_some() {
            let made = Painter::new().and_then(|painter| Ok((TwigWindow::new(None)?, painter)));
            *twig = made.inspect_err(|error| bern::logs::warn!("floating: no twig: {error}")).ok();
        }
        let Some((window, painter)) = twig.as_mut() else { return };
        let theme = shared(|shared| shared.look.as_ref().map(|look| look.theme)).unwrap_or_default();
        let scale = ends.map_or(1.0, |((hwnd, _), _)| scale_of(hwnd));
        window.grow(painter, ends.map(|((_, from), to)| (from, to, System::now().palette(theme))), scale);
    });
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

/// Where a card of `size` stands by something: over it, under it or at a
/// side, wherever it is whole on the screen first; `below` looks under it
/// before over it.
fn beside(by: &RECT, (w, h): (i32, i32), work: &RECT, gap: i32, below: bool) -> POINT {
    let across = |x: i32| x.min(work.right - w).max(work.left);
    let down = |y: i32| y.min(work.bottom - h).max(work.top);
    let middle = across((by.left + by.right - w) / 2);
    let level = down((by.top + by.bottom - h) / 2);
    let (over, under) = (by.top - gap - h, by.bottom + gap);
    let (left, right) = (by.left - gap - w, by.right + gap);
    let (fits_over, fits_under) = (over >= work.top, under + h <= work.bottom);
    if fits_over && !(below && fits_under) {
        POINT { x: middle, y: over }
    } else if fits_under {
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
                bern::logs::warn!("floating: laying a mist failed: {error}");
            }
        }
        self.mist.show(shown);
        self.placed &= shown;
        shared(|shared| {
            if let Some(slot) = shared.slot(self.part) {
                *slot = Some((hwnd.0 as isize, shown.then_some(rect)));
            }
        });
        if self.part == Part::ByLyrics {
            post(WM_CARD);
        }
    }

    fn dress_again(&mut self, hwnd: HWND) {
        if let Err(error) = self.dress(scale_of(hwnd)) {
            bern::logs::warn!("floating: no mist: {error}");
        }
        self.follow(hwnd);
    }
}

/// Bring the mist to its window, and what stands by the window along. No
/// ground may be in use: moving a window of this thread comes back here.
fn follow(hwnd: HWND) {
    let was = shared(|shared| shared.mini.and_then(|(_, rect)| rect));
    let Some(part) = on_ground(hwnd, |ground| {
        ground.follow(hwnd);
        ground.part
    }) else {
        return;
    };
    if part == Part::Mini
        && let Some((was, is)) = was.zip(shared(|shared| shared.mini.and_then(|(_, rect)| rect)))
        && was != is
    {
        if (is.right - is.left, is.bottom - is.top) == (was.right - was.left, was.bottom - was.top) {
            nudge_part(Part::ByMini, is.left - was.left, is.top - was.top, true);
        } else {
            settle_part(Part::ByMini);
        }
    }
    if matches!(part, Part::Mini | Part::ByMini) {
        grow();
    }
}

/// Give the mini window at `rect` its size, unless it has it.
fn lay_mini(hwnd: HWND, rect: &RECT) {
    let flags = SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_NOACTIVATE;
    let (w, h) = (rect.right - rect.left, rect.bottom - rect.top);
    // SAFETY: a window of this thread. Bern keeps the place a window is left
    // at when it hears that moving it ended.
    unsafe {
        let _ = SetWindowPos(hwnd, None, rect.left, rect.top, w, h, flags);
        SendMessageW(hwnd, WM_EXITSIZEMOVE, None, None);
    }
}

/// The mini window was told to have another size, or came.
fn fit(hwnd: HWND) {
    let mut rect = RECT::default();
    // SAFETY: a window of this thread.
    if unsafe { GetWindowRect(hwnd, &mut rect) }.is_err() {
        return;
    }
    let size = mini::pixels(shared(|shared| shared.size), scale_of(hwnd));
    if size != (rect.right - rect.left, rect.bottom - rect.top) {
        lay_mini(hwnd, &mini::resized(&rect, size, &work_of(&rect)));
    }
}

/// Put a mist below `hwnd`, a window of this thread. Nothing changes when
/// this fails.
fn stand(hwnd: HWND, part: Part) -> Result<()> {
    if on_ground(hwnd, |_| ()).is_some() {
        return Ok(());
    }
    let below = window(w!("OkoMist"), mist_proc, WS_EX_TRANSPARENT | WS_EX_NOREDIRECTIONBITMAP, None)?;
    let made = Mist::new(below).and_then(|mist| {
        let mut ground = Ground { mist, system: System::now(), size: (0, 0), part, placed: false };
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
        if let Some(slot) = shared.slot(part) {
            *slot = Some((key, None));
        }
    });
    if part == Part::Mini {
        fit(hwnd);
    }
    follow(hwnd);
    Ok(())
}

fn leave(hwnd: HWND) {
    let key = hwnd.0 as isize;
    let Some(ground) = GROUNDS.with(|grounds| grounds.borrow_mut().remove(&key)) else { return };
    let below = ground.mist.hwnd;
    shared(|shared| {
        shared.standing.retain(|one| *one != key);
        if let Some(slot) = shared.slot(ground.part) {
            *slot = None;
        }
    });
    match ground.part {
        Part::ByLyrics => post(WM_CARD),
        Part::Mini | Part::ByMini => grow(),
        Part::Alone => {}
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

/// Give a card its place by what it stands by, the moment it is to show, and
/// the mini window no size but its own.
fn place(ground: &mut Ground, hwnd: HWND, position: &mut WINDOWPOS) {
    if ground.part == Part::Mini && !position.flags.contains(SWP_NOSIZE) {
        (position.cx, position.cy) = mini::pixels(shared(|shared| shared.size), scale_of(hwnd));
        return;
    }
    let by = shared(|shared| match ground.part {
        Part::ByLyrics => shared.lyrics,
        Part::ByMini => shared.mini.and_then(|(_, rect)| rect),
        Part::Alone | Part::Mini => None,
    });
    let Some(by) = by.filter(|_| !ground.placed && position.flags.contains(SWP_SHOWWINDOW)) else { return };
    let mut size = (position.cx, position.cy);
    if position.flags.contains(SWP_NOSIZE) {
        let mut rect = RECT::default();
        // SAFETY: a window of this thread.
        if unsafe { GetWindowRect(hwnd, &mut rect) }.is_err() {
            return;
        }
        size = (rect.right - rect.left, rect.bottom - rect.top);
    }
    let at = beside(&by, size, &work_of(&by), gap_of(hwnd), ground.part == Part::ByMini);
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
        WM_WINDOWPOSCHANGED => follow(hwnd),
        WM_SETTINGCHANGE | WM_SYSCOLORCHANGE | WM_THEMECHANGED => {
            on_ground(hwnd, |ground| {
                ground.system = System::now();
                ground.dress_again(hwnd);
            });
        }
        _ if message == look_message() => {
            on_ground(hwnd, |ground| ground.dress_again(hwnd));
            grow();
        }
        _ if message == size_message() => fit(hwnd),
        _ => {}
    }
    answer
}

/// Put a mist below the window `hwnd`, a window of the calling thread which
/// the shell calls `id`. Zero when there is no mist to be had: the window then
/// needs a ground of its own.
///
/// # Safety
///
/// `id` points to `len` bytes.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn oko_float_stand(hwnd: isize, id: *const u8, len: usize) -> u8 {
    // SAFETY: as the caller promises.
    let id = if len == 0 { &[] } else { unsafe { std::slice::from_raw_parts(id, len) } };
    match stand(HWND(hwnd as *mut _), Part::of(id)) {
        Ok(()) => 1,
        Err(error) => {
            bern::logs::warn!("floating: no mist below a window: {error}");
            0
        }
    }
}

/// An edge of the window `hwnd` was dragged by `x` and `y` pixels since it was
/// at `start`. Zero when the window may have any size.
///
/// # Safety
///
/// `start` points to a rectangle.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn oko_float_resize(hwnd: isize, edge: i32, start: *const RECT, x: i32, y: i32) -> u8 {
    let hwnd = HWND(hwnd as *mut _);
    if on_ground(hwnd, |ground| ground.part) != Some(Part::Mini) {
        return 0;
    }
    // SAFETY: as the caller promises.
    let (size, rect) = mini::dragged(unsafe { &*start }, edge as u32, (x, y), scale_of(hwnd));
    if shared(|shared| std::mem::replace(&mut shared.size, size)) != size {
        lay_mini(hwnd, &mini::whole(&rect, &work_of(&rect)));
        if let Some(hear) = HEAR.get() {
            hear(size);
        }
    }
    1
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
            let POINT { x, y } = beside(&lyrics, size, work, 84, false);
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

    #[test]
    fn the_queue_stands_under_the_mini_window_first() {
        let place = |by: RECT| beside(&by, (288, 320), &WORK, 84, true);
        assert_eq!(place(at(660, 100)), POINT { x: 816, y: 304 });
        assert_eq!(place(at(660, 850)), POINT { x: 816, y: 446 });
    }
}
