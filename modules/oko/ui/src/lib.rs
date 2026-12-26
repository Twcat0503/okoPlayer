//! The settings of okoPlayer's own additions, among those of the core.

use bern::prelude::*;
use enji_protocol::enji::{self, DesktopLyricValue};
use oko_protocol::oko;

/// The quality of downloads and the sound output, below the quality of
/// playing.
#[component]
pub fn sound_settings(oko: oko::Client) -> impl View {
    ui! {
        if !window.watch {
            Column(gap: 0) {
                Watch(value: true) => oko.load_outputs()
                Column(padding_x: 16) { Divider }
                Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                    Column(width: 22, align: center) {
                        Stack(variant: quiet) {
                            Label(title: tr! { "zh-Hans" => "下载音质", "zh-Hant" => "下載音質", "en" => "Download Quality" }, icon: "arrow.down.circle", display: icon, font_size: 15)
                        }
                    }
                    Text(content: tr! { "zh-Hans" => "下载音质", "zh-Hant" => "下載音質", "en" => "Download Quality" })
                    Spacer
                    Picker(id: download_quality, label: tr! { "zh-Hans" => "下载音质", "zh-Hant" => "下載音質", "en" => "Download Quality" }, label_hidden: true, selected: oko.download_quality, style: menu) => oko.set_download_quality(oko.download_quality)
                }
                if oko.output_supported {
                    Column(padding_x: 16) { Divider }
                    Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                        Column(width: 22, align: center) {
                            Stack(variant: quiet) {
                                Label(title: tr! { "zh-Hans" => "输出设备", "zh-Hant" => "輸出裝置", "en" => "Output Device" }, icon: "hifispeaker", display: icon, font_size: 15)
                            }
                        }
                        Column(gap: 2, align: leading) {
                            Text(content: tr! { "zh-Hans" => "输出设备", "zh-Hant" => "輸出裝置", "en" => "Output Device" })
                            if oko.output_missing {
                                Text(content: tr! { "zh-Hans" => "未连接，暂时使用系统默认的设备", "zh-Hant" => "未連接，暫時使用系統預設的裝置", "en" => "Not connected; using the system's default for now" }, style: caption, emphasis: secondary)
                            }
                        }
                        Spacer
                        Picker(id: output_device, label: tr! { "zh-Hans" => "输出设备", "zh-Hant" => "輸出裝置", "en" => "Output Device" }, label_hidden: true, selected: oko.output, items: oko.outputs, key: id, item_label: name, style: menu) => oko.set_output(oko.output)
                    }
                }
            }
        }
    }
}

/// How the desktop lyrics look and behave where they float on a mist, on the
/// page of their settings.
#[component]
pub fn floating_settings(app: enji::Client, oko: oko::Client) -> impl View {
    ui! {
        if oko.mist_supported {
            Column(gap: 20) {
                Stack(variant: card) {
                    Column(gap: 0) {
                        Column(gap: 6, padding_x: 16, padding_y: 12) {
                            Text(content: tr! { "zh-Hans" => "主行字号：{size}", "zh-Hant" => "主要歌詞大小：{size}", "en" => "Primary text size: {size}"; size: app.desktop_style.primary_size })
                            Slider(id: floating_primary_size, label: tr! { "zh-Hans" => "主行字号", "zh-Hant" => "主要歌詞大小", "en" => "Primary text size" }, label_hidden: true, continuous: true, current: app.desktop_style.primary_size, min: 10, max: 72, step: 1) => app.set_desktop_lyric_value(DesktopLyricValue::PrimarySize, app.desktop_style.primary_size)
                        }
                        Column(padding_x: 16) { Divider }
                        Column(gap: 6, padding_x: 16, padding_y: 12) {
                            Text(content: tr! { "zh-Hans" => "副行字号：{size}", "zh-Hant" => "次要歌詞大小：{size}", "en" => "Secondary text size: {size}"; size: app.desktop_style.secondary_size })
                            Slider(id: floating_secondary_size, label: tr! { "zh-Hans" => "副行字号", "zh-Hant" => "次要歌詞大小", "en" => "Secondary text size" }, label_hidden: true, continuous: true, current: app.desktop_style.secondary_size, min: 10, max: 72, step: 1) => app.set_desktop_lyric_value(DesktopLyricValue::SecondarySize, app.desktop_style.secondary_size)
                        }
                        Column(padding_x: 16) { Divider }
                        Column(gap: 6, padding_x: 16, padding_y: 12) {
                            Text(content: tr! { "zh-Hans" => "雾的浓度：{value}%", "zh-Hant" => "霧的濃度：{value}%", "en" => "Mist: {value}%"; value: oko.lyric_density })
                            Slider(id: floating_density, label: tr! { "zh-Hans" => "雾的浓度", "zh-Hant" => "霧的濃度", "en" => "Mist" }, label_hidden: true, continuous: true, current: oko.lyric_density, min: 0, max: 100, step: 1) => oko.set_lyric_density(oko.lyric_density)
                        }
                        Column(padding_x: 16) { Divider }
                        Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                            Text(content: tr! { "zh-Hans" => "第二行", "zh-Hant" => "第二行", "en" => "Second Line" })
                            Spacer
                            Picker(id: floating_second_line, label: tr! { "zh-Hans" => "第二行", "zh-Hant" => "第二行", "en" => "Second Line" }, label_hidden: true, selected: oko.lyric_second_line, style: segmented) => oko.set_lyric_second_line(oko.lyric_second_line)
                        }
                        Column(padding_x: 16) { Divider }
                        Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                            Text(content: tr! { "zh-Hans" => "逐字亮起", "zh-Hant" => "逐字亮起", "en" => "Light Up Word by Word" })
                            Spacer
                            Switch(id: floating_by_word, label: tr! { "zh-Hans" => "逐字亮起", "zh-Hant" => "逐字亮起", "en" => "Light Up Word by Word" }, label_hidden: true, checked: oko.lyric_by_word, style: switch) => oko.set_lyric_by_word(oko.lyric_by_word)
                        }
                        Column(padding_x: 16) { Divider }
                        Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                            Text(content: tr! { "zh-Hans" => "间奏时淡出", "zh-Hant" => "間奏時淡出", "en" => "Fade Out in Breaks" })
                            Spacer
                            Switch(id: floating_breaks, label: tr! { "zh-Hans" => "间奏时淡出", "zh-Hant" => "間奏時淡出", "en" => "Fade Out in Breaks" }, label_hidden: true, checked: oko.lyric_breaks, style: switch) => oko.set_lyric_breaks(oko.lyric_breaks)
                        }
                    }
                }
                Stack(variant: card) {
                    Column(gap: 0) {
                        Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                            Column(gap: 2, align: leading) {
                                Text(content: tr! { "zh-Hans" => "自定义颜色与效果", "zh-Hant" => "自訂顏色與效果", "en" => "Custom Colors and Effect" })
                                Text(content: tr! { "zh-Hans" => "关闭时使用主题的颜色", "zh-Hant" => "關閉時使用主題的顏色", "en" => "The theme's colors are used when this is off" }, style: caption, emphasis: secondary)
                            }
                            Spacer
                            Switch(id: floating_own_look, label: tr! { "zh-Hans" => "自定义颜色与效果", "zh-Hant" => "自訂顏色與效果", "en" => "Custom Colors and Effect" }, label_hidden: true, checked: oko.lyric_own_look, style: switch) => oko.set_lyric_own_look(oko.lyric_own_look)
                        }
                        if oko.lyric_own_look {
                            Column(padding_x: 16) { Divider }
                            Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                                Text(content: tr! { "zh-Hans" => "主行颜色", "zh-Hant" => "主要歌詞顏色", "en" => "Primary color" })
                                Spacer
                                ColorPicker(id: floating_primary_color, label: tr! { "zh-Hans" => "主行颜色", "zh-Hant" => "主要歌詞顏色", "en" => "Primary color" }, label_hidden: true, current: app.desktop_style.primary_rgb) => app.set_desktop_lyric_color(true, app.desktop_style.primary_rgb)
                            }
                            Column(padding_x: 16) { Divider }
                            Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                                Text(content: tr! { "zh-Hans" => "副行颜色", "zh-Hant" => "次要歌詞顏色", "en" => "Secondary color" })
                                Spacer
                                ColorPicker(id: floating_secondary_color, label: tr! { "zh-Hans" => "副行颜色", "zh-Hant" => "次要歌詞顏色", "en" => "Secondary color" }, label_hidden: true, current: app.desktop_style.secondary_rgb) => app.set_desktop_lyric_color(false, app.desktop_style.secondary_rgb)
                            }
                            Column(padding_x: 16) { Divider }
                            Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                                Text(content: tr! { "zh-Hans" => "文字效果", "zh-Hant" => "文字效果", "en" => "Text Effect" })
                                Spacer
                                Picker(id: floating_effect, label: tr! { "zh-Hans" => "文字效果", "zh-Hant" => "文字效果", "en" => "Text Effect" }, label_hidden: true, selected: app.desktop_style.effect, style: menu) => app.set_desktop_lyric_effect(app.desktop_style.effect)
                            }
                        }
                    }
                }
            }
        }
    }
}

/// The style of the desktop lyrics, on a card by them.
#[component]
pub fn lyrics_style(app: enji::Client, oko: oko::Client) -> impl View {
    ui! {
        ScrollView {
            Column(gap: 12, padding: 16) {
                Text(content: tr! { "zh-Hans" => "歌词样式", "zh-Hant" => "歌詞樣式", "en" => "Lyrics Style" }, style: headline)
                Column(gap: 0) {
                    Row(gap: 8, align: center) {
                        Text(content: tr! { "zh-Hans" => "字号", "zh-Hant" => "大小", "en" => "Size" })
                        Spacer
                        Text(content: tr! { "zh-Hans" => "{size}", "zh-Hant" => "{size}", "en" => "{size}"; size: app.desktop_style.primary_size }, style: caption, emphasis: secondary)
                    }
                    Slider(id: style_size, label: tr! { "zh-Hans" => "字号", "zh-Hant" => "大小", "en" => "Size" }, label_hidden: true, continuous: true, current: app.desktop_style.primary_size, min: 16, max: 60, step: 1) => oko.set_floating_size(app.desktop_style.primary_size)
                }
                Column(gap: 0) {
                    Row(gap: 8, align: center) {
                        Text(content: tr! { "zh-Hans" => "雾的浓度", "zh-Hant" => "霧的濃度", "en" => "Mist" })
                        Spacer
                        Text(content: tr! { "zh-Hans" => "{value}%", "zh-Hant" => "{value}%", "en" => "{value}%"; value: oko.lyric_density }, style: caption, emphasis: secondary)
                    }
                    Slider(id: style_density, label: tr! { "zh-Hans" => "雾的浓度", "zh-Hant" => "霧的濃度", "en" => "Mist" }, label_hidden: true, continuous: true, current: oko.lyric_density, min: 0, max: 100, step: 1) => oko.set_lyric_density(oko.lyric_density)
                }
                Column(gap: 6) {
                    Text(content: tr! { "zh-Hans" => "第二行", "zh-Hant" => "第二行", "en" => "Second Line" })
                    Picker(id: style_second_line, label: tr! { "zh-Hans" => "第二行", "zh-Hant" => "第二行", "en" => "Second Line" }, label_hidden: true, selected: oko.lyric_second_line, style: segmented) => oko.set_lyric_second_line(oko.lyric_second_line)
                }
                Row(gap: 8, align: center) {
                    Text(content: tr! { "zh-Hans" => "逐字亮起", "zh-Hant" => "逐字亮起", "en" => "Light Up Word by Word" })
                    Spacer
                    Switch(id: style_by_word, label: tr! { "zh-Hans" => "逐字亮起", "zh-Hant" => "逐字亮起", "en" => "Light Up Word by Word" }, label_hidden: true, checked: oko.lyric_by_word, style: switch) => oko.set_lyric_by_word(oko.lyric_by_word)
                }
                Row(gap: 8, align: center) {
                    Text(content: tr! { "zh-Hans" => "间奏时淡出", "zh-Hant" => "間奏時淡出", "en" => "Fade Out in Breaks" })
                    Spacer
                    Switch(id: style_breaks, label: tr! { "zh-Hans" => "间奏时淡出", "zh-Hant" => "間奏時淡出", "en" => "Fade Out in Breaks" }, label_hidden: true, checked: oko.lyric_breaks, style: switch) => oko.set_lyric_breaks(oko.lyric_breaks)
                }
            }
        }
    }
}

/// Disk cache limit and clear action in settings.
#[component]
pub fn cache_settings(oko: oko::Client) -> impl View {
    ui! {
        if !window.watch {
            Stack(variant: card) {
                Column(gap: 0) {
                    Watch(value: true) => oko.load_cache()
                    Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                        Column(width: 22, align: center) {
                            Stack(variant: quiet) {
                                Label(title: tr! { "zh-Hans" => "缓存上限", "zh-Hant" => "快取上限", "en" => "Cache Limit" }, icon: "archivebox", display: icon, font_size: 15)
                            }
                        }
                        Text(content: tr! { "zh-Hans" => "缓存上限", "zh-Hant" => "快取上限", "en" => "Cache Limit" })
                        Spacer
                        Picker(id: cache_limit, label: tr! { "zh-Hans" => "缓存上限", "zh-Hant" => "快取上限", "en" => "Cache Limit" }, label_hidden: true, selected: oko.cache_limit, style: menu) => oko.set_cache_limit(oko.cache_limit)
                    }
                    Column(padding_x: 16) { Divider }
                    Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                        Column(width: 22, align: center) {
                            Stack(variant: quiet) {
                                Label(title: tr! { "zh-Hans" => "缓存", "zh-Hant" => "快取", "en" => "Cache" }, icon: "trash", display: icon, font_size: 15)
                            }
                        }
                        Column(gap: 2, align: leading) {
                            Text(content: tr! { "zh-Hans" => "缓存", "zh-Hant" => "快取", "en" => "Cache" })
                            if oko.cache_size != "" {
                                Text(content: tr! { "zh-Hans" => "已使用 {size}・清除暂存的封面、歌单与串流缓存，不影响登录与设置", "zh-Hant" => "已使用 {size}・清除暫存的封面、歌單與串流快取，不影響登入與設定", "en" => "Using {size} · Clears cached covers, playlists and streams without affecting sign-in or settings"; size: oko.cache_size }, style: caption, emphasis: secondary)
                            } else {
                                Text(content: tr! { "zh-Hans" => "清除暂存的封面、歌单与串流缓存，不影响登录与设置", "zh-Hant" => "清除暫存的封面、歌單與串流快取，不影響登入與設定", "en" => "Clears cached covers, playlists and streams without affecting sign-in or settings" }, style: caption, emphasis: secondary)
                            }
                        }
                        Spacer
                        Button(id: clear_cache, label: tr! { "zh-Hans" => "清除缓存", "zh-Hant" => "清除快取", "en" => "Clear Cache" }, enabled: !oko.cache_clearing, shape: capsule) => oko.clear_cache()
                    }
                }
            }
        }
    }
}
