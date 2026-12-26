//! The mini window on its mist: a card in one of three sizes, and the queue
//! on a card of its own by it.

use bern::prelude::*;
use enji_protocol::enji::{self, Login, LowPowerMode};
use oko_protocol::oko::{self, MiniSize};

#[bern::session]
pub struct CardDraft {
    /// The large card shows the lyrics in place of the cover.
    pub lyrics: bool,
    /// The song the queue scrolls to.
    pub queue_at: i64,
}

#[component]
pub fn mini_card(app: enji::Client, oko: oko::Client) -> impl View {
    ui! {
        Stack(align: top_leading, reduce_motion: app.low_power == LowPowerMode::On) {
            match oko.mini_size {
                MiniSize::Small => { mini_small(app: app) }
                MiniSize::Medium => { mini_medium(app: app) }
                MiniSize::Large => { mini_large(app: app) }
            }
            WheelUp => app.step_volume(true)
            WheelDown => app.step_volume(false)
            ContextMenu {
                MenuItem(id: card_small, label: tr! { "zh-Hans" => "小", "zh-Hant" => "小", "en" => "Small" }, checked: oko.mini_size == MiniSize::Small) => oko.set_mini_size(MiniSize::Small)
                MenuItem(id: card_medium, label: tr! { "zh-Hans" => "中", "zh-Hant" => "中", "en" => "Medium" }, checked: oko.mini_size == MiniSize::Medium) => oko.set_mini_size(MiniSize::Medium)
                MenuItem(id: card_large, label: tr! { "zh-Hans" => "大", "zh-Hant" => "大", "en" => "Large" }, checked: oko.mini_size == MiniSize::Large) => oko.set_mini_size(MiniSize::Large)
                Divider
                MenuItem(id: card_menu_restore, label: tr! { "zh-Hans" => "回到主窗口", "zh-Hant" => "回到主視窗", "en" => "Back to Main Window" }) => app.restore_from_mini()
                MenuItem(id: card_menu_close, label: tr! { "zh-Hans" => "关闭 Mini 窗口", "zh-Hant" => "關閉迷你視窗", "en" => "Close Mini Window" }) => app.close_mini_window()
            }
        }
    }
}

#[component]
pub fn mini_small(app: enji::Client) -> impl View {
    ui! {
        Row(gap: 12, padding: 12, width: 256, height: 72, align: center) {
            card_cover(app: app, side: 48.0)
            Column(gap: 0, height: 48, align: leading) {
                if window.hovered {
                    Row(gap: 0, height: 36, align: center) {
                        card_previous(app: app)
                        card_toggle(app: app)
                        card_next(app: app)
                        Spacer
                        card_restore(app: app)
                        card_close(app: app)
                    }
                } else {
                    Column(gap: 0, height: 36, align: leading) {
                        card_title(app: app, size: 14.0, line: 20.0)
                        card_artists(app: app, size: 12.0, line: 16.0)
                    }
                }
                Spacer
                Progress(value: app.progress, total: 1, style: bar)
            }
        }
    }
}

#[component]
pub fn mini_medium(app: enji::Client) -> impl View {
    ui! {
        Stack(width: 320, height: 144, align: top_leading) {
            Column(gap: 0, padding_x: 16, padding_y: 12) {
                Row(gap: 12, height: 96, align: top) {
                    card_cover(app: app, side: 96.0)
                    Column(gap: 0, height: 96, align: leading) {
                        if window.hovered {
                            // Clear of the window's buttons.
                            Column(width: 116, align: leading) {
                                card_title(app: app, size: 16.0, line: 24.0)
                            }
                            card_artists(app: app, size: 13.0, line: 20.0)
                        } else if app.desktop_lyrics || app.lyric_now == "" {
                            card_title(app: app, size: 16.0, line: 24.0)
                            card_artists(app: app, size: 13.0, line: 20.0)
                        } else {
                            Row(gap: 0, height: 24, align: center) {
                                card_title(app: app, size: 16.0, line: 24.0)
                                // Only the room the title leaves; the gap takes
                                // what a shortened one does.
                                Row(gap: 0) {
                                    Stack(width: 24, height: 20) {}
                                    card_artists(app: app, size: 13.0, line: 20.0)
                                    Spacer
                                }
                            }
                            Text(content: app.lyric_now, font_size: 13, line_height: 20, lines: 1, font_family: app.lyric_font)
                        }
                        Spacer
                        card_transport(app: app)
                    }
                }
            }
            Column(gap: 0) {
                Spacer
                Column(gap: 0, height: 36, padding_x: 16) {
                    card_progress(app: app)
                }
            }
            if window.hovered {
                Row(gap: 6, padding_x: 12, padding_y: 8, align: top) {
                    Spacer
                    card_restore_filled(app: app)
                    card_close_filled(app: app)
                }
            }
        }
    }
}

#[component]
pub fn mini_large(app: enji::Client, #[session] draft: CardDraft) -> impl View {
    ui! {
        Stack(width: 288, height: 432, align: top_leading) {
            Column(gap: 0, padding: 16) {
                if draft.lyrics {
                    Button(id: card_show_cover, label: tr! { "zh-Hans" => "显示封面", "zh-Hant" => "顯示封面", "en" => "Show the Cover" }, variant: bare, width: fill, window_drag: true) {
                        card_lyrics(app: app)
                    } => draft.lyrics.set(false)
                } else {
                    Button(id: card_show_lyrics, label: tr! { "zh-Hans" => "显示歌词", "zh-Hant" => "顯示歌詞", "en" => "Show the Lyrics" }, variant: bare, window_drag: true) {
                        card_cover(app: app, side: 256.0)
                    } => draft.lyrics.set(true)
                }
                Column(gap: 0, height: 56, align: leading) {
                    Spacer
                    card_title(app: app, size: 16.0, line: 24.0)
                    if let Some(song) = app.current {
                        if song.album != "" {
                            Text(content: tr! { "zh-Hans" => "{artists} · {album}", "zh-Hant" => "{artists} · {album}", "en" => "{artists} · {album}"; artists: song.artists, album: song.album }, font_size: 12, line_height: 16, emphasis: secondary, lines: 1, font_family: app.track_font)
                        } else {
                            card_artists(app: app, size: 12.0, line: 16.0)
                        }
                    }
                }
                Column(gap: 0, height: 44) {
                    Spacer
                    card_progress(app: app)
                }
                Spacer
                card_transport(app: app)
            }
            if window.hovered {
                Row(gap: 6, padding: 24, align: top) {
                    Spacer
                    card_restore_filled(app: app)
                    card_close_filled(app: app)
                }
            }
        }
    }
}

#[component]
pub fn card_cover(app: enji::Client, side: f64) -> impl View {
    ui! {
        Stack(width: side, height: side, align: center) {
            Canvas(width: side, height: side) {
                Shape(kind: rounded, corner: 6, fill: fill.subtle)
            }
            if let Some(song) = app.current {
                Image(source: song.cover, width: side, height: side, fit: cover, corner: 6)
            } else {
                Stack(variant: quiet) {
                    Label(title: tr! { "zh-Hans" => "未在播放", "zh-Hant" => "尚未播放", "en" => "Not Playing" }, icon: "music.note", display: icon, font_size: 18)
                }
            }
        }
    }
}

#[component]
pub fn card_title(app: enji::Client, size: f64, line: f64) -> impl View {
    ui! {
        if let Some(song) = app.current {
            Text(content: song.name, font_size: size, line_height: line, bold: true, lines: 1, font_family: app.track_font)
        } else {
            Text(content: tr! { "zh-Hans" => "未在播放", "zh-Hant" => "尚未播放", "en" => "Not Playing" }, font_size: size, line_height: line, bold: true, lines: 1)
        }
    }
}

#[component]
pub fn card_artists(app: enji::Client, size: f64, line: f64) -> impl View {
    ui! {
        if let Some(song) = app.current {
            Text(content: song.artists, font_size: size, line_height: line, emphasis: secondary, lines: 1, font_family: app.track_font)
        }
    }
}

/// The sung line and those around it.
#[component]
pub fn card_lyrics(app: enji::Client) -> impl View {
    ui! {
        Stack(width: 256, height: 256, align: leading) {
            if app.has_lyrics {
                Column(gap: 14, align: leading) {
                    ForEach(items: app.lyrics_near, key: key) |line| {
                        if line.current {
                            Text(content: line.text, font_size: 20, line_height: 28, bold: true, lines: 2, font_family: app.lyric_font)
                        } else {
                            Text(content: line.text, font_size: 16, line_height: 24, emphasis: secondary, lines: 1, font_family: app.lyric_font)
                        }
                    }
                }
            } else {
                Text(content: tr! { "zh-Hans" => "没有歌词", "zh-Hant" => "沒有歌詞", "en" => "No Lyrics" }, font_size: 16, emphasis: secondary)
            }
            Watch(value: app.current_id) => app.ensure_lyrics()
        }
    }
}

#[component]
pub fn card_progress(app: enji::Client) -> impl View {
    ui! {
        Row(gap: 10, height: 32, align: center) {
            Text(content: app.elapsed, font_size: 12, emphasis: secondary, lines: 1)
            Slider(id: card_progress, label: tr! { "zh-Hans" => "播放进度", "zh-Hant" => "播放進度", "en" => "Progress" }, label_hidden: true, current: app.progress, min: 0, max: 1) => app.seek(app.progress)
            Text(content: app.total, font_size: 12, emphasis: secondary, lines: 1)
        }
    }
}

#[component]
pub fn card_transport(app: enji::Client) -> impl View {
    ui! {
        Row(gap: 0, height: 36, align: center) {
            if app.current_liked {
                IconButton(id: card_unlike, icon: "heart.fill", font_size: 15, height: 32, prominence: plain, variant: card_on, enabled: app.login == Login::In && app.current_id > 0, label: tr! { "zh-Hans" => "取消喜欢", "zh-Hant" => "取消喜歡", "en" => "Unlike" }) => app.toggle_like()
            } else {
                IconButton(id: card_like, icon: "heart", font_size: 15, height: 32, prominence: plain, variant: card, enabled: app.login == Login::In && app.current_id > 0, label: tr! { "zh-Hans" => "喜欢", "zh-Hant" => "喜歡", "en" => "Like" }) => app.toggle_like()
            }
            Spacer
            card_previous(app: app)
            Spacer
            if app.playing {
                IconButton(id: card_main_pause, icon: "pause.fill", font_size: 16, height: 36, prominence: plain, variant: card_play, label: tr! { "zh-Hans" => "暂停", "zh-Hant" => "暫停", "en" => "Pause" }) => app.toggle()
            } else {
                IconButton(id: card_main_play, icon: "play.fill", font_size: 16, height: 36, prominence: plain, variant: card_play, enabled: app.current_id != 0, label: tr! { "zh-Hans" => "播放", "zh-Hant" => "播放", "en" => "Play" }) => app.toggle()
            }
            Spacer
            card_next(app: app)
            Spacer
            if app.mini_playlist_open {
                IconButton(id: card_queue_close, icon: "list.bullet", font_size: 15, height: 32, prominence: plain, variant: card_on, label: tr! { "zh-Hans" => "播放列表", "zh-Hant" => "播放佇列", "en" => "Queue" }) => app.toggle_mini_playlist()
            } else {
                IconButton(id: card_queue_open, icon: "list.bullet", font_size: 15, height: 32, prominence: plain, variant: card, label: tr! { "zh-Hans" => "播放列表", "zh-Hant" => "播放佇列", "en" => "Queue" }) => app.toggle_mini_playlist()
            }
        }
    }
}

#[component]
pub fn card_previous(app: enji::Client) -> impl View {
    ui! {
        IconButton(id: card_previous, icon: "backward.end.fill", font_size: 15, height: 32, prominence: plain, variant: card, enabled: app.current_id != 0, label: tr! { "zh-Hans" => "上一首", "zh-Hant" => "上一首", "en" => "Previous" }) => app.previous_song()
    }
}

#[component]
pub fn card_toggle(app: enji::Client) -> impl View {
    ui! {
        if app.playing {
            IconButton(id: card_pause, icon: "pause.fill", font_size: 18, height: 32, prominence: plain, variant: card, label: tr! { "zh-Hans" => "暂停", "zh-Hant" => "暫停", "en" => "Pause" }) => app.toggle()
        } else {
            IconButton(id: card_play, icon: "play.fill", font_size: 18, height: 32, prominence: plain, variant: card, enabled: app.current_id != 0, label: tr! { "zh-Hans" => "播放", "zh-Hant" => "播放", "en" => "Play" }) => app.toggle()
        }
    }
}

#[component]
pub fn card_next(app: enji::Client) -> impl View {
    ui! {
        IconButton(id: card_next, icon: "forward.end.fill", font_size: 15, height: 32, prominence: plain, variant: card, enabled: app.current_id != 0, label: tr! { "zh-Hans" => "下一首", "zh-Hant" => "下一首", "en" => "Next" }) => app.next_song()
    }
}

#[component]
pub fn card_restore(app: enji::Client) -> impl View {
    ui! {
        IconButton(id: card_restore, icon: "arrow.up.right.square", font_size: 13, height: 28, prominence: plain, variant: card, label: tr! { "zh-Hans" => "回到主窗口", "zh-Hant" => "回到主視窗", "en" => "Back to Main Window" }) => app.restore_from_mini()
    }
}

#[component]
pub fn card_close(app: enji::Client) -> impl View {
    ui! {
        IconButton(id: card_close, icon: "xmark", font_size: 12, height: 28, prominence: plain, variant: card, label: tr! { "zh-Hans" => "关闭 Mini 窗口", "zh-Hant" => "關閉迷你視窗", "en" => "Close Mini Window" }) => app.close_mini_window()
    }
}

/// The same two on a ground of their own, over a title or the cover.
#[component]
pub fn card_restore_filled(app: enji::Client) -> impl View {
    ui! {
        IconButton(id: card_restore_filled, icon: "arrow.up.right.square", font_size: 13, height: 28, prominence: plain, variant: card_filled, label: tr! { "zh-Hans" => "回到主窗口", "zh-Hant" => "回到主視窗", "en" => "Back to Main Window" }) => app.restore_from_mini()
    }
}

#[component]
pub fn card_close_filled(app: enji::Client) -> impl View {
    ui! {
        IconButton(id: card_close_filled, icon: "xmark", font_size: 12, height: 28, prominence: plain, variant: card_filled, label: tr! { "zh-Hans" => "关闭 Mini 窗口", "zh-Hant" => "關閉迷你視窗", "en" => "Close Mini Window" }) => app.close_mini_window()
    }
}

/// The queue, on a card by the mini window.
#[component]
pub fn mini_queue(app: enji::Client, #[session] draft: CardDraft) -> impl View {
    ui! {
        Column(gap: 8, padding: 12, width: 288, height: 320) {
            Row(padding_x: 4) {
                Text(content: tr! { "zh-Hans" => "播放列表", "zh-Hant" => "播放佇列", "en" => "Queue" }, style: headline)
                Spacer
            }
            if !app.mini_has_queue {
                Stack(align: center) {
                    Text(content: tr! { "zh-Hans" => "播放列表为空", "zh-Hant" => "播放佇列是空的", "en" => "Queue is Empty" }, style: caption, emphasis: secondary)
                }
            } else {
                ScrollView(position: draft.queue_at, anchor: 0.33) {
                    Column(gap: 0) {
                        ForEach(items: app.queue, key: index) |song| {
                            Button(id: card_queued, label: song.name, variant: row, width: fill) {
                                card_queue_row(app: app, song: song)
                            } => app.play_queued(song.index)
                        }
                    }
                }
            }
            Watch(value: app.mini_playlist_scroll_tick) => draft.queue_at.set(app.queue_at)
        }
    }
}

#[component]
pub fn card_queue_row(app: enji::Client, song: enji::Song) -> impl View {
    ui! {
        Stack(height: 40, align: leading) {
            if song.index == app.queue_at {
                Canvas {
                    Shape(kind: rounded, corner: 8, fill: fill.subtle)
                }
            }
            Row(gap: 10, padding_x: 6, height: 40, align: center) {
                Image(source: song.cover, width: 32, height: 32, fit: cover, corner: 6)
                Column(gap: 0, align: leading) {
                    Text(content: song.name, font_size: 13, line_height: 18, bold: song.index == app.queue_at, lines: 1, font_family: app.track_font)
                    Text(content: song.artists, font_size: 12, line_height: 16, emphasis: secondary, lines: 1, font_family: app.track_font)
                }
                Spacer
                if song.index == app.queue_at {
                    Text(content: tr! { "zh-Hans" => "播放中", "zh-Hant" => "播放中", "en" => "Playing" }, font_size: 12, emphasis: secondary, lines: 1)
                } else {
                    Text(content: song.duration, font_size: 12, emphasis: secondary, lines: 1)
                }
            }
        }
    }
}

/// The size of the mini window, among its settings.
#[component]
pub fn mini_settings(oko: oko::Client) -> impl View {
    ui! {
        if oko.mist_supported {
            Column(padding_x: 16) { Divider }
            Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                Column(width: 22, align: center) {
                    Stack(variant: quiet) {
                        Label(title: tr! { "zh-Hans" => "大小", "zh-Hant" => "大小", "en" => "Size" }, icon: "arrow.up.left.and.arrow.down.right", display: icon, font_size: 15)
                    }
                }
                Text(content: tr! { "zh-Hans" => "大小", "zh-Hant" => "大小", "en" => "Size" })
                Spacer
                Picker(id: mini_size, label: tr! { "zh-Hans" => "大小", "zh-Hant" => "大小", "en" => "Size" }, label_hidden: true, selected: oko.mini_size, style: segmented) => oko.set_mini_size(oko.mini_size)
            }
        }
    }
}
