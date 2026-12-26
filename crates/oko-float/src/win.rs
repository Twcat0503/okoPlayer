//! Three windows on a thread of their own, each above the one before: the
//! mist, which takes no clicks, the lines on it, and the controls, which show
//! while the pointer is there.

mod access;
mod ground;
mod mist;
mod paint;

use crate::{Ease, ID, LINGER, Line, Lyrics};
use mist::{EDGE, Matter, Mist};
use paint::{Key, MARGIN_Y, Painter, Palette, Picture, Sheet, System};
use std::cell::RefCell;
use std::sync::{Mutex, mpsc};
use std::time::{Duration, Instant};
use windows::Win32::Foundation::{COLORREF, HINSTANCE, HWND, LPARAM, LRESULT, POINT, RECT, SIZE, WPARAM};
use windows::Win32::Graphics::Gdi::{
    AC_SRC_ALPHA, AC_SRC_OVER, BLENDFUNCTION, GetMonitorInfoW, HMONITOR, MONITOR_DEFAULTTONEAREST,
    MONITOR_DEFAULTTOPRIMARY, MONITORINFO, MonitorFromPoint,
};
use windows::Win32::System::Com::{COINIT_APARTMENTTHREADED, CoInitializeEx};
use windows::Win32::System::LibraryLoader::GetModuleHandleW;
use windows::Win32::System::RemoteDesktop::{NOTIFY_FOR_THIS_SESSION, WTSRegisterSessionNotification};
use windows::Win32::UI::Controls::{
    ICC_BAR_CLASSES, INITCOMMONCONTROLSEX, InitCommonControlsEx, SetWindowTheme, TOOLTIPS_CLASSW, TTF_SUBCLASS,
    TTM_ADDTOOLW, TTM_DELTOOLW, TTM_POP, TTS_ALWAYSTIP, TTS_NOPREFIX, TTTOOLINFOW,
};
use windows::Win32::UI::HiDpi::{
    DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2, GetDpiForMonitor, MDT_EFFECTIVE_DPI, SetThreadDpiAwarenessContext,
};
use windows::Win32::UI::Input::KeyboardAndMouse::{ReleaseCapture, SetCapture};
use windows::Win32::UI::WindowsAndMessaging::{
    CreateWindowExW, DefWindowProcW, DispatchMessageW, GWL_EXSTYLE, GetCursorPos, GetMessageW, GetWindowLongPtrW,
    GetWindowRect, HTCAPTION, HTCLIENT, HWND_TOPMOST, IDC_ARROW, KillTimer, LoadCursorW, MA_NOACTIVATE, MSG,
    PostMessageW, RegisterClassExW, SW_HIDE, SW_SHOWNOACTIVATE, SWP_NOACTIVATE, SWP_NOMOVE, SWP_NOOWNERZORDER,
    SWP_NOSIZE, SWP_NOZORDER, SendMessageW, SetTimer, SetWindowLongPtrW, SetWindowPos, ShowWindow, TranslateMessage,
    ULW_ALPHA, UPDATELAYEREDWINDOWINFO, UpdateLayeredWindow, UpdateLayeredWindowIndirect, WINDOW_EX_STYLE,
    WINDOW_STYLE, WM_APP, WM_DISPLAYCHANGE, WM_DPICHANGED, WM_ENTERSIZEMOVE, WM_EXITSIZEMOVE, WM_GETOBJECT,
    WM_LBUTTONDOWN, WM_LBUTTONUP, WM_MOUSEACTIVATE, WM_MOUSEMOVE, WM_MOVE, WM_NCHITTEST, WM_NCLBUTTONDOWN,
    WM_SETTINGCHANGE, WM_SYSCOLORCHANGE, WM_TIMER, WM_WTSSESSION_CHANGE, WNDCLASSEXW, WS_EX_LAYERED,
    WS_EX_NOACTIVATE, WS_EX_NOREDIRECTIONBITMAP, WS_EX_TOOLWINDOW, WS_EX_TOPMOST, WS_EX_TRANSPARENT, WS_POPUP,
    WTS_SESSION_LOCK, WTS_SESSION_UNLOCK,
};
use windows::core::{HSTRING, PCWSTR, PWSTR, Result, w};

pub enum Message {
    Show(Box<Lyrics>),
    Hide,
}

/// The system changed: its colours, its screens or its settings.
const WM_LOOK_AGAIN: u32 = WM_APP + 1;
/// The card by the lyrics came, moved or went.
const WM_CARD: u32 = WM_APP + 2;

/// Runs only while something comes, goes or grows.
const FRAME: usize = 1;
const FRAME_EVERY: u32 = 15;
/// Lights the words, about thirty times a second.
const LIGHT: usize = 2;
const LIGHT_EVERY: u32 = 30;
/// Looks where the pointer is: a window that lets clicks through is not told.
const LOOK: usize = 3;
const LOOK_EVERY: u32 = 100;
/// Goes off once, at the next second something changes by itself.
const TURN: usize = 4;

/// A control's side, the room between two and between two groups, and what
/// the mist grows by for them, in points.
const KEY: f32 = 32.0;
const KEY_GAP: f32 = 4.0;
const GROUP_GAP: f32 = 16.0;
const GROWTH: f32 = 44.0;
/// Over the card's edge, so that the pointer never leaves on its way.
const LAP: f32 = 4.0;
/// Room in the mist's window for the tallest lines.
const TALL: f32 = 400.0;

/// What is left of locked lyrics under the pointer.
const FAINT: f32 = 0.3;

const COME: f32 = 0.45;
const GO: f32 = 0.7;
const GROW: f32 = 0.2;

static CHANNEL: Mutex<Option<(mpsc::Sender<Message>, isize)>> = Mutex::new(None);

pub fn send(message: Message) {
    let mut channel = CHANNEL.lock().unwrap_or_else(|e| e.into_inner());
    if channel.is_none() {
        if matches!(message, Message::Hide) {
            return;
        }
        let (sender, messages) = mpsc::channel();
        let (ready, started) = mpsc::channel();
        let spawned = std::thread::Builder::new().name("oko-float".into()).spawn(move || run(messages, &ready));
        if spawned.is_err() {
            return;
        }
        let Ok(hwnd) = started.recv() else { return };
        *channel = Some((sender, hwnd));
    }
    if let Some((sender, hwnd)) = channel.as_ref()
        && sender.send(message).is_ok()
    {
        // SAFETY: only posts, to a window that lives as long as its thread.
        let _ = unsafe { PostMessageW(Some(HWND(*hwnd as *mut _)), WM_APP, WPARAM(0), LPARAM(0)) };
    }
}

/// Tell the lyrics' thread, if there is one.
fn post(message: u32) {
    let channel = CHANNEL.lock().unwrap_or_else(|e| e.into_inner());
    if let Some((_, hwnd)) = channel.as_ref() {
        // SAFETY: as in `send`.
        let _ = unsafe { PostMessageW(Some(HWND(*hwnd as *mut _)), message, WPARAM(0), LPARAM(0)) };
    }
}

/// A control of the row.
#[derive(Clone, Debug, PartialEq)]
struct Control {
    id: &'static str,
    glyph: u16,
    large: bool,
    /// Whether it is on, for one that stays on or off.
    on: Option<bool>,
    group: u8,
    name: String,
}

fn controls(lyrics: &Lyrics, carded: bool) -> Vec<Control> {
    let names = &lyrics.names;
    let one = |id, glyph, group, name: &String| Control { id, glyph, large: false, on: None, group, name: name.clone() };
    if lyrics.locked {
        return vec![one("lock", 0xe785, 0, &names.unlock)];
    }
    let (glyph, name) = if lyrics.playing { (0xf8ae, &names.pause) } else { (0xf5b0, &names.play) };
    vec![
        one("previous", 0xf8ac, 0, &names.previous),
        Control { large: true, ..one("toggle", glyph, 0, name) },
        one("next", 0xf8ad, 0, &names.next),
        Control { on: Some(lyrics.translated), ..one("translation", 0xe8c1, 1, &names.translation) },
        Control { on: Some(carded), ..one("style", 0xe9e9, 1, &names.style) },
        one("lock", 0xe72e, 2, &names.lock),
        one("close", 0xe711, 2, &names.close),
    ]
}

/// What the picture of the lines was drawn from.
#[derive(Clone, PartialEq)]
struct Drawn {
    lines: Vec<Line>,
    look: crate::Look,
    palette: Palette,
    scale: f32,
    /// How wide the lines may be, in points.
    limit: f32,
    /// On a plain ground, where there is no mist.
    plate: bool,
    /// Pixels take the pointer even where nothing is drawn.
    solid: bool,
}

impl Drawn {
    /// How much the lines and the controls must bring a ground of their own.
    fn bare(&self) -> f32 {
        if self.plate { 0.0 } else { self.look.bare() }
    }
}

struct Stage {
    text: HWND,
    bar: HWND,
    tip: HWND,
    twig: HWND,
    /// Which twig the window shows: from where to where, and in what.
    grown: Option<(RECT, RECT, Palette)>,
    mist: Option<Mist>,
    painter: Painter,
    system: System,
    lyrics: Option<Lyrics>,
    drawn: Option<Drawn>,
    picture: Option<Picture>,
    controls: Vec<Control>,
    /// Where each control is in the bar's window.
    rects: Vec<RECT>,
    sheet: Option<Sheet>,
    /// The middle of the card's bottom edge on the screen, once it was moved.
    anchor: Option<(f64, f64)>,
    /// The card on the screen: the lines and the room around them.
    card: RECT,
    /// There is no room below: the controls stand above.
    up: bool,
    scale: f32,
    over: bool,
    /// The card with the style is open; everything stays for it.
    carded: bool,
    /// How many looks in a row the pointer was there.
    stayed: u32,
    hot: Option<usize>,
    pressed: Option<usize>,
    presence: Ease,
    open: Ease,
    faint: Ease,
    breadth: Ease,
    height: Ease,
    linger: Option<Instant>,
    dragging: bool,
    /// The lines show, and were put over all others when they came.
    up_front: bool,
    /// The session is locked: nobody looks.
    asleep: bool,
    timers: [bool; 5],
    seen: access::Shared,
}

thread_local! {
    static STAGE: RefCell<Option<Stage>> = const { RefCell::new(None) };
    static INBOX: RefCell<Option<mpsc::Receiver<Message>>> = const { RefCell::new(None) };
}

/// Do `act` with the stage, unless it is busy further up this thread.
fn on_stage<T>(act: impl FnOnce(&mut Stage) -> T) -> Option<T> {
    STAGE.with(|stage| Some(act(stage.try_borrow_mut().ok()?.as_mut()?)))
}

fn blend(alpha: f32) -> BLENDFUNCTION {
    BLENDFUNCTION {
        BlendOp: AC_SRC_OVER as u8,
        BlendFlags: 0,
        SourceConstantAlpha: (alpha.clamp(0.0, 1.0) * 255.0).round() as u8,
        AlphaFormat: AC_SRC_ALPHA as u8,
    }
}

/// Show `sheet` as the window `hwnd`, at `at` of the screen.
fn put(hwnd: HWND, sheet: &Sheet, at: POINT, alpha: f32) {
    let size = SIZE { cx: sheet.width, cy: sheet.height };
    let from = POINT::default();
    // SAFETY: a window of this thread, and locals that outlive the call.
    let _ = unsafe {
        UpdateLayeredWindow(
            hwnd,
            None,
            Some(&at),
            Some(&size),
            Some(sheet.dc),
            Some(&from),
            COLORREF(0),
            Some(&blend(alpha)),
            ULW_ALPHA,
        )
    };
}

/// Change only how much of a window shows.
fn fade(hwnd: HWND, alpha: f32) {
    // SAFETY: as in `put`.
    let _ =
        unsafe { UpdateLayeredWindow(hwnd, None, None, None, None, None, COLORREF(0), Some(&blend(alpha)), ULW_ALPHA) };
}

fn inside(rect: &RECT, point: POINT) -> bool {
    point.x >= rect.left && point.x < rect.right && point.y >= rect.top && point.y < rect.bottom
}

/// The screen a point is on, or the nearest one.
fn screen_of(point: Option<(f64, f64)>) -> (RECT, RECT, f32) {
    // SAFETY: asks the system about its monitors.
    unsafe {
        let monitor: HMONITOR = match point {
            Some((x, y)) => MonitorFromPoint(POINT { x: x as i32, y: y as i32 - 1 }, MONITOR_DEFAULTTONEAREST),
            None => MonitorFromPoint(POINT::default(), MONITOR_DEFAULTTOPRIMARY),
        };
        let mut info = MONITORINFO { cbSize: size_of::<MONITORINFO>() as u32, ..Default::default() };
        let _ = GetMonitorInfoW(monitor, &mut info);
        let (mut x, mut y) = (96, 96);
        let _ = GetDpiForMonitor(monitor, MDT_EFFECTIVE_DPI, &mut x, &mut y);
        (info.rcMonitor, info.rcWork, x.max(96) as f32 / 96.0)
    }
}

/// Where the pointer is on the screen.
fn pointer() -> Option<POINT> {
    #[cfg(debug_assertions)]
    if let Some((x, y)) = *crate::POINTER.lock().unwrap_or_else(|e| e.into_inner()) {
        return Some(POINT { x, y });
    }
    let mut point = POINT::default();
    // SAFETY: fills the local.
    unsafe { GetCursorPos(&mut point) }.is_ok().then_some(point)
}

impl Stage {
    fn timer(&mut self, id: usize, every: Option<u32>) {
        let on = every.is_some();
        // A timer that runs is left alone, or it would never go off; the turn
        // is set anew each time.
        if on == self.timers[id] && (!on || id != TURN) {
            return;
        }
        self.timers[id] = on;
        // SAFETY: a window of this thread.
        unsafe {
            match every {
                Some(every) => {
                    SetTimer(Some(self.text), id, every, None);
                }
                None => {
                    let _ = KillTimer(Some(self.text), id);
                }
            }
        }
    }

    fn locked(&self) -> bool {
        self.lyrics.as_ref().is_some_and(|lyrics| lyrics.locked)
    }

    /// The controls show.
    fn row(&self) -> bool {
        self.over || (self.carded && !self.locked())
    }

    fn low_power(&self) -> bool {
        self.lyrics.as_ref().is_some_and(|lyrics| lyrics.look.low_power)
    }

    /// Nothing moves: the system or the person asks for that.
    fn still(&self) -> bool {
        self.system.still || self.low_power()
    }

    fn span(&self, span: f32) -> f32 {
        if self.still() { 0.0 } else { span }
    }

    fn take(&mut self, message: Message) {
        match message {
            Message::Show(lyrics) => {
                let anew = self.lyrics.as_ref().is_none_or(|was| was.song != lyrics.song);
                if anew {
                    self.linger = Some(Instant::now() + Duration::from_secs_f64(LINGER));
                }
                ground::dress(&lyrics.look);
                self.lyrics = Some(*lyrics);
                self.refresh();
            }
            Message::Hide => {
                self.lyrics = None;
                self.over = false;
                ground::lyrics_at(None);
                self.grow();
                let span = self.span(GROW);
                self.presence.go(0.0, span);
                self.timer(LIGHT, None);
                self.timer(LOOK, None);
                self.timer(TURN, None);
                self.timer(FRAME, Some(FRAME_EVERY));
                self.step();
            }
        }
    }

    /// Bring everything to what the lyrics say now.
    fn refresh(&mut self) {
        if self.asleep {
            return;
        }
        let Some(lyrics) = self.lyrics.clone() else { return };
        let second = lyrics.second();
        let mut lines = lyrics.lines_at(second).to_vec();
        if self.still() {
            for line in &mut lines {
                (line.route, line.lit) = (None, None);
            }
        }
        let now = Instant::now();
        self.linger = self.linger.filter(|until| *until > now);
        let held = self.linger.is_some() || self.dragging || self.carded || (self.over && !lyrics.locked);
        let gone = lyrics.gone_at(second) && !held;
        // What goes stays as it was; what comes is drawn first.
        if !gone {
            self.draw(&lyrics, &lines);
        }
        let shown = !gone && self.picture.is_some();
        let span = self.span(if shown { COME } else { GO });
        self.presence.go(if shown { 1.0 } else { 0.0 }, span);
        if !shown {
            self.over = false;
        }
        self.controls_of(&lyrics);
        let span = self.span(GROW);
        self.open.go(if self.row() { 1.0 } else { 0.0 }, span);
        self.faint.go(if self.over && lyrics.locked { 1.0 } else { 0.0 }, span);
        self.describe();

        let moving = shown
            && lines.iter().filter_map(|line| line.route.as_ref()).any(|route| {
                route.moving() && route.points.last().is_some_and(|(end, _)| second < *end + 0.1)
            });
        self.timer(LIGHT, moving.then_some(LIGHT_EVERY));
        self.timer(LOOK, shown.then_some(LOOK_EVERY));
        let turn = lyrics.turn_after(second).map(|at| at - second);
        let linger = self.linger.map(|until| until.saturating_duration_since(now).as_secs_f64());
        let next = turn.into_iter().chain(linger).min_by(f64::total_cmp);
        self.timer(TURN, next.map(|wait| ((wait * 1000.0).ceil() as u32 + 5).min(600_000)));
        self.step();
    }

    /// Draw the lines if they are not those drawn last.
    fn draw(&mut self, lyrics: &Lyrics, lines: &[Line]) {
        let (screen, _, scale) = screen_of(self.anchor);
        let palette = self.system.palette(lyrics.look.theme);
        let plate = self.mist.is_none() || palette.contrast;
        let still = |line: &Line| Line { route: None, lit: line.lights().then_some(0.0), ..line.clone() };
        let next = Drawn {
            lines: lines.iter().map(still).collect(),
            look: lyrics.look.clone(),
            limit: (screen.right - screen.left) as f32 / scale * 0.9,
            palette,
            scale,
            plate,
            solid: !lyrics.locked,
        };
        self.scale = scale;
        if self.drawn.as_ref() == Some(&next) {
            // The clock may have jumped.
            self.light(lines);
            return;
        }
        let drawn = self.painter.picture(lines, &next);
        let was = self.picture.is_some() && self.presence.value() > 0.0;
        self.picture = drawn.unwrap_or_else(|error| {
            bern::logs::warn!("the lyrics float: drawing the lyrics failed: {error}");
            None
        });
        if let Some(mist) = &mut self.mist {
            let opaque = self.system.opaque || lyrics.look.low_power;
            let glow = if lyrics.look.theme == crate::Theme::Oko { lyrics.look.glow.as_slice() } else { &[] };
            let matter = Matter::new(&next.palette, lyrics.look.density, opaque, glow, scale);
            if let Err(error) = mist.make_of(matter) {
                bern::logs::warn!("the lyrics float: no mist: {error}");
                mist.show(false);
                self.mist = None;
                self.drawn = None;
                return self.draw(lyrics, lines);
            }
        }
        let dark = next.palette.dark;
        self.drawn = Some(next);
        // SAFETY: a window of this thread.
        let _ = unsafe { SetWindowTheme(self.tip, if dark { w!("DarkMode_Explorer") } else { w!("Explorer") }, None) };
        let Some(picture) = &self.picture else { return };
        let (width, height) = (picture.sheet.width as f32, picture.sheet.height as f32);
        let span = if was { self.span(GROW) } else { 0.0 };
        self.breadth.go(width, span);
        self.height.go(height, span);
        self.sheet = None;
        self.place();
    }

    /// Put the card where it belongs, whole on its screen.
    fn place(&mut self) {
        let Some(picture) = &self.picture else { return };
        let (width, height) = (picture.sheet.width, picture.sheet.height);
        let (screen, work, scale) = screen_of(self.anchor);
        let (x, y) = self.anchor.unwrap_or_else(|| {
            let tenth = f64::from(work.bottom - work.top) * 0.1;
            (f64::from(work.left + work.right) / 2.0, f64::from(work.bottom) - tenth)
        });
        let left = (x as i32 - width / 2).min(screen.right - width).max(screen.left);
        let bottom = (y as i32).min(screen.bottom).max(screen.top + height);
        self.card = RECT { left, top: bottom - height, right: left + width, bottom };
        let growth = (GROWTH * scale) as i32;
        // The controls stay clear of the taskbar.
        self.up = bottom + growth > work.bottom && self.card.top - growth >= screen.top;
        self.around();
        let at = POINT { x: self.card.left, y: self.card.top };
        let alpha = self.presence.value() * self.left_of();
        if let Some(picture) = &self.picture {
            put(self.text, &picture.sheet, at, alpha);
        }
    }

    /// Put the mist and the controls around the lines.
    fn around(&mut self) {
        let RECT { left, right, bottom, .. } = self.card;
        let scale = self.scale;
        if let Some(mist) = &self.mist {
            let (screen, ..) = screen_of(self.anchor);
            let half = (screen.right - screen.left) / 2 + (EDGE * scale) as i32;
            let middle = (left + right) / 2;
            let below = bottom + ((EDGE + GROWTH) * scale) as i32;
            let tall = ((TALL + 2.0 * (EDGE + GROWTH)) * scale) as i32;
            mist.place(RECT { left: middle - half, top: below - tall, right: middle + half, bottom: below });
        }
        let at = self.bar_rect();
        let flags = SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_NOSIZE;
        // SAFETY: a window of this thread.
        let _ = unsafe { SetWindowPos(self.bar, None, at.left, at.top, 0, 0, flags) };
        ground::lyrics_at(Some(self.whole()));
        self.grow();
    }

    /// The lyrics with their controls.
    fn whole(&self) -> RECT {
        let bar = self.bar_rect();
        RECT { top: self.card.top.min(bar.top), bottom: self.card.bottom.max(bar.bottom), ..self.card }
    }

    /// The card with the style came, moved or went.
    fn card_moved(&mut self) {
        let carded = ground::carded();
        if carded != self.carded {
            self.carded = carded;
            self.refresh();
        }
        self.grow();
    }

    /// Lay the twig from the lyrics to the card with their style.
    fn grow(&mut self) {
        let card = if self.carded && self.lyrics.is_some() { ground::card() } else { None };
        let next = card.zip(self.drawn.as_ref()).map(|(card, drawn)| (self.whole(), card, drawn.palette.clone()));
        if next == self.grown {
            return;
        }
        let laid = next.as_ref().and_then(|(from, to, palette)| {
            self.painter
                .twig(from, to, palette, self.scale)
                .inspect_err(|error| bern::logs::warn!("the lyrics float: drawing the twig failed: {error}"))
                .ok()?
        });
        if let Some((sheet, at)) = &laid {
            put(self.twig, sheet, *at, 1.0);
        }
        self.visible(self.twig, laid.is_some());
        self.grown = next;
    }

    /// Where the controls' window is.
    fn bar_rect(&self) -> RECT {
        let px = |points: f32| (points * self.scale).round() as i32;
        let RECT { left, top, right, bottom } = self.card;
        if self.locked() {
            let (screen, ..) = screen_of(self.anchor);
            let side = px(KEY);
            let left = if right + side <= screen.right { right } else { left - side };
            let top = (top + bottom - side) / 2;
            return RECT { left, top, right: left + side, bottom: top + side };
        }
        let height = px(GROWTH) + px(LAP);
        let top = if self.up { top - px(GROWTH) } else { bottom - px(LAP) };
        RECT { left, top, right, bottom: top + height }
    }

    fn controls_of(&mut self, lyrics: &Lyrics) {
        let next = controls(lyrics, self.carded);
        if next == self.controls && self.sheet.is_some() {
            return;
        }
        if next.len() != self.controls.len() {
            (self.hot, self.pressed) = (None, None);
        }
        self.controls = next;
        let px = |points: f32| points * self.scale;
        let bar = self.bar_rect();
        let mut rects = Vec::new();
        if lyrics.locked {
            rects.push(RECT { left: 0, top: 0, right: bar.right - bar.left, bottom: bar.bottom - bar.top });
        } else {
            let gap = |pair: &[Control]| px(if pair[0].group == pair[1].group { KEY_GAP } else { GROUP_GAP });
            let gaps: Vec<f32> = self.controls.windows(2).map(gap).collect();
            let whole = px(KEY) * self.controls.len() as f32 + gaps.iter().sum::<f32>();
            let mut left = ((bar.right - bar.left) as f32 - whole) / 2.0;
            let top = if self.up { px(MARGIN_Y) } else { 0.0 };
            for index in 0..self.controls.len() {
                let (x, y, side) = (left.round() as i32, top.round() as i32, px(KEY).round() as i32);
                rects.push(RECT { left: x, top: y, right: x + side, bottom: y + side });
                left += px(KEY) + gaps.get(index).copied().unwrap_or(0.0);
            }
        }
        self.name(&rects);
        self.rects = rects;
        self.around();
        self.paint_bar();
        self.through(self.text, lyrics.locked);
    }

    /// Let clicks through `hwnd` to what lies below, or not.
    fn through(&self, hwnd: HWND, through: bool) {
        // SAFETY: a window of this thread.
        unsafe {
            let was = GetWindowLongPtrW(hwnd, GWL_EXSTYLE);
            let bit = WS_EX_TRANSPARENT.0 as isize;
            let next = if through { was | bit } else { was & !bit };
            if next != was {
                SetWindowLongPtrW(hwnd, GWL_EXSTYLE, next);
            }
        }
    }

    /// Give each control its tooltip.
    fn name(&self, rects: &[RECT]) {
        // Without the last field, which older common controls do not know.
        let size = std::mem::offset_of!(TTTOOLINFOW, lpReserved) as u32;
        let tool = |id: usize| TTTOOLINFOW { cbSize: size, uFlags: TTF_SUBCLASS, hwnd: self.bar, uId: id, ..Default::default() };
        // SAFETY: a tooltip of this thread; the texts live through the calls.
        unsafe {
            for id in 0..self.rects.len() {
                let tool = tool(id);
                SendMessageW(self.tip, TTM_DELTOOLW, None, Some(LPARAM((&raw const tool) as isize)));
            }
            for (id, (control, rect)) in self.controls.iter().zip(rects).enumerate() {
                let mut text: Vec<u16> = control.name.encode_utf16().chain([0]).collect();
                let tool = TTTOOLINFOW { rect: *rect, lpszText: PWSTR(text.as_mut_ptr()), ..tool(id) };
                SendMessageW(self.tip, TTM_ADDTOOLW, None, Some(LPARAM((&raw const tool) as isize)));
            }
        }
    }

    fn paint_bar(&mut self) {
        let Some(drawn) = &self.drawn else { return };
        let bar = self.bar_rect();
        let locked = self.locked();
        let keys: Vec<Key> = self
            .controls
            .iter()
            .zip(&self.rects)
            .enumerate()
            .map(|(index, (control, rect))| Key {
                rect: *rect,
                glyph: control.glyph,
                large: control.large,
                hot: self.hot == Some(index),
                pressed: self.pressed == Some(index) && self.hot == Some(index),
                on: control.on == Some(true),
                ground: if locked { 1.0 } else { drawn.bare() },
                palette: &drawn.palette,
            })
            .collect();
        let plate = (drawn.plate && !locked).then_some(&drawn.palette);
        let sheet =
            self.painter.keys(&keys, bar.right - bar.left, bar.bottom - bar.top, self.scale, plate, !locked);
        match sheet {
            Ok(sheet) => {
                put(self.bar, &sheet, POINT { x: bar.left, y: bar.top }, self.open.value() * self.presence.value());
                self.sheet = Some(sheet);
            }
            Err(error) => bern::logs::warn!("the lyrics float: drawing the controls failed: {error}"),
        }
    }

    /// How much of the lyrics locked ones leave under the pointer.
    fn left_of(&self) -> f32 {
        1.0 - (1.0 - FAINT) * self.faint.value()
    }

    /// Show everything as far as it has come or gone.
    fn step(&mut self) {
        let (presence, open, left) = (self.presence.value(), self.open.value(), self.left_of());
        let moving = [&self.presence, &self.open, &self.faint, &self.breadth, &self.height].iter().any(|e| e.moving());
        let shown = presence > 0.0 || self.presence.to > 0.0;
        let scale = self.scale;
        // The row makes the mist grow; the lock alone does not.
        let growth = if self.controls.len() > 1 { open * GROWTH * scale } else { 0.0 };
        if let Some(mist) = &mut self.mist {
            let plain = self.drawn.as_ref().is_some_and(|drawn| drawn.plate);
            let (w, h) = (self.breadth.value() + 2.0 * EDGE * scale, self.height.value() + 2.0 * EDGE * scale + growth);
            let (screen, ..) = screen_of(self.anchor);
            let middle = ((screen.right - screen.left) / 2 + (EDGE * scale) as i32) as f32;
            let foot = (TALL + EDGE + GROWTH) * scale + if self.up { 0.0 } else { growth } + EDGE * scale;
            let laid = mist.lay(middle - w / 2.0, foot - h, w, h, presence * left);
            if let Err(error) = laid {
                bern::logs::warn!("the lyrics float: laying the mist failed: {error}");
            }
            mist.show(shown && !plain);
        }
        fade(self.text, presence * left);
        fade(self.bar, presence * open);
        if shown && !self.up_front {
            self.to_front();
        }
        self.up_front = shown;
        self.visible(self.text, shown);
        self.visible(self.bar, shown && (open > 0.0 || self.open.to > 0.0));
        self.timer(FRAME, moving.then_some(FRAME_EVERY));
    }

    /// Over all others that stay on top, the mist right below the lines.
    fn to_front(&self) {
        let flags = SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE;
        // SAFETY: a window of this thread.
        let _ = unsafe { SetWindowPos(self.text, Some(HWND_TOPMOST), 0, 0, 0, 0, flags) };
    }

    fn visible(&self, hwnd: HWND, shown: bool) {
        // SAFETY: a window of this thread.
        let _ = unsafe { ShowWindow(hwnd, if shown { SW_SHOWNOACTIVATE } else { SW_HIDE }) };
    }

    /// Light the words sung since.
    fn light(&mut self, lines: &[Line]) {
        let alpha = self.presence.value() * self.left_of();
        let Some(picture) = &mut self.picture else { return };
        let Some(dirty) = picture.advance(lines) else { return };
        let size = SIZE { cx: picture.sheet.width, cy: picture.sheet.height };
        let from = POINT::default();
        let blend = blend(alpha);
        let info = UPDATELAYEREDWINDOWINFO {
            cbSize: size_of::<UPDATELAYEREDWINDOWINFO>() as u32,
            psize: &size,
            hdcSrc: picture.sheet.dc,
            pptSrc: &from,
            pblend: &blend,
            dwFlags: ULW_ALPHA,
            prcDirty: &dirty,
            ..Default::default()
        };
        // SAFETY: a window of this thread, and locals that outlive the call.
        let _ = unsafe { UpdateLayeredWindowIndirect(self.text, &info) };
    }

    fn light_tick(&mut self) {
        let Some(lyrics) = &self.lyrics else { return };
        let second = lyrics.second();
        let lines = lyrics.lines_at(second).to_vec();
        self.light(&lines);
        let done = lines
            .iter()
            .filter_map(|line| line.route.as_ref())
            .all(|route| route.points.last().is_none_or(|(end, _)| second > *end + 0.1));
        if done {
            self.timer(LIGHT, None);
        }
    }

    /// The pointer came or left.
    fn look(&mut self) {
        if self.dragging {
            return;
        }
        // Something may have taken the lyrics off the top.
        // SAFETY: a window of this thread.
        if unsafe { GetWindowLongPtrW(self.text, GWL_EXSTYLE) } as u32 & WS_EX_TOPMOST.0 == 0 {
            self.to_front();
        }
        let Some(point) = pointer() else { return };
        let bar = self.bar_rect();
        let there = inside(&self.card, point) || (self.row() && inside(&bar, point));
        self.stayed = if there { self.stayed + 1 } else { 0 };
        // Passing over is not staying, unless the lyrics are in the way.
        let over = there && (self.over || self.locked() || self.stayed > 1);
        let hot = if over { self.key_at(point.x - bar.left, point.y - bar.top) } else { None };
        let changed = over != self.over;
        self.point_at(hot);
        if changed {
            self.over = over;
            if !over {
                self.pressed = None;
                // SAFETY: a tooltip of this thread.
                unsafe { SendMessageW(self.tip, TTM_POP, None, None) };
            }
            self.refresh();
        }
    }

    fn key_at(&self, x: i32, y: i32) -> Option<usize> {
        self.rects.iter().position(|rect| inside(rect, POINT { x, y }))
    }

    fn point_at(&mut self, hot: Option<usize>) {
        if self.hot != hot {
            self.hot = hot;
            self.paint_bar();
        }
    }

    /// Tell assistive technology what there is.
    fn describe(&self) {
        let bar = self.bar_rect();
        let buttons = self.controls.iter().zip(&self.rects).map(|(control, rect)| access::Seen {
            id: control.id,
            name: control.name.clone(),
            on: control.on,
            rect: RECT {
                left: bar.left + rect.left,
                top: bar.top + rect.top,
                right: bar.left + rect.right,
                bottom: bar.top + rect.bottom,
            },
            hidden: !self.row(),
        });
        let title = self.lyrics.as_ref().map(|lyrics| lyrics.names.window.clone()).unwrap_or_default();
        access::tell(&self.seen, title, buttons.collect());
    }

    /// The card was dragged to where its window is now.
    fn follow(&mut self) {
        let mut rect = RECT::default();
        // SAFETY: a window of this thread.
        if self.dragging && unsafe { GetWindowRect(self.text, &mut rect) }.is_ok() {
            let was = self.foot();
            self.card = rect;
            let foot = self.foot();
            self.anchor = Some(foot);
            self.around();
            ground::nudge((foot.0 - was.0) as i32, (foot.1 - was.1) as i32, false);
        }
    }

    /// The middle of the card's bottom edge.
    fn foot(&self) -> (f64, f64) {
        (f64::from(self.card.left + self.card.right) / 2.0, f64::from(self.card.bottom))
    }

    fn dropped(&mut self) {
        self.follow();
        self.dragging = false;
        let place = self.foot();
        self.anchor = Some(place);
        bern::overlay::save_place(ID, place.0, place.1);
        // Another screen may have another scale, or no room below.
        self.sheet = None;
        self.place();
        self.refresh();
        let foot = self.foot();
        ground::nudge((foot.0 - place.0) as i32, (foot.1 - place.1) as i32, true);
    }

    fn look_again(&mut self) {
        self.system = System::now();
        self.drawn = None;
        self.sheet = None;
        self.refresh();
    }

    fn sleep(&mut self, asleep: bool) {
        self.asleep = asleep;
        if asleep {
            for id in [FRAME, LIGHT, LOOK, TURN] {
                self.timer(id, None);
            }
        } else {
            self.refresh();
        }
    }
}

fn drain() {
    // Only the last of them counts.
    let last = INBOX.with(|inbox| inbox.borrow().as_ref().and_then(|inbox| inbox.try_iter().last()));
    if let Some(message) = last {
        on_stage(|stage| stage.take(message));
    }
}

fn at_of(lparam: LPARAM) -> (i32, i32) {
    (i32::from((lparam.0 & 0xffff) as i16), i32::from(((lparam.0 >> 16) & 0xffff) as i16))
}

extern "system" fn text_proc(hwnd: HWND, message: u32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    match message {
        WM_APP => drain(),
        WM_LOOK_AGAIN => drop(on_stage(Stage::look_again)),
        WM_CARD => drop(on_stage(Stage::card_moved)),
        // The lines are what the card is dragged by.
        WM_NCHITTEST => return LRESULT(HTCAPTION as isize),
        WM_MOUSEACTIVATE => return LRESULT(MA_NOACTIVATE as isize),
        WM_ENTERSIZEMOVE => drop(on_stage(|stage| stage.dragging = true)),
        WM_EXITSIZEMOVE => drop(on_stage(Stage::dropped)),
        WM_MOVE => drop(on_stage(Stage::follow)),
        WM_TIMER => {
            on_stage(|stage| match wparam.0 {
                FRAME => stage.step(),
                LIGHT => stage.light_tick(),
                LOOK => stage.look(),
                TURN => {
                    stage.timer(TURN, None);
                    stage.refresh();
                }
                _ => {}
            });
        }
        WM_WTSSESSION_CHANGE => match wparam.0 as u32 {
            WTS_SESSION_LOCK => drop(on_stage(|stage| stage.sleep(true))),
            WTS_SESSION_UNLOCK => drop(on_stage(|stage| stage.sleep(false))),
            _ => {}
        },
        WM_SETTINGCHANGE | WM_SYSCOLORCHANGE | WM_DISPLAYCHANGE | WM_DPICHANGED => {
            // SAFETY: only posts, once the system is done telling.
            let _ = unsafe { PostMessageW(Some(hwnd), WM_LOOK_AGAIN, WPARAM(0), LPARAM(0)) };
        }
        WM_GETOBJECT => {
            let seen = on_stage(|stage| stage.seen.clone());
            if let Some(answer) = seen.and_then(|seen| access::answer(hwnd, wparam, lparam, seen)) {
                return answer;
            }
            // SAFETY: the default handling of a window of this thread.
            return unsafe { DefWindowProcW(hwnd, message, wparam, lparam) };
        }
        // SAFETY: as above.
        _ => return unsafe { DefWindowProcW(hwnd, message, wparam, lparam) },
    }
    LRESULT(0)
}

extern "system" fn bar_proc(hwnd: HWND, message: u32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    match message {
        WM_NCHITTEST => return LRESULT(HTCLIENT as isize),
        WM_MOUSEACTIVATE => return LRESULT(MA_NOACTIVATE as isize),
        WM_MOUSEMOVE => {
            let (x, y) = at_of(lparam);
            on_stage(|stage| stage.point_at(stage.key_at(x, y)));
        }
        WM_LBUTTONDOWN => {
            let (x, y) = at_of(lparam);
            let pressed = on_stage(|stage| {
                stage.pressed = stage.key_at(x, y);
                stage.paint_bar();
                (stage.pressed.is_some(), stage.text, stage.locked())
            });
            // SAFETY: windows of this thread.
            match pressed {
                Some((true, ..)) => unsafe {
                    SetCapture(hwnd);
                },
                // Between the controls the card is dragged too.
                Some((false, text, false)) => unsafe {
                    let _ = ReleaseCapture();
                    let mut point = POINT::default();
                    let _ = GetCursorPos(&mut point);
                    let at = (point.y << 16 | (point.x & 0xffff)) as isize;
                    SendMessageW(text, WM_NCLBUTTONDOWN, Some(WPARAM(HTCAPTION as usize)), Some(LPARAM(at)));
                },
                _ => {}
            }
        }
        WM_LBUTTONUP => {
            let (x, y) = at_of(lparam);
            // SAFETY: ends what `WM_LBUTTONDOWN` began.
            let _ = unsafe { ReleaseCapture() };
            let id = on_stage(|stage| {
                let down = stage.pressed.take();
                stage.paint_bar();
                let up = stage.key_at(x, y).filter(|up| down == Some(*up))?;
                stage.controls.get(up).map(|control| control.id)
            });
            if let Some(Some(id)) = id {
                bern::overlay::press(ID, id);
            }
        }
        // SAFETY: the default handling of a window of this thread.
        _ => return unsafe { DefWindowProcW(hwnd, message, wparam, lparam) },
    }
    LRESULT(0)
}

extern "system" fn mist_proc(hwnd: HWND, message: u32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    // SAFETY: the default handling of a window of this thread.
    unsafe { DefWindowProcW(hwnd, message, wparam, lparam) }
}

type Proc = extern "system" fn(HWND, u32, WPARAM, LPARAM) -> LRESULT;

/// A window without a border, over all others, that is never the active one.
fn window(class: PCWSTR, proc: Proc, more: WINDOW_EX_STYLE, owner: Option<HWND>) -> Result<HWND> {
    // SAFETY: a class and a window of this thread.
    unsafe {
        let instance: HINSTANCE = GetModuleHandleW(None)?.into();
        let class = WNDCLASSEXW {
            cbSize: size_of::<WNDCLASSEXW>() as u32,
            lpfnWndProc: Some(proc),
            hInstance: instance,
            hCursor: LoadCursorW(None, IDC_ARROW)?,
            lpszClassName: class,
            ..Default::default()
        };
        RegisterClassExW(&class);
        let style = WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE | WS_EX_TOPMOST | more;
        CreateWindowExW(
            style,
            class.lpszClassName,
            &HSTRING::new(),
            WS_POPUP,
            0,
            0,
            1,
            1,
            owner,
            None,
            Some(instance),
            None,
        )
    }
}

fn set_up() -> Result<Stage> {
    // SAFETY: this thread's own settings and windows.
    unsafe {
        let _ = SetThreadDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
        CoInitializeEx(None, COINIT_APARTMENTTHREADED).ok()?;
        let ground = window(w!("OkoMist"), mist_proc, WS_EX_TRANSPARENT | WS_EX_NOREDIRECTIONBITMAP, None)?;
        let text = window(w!("OkoLyrics"), text_proc, WINDOW_EX_STYLE(0), Some(ground))?;
        let bar = window(w!("OkoLyricsBar"), bar_proc, WINDOW_EX_STYLE(0), Some(text))?;
        let twig = window(w!("OkoTwig"), mist_proc, WS_EX_TRANSPARENT, Some(ground))?;
        let classes = INITCOMMONCONTROLSEX { dwSize: size_of::<INITCOMMONCONTROLSEX>() as u32, dwICC: ICC_BAR_CLASSES };
        let _ = InitCommonControlsEx(&classes);
        let tip = CreateWindowExW(
            WS_EX_TOPMOST | WS_EX_NOACTIVATE,
            TOOLTIPS_CLASSW,
            w!(""),
            WINDOW_STYLE(TTS_ALWAYSTIP | TTS_NOPREFIX) | WS_POPUP,
            0,
            0,
            0,
            0,
            Some(bar),
            None,
            None,
            None,
        )?;
        let _ = WTSRegisterSessionNotification(text, NOTIFY_FOR_THIS_SESSION);
        let mist = Mist::new(ground).inspect_err(|error| bern::logs::warn!("the lyrics float: no mist: {error}")).ok();
        Ok(Stage {
            text,
            bar,
            tip,
            twig,
            grown: None,
            mist,
            painter: Painter::new()?,
            system: System::now(),
            lyrics: None,
            drawn: None,
            picture: None,
            controls: Vec::new(),
            rects: Vec::new(),
            sheet: None,
            anchor: bern::overlay::saved_place(ID),
            card: RECT::default(),
            up: false,
            scale: 1.0,
            over: false,
            carded: false,
            stayed: 0,
            hot: None,
            pressed: None,
            presence: Ease::still(0.0),
            open: Ease::still(0.0),
            faint: Ease::still(0.0),
            breadth: Ease::still(0.0),
            height: Ease::still(0.0),
            linger: None,
            dragging: false,
            up_front: false,
            asleep: false,
            timers: [false; 5],
            seen: access::Shared::default(),
        })
    }
}

fn run(messages: mpsc::Receiver<Message>, ready: &mpsc::Sender<isize>) {
    let stage = match set_up() {
        Ok(stage) => stage,
        Err(error) => return bern::logs::warn!("the lyrics float: no windows for the lyrics: {error}"),
    };
    let text = stage.text;
    INBOX.with(|inbox| *inbox.borrow_mut() = Some(messages));
    STAGE.with(|kept| *kept.borrow_mut() = Some(stage));
    let _ = ready.send(text.0 as isize);
    let mut message = MSG::default();
    // SAFETY: this thread's message loop.
    unsafe {
        while GetMessageW(&mut message, None, 0, 0).as_bool() {
            let _ = TranslateMessage(&message);
            DispatchMessageW(&message);
        }
    }
}
