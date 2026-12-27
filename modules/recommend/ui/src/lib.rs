//! The For You page. On a computer it is the home page of the Mac app:
//! tall cards, the latest plays and the playlists NetEase recommends;
//! elsewhere a greeting, today's songs and those playlists.

use bern::prelude::*;
use enji_protocol::enji::{self, Detail, Login, Source};
use enji_ui::{
    back_row, back_row_props, cover_placeholder, cover_placeholder_props, detail_view,
    detail_view_props, history_row, history_row_props, playlist_card, playlist_card_props,
    song_header, song_header_props, song_row, song_row_props, watch_playlist_row,
    watch_playlist_row_props,
};
use recommend_protocol::recommend::{self, DayPart};

#[bern::session]
pub struct HomeDraft {
    /// The list of today's songs is open over the home page.
    pub daily_open: bool,
}

/// The page, or what was opened from it over it.
#[component]
pub fn recommend_page(
    app: enji::Client,
    recommend: recommend::Client,
    #[session] draft: HomeDraft,
) -> impl View {
    ui! {
        Stack(align: top_leading) {
            // Choosing the page in the sidebar, again as well, starts at its top
            // level; coming back from an artist or album keeps the list open.
            Watch(value: app.page_visits) => draft.daily_open.set(false)
            if app.detail != Detail::Page && !app.detail_default_library && !app.library_page_active {
                detail_view(app: app)
            } else if window.compact || window.short || window.tv || window.watch {
                home_page(app: app, recommend: recommend)
            } else if draft.daily_open {
                daily_page(app: app, recommend: recommend)
            } else {
                desktop_home(app: app, recommend: recommend)
            }
        }
    }
}

#[component]
pub fn desktop_home(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        ScrollView(restore_key: "recommend") {
            Column(gap: 28, padding: 32) {
                Watch(value: true) => app.ensure_online()
                Watch(value: true) => app.ensure_history()
                Text(content: tr! { "zh-Hans" => "首页", "zh-Hant" => "首頁", "en" => "Home" }, style: large_title, bold: true)
                Column(gap: 10) {
                    Text(content: tr! { "zh-Hans" => "为你推荐", "zh-Hant" => "為你推薦", "en" => "For You" }, style: title2, bold: true)
                    if app.login == Login::In {
                        feature_cards(app: app, recommend: recommend)
                    } else {
                        sign_in_prompt(app: app)
                    }
                }
                if app.has_history {
                    recent_shelf(app: app)
                }
                home_picks(app: app, recommend: recommend)
            }
        }
    }
}

/// Four cards of one width, each under a line that says what it is.
#[component]
pub fn feature_cards(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        Row(gap: 16, align: top) {
            daily_card(app: app, recommend: recommend)
            fm_card(app: app)
            if let Some(list) = app.liked_list {
                heart_card(app: app, ready: true)
            } else {
                heart_card(app: app, ready: false)
            }
            if let Some(list) = recommend.lead {
                lead_card(app: app, list: list)
            } else {
                // Keeps the place, so that the others keep their width.
                Column {
                    Skeleton(aspect: 0.8, opacity: 0, pulse: false)
                }
            }
        }
    }
}

#[component]
pub fn daily_card(
    app: enji::Client,
    recommend: recommend::Client,
    #[session] draft: HomeDraft,
) -> impl View {
    ui! {
        Column(gap: 6) {
            Text(content: tr! { "zh-Hans" => "每天早上 6 点更新", "zh-Hant" => "每天早上 6 點更新", "en" => "Updated daily at 6 a.m." }, style: callout, emphasis: secondary, lines: 1)
            Stack(align: bottom_leading) {
                Button(id: home_daily, label: tr! { "zh-Hans" => "每日推荐", "zh-Hant" => "每日推薦", "en" => "Daily Songs" }, variant: feature_still) {
                    Stack(align: bottom, variant: daily_card) {
                        Stack(align: top_leading) {
                            Skeleton(aspect: 0.8, opacity: 0, pulse: false)
                            Column(gap: 0, padding: if window.medium { 12 } else { 16 }) {
                                Row(gap: 0) {
                                    month_name(month: recommend.month)
                                    Text(content: tr! { "zh-Hans" => "・", "zh-Hant" => "・", "en" => "\u{a0}·\u{a0}" }, style: subheadline, bold: true, lines: 1)
                                    weekday_name(weekday: recommend.weekday)
                                }
                                day_number(day: recommend.day)
                            }
                        }
                        Stack(variant: daily_band) {
                            Skeleton(height: 62, opacity: 0, pulse: false)
                        }
                        Stack(variant: white_ink) {
                            Row(padding_x: 12, height: 62, align: center) {
                                Column(gap: 2) {
                                    Text(content: tr! { "zh-Hans" => "每日推荐", "zh-Hant" => "每日推薦", "en" => "Daily Songs" }, style: headline, bold: true, lines: 1)
                                    Text(content: tr! { "zh-Hans" => "按你的喜好挑选", "zh-Hant" => "依你的喜好挑選", "en" => "Picked for your taste" }, style: caption, lines: 1, opacity: 0.85)
                                }
                                Spacer
                            }
                        }
                    }
                } => draft.daily_open.set(true)
                // Below the number where the cards are wide enough, beside it
                // where they are not.
                // The room under the button holds it off the card's foot. It
                // adds nothing above, where a short card would have to grow,
                // and has no background, so a press there reaches the card.
                if window.medium {
                    Column(gap: 0) {
                        Row(padding_x: 10) {
                            Spacer
                            daily_play_button(app: app, recommend: recommend)
                        }
                        Column(height: 70) {
                            Spacer
                        }
                    }
                } else {
                    Column(gap: 0, padding_x: 16) {
                        daily_play_button(app: app, recommend: recommend)
                        Column(height: 70) {
                            Spacer
                        }
                    }
                }
            }
        }
    }
}

#[component]
pub fn daily_play_button(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        IconButton(id: home_play_daily, icon: "play.fill", height: 36, font_size: 15, variant: daily_play, enabled: recommend.has_daily, label: tr! { "zh-Hans" => "播放每日推荐", "zh-Hant" => "播放每日推薦", "en" => "Play Daily Songs" }) => app.play(Source::Daily, 0)
    }
}

/// The day of the month, smaller where the cards are narrow.
#[component]
pub fn day_number(day: i64) -> impl View {
    ui! {
        if window.medium {
            Text(content: tr! { "zh-Hans" => "{n}", "zh-Hant" => "{n}", "en" => "{n}"; n: day }, font_size: 40, bold: true, lines: 1)
        } else if window.expanded {
            Text(content: tr! { "zh-Hans" => "{n}", "zh-Hant" => "{n}", "en" => "{n}"; n: day }, font_size: 52, bold: true, lines: 1)
        } else {
            Text(content: tr! { "zh-Hans" => "{n}", "zh-Hant" => "{n}", "en" => "{n}"; n: day }, font_size: 84, bold: true, lines: 1)
        }
    }
}

#[component]
pub fn month_name(month: i64) -> impl View {
    ui! {
        if month == 1 {
            Text(content: tr! { "zh-Hans" => "1月", "zh-Hant" => "1月", "en" => "January" }, style: subheadline, bold: true, lines: 1)
        } else if month == 2 {
            Text(content: tr! { "zh-Hans" => "2月", "zh-Hant" => "2月", "en" => "February" }, style: subheadline, bold: true, lines: 1)
        } else if month == 3 {
            Text(content: tr! { "zh-Hans" => "3月", "zh-Hant" => "3月", "en" => "March" }, style: subheadline, bold: true, lines: 1)
        } else if month == 4 {
            Text(content: tr! { "zh-Hans" => "4月", "zh-Hant" => "4月", "en" => "April" }, style: subheadline, bold: true, lines: 1)
        } else if month == 5 {
            Text(content: tr! { "zh-Hans" => "5月", "zh-Hant" => "5月", "en" => "May" }, style: subheadline, bold: true, lines: 1)
        } else if month == 6 {
            Text(content: tr! { "zh-Hans" => "6月", "zh-Hant" => "6月", "en" => "June" }, style: subheadline, bold: true, lines: 1)
        } else if month == 7 {
            Text(content: tr! { "zh-Hans" => "7月", "zh-Hant" => "7月", "en" => "July" }, style: subheadline, bold: true, lines: 1)
        } else if month == 8 {
            Text(content: tr! { "zh-Hans" => "8月", "zh-Hant" => "8月", "en" => "August" }, style: subheadline, bold: true, lines: 1)
        } else if month == 9 {
            Text(content: tr! { "zh-Hans" => "9月", "zh-Hant" => "9月", "en" => "September" }, style: subheadline, bold: true, lines: 1)
        } else if month == 10 {
            Text(content: tr! { "zh-Hans" => "10月", "zh-Hant" => "10月", "en" => "October" }, style: subheadline, bold: true, lines: 1)
        } else if month == 11 {
            Text(content: tr! { "zh-Hans" => "11月", "zh-Hant" => "11月", "en" => "November" }, style: subheadline, bold: true, lines: 1)
        } else {
            Text(content: tr! { "zh-Hans" => "12月", "zh-Hant" => "12月", "en" => "December" }, style: subheadline, bold: true, lines: 1)
        }
    }
}

/// 0 is Sunday.
#[component]
pub fn weekday_name(weekday: i64) -> impl View {
    ui! {
        if weekday == 0 {
            Text(content: tr! { "zh-Hans" => "星期日", "zh-Hant" => "星期日", "en" => "Sunday" }, style: subheadline, bold: true, lines: 1)
        } else if weekday == 1 {
            Text(content: tr! { "zh-Hans" => "星期一", "zh-Hant" => "星期一", "en" => "Monday" }, style: subheadline, bold: true, lines: 1)
        } else if weekday == 2 {
            Text(content: tr! { "zh-Hans" => "星期二", "zh-Hant" => "星期二", "en" => "Tuesday" }, style: subheadline, bold: true, lines: 1)
        } else if weekday == 3 {
            Text(content: tr! { "zh-Hans" => "星期三", "zh-Hant" => "星期三", "en" => "Wednesday" }, style: subheadline, bold: true, lines: 1)
        } else if weekday == 4 {
            Text(content: tr! { "zh-Hans" => "星期四", "zh-Hant" => "星期四", "en" => "Thursday" }, style: subheadline, bold: true, lines: 1)
        } else if weekday == 5 {
            Text(content: tr! { "zh-Hans" => "星期五", "zh-Hant" => "星期五", "en" => "Friday" }, style: subheadline, bold: true, lines: 1)
        } else {
            Text(content: tr! { "zh-Hans" => "星期六", "zh-Hant" => "星期六", "en" => "Saturday" }, style: subheadline, bold: true, lines: 1)
        }
    }
}

#[component]
pub fn fm_card(app: enji::Client) -> impl View {
    ui! {
        Column(gap: 6) {
            Text(content: tr! { "zh-Hans" => "按你的喜好连续播放", "zh-Hant" => "依你的喜好連續播放", "en" => "Nonstop music for your taste" }, style: callout, emphasis: secondary, lines: 1)
            Button(id: home_fm, label: tr! { "zh-Hans" => "私人漫游", "zh-Hant" => "私人漫遊", "en" => "Personal FM" }, variant: feature) {
                Stack(align: bottom, variant: fm_card) {
                    Stack {
                        Skeleton(aspect: 0.8, opacity: 0, pulse: false)
                        Column(gap: 0, align: center) {
                            Label(title: tr! { "zh-Hans" => "私人漫游", "zh-Hant" => "私人漫遊", "en" => "Personal FM" }, icon: "dot.radiowaves.left.and.right", display: icon, font_size: 64)
                            Skeleton(width: 1, height: 44, opacity: 0, pulse: false)
                        }
                    }
                    Stack(variant: shade, opacity: 0.45) {
                        Skeleton(height: 62, opacity: 0, pulse: false)
                    }
                    Stack(variant: white_ink) {
                        Row(padding_x: 12, height: 62, align: center) {
                            Column(gap: 2) {
                                Text(content: tr! { "zh-Hans" => "私人漫游", "zh-Hant" => "私人漫遊", "en" => "Personal FM" }, style: headline, bold: true, lines: 1)
                                Text(content: tr! { "zh-Hans" => "一首接一首的新歌", "zh-Hant" => "一首接一首的新歌", "en" => "One new song after another" }, style: caption, lines: 1, opacity: 0.85)
                            }
                            Spacer
                        }
                    }
                }
            } => app.play_fm()
        }
    }
}

#[component]
pub fn heart_card(app: enji::Client, ready: bool) -> impl View {
    ui! {
        Column(gap: 6) {
            Text(content: tr! { "zh-Hans" => "从你喜欢的歌延伸", "zh-Hant" => "從你喜歡的歌延伸", "en" => "Starts from songs you like" }, style: callout, emphasis: secondary, lines: 1)
            Button(id: home_heart, label: tr! { "zh-Hans" => "心动模式", "zh-Hant" => "心動模式", "en" => "Heart Mode" }, variant: feature, enabled: ready) {
                Stack(align: bottom, variant: heart_card) {
                    Stack {
                        Skeleton(aspect: 0.8, opacity: 0, pulse: false)
                        Column(gap: 0, align: center) {
                            if window.medium {
                                Label(title: tr! { "zh-Hans" => "心动模式", "zh-Hant" => "心動模式", "en" => "Heart Mode" }, icon: "heart.fill", display: icon, font_size: 64)
                            } else {
                                Label(title: tr! { "zh-Hans" => "心动模式", "zh-Hant" => "心動模式", "en" => "Heart Mode" }, icon: "heart.fill", display: icon, font_size: 84)
                            }
                            Skeleton(width: 1, height: 44, opacity: 0, pulse: false)
                        }
                    }
                    Stack(variant: heart_band) {
                        Skeleton(height: 62, opacity: 0, pulse: false)
                    }
                    Stack(variant: white_ink) {
                        Row(padding_x: 12, height: 62, align: center) {
                            Column(gap: 2) {
                                Text(content: tr! { "zh-Hans" => "心动模式", "zh-Hant" => "心動模式", "en" => "Heart Mode" }, style: headline, bold: true, lines: 1)
                                Text(content: tr! { "zh-Hans" => "我喜欢的音乐", "zh-Hant" => "我喜歡的音樂", "en" => "Liked Songs" }, style: caption, lines: 1, opacity: 0.85)
                            }
                            Spacer
                        }
                    }
                }
            } => app.play_heart()
        }
    }
}

/// The first recommended playlist, shown large.
#[component]
pub fn lead_card(app: enji::Client, list: enji::Playlist) -> impl View {
    ui! {
        Column(gap: 6) {
            Text(content: tr! { "zh-Hans" => "推荐歌单", "zh-Hant" => "推薦歌單", "en" => "Recommended Playlists" }, style: callout, emphasis: secondary, lines: 1)
            Button(id: home_lead, label: list.name, variant: feature) {
                Stack(align: bottom, variant: lead_card) {
                    Stack {
                        Skeleton(aspect: 0.8, opacity: 0, pulse: false)
                        Image(source: list.cover, aspect: 0.8, fit: cover)
                    }
                    Stack(variant: shade, opacity: 0.45) {
                        Skeleton(height: 62, opacity: 0, pulse: false)
                    }
                    Stack(variant: white_ink) {
                        Row(padding_x: 12, height: 62, align: center) {
                            Column(gap: 2) {
                                Text(content: list.name, style: headline, bold: true, lines: 1)
                                Text(content: list.detail, style: caption, lines: 1, opacity: 0.85)
                            }
                            Spacer
                        }
                    }
                }
                ContextMenu {
                    MenuItem(id: home_play_lead, label: tr! { "zh-Hans" => "播放", "zh-Hant" => "播放", "en" => "Play" }, icon: "play.fill") => app.play_playlist(list.id)
                }
            } => app.show_playlist(list)
        }
    }
}

/// Takes the place of the personal cards while signed out.
#[component]
pub fn sign_in_prompt(app: enji::Client) -> impl View {
    ui! {
        Stack(variant: card) {
            Row(padding: 20) {
                Column(gap: 12, align: leading) {
                    Stack(variant: tint) {
                        Label(title: tr! { "zh-Hans" => "账号", "zh-Hant" => "帳號", "en" => "Accounts" }, icon: "person.crop.circle", display: icon, font_size: 34)
                    }
                    Text(content: tr! { "zh-Hans" => "登录网易云音乐", "zh-Hant" => "登入網易雲音樂", "en" => "Sign In to NetEase Cloud Music" }, style: title2, bold: true)
                    Text(content: tr! { "zh-Hans" => "登录后即可看到每日推荐、私人漫游和你的歌单。", "zh-Hant" => "登入後即可看到每日推薦、私人漫遊和你的歌單。", "en" => "Sign in for daily songs, personal FM and your playlists." }, emphasis: secondary)
                    Button(id: home_sign_in, label: tr! { "zh-Hans" => "登录", "zh-Hant" => "登入", "en" => "Sign In" }, prominence: prominent, shape: capsule, height: 40, enabled: app.login == Login::Out) => app.sign_in()
                }
                Spacer
            }
        }
    }
}

/// The latest plays, each song once; the title leads to the whole history.
#[component]
pub fn recent_shelf(app: enji::Client) -> impl View {
    ui! {
        Column(gap: 6) {
            Button(id: home_history, label: tr! { "zh-Hans" => "最近播放", "zh-Hant" => "最近播放", "en" => "Recently Played" }, variant: bare, cursor: pointer) {
                Row(gap: 4, align: center) {
                    Text(content: tr! { "zh-Hans" => "最近播放", "zh-Hant" => "最近播放", "en" => "Recently Played" }, style: title2, bold: true)
                    Stack(variant: quiet) {
                        Label(title: tr! { "zh-Hans" => "打开", "zh-Hant" => "開啟", "en" => "Open" }, icon: "chevron.right", display: icon, font_size: 14)
                    }
                }
            } => pages.history.show()
            ScrollView(axis: horizontal, indicators: mouse, drag_scroll: true, restore_key: "home_recent") {
                // The foot keeps the scroll bar off the names.
                Column(padding_y: 8) {
                    Row(gap: 16, align: top) {
                        ForEach(items: app.history, key: key) |played| {
                            if played.key < 20 {
                                history_row(app: app, played: played, tile: true)
                            }
                        }
                    }
                }
            }
        }
    }
}

#[component]
pub fn home_picks(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        if recommend.loading || recommend.has_more {
            Column(gap: 10) {
                Text(content: tr! { "zh-Hans" => "推荐歌单", "zh-Hant" => "推薦歌單", "en" => "Recommended Playlists" }, style: title2, bold: true)
                Grid(min_width: 160, gap: 18, cell_ratio: 1, cell_extra: 58, skeleton: recommend.loading, skeleton_count: 10) {
                    ForEach(items: recommend.more, key: id, stagger: 0.03) |list| {
                        playlist_card(app: app, list: list)
                    }
                }
            }
        } else if !recommend.has_picks {
            Column(gap: 10) {
                Text(content: tr! { "zh-Hans" => "推荐歌单", "zh-Hant" => "推薦歌單", "en" => "Recommended Playlists" }, style: title2, bold: true)
                Row {
                    Spacer
                    Column(gap: 12, padding_y: 32, align: center) {
                        Stack(variant: quiet) {
                            Label(title: tr! { "zh-Hans" => "推荐歌单", "zh-Hant" => "推薦歌單", "en" => "Recommended Playlists" }, icon: "music.note.list", display: icon, font_size: 40)
                        }
                        Text(content: tr! { "zh-Hans" => "目前没有推荐内容", "zh-Hant" => "目前沒有推薦內容", "en" => "No Recommendations Yet" }, style: title2, bold: true)
                        Button(id: home_retry, label: tr! { "zh-Hans" => "重试", "zh-Hant" => "重試", "en" => "Try Again" }, shape: capsule, height: 36) => recommend.refresh()
                    }
                    Spacer
                }
            }
        }
    }
}

/// Today's songs for the account, opened from their card.
#[component]
pub fn daily_page(
    app: enji::Client,
    recommend: recommend::Client,
    #[session] draft: HomeDraft,
) -> impl View {
    ui! {
        Stack(align: top_leading) {
            ScrollView(restore_key: "recommend_daily") {
                Column(gap: 0, padding_x: 24, padding_y: 12) {
                    Watch(value: true) => app.ensure_online()
                    back_row(app: app)
                    Row(gap: 24, padding_x: 8, padding_y: 16, align: center) {
                        Stack(width: 180, height: 180) {
                            cover_placeholder(side: 180.0)
                            ForEach(items: recommend.daily, key: index) |song| {
                                if song.index == 0 {
                                    Image(source: song.cover, width: 180, height: 180, fit: cover, corner: 12)
                                }
                            }
                        }
                        Column(gap: 6, align: leading) {
                            Text(content: tr! { "zh-Hans" => "每日推荐", "zh-Hant" => "每日推薦", "en" => "Daily Songs" }, style: large_title, bold: true)
                            Row(gap: 6) {
                                Row(gap: 0) {
                                    month_name(month: recommend.month)
                                    Text(content: tr! { "zh-Hans" => "{n}日", "zh-Hant" => "{n}日", "en" => "\u{a0}{n}"; n: recommend.day }, style: subheadline, bold: true, lines: 1)
                                }
                                weekday_name(weekday: recommend.weekday)
                            }
                            Text(content: tr! { "zh-Hans" => "按你的喜好挑选", "zh-Hant" => "依你的喜好挑選", "en" => "Picked for your taste" }, style: callout, emphasis: secondary)
                            Row(gap: 10, padding_y: 6) {
                                Button(id: daily_play_all, label: tr! { "zh-Hans" => "播放全部", "zh-Hant" => "播放全部", "en" => "Play All" }, icon: "play.fill", prominence: prominent, shape: capsule, height: 36, enabled: recommend.has_daily) => app.play(Source::Daily, 0)
                                Button(id: daily_shuffle, label: tr! { "zh-Hans" => "随机播放", "zh-Hant" => "隨機播放", "en" => "Shuffle" }, icon: "shuffle", shape: capsule, height: 36, enabled: recommend.has_daily) => app.shuffle(Source::Daily)
                            }
                        }
                        Spacer
                    }
                    song_header(app: app)
                    Column(gap: 2) {
                        ForEach(items: recommend.daily, key: index) |song| {
                            song_row(app: app, song: song, source: Source::Daily, full: true, removable: false)
                        }
                    }
                    if !recommend.has_daily {
                        Row(padding_y: 32) {
                            Spacer
                            if recommend.loading {
                                Progress(label: tr! { "zh-Hans" => "加载中", "zh-Hant" => "載入中", "en" => "Loading" })
                            } else {
                                Text(content: tr! { "zh-Hans" => "目前没有推荐内容", "zh-Hant" => "目前沒有推薦內容", "en" => "No Recommendations Yet" }, emphasis: secondary)
                            }
                            Spacer
                        }
                    }
                }
            }
            Column(padding_x: 24, padding_y: 12) {
                IconButton(id: daily_back, icon: "chevron.left", height: 36, font_size: 15, variant: round, label: tr! { "zh-Hans" => "返回", "zh-Hant" => "返回", "en" => "Back" }) => draft.daily_open.set(false)
            }
        }
    }
}

#[component]
pub fn watch_greeting(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        if app.nickname == "" {
            match recommend.day_part {
                DayPart::Morning => { Text(content: tr! { "zh-Hans" => "早上好", "zh-Hant" => "早安", "en" => "Good Morning" }, style: headline, bold: true) }
                DayPart::Noon => { Text(content: tr! { "zh-Hans" => "中午好", "zh-Hant" => "午安", "en" => "Hello" }, style: headline, bold: true) }
                DayPart::Afternoon => { Text(content: tr! { "zh-Hans" => "下午好", "zh-Hant" => "午安", "en" => "Good Afternoon" }, style: headline, bold: true) }
                DayPart::Evening => { Text(content: tr! { "zh-Hans" => "晚上好", "zh-Hant" => "晚安", "en" => "Good Evening" }, style: headline, bold: true) }
            }
        } else {
            match recommend.day_part {
                DayPart::Morning => { Text(content: tr! { "zh-Hans" => "早上好，{name}", "zh-Hant" => "早安，{name}", "en" => "Good Morning, {name}"; name: app.nickname }, style: headline, bold: true) }
                DayPart::Noon => { Text(content: tr! { "zh-Hans" => "中午好，{name}", "zh-Hant" => "午安，{name}", "en" => "Hello, {name}"; name: app.nickname }, style: headline, bold: true) }
                DayPart::Afternoon => { Text(content: tr! { "zh-Hans" => "下午好，{name}", "zh-Hant" => "午安，{name}", "en" => "Good Afternoon, {name}"; name: app.nickname }, style: headline, bold: true) }
                DayPart::Evening => { Text(content: tr! { "zh-Hans" => "晚上好，{name}", "zh-Hant" => "晚安，{name}", "en" => "Good Evening, {name}"; name: app.nickname }, style: headline, bold: true) }
            }
        }
    }
}

/// Good morning, afternoon or evening, with the account's name.
#[component]
pub fn greeting(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        if app.nickname == "" {
            match recommend.day_part {
                DayPart::Morning => { Text(content: tr! { "zh-Hans" => "早上好", "zh-Hant" => "早安", "en" => "Good Morning" }, style: large_title) }
                DayPart::Noon => { Text(content: tr! { "zh-Hans" => "中午好", "zh-Hant" => "午安", "en" => "Hello" }, style: large_title) }
                DayPart::Afternoon => { Text(content: tr! { "zh-Hans" => "下午好", "zh-Hant" => "午安", "en" => "Good Afternoon" }, style: large_title) }
                DayPart::Evening => { Text(content: tr! { "zh-Hans" => "晚上好", "zh-Hant" => "晚安", "en" => "Good Evening" }, style: large_title) }
            }
        } else {
            match recommend.day_part {
                DayPart::Morning => { Text(content: tr! { "zh-Hans" => "早上好，{name}", "zh-Hant" => "早安，{name}", "en" => "Good Morning, {name}"; name: app.nickname }, style: large_title) }
                DayPart::Noon => { Text(content: tr! { "zh-Hans" => "中午好，{name}", "zh-Hant" => "午安，{name}", "en" => "Hello, {name}"; name: app.nickname }, style: large_title) }
                DayPart::Afternoon => { Text(content: tr! { "zh-Hans" => "下午好，{name}", "zh-Hant" => "午安，{name}", "en" => "Good Afternoon, {name}"; name: app.nickname }, style: large_title) }
                DayPart::Evening => { Text(content: tr! { "zh-Hans" => "晚上好，{name}", "zh-Hant" => "晚安，{name}", "en" => "Good Evening, {name}"; name: app.nickname }, style: large_title) }
            }
        }
    }
}

#[component]
pub fn home_page(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        if window.watch {
            watch_home_page(app: app, recommend: recommend)
        } else {
            ScrollView(restore_key: "recommend") {
                Column(gap: 20, padding: if window.compact { 18 } else { 32 }) {
                    Watch(value: true) => app.ensure_online()
                    greeting(app: app, recommend: recommend)
                    if app.login == Login::In {
                        Row {
                            Button(id: play_fm, label: tr! { "zh-Hans" => "私人漫游", "zh-Hant" => "私人漫遊", "en" => "Roaming" }, icon: "dot.radiowaves.left.and.right", shape: capsule, height: 36) => app.play_fm()
                        }
                    }
                    if recommend.has_daily {
                        Row(gap: 12, align: center) {
                            Text(content: tr! { "zh-Hans" => "每日推荐", "zh-Hant" => "每日推薦", "en" => "Daily Mix" }, style: title2)
                            Spacer
                            Button(id: play_daily, label: tr! { "zh-Hans" => "播放全部", "zh-Hant" => "播放全部", "en" => "Play All" }, icon: "play.fill", prominence: prominent, shape: capsule, height: 32) => app.play(Source::Daily, 0)
                        }
                        Grid(min_width: 320, gap: 2) {
                            ForEach(items: recommend.daily, key: index) |song| {
                                song_row(app: app, song: song, source: Source::Daily, full: false, removable: false)
                            }
                        }
                    }
                    Text(content: tr! { "zh-Hans" => "推荐歌单", "zh-Hant" => "推薦歌單", "en" => "Playlists for You" }, style: title2)
                    Grid(min_width: 160, gap: 22, cell_ratio: 1, cell_extra: if window.tv { 124 } else { 58 }, skeleton: recommend.loading, skeleton_count: 10) {
                        ForEach(items: recommend.picks, key: id, stagger: 0.03) |list| {
                            playlist_card(app: app, list: list)
                        }
                    }
                }
            }
        }
    }
}

#[component]
pub fn watch_home_page(app: enji::Client, recommend: recommend::Client) -> impl View {
    ui! {
        ScrollView(restore_key: "watch_recommend") {
            Column(gap: 8, variant: watch_page) {
                Watch(value: true) => app.ensure_online()
                Row(align: center) {
                    Spacer
                    watch_greeting(app: app, recommend: recommend)
                    Spacer
                }
                if app.login == Login::In {
                    Button(id: play_fm, label: tr! { "zh-Hans" => "私人漫游", "zh-Hant" => "私人漫遊", "en" => "Roaming" }, icon: "dot.radiowaves.left.and.right", prominence: prominent, width: fill) => app.play_fm()
                }
                if recommend.has_daily {
                    Text(content: tr! { "zh-Hans" => "每日推荐", "zh-Hant" => "每日推薦", "en" => "Daily Mix" }, style: callout, bold: true)
                    Button(id: play_daily, label: tr! { "zh-Hans" => "播放全部", "zh-Hant" => "播放全部", "en" => "Play All" }, icon: "play.fill", prominence: prominent, width: fill) => app.play(Source::Daily, 0)
                    Column(gap: 2) {
                        ForEach(items: recommend.daily, key: index) |song| {
                            song_row(app: app, song: song, source: Source::Daily, full: false, removable: false)
                        }
                    }
                }
                Text(content: tr! { "zh-Hans" => "推荐歌单", "zh-Hant" => "推薦歌單", "en" => "Playlists for You" }, style: callout, bold: true)
                Column(gap: 4, skeleton: recommend.loading) {
                    ForEach(items: recommend.picks, key: id) |list| {
                        watch_playlist_row(app: app, list: list)
                    }
                }
            }
        }
    }
}

/// The way from the empty history to this page.
#[component]
pub fn see_for_you(recommend: recommend::Client) -> impl View {
    ui! {
        if recommend.available {
            Button(id: go_for_you, label: tr! { "zh-Hans" => "去看看推荐", "zh-Hant" => "去看看推薦", "en" => "See For You" }, icon: "sparkles", shape: capsule, height: 40) => pages.home.show()
        }
    }
}
