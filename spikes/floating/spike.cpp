// Can WinUI 3 content float over a blurred ground whose edge fades out?
#include "pch.h"

namespace xaml = winrt::Microsoft::UI::Xaml;
namespace wuc = winrt::Windows::UI::Composition;
namespace fx = winrt::Windows::Graphics::Effects;
using winrt::Windows::Foundation::Numerics::float2;
using winrt::Windows::Foundation::Numerics::float3;
using winrt::Windows::Foundation::IPropertyValue;
using winrt::Windows::Foundation::PropertyValue;

static FILE* logFile = nullptr;
static void Say(char const* format, ...) {
    va_list args; va_start(args, format);
    vfprintf(logFile, format, args); va_end(args);
    fputc('\n', logFile); fflush(logFile);
}
static std::wstring mode = L"all", wallPath, outName = L"shot";
static bool light = false;
static int seconds = 0, pace = 0;

// --- Effects the compositor runs ------------------------------------------------
struct Effect : winrt::implements<Effect, fx::IGraphicsEffect, fx::IGraphicsEffectSource, ABI::Windows::Graphics::Effects::IGraphicsEffectD2D1Interop> {
    GUID id; std::vector<winrt::Windows::Foundation::IInspectable> values; fx::IGraphicsEffectSource source; winrt::hstring name;
    Effect(GUID const& i, std::vector<winrt::Windows::Foundation::IInspectable> v, fx::IGraphicsEffectSource const& s) : id(i), values(std::move(v)), source(s) {}
    winrt::hstring Name() { return name; }
    void Name(winrt::hstring const& n) { name = n; }
    HRESULT STDMETHODCALLTYPE GetEffectId(GUID* out) noexcept override { *out = id; return S_OK; }
    HRESULT STDMETHODCALLTYPE GetNamedPropertyMapping(LPCWSTR, UINT*, ABI::Windows::Graphics::Effects::GRAPHICS_EFFECT_PROPERTY_MAPPING*) noexcept override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetPropertyCount(UINT* out) noexcept override { *out = UINT(values.size()); return S_OK; }
    HRESULT STDMETHODCALLTYPE GetProperty(UINT index, ABI::Windows::Foundation::IPropertyValue** out) noexcept override {
        if (index >= values.size()) return E_BOUNDS;
        return values[index].as(__uuidof(ABI::Windows::Foundation::IPropertyValue), reinterpret_cast<void**>(out)), S_OK;
    }
    HRESULT STDMETHODCALLTYPE GetSource(UINT index, ABI::Windows::Graphics::Effects::IGraphicsEffectSource** out) noexcept override {
        if (index) return E_BOUNDS;
        return source.as(__uuidof(ABI::Windows::Graphics::Effects::IGraphicsEffectSource), reinterpret_cast<void**>(out)), S_OK;
    }
    HRESULT STDMETHODCALLTYPE GetSourceCount(UINT* out) noexcept override { *out = 1; return S_OK; }
};

static wuc::Compositor compositor{nullptr};
static winrt::Windows::System::DispatcherQueueController queue{nullptr};

static wuc::Compositor const& Comp() {
    if (!compositor) {
        DispatcherQueueOptions options{sizeof options, DQTYPE_THREAD_CURRENT, DQTAT_COM_NONE};
        winrt::check_hresult(CreateDispatcherQueueController(options, reinterpret_cast<ABI::Windows::System::IDispatcherQueueController**>(winrt::put_abi(queue))));
        compositor = wuc::Compositor();
    }
    return compositor;
}

// --- The soft edge ----------------------------------------------------------------
static void Stops(wuc::CompositionColorGradientStopCollection const& list) {
    for (int step = 0; step <= 8; ++step) {
        float t = step / 8.0f, alpha = 1.0f - t * t * (3.0f - 2.0f * t);
        list.Append(Comp().CreateColorGradientStop(t, {uint8_t(std::lround(alpha * 255)), 255, 255, 255}));
    }
}
static wuc::CompositionBrush Feather(float2 size, float clear, float solid) {
    auto c = Comp();
    float f = solid - clear, right = size.x - solid, bottom = size.y - solid, w = right - solid, h = bottom - solid;
    auto all = c.CreateContainerVisual();
    auto add = [&](float x, float y, float cx, float cy, wuc::CompositionBrush const& brush) {
        auto part = c.CreateSpriteVisual(); part.Offset({x, y, 0}); part.Size({cx, cy}); part.Brush(brush); all.Children().InsertAtTop(part);
    };
    auto corner = [&](float x, float y) { auto b = c.CreateRadialGradientBrush(); b.EllipseCenter({x, y}); b.EllipseRadius({1, 1}); Stops(b.ColorStops()); return b; };
    auto edge = [&](float2 from, float2 to) { auto b = c.CreateLinearGradientBrush(); b.StartPoint(from); b.EndPoint(to); Stops(b.ColorStops()); return b; };
    add(clear, clear, f, f, corner(1, 1)); add(right, clear, f, f, corner(0, 1)); add(clear, bottom, f, f, corner(1, 0)); add(right, bottom, f, f, corner(0, 0));
    add(solid, clear, w, f, edge({0, 1}, {0, 0})); add(solid, bottom, w, f, edge({0, 0}, {0, 1}));
    add(clear, solid, f, h, edge({1, 0}, {0, 0})); add(right, solid, f, h, edge({0, 0}, {1, 0}));
    add(solid, solid, w, h, c.CreateColorBrush({255, 255, 255, 255}));
    auto surface = c.CreateVisualSurface(); surface.SourceVisual(all); surface.SourceSize(size);
    auto brush = c.CreateSurfaceBrush(surface); brush.Stretch(wuc::CompositionStretch::Fill);
    return brush;
}

static wuc::CompositionMaskBrush Masked(wuc::CompositionBrush const& source, wuc::CompositionBrush const& mask) {
    auto b = Comp().CreateMaskBrush(); b.Source(source); b.Mask(mask); return b;
}
static winrt::Windows::UI::Color Tint() { return light ? winrt::Windows::UI::Color{158, 250, 251, 253} : winrt::Windows::UI::Color{140, 16, 19, 25}; }

/// The tint and the blur flattened: tint * a + blur * (1 - a), all of it as D2D effects.
struct Mix : winrt::implements<Mix, fx::IGraphicsEffect, fx::IGraphicsEffectSource, ABI::Windows::Graphics::Effects::IGraphicsEffectD2D1Interop> {
    fx::IGraphicsEffectSource under, over;
    Mix(fx::IGraphicsEffectSource const& u, fx::IGraphicsEffectSource const& o) : under(u), over(o) {}
    winrt::hstring Name() { return {}; }
    void Name(winrt::hstring const&) {}
    HRESULT STDMETHODCALLTYPE GetEffectId(GUID* out) noexcept override { *out = CLSID_D2D1Composite; return S_OK; }
    HRESULT STDMETHODCALLTYPE GetNamedPropertyMapping(LPCWSTR, UINT*, ABI::Windows::Graphics::Effects::GRAPHICS_EFFECT_PROPERTY_MAPPING*) noexcept override { return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetPropertyCount(UINT* out) noexcept override { *out = 1; return S_OK; }
    HRESULT STDMETHODCALLTYPE GetProperty(UINT, ABI::Windows::Foundation::IPropertyValue** out) noexcept override {
        return PropertyValue::CreateUInt32(D2D1_COMPOSITE_MODE_SOURCE_OVER).as(__uuidof(ABI::Windows::Foundation::IPropertyValue), reinterpret_cast<void**>(out)), S_OK;
    }
    HRESULT STDMETHODCALLTYPE GetSource(UINT index, ABI::Windows::Graphics::Effects::IGraphicsEffectSource** out) noexcept override {
        auto& s = index ? over : under;
        return s.as(__uuidof(ABI::Windows::Graphics::Effects::IGraphicsEffectSource), reinterpret_cast<void**>(out)), S_OK;
    }
    HRESULT STDMETHODCALLTYPE GetSourceCount(UINT* out) noexcept override { *out = 2; return S_OK; }
};
static wuc::CompositionBrush Tinted() {
    auto single = [](float v) { return PropertyValue::CreateSingle(v); };
    auto number = [](uint32_t v) { return PropertyValue::CreateUInt32(v); };
    using List = std::vector<winrt::Windows::Foundation::IInspectable>;
    fx::IGraphicsEffectSource source = wuc::CompositionEffectSourceParameter(L"backdrop");
    auto blur = winrt::make<Effect>(CLSID_D2D1GaussianBlur, List{single(26), number(1), number(1)}, source).as<fx::IGraphicsEffectSource>();
    auto vivid = winrt::make<Effect>(CLSID_D2D1Saturation, List{single(light ? 1.5f : 1.7f)}, blur).as<fx::IGraphicsEffectSource>();
    auto exposed = winrt::make<Effect>(CLSID_D2D1Exposure, List{single(light ? 0.05f : -1.0f)}, vivid).as<fx::IGraphicsEffectSource>();
    fx::IGraphicsEffectSource tint = wuc::CompositionEffectSourceParameter(L"tint");
    auto mix = winrt::make<Mix>(exposed, tint);
    auto brush = Comp().CreateEffectFactory(mix.as<fx::IGraphicsEffect>()).CreateBrush();
    brush.SetSourceParameter(L"backdrop", Comp().CreateHostBackdropBrush());
    brush.SetSourceParameter(L"tint", Comp().CreateColorBrush(Tint()));
    return brush;
}

// --- Windows ------------------------------------------------------------------------
static HWND stage = nullptr;
static HBITMAP wall = nullptr;
static LRESULT CALLBACK StageProc(HWND hwnd, UINT message, WPARAM w, LPARAM l) {
    if (message != WM_PAINT) return DefWindowProcW(hwnd, message, w, l);
    PAINTSTRUCT ps; HDC dc = BeginPaint(hwnd, &ps); RECT area; GetClientRect(hwnd, &area);
    if (wall) {
        HDC m = CreateCompatibleDC(dc); auto old = SelectObject(m, wall); BitBlt(dc, 0, 0, area.right, area.bottom, m, 0, 0, SRCCOPY); SelectObject(m, old); DeleteDC(m);
    } else {
        for (int x = 0, i = 0; x < area.right; x += 24, ++i) {
            COLORREF warm[4] = {0xf0f0f0, 0x202020, 0x3090f0, 0x3060d0}, cold[4] = {0xf0f0f0, 0x202020, 0xf09030, 0xa05020};
            HBRUSH b = CreateSolidBrush((x / 200) % 2 ? cold[i % 4] : warm[i % 4]); RECT r{x, 0, x + 24, area.bottom}; FillRect(dc, &r, b); DeleteObject(b);
        }
    }
    EndPaint(hwnd, &ps); return 0;
}
static constexpr int kStageW = 1280, kStageH = 640;
static void OpenStage() {
    WNDCLASSW c{}; c.lpfnWndProc = StageProc; c.hInstance = GetModuleHandleW(nullptr); c.lpszClassName = L"oko-spike-stage"; RegisterClassW(&c);
    if (!wallPath.empty()) wall = HBITMAP(LoadImageW(nullptr, wallPath.c_str(), IMAGE_BITMAP, 0, 0, LR_LOADFROMFILE | LR_CREATEDIBSECTION));
    int x = (GetSystemMetrics(SM_CXSCREEN) - kStageW) / 2, y = (GetSystemMetrics(SM_CYSCREEN) - kStageH) / 2;
    stage = CreateWindowExW(WS_EX_TOPMOST | WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW, c.lpszClassName, L"okoPlayer spike", WS_POPUP, x, y, kStageW, kStageH, nullptr, nullptr, c.hInstance, nullptr);
    ShowWindow(stage, SW_SHOWNOACTIVATE); UpdateWindow(stage);
}

static void HostBackdrop(HWND hwnd) { BOOL on = TRUE; winrt::check_hresult(DwmSetWindowAttribute(hwnd, DWMWA_USE_HOSTBACKDROPBRUSH, &on, sizeof on)); }

/// The way WinUI windows become see-through: the brush below the content, and no
/// opaque ground from the window itself.
struct BrushBackdrop : xaml::Media::SystemBackdropT<BrushBackdrop> {
    std::function<wuc::CompositionBrush()> make;
    explicit BrushBackdrop(std::function<wuc::CompositionBrush()> m) : make(std::move(m)) {}
    void OnTargetConnected(winrt::Microsoft::UI::Composition::ICompositionSupportsSystemBackdrop const& target, xaml::XamlRoot const&) { target.SystemBackdrop(make()); }
    void OnTargetDisconnected(winrt::Microsoft::UI::Composition::ICompositionSupportsSystemBackdrop const& target) { target.SystemBackdrop(nullptr); }
};

struct SteadyAcrylic : xaml::Media::SystemBackdropT<SteadyAcrylic> {
    winrt::Microsoft::UI::Composition::SystemBackdrops::DesktopAcrylicController controller{nullptr};
    winrt::Microsoft::UI::Composition::SystemBackdrops::SystemBackdropConfiguration config{nullptr};
    void OnTargetConnected(winrt::Microsoft::UI::Composition::ICompositionSupportsSystemBackdrop const& target, xaml::XamlRoot const&) {
        config = {}; config.IsInputActive(true);
        config.Theme(light ? winrt::Microsoft::UI::Composition::SystemBackdrops::SystemBackdropTheme::Light : winrt::Microsoft::UI::Composition::SystemBackdrops::SystemBackdropTheme::Dark);
        controller = {}; controller.SetSystemBackdropConfiguration(config); controller.AddSystemBackdropTarget(target);
    }
    void OnTargetDisconnected(winrt::Microsoft::UI::Composition::ICompositionSupportsSystemBackdrop const& target) { if (controller) { controller.RemoveSystemBackdropTarget(target); controller.Close(); controller = nullptr; } }
};

static WNDPROC original = nullptr;
static HWND followed = nullptr, follower = nullptr;
static wuc::CompositionMaskBrush layerMask{nullptr}, ownMask{nullptr};
static int pad = 40;
static LRESULT CALLBACK Clear(HWND hwnd, UINT message, WPARAM w, LPARAM l) {
    if (message == WM_ERASEBKGND) { RECT r; GetClientRect(hwnd, &r); FillRect(HDC(w), &r, HBRUSH(GetStockObject(BLACK_BRUSH))); return 1; }
    if (message == WM_WINDOWPOSCHANGED && hwnd == followed && follower) {
        auto p = reinterpret_cast<WINDOWPOS*>(l);
        if (!(p->flags & SWP_NOMOVE)) SetWindowPos(follower, nullptr, p->x - pad, p->y - pad, 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
    }
    return CallWindowProcW(original, hwnd, message, w, l);
}

static wchar_t const* kCard = LR"(
<Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" RequestedTheme="THEME" Background="Transparent" Padding="PAD">
  <Grid Padding="16,12" RowDefinitions="96,*" >
    <Grid ColumnDefinitions="96,*" ColumnSpacing="12">
      <Border CornerRadius="8" Background="#0E2A3E"><Grid><Rectangle Height="20" VerticalAlignment="Center" Fill="#E9A15B"/><Ellipse Width="22" Height="22" Margin="30,-26,0,0" Fill="#FFE2B0"/></Grid></Border>
      <Grid Grid.Column="1" RowDefinitions="*,36">
        <StackPanel><TextBlock x:Name="Title" Text="夜航" FontSize="16" FontWeight="Bold"/><TextBlock Text="NAME" FontSize="13" Foreground="{ThemeResource TextFillColorSecondaryBrush}"/></StackPanel>
        <Grid Grid.Row="1" ColumnDefinitions="*,*,*,*,*">
          <Grid.Resources><Style TargetType="Button" BasedOn="{StaticResource DefaultButtonStyle}"><Setter Property="Background" Value="Transparent"/><Setter Property="BorderThickness" Value="0"/><Setter Property="Width" Value="32"/><Setter Property="Height" Value="32"/><Setter Property="Padding" Value="0"/><Setter Property="HorizontalAlignment" Value="Center"/></Style></Grid.Resources>
          <Button><FontIcon Glyph="&#xEB52;" FontSize="16" Foreground="{ThemeResource AccentTextFillColorPrimaryBrush}"/></Button>
          <Button Grid.Column="1"><FontIcon Glyph="&#xE892;" FontSize="16"/></Button>
          <Button x:Name="Play" Grid.Column="2" Width="36" Height="36" CornerRadius="18" Style="{StaticResource AccentButtonStyle}" Padding="0" HorizontalAlignment="Center"><FontIcon Glyph="&#xE769;" FontSize="16"/></Button>
          <Button Grid.Column="3"><FontIcon Glyph="&#xE893;" FontSize="16"/></Button>
          <Button Grid.Column="4"><FontIcon Glyph="&#xE8FD;" FontSize="16"/></Button>
        </Grid>
      </Grid>
    </Grid>
    <Grid Grid.Row="1" ColumnDefinitions="Auto,*,Auto" ColumnSpacing="8" VerticalAlignment="Center" Margin="0,4,0,-8"><TextBlock Text="1:41" FontSize="12" VerticalAlignment="Center"/><Slider Grid.Column="1" Value="39" VerticalAlignment="Center"/><TextBlock Grid.Column="2" Text="4:18" FontSize="12" VerticalAlignment="Center"/></Grid>
  </Grid>
</Grid>)";

struct Card { std::string name; xaml::Window window{nullptr}; HWND hwnd{}; int x{}, y{}; int inset{}; bool pressed{}; };
static std::vector<Card*> cards;
static std::vector<HWND> keepLayers;
static std::vector<winrt::Windows::Foundation::IInspectable> keep;

static Card* Open(char const* name, wchar_t const* label, int x, int y, int inset, winrt::Windows::Foundation::IInspectable const& backdrop) {
    auto card = new Card{name}; card->x = x; card->y = y; card->inset = inset;
    std::wstring text = kCard;
    auto put = [&](std::wstring const& from, std::wstring const& to) { for (size_t at; (at = text.find(from)) != std::wstring::npos;) text.replace(at, from.size(), to); };
    put(L"THEME", light ? L"Light" : L"Dark"); put(L"PAD", std::to_wstring(inset)); put(L"NAME", label);
    auto root = xaml::Markup::XamlReader::Load(text).as<xaml::FrameworkElement>();
    xaml::Window window; card->window = window; window.Content(root); window.Title(L"okoPlayer spike");
    winrt::check_hresult(window.as<IWindowNative>()->get_WindowHandle(&card->hwnd));
    auto presenter = window.AppWindow().Presenter().as<winrt::Microsoft::UI::Windowing::OverlappedPresenter>();
    presenter.SetBorderAndTitleBar(false, false); presenter.IsResizable(false); presenter.IsAlwaysOnTop(true);
    SetWindowLongPtrW(card->hwnd, GWL_EXSTYLE, GetWindowLongPtrW(card->hwnd, GWL_EXSTYLE) | WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW);
    LONG_PTR style = GetWindowLongPtrW(card->hwnd, GWL_STYLE); SetWindowLongPtrW(card->hwnd, GWL_STYLE, (style & ~(WS_CAPTION | WS_THICKFRAME)) | WS_POPUP);
    if (inset || name == std::string("two")) {
        DWORD corner = DWMWCP_DONOTROUND; DwmSetWindowAttribute(card->hwnd, DWMWA_WINDOW_CORNER_PREFERENCE, &corner, sizeof corner);
        COLORREF none = DWMWA_COLOR_NONE; DwmSetWindowAttribute(card->hwnd, DWMWA_BORDER_COLOR, &none, sizeof none);
        original = reinterpret_cast<WNDPROC>(SetWindowLongPtrW(card->hwnd, GWLP_WNDPROC, reinterpret_cast<LONG_PTR>(Clear)));
        MARGINS margins{}; DwmExtendFrameIntoClientArea(card->hwnd, &margins);
        HRGN empty = CreateRectRgn(-2, -2, -1, -1); DWM_BLURBEHIND blur{DWM_BB_ENABLE | DWM_BB_BLURREGION, TRUE, empty, FALSE}; DwmEnableBlurBehindWindow(card->hwnd, &blur); DeleteObject(empty);
    } else { DWORD corner = DWMWCP_ROUND; DwmSetWindowAttribute(card->hwnd, DWMWA_WINDOW_CORNER_PREFERENCE, &corner, sizeof corner); }
    if (inset) HostBackdrop(card->hwnd);
    window.SystemBackdrop(backdrop.as<xaml::Media::SystemBackdrop>());
    RECT s; GetWindowRect(stage, &s);
    SetWindowPos(card->hwnd, HWND_TOPMOST, s.left + x - inset, s.top + y - inset, 320 + 2 * inset, 144 + 2 * inset, SWP_NOACTIVATE | SWP_FRAMECHANGED);
    window.AppWindow().Show(false);
    root.as<xaml::Controls::Grid>().FindName(L"Play").as<xaml::Controls::Button>().Click([card](auto&&, auto&&) { card->pressed = true; });
    cards.push_back(card);
    return card;
}

/// The ground of the two-window way: takes no clicks, shows no content.
static HWND Layer(int x, int y, int w, int h) {
    WNDCLASSW c{}; c.lpfnWndProc = DefWindowProcW; c.hInstance = GetModuleHandleW(nullptr); c.lpszClassName = L"oko-spike-layer"; RegisterClassW(&c);
    HWND hwnd = CreateWindowExW(WS_EX_TOPMOST | WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW | WS_EX_NOREDIRECTIONBITMAP | WS_EX_TRANSPARENT | WS_EX_LAYERED, c.lpszClassName, L"okoPlayer spike", WS_POPUP, x, y, w, h, nullptr, nullptr, c.hInstance, nullptr);
    SetLayeredWindowAttributes(hwnd, 0, 255, LWA_ALPHA);
    HostBackdrop(hwnd);
    auto interop = Comp().as<ABI::Windows::UI::Composition::Desktop::ICompositorDesktopInterop>();
    wuc::Desktop::DesktopWindowTarget target{nullptr};
    winrt::check_hresult(interop->CreateDesktopWindowTarget(hwnd, FALSE, reinterpret_cast<ABI::Windows::UI::Composition::Desktop::IDesktopWindowTarget**>(winrt::put_abi(target))));
    auto root = Comp().CreateSpriteVisual(); root.RelativeSizeAdjustment({1, 1}); auto mask = Masked(Tinted(), Feather({float(w), float(h)}, 6, 54)); if (!layerMask) layerMask = mask; root.Brush(mask);
    target.Root(root); keep.push_back(target); keep.push_back(root);
    ShowWindow(hwnd, SW_SHOWNOACTIVATE);
    return hwnd;
}

/// Lyrics the way the app draws them today: a layered window with its own alpha.
static HWND lyrics = nullptr;
static HWND Lyrics(HWND ground, int x, int y, int w, int h) {
    HWND hwnd = CreateWindowExW(WS_EX_TOPMOST | WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW | WS_EX_LAYERED, L"oko-spike-layer", L"okoPlayer spike", WS_POPUP, x, y, w, h, ground, nullptr, GetModuleHandleW(nullptr), nullptr);
    HDC screen = GetDC(nullptr), dc = CreateCompatibleDC(screen);
    BITMAPINFO info{}; info.bmiHeader = {sizeof(BITMAPINFOHEADER), w, -h, 1, 32, BI_RGB}; uint32_t* px = nullptr;
    HBITMAP bitmap = CreateDIBSection(screen, &info, DIB_RGB_COLORS, reinterpret_cast<void**>(&px), nullptr, 0); auto old = SelectObject(dc, bitmap);
    SetBkMode(dc, TRANSPARENT);
    auto line = [&](wchar_t const* text, int size, int weight, int top, int litChars, int dim) {
        HFONT font = CreateFontW(-size, 0, 0, 0, weight, 0, 0, 0, DEFAULT_CHARSET, 0, 0, ANTIALIASED_QUALITY, 0, L"Microsoft JhengHei UI"); auto was = SelectObject(dc, font);
        SIZE whole; int n = int(wcslen(text)); GetTextExtentPoint32W(dc, text, n, &whole); int left = (w - whole.cx) / 2;
        SetTextColor(dc, RGB(dim, dim, dim)); TextOutW(dc, left, top, text, n);
        if (litChars) { SetTextColor(dc, RGB(255, 255, 255)); TextOutW(dc, left, top, text, litChars); }
        SelectObject(dc, was); DeleteObject(font);
    };
    line(L"夜航的人不問終點", 28, 700, 12, 4, 150); line(L"只問還有多少星光", 16, 400, 56, 0, 215); GdiFlush();
    uint32_t ink = light ? 0x14171C : 0xF5F6F8;
    for (int i = 0; i < w * h; ++i) {
        uint32_t a = px[i] >> 8 & 0xff; auto part = [&](int shift) { return ((ink >> shift & 0xff) * a / 255) << shift; };
        px[i] = (a ? a : 1) << 24 | part(16) | part(8) | part(0);
    }
    POINT at{x, y}, from{}; SIZE size{w, h}; BLENDFUNCTION blend{AC_SRC_OVER, 0, 255, AC_SRC_ALPHA};
    winrt::check_bool(UpdateLayeredWindow(hwnd, screen, &at, &size, dc, &from, 0, &blend, ULW_ALPHA));
    ShowWindow(hwnd, SW_SHOWNOACTIVATE);
    SelectObject(dc, old); DeleteObject(bitmap); DeleteDC(dc); ReleaseDC(nullptr, screen); return hwnd;
}

// --- Looking at the result ---------------------------------------------------------
struct Shot { int w{}, h{}; std::vector<uint8_t> p; uint8_t const* at(int x, int y) const { return &p[(size_t(y) * w + x) * 4]; } };
static Shot Capture(int x, int y, int w, int h) {
    HDC screen = GetDC(nullptr), memory = CreateCompatibleDC(screen);
    BITMAPINFO info{}; info.bmiHeader = {sizeof(BITMAPINFOHEADER), w, -h, 1, 32, BI_RGB}; void* bits = nullptr;
    HBITMAP bitmap = CreateDIBSection(screen, &info, DIB_RGB_COLORS, &bits, nullptr, 0); auto old = SelectObject(memory, bitmap);
    BitBlt(memory, 0, 0, w, h, screen, x, y, SRCCOPY | CAPTUREBLT); GdiFlush();
    Shot s{w, h, {static_cast<uint8_t*>(bits), static_cast<uint8_t*>(bits) + size_t(w) * h * 4}};
    SelectObject(memory, old); DeleteObject(bitmap); DeleteDC(memory); ReleaseDC(nullptr, screen); return s;
}
static void Save(Shot const& s, std::wstring const& path) {
    FILE* f = _wfopen(path.c_str(), L"wb"); if (!f) return;
    BITMAPFILEHEADER a{0x4d42, DWORD(54 + s.p.size()), 0, 0, 54}; BITMAPINFOHEADER b{sizeof b, s.w, -s.h, 1, 32, BI_RGB, DWORD(s.p.size())};
    fwrite(&a, sizeof a, 1, f); fwrite(&b, sizeof b, 1, f); fwrite(s.p.data(), 1, s.p.size(), f); fclose(f);
}
static double Rough(Shot const& s, int x1, int x2, int y) { double sum = 0; for (int x = x1; x < x2; ++x) sum += std::abs(int(s.at(x + 1, y)[1]) - int(s.at(x, y)[1])); return sum / (x2 - x1); }
static std::string Owner(HWND hit) {
    HWND top = GetAncestor(hit, GA_ROOT);
    if (top == stage) return "what is behind";
    for (auto c : cards) if (c->hwnd == top) return "the card";
    return "another window";
}
static void Report() {
    RECT s; GetWindowRect(stage, &s);
    Shot shot = Capture(s.left, s.top, kStageW, kStageH); Save(shot, outName + L".bmp");
    Say("pattern: neighbours differ by %.2f", Rough(shot, 2, 60, 620));
    HWND front = GetForegroundWindow();
    if (lyrics) {
        auto who = [&](int x, int y) { HWND hit = WindowFromPoint({s.left + x, s.top + y}); return hit == lyrics ? "the lyrics" : hit == stage ? "what is behind" : "another window"; };
        auto line = [&](char const* state) { Say("[lyrics] %s: click on the line -> %s | 12px outside -> %s", state, who(920, 470), who(668, 470)); };
        line("free");
        LONG_PTR ex = GetWindowLongPtrW(lyrics, GWL_EXSTYLE); SetWindowLongPtrW(lyrics, GWL_EXSTYLE, ex | WS_EX_TRANSPARENT); line("locked");
        SetWindowLongPtrW(lyrics, GWL_EXSTYLE, ex); line("free again");
        Say("[lyrics] above its mist: %s", GetWindow(lyrics, GW_HWNDNEXT) == keepLayers.back() || GetWindow(lyrics, GW_OWNER) == keepLayers.back() ? "yes" : "no");
    }
    for (auto c : cards) {
        int row = c->y + 6;
        auto l = shot.at(c->x + 24, row), r = shot.at(c->x + 300, row);
        Say("[%s] focus=%s  under the card: neighbours differ by %.2f  left=%d,%d,%d right=%d,%d,%d", c->name.c_str(), front == c->hwnd ? "yes" : "no", Rough(shot, c->x + 24, c->x + 300, row), l[2], l[1], l[0], r[2], r[1], r[0]);
        std::string edge;
        for (int d = -36; d <= 12; d += 8) { char b[32]; snprintf(b, sizeof b, " %d:%.1f", -d, Rough(shot, c->x + 60, c->x + 260, c->y + d)); edge += b; }
        Say("[%s] roughness by distance outside the top edge:%s", c->name.c_str(), edge.c_str());
        auto who = [&](int x, int y) { return Owner(WindowFromPoint({s.left + x, s.top + y})); };
        Say("[%s] click middle -> %s | 12px outside -> %s | 60px outside -> %s", c->name.c_str(), who(c->x + 160, c->y + 72).c_str(), who(c->x - 12, c->y + 72).c_str(), who(c->x - 60, c->y + 72).c_str());
        auto play = c->window.Content().as<xaml::Controls::Grid>().FindName(L"Play").as<xaml::Controls::Button>();
        xaml::Automation::Peers::ButtonAutomationPeer peer(play); peer.Invoke();
    }
}
/// Moves the card like a drag does and looks how far the ground is from it in every frame.
static void MoveTest(Card* card) {
    RECT s; GetWindowRect(stage, &s);
    int worst = 0, late = 0, seen = 0; std::string offs;
    for (int i = 0; i < 90; ++i) {
        int dx = 60 + int(60 * std::sin(i * 0.28));
        SetWindowPos(card->hwnd, nullptr, s.left + card->x - card->inset + dx, s.top + card->y - card->inset, 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
        MSG m; while (PeekMessageW(&m, nullptr, 0, 0, PM_REMOVE)) { TranslateMessage(&m); DispatchMessageW(&m); }
        DwmFlush();
        // The cover is content; the middle of the darkened (or lightened) strip above it is ground.
        Shot row = Capture(s.left, s.top + card->y + 60, kStageW, 1), over = Capture(s.left, s.top + card->y - 4, kStageW, 1);
        int cover = -1; for (int x = std::max(1, card->x - 200); x < kStageW - 8 && cover < 0; ++x) { bool all = true; for (int k = 0; k < 8 && all; ++k) { auto p = row.at(x + k, 0); all = abs(p[2] - 0xE9) < 6 && abs(p[1] - 0xA1) < 6 && abs(p[0] - 0x5B) < 6; } if (all) cover = x; }
        if (cover < 0) continue;
        double best = 1e9; int at = 0;
        // On a plain wall the ground is where the row is darkest, weighted: take its centre of mass.
        double mass = 0, sum = 0; auto base = over.at(2, 0); (void)best;
        for (int x = std::max(0, card->x - 200); x < std::min(kStageW, card->x + 520); ++x) { auto p = over.at(x, 0); double d = std::abs(int(p[1]) - int(base[1])) > 6 ? 1 : 0; mass += d; sum += d * x; }
        if (mass < 100) continue; at = int(std::lround(sum / mass));
        int off = (at - 160) - (cover - 16); seen++; if (i % 6 == 0) offs += " " + std::to_string(off);
        if (std::abs(off) > 2) late++; if (std::abs(off) > std::abs(worst)) worst = off;
    }
    Say("[%s] moving: %d frames read, %d with the ground more than 2px away, worst %d px; every sixth:%s", card->name.c_str(), seen, late, worst, offs.c_str());
    SetWindowPos(card->hwnd, nullptr, s.left + card->x - card->inset, s.top + card->y - card->inset, 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
}

static void ResizeTest(Card* card) {
    RECT s; GetWindowRect(stage, &s);
    int sizes[3][2] = {{288, 432}, {256, 72}, {320, 144}}; int bare = 0, seen = 0;
    int px = card->x + 128, py = card->y + 2;
    Shot before = Capture(s.left, s.top, 4, 4); auto ground = before.at(1, 1);
    for (auto& size : sizes) {
        float2 full{float(size[0] + 2 * pad), float(size[1] + 2 * pad)};
        HDWP batch = BeginDeferWindowPos(2);
        batch = DeferWindowPos(batch, card->hwnd, nullptr, 0, 0, size[0] + 2 * card->inset, size[1] + 2 * card->inset, SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE);
        if (!card->inset) batch = DeferWindowPos(batch, follower, nullptr, 0, 0, int(full.x), int(full.y), SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE);
        EndDeferWindowPos(batch);
        (card->inset ? ownMask : layerMask).Mask(Feather(full, 6, 54));
        std::string trail;
        for (int i = 0; i < 30; ++i) {
            MSG m; while (PeekMessageW(&m, nullptr, 0, 0, PM_REMOVE)) { TranslateMessage(&m); DispatchMessageW(&m); }
            DwmFlush(); Shot dot = Capture(s.left + px, s.top + py, 1, 1); auto p = dot.at(0, 0); seen++;
            if (std::abs(int(p[1]) - int(ground[1])) < 8) bare++;
            if (i < 4 || i % 9 == 0) trail += " " + std::to_string(p[2]) + "," + std::to_string(p[1]) + "," + std::to_string(p[0]);
        }
        Say("[%s] %dx%d wall=%d,%d,%d seen:%s", card->name.c_str(), size[0], size[1], ground[2], ground[1], ground[0], trail.c_str());
        if (size[0] == 288) Save(Capture(s.left, s.top, kStageW, kStageH), outName + (card->inset ? L"-one-large.bmp" : L"-two-large.bmp"));
    }
    Say("[%s] three sizes: %d frames read, %d without the ground", card->name.c_str(), seen, bare);
}

struct App : xaml::ApplicationT<App, xaml::Markup::IXamlMetadataProvider> {
    xaml::XamlTypeInfo::XamlControlsXamlMetaDataProvider provider;
    winrt::Microsoft::UI::Dispatching::DispatcherQueueTimer timer{nullptr};
    winrt::Microsoft::UI::Dispatching::DispatcherQueueTimer lyric{nullptr};
    int step = 0, ticks = 0; double at = 0;
    App() { UnhandledException([](auto&&, xaml::UnhandledExceptionEventArgs const& a) { Say("unhandled 0x%08x %s", unsigned(a.Exception().value), winrt::to_string(a.Message()).c_str()); }); }
    void Guard(char const* what, std::function<void()> const& run) {
        try { run(); Say("%s: ok", what); } catch (winrt::hresult_error const& e) { Say("%s: failed 0x%08x %s", what, unsigned(e.code().value), winrt::to_string(e.message()).c_str()); }
    }
    void OnLaunched(xaml::LaunchActivatedEventArgs const&) {
        Resources().MergedDictionaries().Append(xaml::Controls::XamlControlsResources());
        OpenStage();
        bool all = mode == L"all";
        if (all || mode == L"one") Guard("one window, masked brush as its backdrop", [] {
            Open("one", L"單一視窗", 120, 100, 40, winrt::make<BrushBackdrop>([] { ownMask = Masked(Tinted(), Feather({400, 224}, 6, 54)); return wuc::CompositionBrush(ownMask); })); });
        if (all || mode == L"two") Guard("two windows, clear content over a mist layer", [] {
            RECT s; GetWindowRect(stage, &s);
            follower = Layer(s.left + 760 - pad, s.top + 100 - pad, 320 + 2 * pad, 144 + 2 * pad);
            auto card = Open("two", L"內容與霧分開", 760, 100, 0, winrt::make<BrushBackdrop>([] { return wuc::CompositionBrush(Comp().CreateColorBrush({0, 0, 0, 0})); }));
            followed = card->hwnd;
            SetWindowLongPtrW(card->hwnd, GWLP_HWNDPARENT, reinterpret_cast<LONG_PTR>(follower)); });
        if (all || mode == L"acrylic") Guard("acrylic, the fallback", [] {
            Open("acrylic", L"備案：Acrylic", 120, 400, 0, winrt::make<SteadyAcrylic>()); });
        if (pace && !cards.empty()) {
            auto title = cards[0]->window.Content().as<xaml::Controls::Grid>().FindName(L"Title").as<xaml::Controls::TextBlock>();
            title.Text(L"夜航的人不問終點");
            lyric = winrt::Microsoft::UI::Dispatching::DispatcherQueue::GetForCurrentThread().CreateTimer(); lyric.Interval(std::chrono::milliseconds(pace));
            lyric.Tick([this, title](auto&&, auto&&) { xaml::Media::RectangleGeometry g; g.Rect({0, 0, float(at = std::fmod(at + pace * 0.03, 130.0)), 30}); title.Clip(g); ++ticks; }); lyric.Start();
        }
        if (all || mode == L"lyrics") Guard("today's lyrics window over the same mist layer", [] {
            RECT s; GetWindowRect(stage, &s); int x = s.left + 680, y = s.top + 440;
            HWND ground = Layer(x - pad, y - pad, 480 + 2 * pad, 96 + 2 * pad); keepLayers.push_back(ground);
            lyrics = Lyrics(ground, x, y, 480, 96); });
        timer = winrt::Microsoft::UI::Dispatching::DispatcherQueue::GetForCurrentThread().CreateTimer();
        timer.Interval(std::chrono::milliseconds(1500));
        timer.Tick([this](auto&&, auto&&) { Next(); }); timer.Start();
    }
    void Next() {
        if (step == 0) { if (seconds) { step = 9; timer.Interval(std::chrono::seconds(seconds)); return; } Report(); }
        else if (step == 1) { timer.Stop(); for (auto c : cards) { Say("[%s] button pressed through automation: %s", c->name.c_str(), c->pressed ? "yes" : "no"); if (wall && c->name != "acrylic") { MoveTest(c); ResizeTest(c); } } step = 2; timer.Start(); return; }
        else { timer.Stop(); if (pace) Say("ticks %d in %d s", ticks, seconds); Say("done"); for (auto c : cards) c->window.Close(); if (lyrics) DestroyWindow(lyrics); for (HWND h : keepLayers) DestroyWindow(h); if (follower) DestroyWindow(follower); DestroyWindow(stage); Exit(); return; }
        step++;
    }
    xaml::Markup::IXamlType GetXamlType(winrt::Windows::UI::Xaml::Interop::TypeName const& t) { return provider.GetXamlType(t); }
    xaml::Markup::IXamlType GetXamlType(winrt::hstring const& n) { return provider.GetXamlType(n); }
    winrt::com_array<xaml::Markup::XmlnsDefinition> GetXmlnsDefinitions() { return provider.GetXmlnsDefinitions(); }
};

int wmain(int argc, wchar_t** argv) {
    for (int i = 1; i < argc; ++i) {
        std::wstring a = argv[i];
        if (a == L"--light") light = true;
        else if (a == L"--mode" && i + 1 < argc) mode = argv[++i];
        else if (a == L"--wall" && i + 1 < argc) wallPath = argv[++i];
        else if (a == L"--out" && i + 1 < argc) outName = argv[++i];
        else if (a == L"--pace" && i + 1 < argc) pace = _wtoi(argv[++i]);
        else if (a == L"--hold" && i + 1 < argc) seconds = _wtoi(argv[++i]);
    }
    _wfopen_s(&logFile, (outName + L".txt").c_str(), L"w"); if (!logFile) return 2;
    winrt::init_apartment(winrt::apartment_type::single_threaded);
    PACKAGE_VERSION least{}; least.Major = 2;
    HRESULT found = MddBootstrapInitialize2(0x00020000, L"", least, MddBootstrapInitializeOptions_None);
    if (FAILED(found)) { Say("no runtime 0x%08x", unsigned(found)); return 1; }
    xaml::Application::Start([](auto&&) { winrt::make<App>(); });
    MddBootstrapShutdown();
    return 0;
}
