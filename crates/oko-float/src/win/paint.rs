//! Draws the lines and the controls. The way a line lights up, one picture of
//! it lit and one not, with a cut that moves along, follows Bern's overlay
//! (MIT, Copyright (c) 2026 MCDFSteve).

use super::Drawn;
use crate::{Line, Look, TextEffect, Theme};
use std::cell::RefCell;
use std::path::PathBuf;
use windows::UI::ViewManagement::{UIColorType, UISettings};
use windows::Win32::Foundation::{POINT, RECT};
use windows::Win32::Graphics::Direct2D::Common::{
    D2D_RECT_F, D2D1_ALPHA_MODE_PREMULTIPLIED, D2D1_BEZIER_SEGMENT, D2D1_COLOR_F, D2D1_FIGURE_BEGIN_FILLED,
    D2D1_FIGURE_END_CLOSED, D2D1_PIXEL_FORMAT,
};
use windows::Win32::Graphics::Direct2D::{
    D2D1_DRAW_TEXT_OPTIONS_NONE, D2D1_FACTORY_TYPE_SINGLE_THREADED, D2D1_RENDER_TARGET_PROPERTIES,
    D2D1_ROUNDED_RECT, D2D1_TEXT_ANTIALIAS_MODE_GRAYSCALE, D2D1CreateFactory, ID2D1DCRenderTarget, ID2D1Factory,
    ID2D1SolidColorBrush,
};
use windows::Win32::Graphics::DirectWrite::{
    DWRITE_FACTORY_TYPE_SHARED, DWRITE_FONT_STRETCH_NORMAL, DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_WEIGHT_BOLD,
    DWRITE_FONT_WEIGHT_NORMAL, DWRITE_HIT_TEST_METRICS, DWRITE_TEXT_METRICS, DWRITE_TRIMMING,
    DWRITE_TRIMMING_GRANULARITY_CHARACTER, DWRITE_WORD_WRAPPING_NO_WRAP, DWriteCreateFactory, IDWriteFactory,
    IDWriteFactory3, IDWriteFactory5, IDWriteFontCollection, IDWriteFontSetBuilder, IDWriteTextFormat,
    IDWriteTextLayout,
};
use windows::Win32::Graphics::Dxgi::Common::DXGI_FORMAT_B8G8R8A8_UNORM;
use windows::Win32::Graphics::Gdi::{
    BI_RGB, BITMAPINFO, BITMAPINFOHEADER, COLOR_BTNTEXT, COLOR_HIGHLIGHT, COLOR_WINDOW, COLOR_WINDOWTEXT,
    CreateCompatibleDC, CreateDIBSection, DIB_RGB_COLORS, DeleteDC, DeleteObject, GdiFlush, GetSysColor, HBITMAP, HDC,
    HGDIOBJ, SYS_COLOR_INDEX, SelectObject,
};
use windows::Win32::System::Registry::{HKEY_CURRENT_USER, RRF_RT_REG_DWORD, RegGetValueW};
use windows::Win32::UI::Accessibility::{HCF_HIGHCONTRASTON, HIGHCONTRASTW};
use windows::Win32::UI::WindowsAndMessaging::{SPI_GETHIGHCONTRAST, SystemParametersInfoW};
use windows::core::{BOOL, HSTRING, Interface, PCWSTR, Result, w};
use windows_numerics::Vector2;

/// The colours of a theme.
#[derive(Clone, Debug, PartialEq)]
pub struct Palette {
    pub ink: [u8; 3],
    pub second: [u8; 3],
    /// How much of the ink what is not sung yet keeps.
    pub unlit: f32,
    /// Over the ground, for the control under the pointer.
    pub hover: f32,
    pub accent: [u8; 3],
    pub tint: [u8; 3],
    pub cover: u8,
    pub solid: [u8; 3],
    pub saturation: f32,
    pub exposure: f32,
    pub dark: bool,
    /// The system's high contrast: its colours, on a plain ground.
    pub contrast: bool,
}

impl Palette {
    /// What sets the ink off from any ground.
    fn rim(&self) -> [u8; 3] {
        if self.dark { [0, 0, 0] } else { [255, 255, 255] }
    }
}

const DARK: Palette = Palette {
    ink: [0xf5, 0xf6, 0xf8],
    second: [0xd2, 0xd8, 0xe0],
    unlit: 0.62,
    hover: 0.09,
    accent: [0x4c, 0xc2, 0xff],
    tint: [16, 19, 25],
    cover: 162,
    solid: [0x1c, 0x1f, 0x24],
    saturation: 1.7,
    exposure: -1.0,
    dark: true,
    contrast: false,
};

const LIGHT: Palette = Palette {
    ink: [0x14, 0x17, 0x1c],
    second: [0x36, 0x3d, 0x47],
    unlit: 0.72,
    hover: 0.07,
    accent: [0x00, 0x5f, 0xb8],
    tint: [250, 251, 253],
    cover: 184,
    solid: [0xff, 0xff, 0xff],
    saturation: 1.5,
    exposure: 0.05,
    dark: false,
    contrast: false,
};

/// What the system asks of what is drawn.
#[derive(Clone, Debug, PartialEq)]
pub struct System {
    dark: bool,
    contrast: bool,
    accent: [Option<[u8; 3]>; 2],
    pub opaque: bool,
    pub still: bool,
}

impl System {
    pub fn now() -> Self {
        let settings = UISettings::new().ok();
        let color = |kind| {
            let color = settings.as_ref()?.GetColorValue(kind).ok()?;
            Some([color.R, color.G, color.B])
        };
        let mut contrast = HIGHCONTRASTW { cbSize: size_of::<HIGHCONTRASTW>() as u32, ..Default::default() };
        // SAFETY: fills the struct whose size it is told.
        let asked = unsafe {
            SystemParametersInfoW(
                SPI_GETHIGHCONTRAST,
                contrast.cbSize,
                Some((&raw mut contrast).cast()),
                Default::default(),
            )
        };
        Self {
            dark: !apps_light(),
            contrast: asked.is_ok() && contrast.dwFlags.contains(HCF_HIGHCONTRASTON),
            accent: [color(UIColorType::AccentLight2), color(UIColorType::AccentDark1)],
            opaque: settings.as_ref().and_then(|s| s.AdvancedEffectsEnabled().ok()) == Some(false),
            still: settings.as_ref().and_then(|s| s.AnimationsEnabled().ok()) == Some(false),
        }
    }

    pub fn palette(&self, theme: Theme) -> Palette {
        if self.contrast {
            let [window, text, button, accent] =
                [COLOR_WINDOW, COLOR_WINDOWTEXT, COLOR_BTNTEXT, COLOR_HIGHLIGHT].map(system_color);
            return Palette {
                ink: text,
                second: button,
                unlit: 0.75,
                hover: 0.2,
                accent,
                solid: window,
                contrast: true,
                ..DARK
            };
        }
        match theme {
            Theme::Oko => Palette { accent: [0xff, 0x9d, 0xb8], tint: [28, 24, 30], cover: 150, ..DARK },
            Theme::Dark => self.accented(DARK),
            Theme::Light => self.accented(LIGHT),
            Theme::System => self.accented(if self.dark { DARK } else { LIGHT }),
        }
    }

    fn accented(&self, palette: Palette) -> Palette {
        let accent = self.accent[usize::from(!palette.dark)].unwrap_or(palette.accent);
        Palette { accent, ..palette }
    }
}

fn system_color(index: SYS_COLOR_INDEX) -> [u8; 3] {
    // SAFETY: only reads.
    let [r, g, b, _] = unsafe { GetSysColor(index) }.to_le_bytes();
    [r, g, b]
}

fn apps_light() -> bool {
    let (mut light, mut size) = (0_u32, 4_u32);
    // SAFETY: reads one number into `light`.
    let read = unsafe {
        RegGetValueW(
            HKEY_CURRENT_USER,
            w!(r"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"),
            w!("AppsUseLightTheme"),
            RRF_RT_REG_DWORD,
            None,
            Some((&raw mut light).cast()),
            Some(&mut size),
        )
    };
    read.is_ok() && light != 0
}

/// Pixels a layered window shows, with a device context that holds them.
pub struct Sheet {
    pub dc: HDC,
    bitmap: HBITMAP,
    previous: HGDIOBJ,
    bits: *mut u32,
    pub width: i32,
    pub height: i32,
}

impl Sheet {
    fn new(width: i32, height: i32) -> Result<Self> {
        let info = BITMAPINFO {
            bmiHeader: BITMAPINFOHEADER {
                biSize: size_of::<BITMAPINFOHEADER>() as u32,
                biWidth: width,
                biHeight: -height,
                biPlanes: 1,
                biBitCount: 32,
                biCompression: BI_RGB.0,
                ..Default::default()
            },
            ..Default::default()
        };
        let mut bits = std::ptr::null_mut();
        // SAFETY: GDI objects this sheet owns until it is dropped.
        unsafe {
            let dc = CreateCompatibleDC(None);
            let bitmap = match CreateDIBSection(Some(dc), &info, DIB_RGB_COLORS, &mut bits, None, 0) {
                Ok(bitmap) => bitmap,
                Err(error) => {
                    let _ = DeleteDC(dc);
                    return Err(error);
                }
            };
            let previous = SelectObject(dc, HGDIOBJ(bitmap.0));
            Ok(Self { dc, bitmap, previous, bits: bits.cast(), width, height })
        }
    }

    fn pixels(&mut self) -> &mut [u32] {
        // SAFETY: the bitmap's own pixels, the top row first.
        unsafe { std::slice::from_raw_parts_mut(self.bits, (self.width * self.height) as usize) }
    }
}

impl Drop for Sheet {
    fn drop(&mut self) {
        // SAFETY: this sheet's own objects.
        unsafe {
            SelectObject(self.dc, self.previous);
            let _ = DeleteObject(HGDIOBJ(self.bitmap.0));
            let _ = DeleteDC(self.dc);
        }
    }
}

/// A line that lights up.
struct LitLine {
    index: usize,
    top: i32,
    bottom: i32,
    /// Where each character starts, and then where the last ends.
    edges: Vec<f32>,
    at: i32,
}

impl LitLine {
    fn cut(&self, place: f64, width: i32) -> i32 {
        let last = self.edges.len().saturating_sub(1);
        let whole = (place.max(0.0) as usize).min(last);
        let start = self.edges.get(whole).copied().unwrap_or(0.0);
        let end = self.edges.get(whole + 1).copied().unwrap_or(start);
        ((start + (end - start) * place.max(0.0).fract() as f32).round() as i32).clamp(0, width)
    }
}

/// The lines as drawn.
pub struct Picture {
    pub sheet: Sheet,
    /// All of it lit, and none of it.
    bright: Vec<u32>,
    faded: Vec<u32>,
    lit: Vec<LitLine>,
}

fn place_of(line: &Line) -> Option<f64> {
    match &line.route {
        Some(route) => Some(route.place()),
        None => line.lit.filter(|lit| *lit >= 0.0),
    }
}

impl Picture {
    /// Light what was sung since, and tell which part of the picture changed.
    pub fn advance(&mut self, lines: &[Line]) -> Option<RECT> {
        let width = self.sheet.width;
        let mut dirty: Option<RECT> = None;
        for lit in &mut self.lit {
            let Some(place) = lines.get(lit.index).and_then(place_of) else { continue };
            let to = lit.cut(place, width);
            if to == lit.at {
                continue;
            }
            let (left, right) = (to.min(lit.at), to.max(lit.at));
            let source = if to > lit.at { &self.bright } else { &self.faded };
            // SAFETY: the sheet's own pixels; `source` is a picture as large.
            let pixels =
                unsafe { std::slice::from_raw_parts_mut(self.sheet.bits, (width * self.sheet.height) as usize) };
            for row in lit.top..lit.bottom {
                let span = (row * width + left) as usize..(row * width + right) as usize;
                pixels[span.clone()].copy_from_slice(&source[span]);
            }
            lit.at = to;
            let part = RECT { left, top: lit.top, right, bottom: lit.bottom };
            dirty = Some(dirty.map_or(part, |was| RECT {
                left: was.left.min(part.left),
                top: was.top.min(part.top),
                right: was.right.max(part.right),
                bottom: was.bottom.max(part.bottom),
            }));
        }
        dirty
    }
}

/// A line laid out, with its readings above it.
struct Laid {
    index: usize,
    layout: IDWriteTextLayout,
    width: f32,
    height: f32,
    /// The room the readings take.
    band: f32,
    readings: Vec<(IDWriteTextLayout, f32, f32)>,
    text: String,
}

/// One control as it is drawn.
pub struct Key<'a> {
    pub rect: RECT,
    pub glyph: u16,
    pub large: bool,
    pub hot: bool,
    pub pressed: bool,
    /// On, for a control that stays on or off.
    pub on: bool,
    /// How much of a ground of its own it brings.
    pub ground: f32,
    pub palette: &'a Palette,
}

/// Where a twig runs between two cards.
#[derive(Clone, Copy, Debug, PartialEq)]
struct Twig {
    start: (f32, f32),
    end: (f32, f32),
    /// From one down to the other, not across.
    upright: bool,
}

impl Twig {
    /// How far outside of a card the mist still covers the twig, how short
    /// one may be, and how far it swings to a side, in points.
    const INTO: f32 = 12.0;
    const SHORT: f32 = 16.0;
    const SWING: f32 = 36.0;

    fn between(from: &RECT, to: &RECT, scale: f32) -> Option<Self> {
        let [into, short, swing] = [Self::INTO, Self::SHORT, Self::SWING].map(|points| points * scale);
        let run = |from: (i32, i32), to: (i32, i32)| {
            let (gap, ends) = if to.1 <= from.0 {
                (from.0 - to.1, (from.0 as f32 - into, to.1 as f32 + into))
            } else {
                (to.0 - from.1, (from.1 as f32 + into, to.0 as f32 - into))
            };
            (gap as f32 >= 2.0 * into + short).then_some(ends)
        };
        // Leaves the middle a little and comes in on the other side of it.
        let sides = |from: (i32, i32), to: (i32, i32)| {
            let (a, b) = ((from.0 + from.1) as f32 / 2.0, (to.0 + to.1) as f32 / 2.0);
            let lean = if b < a { -1.0 } else { 1.0 };
            let within = |at: f32, (low, high): (i32, i32)| at.clamp(low as f32, high as f32);
            (within(a - lean * swing / 2.0, from), within(b + lean * swing / 2.0, to))
        };
        let (across, down) = (((from.left, from.right), (to.left, to.right)), ((from.top, from.bottom), (to.top, to.bottom)));
        if let Some((y1, y2)) = run(down.0, down.1) {
            let (x1, x2) = sides(across.0, across.1);
            return Some(Self { start: (x1, y1), end: (x2, y2), upright: true });
        }
        let (x1, x2) = run(across.0, across.1)?;
        let (y1, y2) = sides(down.0, down.1);
        Some(Self { start: (x1, y1), end: (x2, y2), upright: false })
    }

    /// The control points of its curve.
    fn bends(&self) -> [(f32, f32); 2] {
        let middle = ((self.start.0 + self.end.0) / 2.0, (self.start.1 + self.end.1) / 2.0);
        if self.upright {
            [(self.start.0, middle.1), (self.end.0, middle.1)]
        } else {
            [(middle.0, self.start.1), (middle.0, self.end.1)]
        }
    }
}

type Fonts = (Vec<PathBuf>, Option<IDWriteFontCollection>);

pub struct Painter {
    d2d: ID2D1Factory,
    dwrite: IDWriteFactory,
    fonts: RefCell<Fonts>,
}

/// Room around the lines and between them, in points.
const MARGIN_X: f32 = 32.0;
pub const MARGIN_Y: f32 = 16.0;
const GAP: f32 = 4.0;
/// The mist is at least this wide, so that short lines do not make it jump.
const NARROW: f32 = 480.0;

/// Unlimited, for a line that is only measured.
const WIDE: f32 = 8192.0;

fn rgba([r, g, b]: [u8; 3], a: f32) -> D2D1_COLOR_F {
    D2D1_COLOR_F { r: f32::from(r) / 255.0, g: f32::from(g) / 255.0, b: f32::from(b) / 255.0, a }
}

fn wide(text: &str) -> Vec<u16> {
    text.encode_utf16().chain([0]).collect()
}

impl Painter {
    pub fn new() -> Result<Self> {
        // SAFETY: factories used on this thread only.
        unsafe {
            Ok(Self {
                d2d: D2D1CreateFactory::<ID2D1Factory>(D2D1_FACTORY_TYPE_SINGLE_THREADED, None)?,
                dwrite: DWriteCreateFactory::<IDWriteFactory>(DWRITE_FACTORY_TYPE_SHARED)?,
                fonts: RefCell::new((Vec::new(), None)),
            })
        }
    }

    /// The fonts the person added, read again when they change.
    fn added(&self, files: &[PathBuf]) -> Option<IDWriteFontCollection> {
        let mut fonts = self.fonts.borrow_mut();
        if fonts.0 != files {
            fonts.0 = files.to_vec();
            fonts.1 = self.collection(files).ok();
        }
        fonts.1.clone()
    }

    fn collection(&self, files: &[PathBuf]) -> Result<IDWriteFontCollection> {
        // SAFETY: DirectWrite objects of this thread.
        unsafe {
            let builder = self.dwrite.cast::<IDWriteFactory5>()?.CreateFontSetBuilder()?;
            for path in files {
                if let Ok(file) = self.dwrite.CreateFontFileReference(&HSTRING::from(path.as_path()), None) {
                    let _ = builder.AddFontFile(&file);
                }
            }
            let set = builder.cast::<IDWriteFontSetBuilder>()?.CreateFontSet()?;
            self.dwrite.cast::<IDWriteFactory3>()?.CreateFontCollectionFromFontSet(&set)?.cast()
        }
    }

    fn installed(&self) -> Option<IDWriteFontCollection> {
        let mut fonts = None;
        // SAFETY: as above.
        unsafe { self.dwrite.GetSystemFontCollection(&mut fonts, false).ok()? };
        fonts
    }

    /// Whether `family` is in `fonts`, with all of the characters of `text`.
    fn has(&self, fonts: &IDWriteFontCollection, family: &str, text: &str) -> bool {
        let name = wide(family);
        let (mut index, mut exists) = (0, BOOL(0));
        // SAFETY: as above; `name` lives through the calls.
        unsafe {
            if fonts.FindFamilyName(PCWSTR(name.as_ptr()), &mut index, &mut exists).is_err() || !exists.as_bool() {
                return false;
            }
            let font = fonts.GetFontFamily(index).and_then(|family| {
                family.GetFirstMatchingFont(
                    DWRITE_FONT_WEIGHT_NORMAL,
                    DWRITE_FONT_STRETCH_NORMAL,
                    DWRITE_FONT_STYLE_NORMAL,
                )
            });
            font.is_ok_and(|font| {
                text.chars()
                    .filter(|c| !c.is_whitespace())
                    .all(|c| font.HasCharacter(c as u32).is_ok_and(|has| has.as_bool()))
            })
        }
    }

    fn format(&self, line: &Line, look: &Look, japanese: bool, size: f32) -> Result<IDWriteTextFormat> {
        let weight = if line.bold { DWRITE_FONT_WEIGHT_BOLD } else { DWRITE_FONT_WEIGHT_NORMAL };
        let make = |family: &str, fonts: Option<&IDWriteFontCollection>| {
            let name = wide(family);
            // SAFETY: as above.
            unsafe {
                self.dwrite.CreateTextFormat(
                    PCWSTR(name.as_ptr()),
                    fonts,
                    weight,
                    DWRITE_FONT_STYLE_NORMAL,
                    DWRITE_FONT_STRETCH_NORMAL,
                    size,
                    w!(""),
                )
            }
        };
        let installed = self.installed();
        if let Some(family) = look.font_family.as_deref().map(str::trim).filter(|family| !family.is_empty()) {
            let added = self.added(&look.font_files);
            if let Some(fonts) = added.filter(|fonts| self.has(fonts, family, "")) {
                return make(family, Some(&fonts));
            }
            if installed.as_ref().is_some_and(|fonts| self.has(fonts, family, "")) {
                return make(family, None);
            }
        }
        // The system's font for the writing, if it has every character: a
        // line in two fonts looks broken.
        let preferred: &[&str] = if japanese {
            &["Yu Gothic UI"]
        } else if look.traditional {
            &["Microsoft JhengHei UI"]
        } else {
            &[]
        };
        let family = preferred
            .iter()
            .find(|family| installed.as_ref().is_some_and(|fonts| self.has(fonts, family, &line.text)))
            .unwrap_or(&"Microsoft YaHei UI");
        make(family, None)
    }

    /// `line` on one line, its width and its height; what is wider than
    /// `limit` ends in an ellipsis.
    fn layout(
        &self,
        line: &Line,
        look: &Look,
        japanese: bool,
        size: f32,
        limit: f32,
    ) -> Result<(IDWriteTextLayout, f32, f32)> {
        let format = self.format(line, look, japanese, size)?;
        let text: Vec<u16> = line.text.encode_utf16().collect();
        // SAFETY: as above.
        unsafe {
            format.SetWordWrapping(DWRITE_WORD_WRAPPING_NO_WRAP)?;
            if limit < WIDE {
                let sign = self.dwrite.CreateEllipsisTrimmingSign(&format)?;
                let trimming = DWRITE_TRIMMING {
                    granularity: DWRITE_TRIMMING_GRANULARITY_CHARACTER,
                    ..Default::default()
                };
                format.SetTrimming(&trimming, &sign)?;
            }
            let layout = self.dwrite.CreateTextLayout(&text, &format, limit.max(1.0), WIDE)?;
            let mut metrics = DWRITE_TEXT_METRICS::default();
            layout.GetMetrics(&mut metrics)?;
            Ok((layout, metrics.widthIncludingTrailingWhitespace.min(limit), metrics.height))
        }
    }

    fn lay(&self, index: usize, line: &Line, look: &Look, scale: f32, limit: f32) -> Result<Laid> {
        let mut size = line.size as f32 * scale;
        let japanese = look.japanese.get(index) == Some(&true);
        let measured = self.layout(line, look, japanese, size, WIDE)?;
        // A long line is set smaller before it is cut.
        let (layout, width, height) = if measured.1 > limit {
            size *= (limit / measured.1).max(0.7);
            self.layout(line, look, japanese, size, limit)?
        } else {
            measured
        };
        let spans = line.ruby_spans();
        let band = if spans.is_empty() { 0.0 } else { size * 0.6 };
        let units: Vec<u32> = std::iter::once(0)
            .chain(line.text.chars().scan(0, |at, c| {
                *at += c.len_utf16() as u32;
                Some(*at)
            }))
            .collect();
        let mut readings = Vec::new();
        for (start, end, text) in spans {
            let (left, right) = (edge(&layout, units[start])?.0, edge(&layout, units[end - 1])?.1);
            if right > width + 0.5 {
                continue;
            }
            let reading = Line { text, bold: false, ..line.clone() };
            let small = size * 0.45;
            let (_, full, _) = self.layout(&reading, look, true, small, WIDE)?;
            let fit = ((right - left).max(1.0) / full.max(1.0)).clamp(0.6, 1.0);
            let (layout, wide, high) = self.layout(&reading, look, true, small * fit, WIDE)?;
            readings.push((layout, left + (right - left - wide) / 2.0, band - high));
        }
        Ok(Laid { index, layout, width, height: height + band, band, readings, text: line.text.clone() })
    }

    fn target(&self, sheet: &Sheet) -> Result<ID2D1DCRenderTarget> {
        let properties = D2D1_RENDER_TARGET_PROPERTIES {
            pixelFormat: D2D1_PIXEL_FORMAT {
                format: DXGI_FORMAT_B8G8R8A8_UNORM,
                alphaMode: D2D1_ALPHA_MODE_PREMULTIPLIED,
            },
            dpiX: 96.0,
            dpiY: 96.0,
            ..Default::default()
        };
        // SAFETY: draws into the sheet, which outlives the target.
        unsafe {
            let target = self.d2d.CreateDCRenderTarget(&properties)?;
            target.BindDC(sheet.dc, &RECT { left: 0, top: 0, right: sheet.width, bottom: sheet.height })?;
            target.SetTextAntialiasMode(D2D1_TEXT_ANTIALIAS_MODE_GRAYSCALE);
            Ok(target)
        }
    }

    /// Draw `lines` the way `drawn` says.
    pub fn picture(&self, lines: &[Line], drawn: &Drawn) -> Result<Option<Picture>> {
        let Drawn { look, palette, scale, limit, plate, solid, .. } = drawn;
        let (scale, limit, plate, solid) = (*scale, *limit, *plate, *solid);
        let limit = (limit - 2.0 * MARGIN_X) * scale;
        let laid: Vec<Laid> = lines
            .iter()
            .enumerate()
            .filter(|(_, line)| !line.text.trim().is_empty())
            .map(|(index, line)| self.lay(index, line, look, scale, limit))
            .collect::<Result<_>>()?;
        if laid.is_empty() {
            return Ok(None);
        }
        let gap = GAP * scale;
        let across = laid.iter().map(|line| line.width).fold(0.0, f32::max) + 2.0 * MARGIN_X * scale;
        // In steps, so that the mist stays as it is for lines much alike.
        let step = 48.0 * scale;
        let width = ((across / step).ceil() * step).max(NARROW * scale).ceil() as i32;
        let down: f32 = laid.iter().map(|line| line.height).sum::<f32>() + gap * (laid.len() - 1) as f32;
        let height = (down + 2.0 * MARGIN_Y * scale).ceil() as i32;

        let mut sheet = Sheet::new(width, height)?;
        let target = self.target(&sheet)?;
        let lights = laid.iter().any(|line| lines[line.index].lights());
        let bare = drawn.bare();
        let (rim, strength) = match look.own {
            Some(_) => ([0, 0, 0], 0.75),
            None => (palette.rim(), 0.5 * bare),
        };
        let offsets: &[(f32, f32)] = match look.own {
            Some(TextEffect::Shadow) => &[(1.0, 1.5), (0.0, 1.0), (1.0, 0.0), (-0.5, 1.0)],
            Some(TextEffect::Outline) | None if look.own.is_some() || bare > 0.0 => &[
                (-1.5, 0.0),
                (1.5, 0.0),
                (0.0, -1.5),
                (0.0, 1.5),
                (-1.0, -1.0),
                (1.0, -1.0),
                (-1.0, 1.0),
                (1.0, 1.0),
            ],
            _ => &[],
        };
        let (mut bright, mut faded, mut lit) = (Vec::new(), Vec::new(), Vec::new());
        for dim in [false, true].into_iter().take(if lights { 2 } else { 1 }) {
            // SAFETY: draws with objects of this thread into the sheet.
            unsafe {
                target.BeginDraw();
                target.Clear(None);
                if plate {
                    self.plate(&target, width, height, palette, scale)?;
                }
                let mut top = MARGIN_Y * scale;
                for line in &laid {
                    let shown = &lines[line.index];
                    let left = (width as f32 - line.width) / 2.0;
                    let ink = match look.own {
                        Some(_) => [shown.color[0], shown.color[1], shown.color[2]],
                        None if line.index == 0 => palette.ink,
                        None => palette.second,
                    };
                    let alpha = if dim && shown.lights() { palette.unlit } else { 1.0 };
                    let brush = target.CreateSolidColorBrush(&rgba(ink, alpha), None)?;
                    let shadow = target.CreateSolidColorBrush(&rgba(rim, strength * alpha), None)?;
                    let draw = |layout: &IDWriteTextLayout, x: f32, y: f32| {
                        for (dx, dy) in offsets {
                            text_at(&target, layout, x + dx * scale, y + dy * scale, &shadow);
                        }
                        text_at(&target, layout, x, y, &brush);
                    };
                    draw(&line.layout, left, top + line.band);
                    for (reading, x, y) in &line.readings {
                        draw(reading, left + x, top + y);
                    }
                    if dim && shown.lights() {
                        let mut unit = 0;
                        let mut edges = Vec::new();
                        let mut end = 0.0;
                        for c in line.text.chars() {
                            let (from, to) = edge(&line.layout, unit)?;
                            edges.push(left + from);
                            end = to;
                            unit += c.len_utf16() as u32;
                        }
                        edges.push(left + end);
                        lit.push(LitLine {
                            index: line.index,
                            top: (top.floor() as i32 - 2).max(0),
                            bottom: ((top + line.height).ceil() as i32 + 2).min(height),
                            edges,
                            at: 0,
                        });
                    }
                    top += line.height + gap;
                }
                target.EndDraw(None, None)?;
                let _ = GdiFlush();
            }
            if solid {
                touchable(sheet.pixels());
            }
            if lights {
                *if dim { &mut faded } else { &mut bright } = sheet.pixels().to_vec();
            }
        }
        let mut picture = Picture { sheet, bright, faded, lit };
        picture.advance(lines);
        Ok(Some(picture))
    }

    /// The controls, on a sheet of `width` by `height`.
    pub fn keys(
        &self,
        keys: &[Key],
        width: i32,
        height: i32,
        scale: f32,
        ground: Option<&Palette>,
        solid: bool,
    ) -> Result<Sheet> {
        let mut sheet = Sheet::new(width, height)?;
        let target = self.target(&sheet)?;
        // SAFETY: as in `picture`.
        unsafe {
            target.BeginDraw();
            target.Clear(None);
            if let Some(palette) = ground {
                self.plate(&target, width, height, palette, scale)?;
            }
            for key in keys {
                let RECT { left, top, right, bottom } = key.rect;
                let rect =
                    D2D_RECT_F { left: left as f32, top: top as f32, right: right as f32, bottom: bottom as f32 };
                let round = D2D1_ROUNDED_RECT { rect, radiusX: 4.0 * scale, radiusY: 4.0 * scale };
                let fill = |color| -> Result<()> {
                    target.FillRoundedRectangle(&round, &target.CreateSolidColorBrush(&color, None)?);
                    Ok(())
                };
                let palette = key.palette;
                if key.ground > 0.0 {
                    fill(if palette.contrast { rgba(palette.solid, 1.0) } else { rgba(palette.tint, 0.86 * key.ground) })?;
                }
                let over = match (key.pressed, key.hot, key.on) {
                    (true, ..) => palette.hover * 0.6,
                    (_, true, _) => palette.hover,
                    (_, _, true) => palette.hover * 0.8,
                    _ => 0.0,
                };
                if over > 0.0 {
                    fill(rgba(palette.ink, over))?;
                }
                let ink = if key.on { palette.accent } else { palette.ink };
                let brush = target.CreateSolidColorBrush(&rgba(ink, 1.0), None)?;
                let (layout, w, h) = self.glyph(key.glyph, if key.large { 20.0 } else { 16.0 } * scale)?;
                let (x, y) = ((rect.left + rect.right - w) / 2.0, (rect.top + rect.bottom - h) / 2.0);
                text_at(&target, &layout, x.round(), y.round(), &brush);
            }
            target.EndDraw(None, None)?;
            let _ = GdiFlush();
        }
        if solid {
            touchable(sheet.pixels());
        }
        Ok(sheet)
    }

    /// The twig between two cards, thin and thinner towards `to`, and where it
    /// is on the screen; none when they are too near each other.
    pub fn twig(&self, from: &RECT, to: &RECT, palette: &Palette, scale: f32) -> Result<Option<(Sheet, POINT)>> {
        let Some(twig) = Twig::between(from, to, scale) else { return Ok(None) };
        let pad = (3.0 * scale).ceil();
        let (left, top) = (twig.start.0.min(twig.end.0) - pad, twig.start.1.min(twig.end.1) - pad);
        let (right, bottom) = (twig.start.0.max(twig.end.0) + pad, twig.start.1.max(twig.end.1) + pad);
        let mut sheet = Sheet::new((right - left).ceil() as i32, (bottom - top).ceil() as i32)?;
        let target = self.target(&sheet)?;
        let at = |(x, y): (f32, f32)| Vector2 { X: x - left, Y: y - top };
        let across = |by: f32| move |(x, y): (f32, f32)| if twig.upright { (x + by, y) } else { (x, y + by) };
        let ([a, b], (start, end)) = (twig.bends(), (twig.start, twig.end));
        let curve = |a: (f32, f32), b: (f32, f32), end: (f32, f32)| D2D1_BEZIER_SEGMENT {
            point1: at(a),
            point2: at(b),
            point3: at(end),
        };
        // SAFETY: as in `picture`.
        unsafe {
            let shape = self.d2d.CreatePathGeometry()?;
            let sink = shape.Open()?;
            let (thick, thin) = (1.5 * scale, 0.6 * scale);
            sink.BeginFigure(at(across(-thick)(start)), D2D1_FIGURE_BEGIN_FILLED);
            sink.AddBezier(&curve(across(-thick)(a), across(-thin)(b), across(-thin)(end)));
            sink.AddLine(at(across(thin)(end)));
            sink.AddBezier(&curve(across(thin)(b), across(thick)(a), across(thick)(start)));
            sink.EndFigure(D2D1_FIGURE_END_CLOSED);
            sink.Close()?;
            target.BeginDraw();
            target.Clear(None);
            // On a ground as light, or as dark, as the twig its rim still shows.
            let rim = target.CreateSolidColorBrush(&rgba(palette.rim(), 0.35), None)?;
            target.DrawGeometry(&shape, &rim, 1.5 * scale, None);
            let brush = target.CreateSolidColorBrush(&rgba(palette.ink, if palette.contrast { 1.0 } else { 0.7 }), None)?;
            target.FillGeometry(&shape, &brush, None);
            target.EndDraw(None, None)?;
            let _ = GdiFlush();
        }
        let (width, height) = (sheet.width as usize, sheet.height as usize);
        let (length, fade) = (if twig.upright { height } else { width } as f32, 12.0 * scale);
        for (index, pixel) in sheet.pixels().iter_mut().enumerate().filter(|(_, pixel)| **pixel != 0) {
            let along = if twig.upright { index / width } else { index % width } as f32 - pad;
            let keep = (along.min(length - 2.0 * pad - along) / fade).clamp(0.0, 1.0);
            *pixel = u32::from_le_bytes(pixel.to_le_bytes().map(|part| (f32::from(part) * keep) as u8));
        }
        Ok(Some((sheet, POINT { x: left as i32, y: top as i32 })))
    }

    unsafe fn plate(
        &self,
        target: &ID2D1DCRenderTarget,
        width: i32,
        height: i32,
        palette: &Palette,
        scale: f32,
    ) -> Result<()> {
        let rect = D2D_RECT_F { left: 0.0, top: 0.0, right: width as f32, bottom: height as f32 };
        let round = D2D1_ROUNDED_RECT { rect, radiusX: 8.0 * scale, radiusY: 8.0 * scale };
        let alpha = if palette.contrast { 1.0 } else { 0.94 };
        // SAFETY: between the caller's `BeginDraw` and `EndDraw`.
        unsafe {
            target.FillRoundedRectangle(&round, &target.CreateSolidColorBrush(&rgba(palette.solid, alpha), None)?);
        }
        Ok(())
    }

    fn glyph(&self, code: u16, size: f32) -> Result<(IDWriteTextLayout, f32, f32)> {
        let fluent = self.installed().is_some_and(|fonts| self.has(&fonts, "Segoe Fluent Icons", ""));
        let family = if fluent { w!("Segoe Fluent Icons") } else { w!("Segoe MDL2 Assets") };
        // SAFETY: as in `format`.
        unsafe {
            let format = self.dwrite.CreateTextFormat(
                family,
                None,
                DWRITE_FONT_WEIGHT_NORMAL,
                DWRITE_FONT_STYLE_NORMAL,
                DWRITE_FONT_STRETCH_NORMAL,
                size,
                w!(""),
            )?;
            let layout = self.dwrite.CreateTextLayout(&[code], &format, 256.0, 256.0)?;
            let mut metrics = DWRITE_TEXT_METRICS::default();
            layout.GetMetrics(&mut metrics)?;
            Ok((layout, metrics.widthIncludingTrailingWhitespace, metrics.height))
        }
    }
}

fn text_at(target: &ID2D1DCRenderTarget, layout: &IDWriteTextLayout, x: f32, y: f32, brush: &ID2D1SolidColorBrush) {
    // SAFETY: called while the target draws.
    unsafe { target.DrawTextLayout(Vector2 { X: x, Y: y }, layout, brush, D2D1_DRAW_TEXT_OPTIONS_NONE) };
}

/// Where the character at `unit` starts and ends.
fn edge(layout: &IDWriteTextLayout, unit: u32) -> Result<(f32, f32)> {
    let (mut x, mut y) = (0.0, 0.0);
    let mut metrics = DWRITE_HIT_TEST_METRICS::default();
    // SAFETY: fills the locals.
    unsafe { layout.HitTestTextPosition(unit, false, &mut x, &mut y, &mut metrics)? };
    Ok((x, x + metrics.width))
}

/// A layered window lets the pointer through where it shows nothing at all;
/// this much no one sees.
fn touchable(pixels: &mut [u32]) {
    for pixel in pixels.iter_mut().filter(|pixel| **pixel >> 24 == 0) {
        *pixel = 0x0100_0000;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_twig_runs_between_the_nearest_edges_and_not_through_a_card() {
        let lyrics = RECT { left: 600, top: 800, right: 1200, bottom: 900 };
        let above = RECT { left: 760, top: 400, right: 1040, bottom: 716 };
        let twig = Twig::between(&lyrics, &above, 1.0).unwrap();
        assert_eq!((twig.start.1, twig.end.1, twig.upright), (788.0, 728.0, true));
        assert!(twig.start.0 < 900.0 && twig.end.0 > 900.0);
        let side = RECT { left: 1284, top: 700, right: 1572, bottom: 1000 };
        let twig = Twig::between(&lyrics, &side, 1.0).unwrap();
        assert_eq!((twig.start.0, twig.end.0, twig.upright), (1212.0, 1272.0, false));
        assert_eq!(Twig::between(&lyrics, &lyrics, 1.0), None);
        assert_eq!(Twig::between(&lyrics, &RECT { left: 1210, ..side }, 1.0), None);
    }
}
