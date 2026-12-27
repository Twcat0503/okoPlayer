//! Shows made-up lyrics, to look at them without the app:
//! `cargo run -p oko-float --example lyrics -- [light|dark|oko] [locked]
//! [japanese] [still] [x,y] [thin=40] [seconds]`. `still` leaves out the
//! break, `x,y` is where the pointer is taken to be, and `thin` is how thick
//! the mist is.

use bern::overlay::{Line, Route, take_presses};
use oko_float::{Look, Lyrics, Names, Theme};
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

fn line(text: &str, ruby: &str, size: f64, route: Option<Route>) -> Line {
    Line { text: text.into(), ruby: ruby.into(), size, bold: size > 20.0, color: [255; 4], lit: None, route }
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let is = |word: &str| args.iter().any(|arg| arg == word);
    let seconds = args.iter().find_map(|arg| arg.parse::<u64>().ok()).unwrap_or(30);
    let point: Option<(i32, i32)> =
        args.iter().find_map(|arg| arg.split_once(',')).and_then(|(x, y)| Some((x.parse().ok()?, y.parse().ok()?)));
    #[cfg(all(windows, debug_assertions))]
    {
        // Nowhere, unless it is told: the person's own pointer stays out of it.
        *oko_float::POINTER.lock().unwrap() = Some(point.unwrap_or((-1, -1)));
    }
    let _ = point;
    let theme = match () {
        () if is("light") => Theme::Light,
        () if is("dark") => Theme::Dark,
        () if is("oko") => Theme::Oko,
        () => Theme::System,
    };
    let now = SystemTime::now().duration_since(UNIX_EPOCH).map_or(0.0, |now| now.as_secs_f64());
    let path = |from: f64, count: usize| {
        let word = |i: usize| format!("{} {i} {} {}", from + i as f64 * 0.45, from + i as f64 * 0.45 + 0.4, i + 1);
        Some(Route::new(&(0..count).map(word).collect::<Vec<_>>().join(" "), 0.0, now))
    };
    let japanese = is("japanese");
    let density = args.iter().find_map(|arg| arg.strip_prefix("thin=")?.parse().ok());
    let sung = if japanese {
        line("夕焼けの駅で　君を待ってた", r#"[[0,2,"ゆうや"],[4,5,"えき"],[7,8,"きみ"],[9,10,"ま"]]"#, 28.0, path(1.0, 13))
    } else {
        line("夜航的人不問終點", "", 28.0, path(1.0, 8))
    };
    let mut lyrics = Lyrics {
        song: 1,
        lines: vec![sung, line("只問還有多少星光", "", 16.0, None)],
        then: Some((14.0, vec![line("只問還有多少星光", "", 28.0, path(15.0, 8)), line("在燈塔熄滅以前", "", 16.0, None)])),
        away: Some((7.0, 14.0)),
        clock: 0.0,
        since: now,
        locked: is("locked"),
        playing: true,
        translated: false,
        look: Look {
            theme,
            density: density.unwrap_or(oko_float::DENSITY),
            traditional: true,
            japanese: [japanese, false],
            glow: vec![[18, 48, 70], [30, 80, 92], [150, 96, 52], [120, 70, 40], [16, 40, 60]],
            ..Look::default()
        },
        names: Names {
            window: "桌面歌詞".into(),
            previous: "上一首".into(),
            play: "播放".into(),
            pause: "暫停".into(),
            next: "下一首".into(),
            translation: "翻譯".into(),
            style: "歌詞樣式".into(),
            lock: "鎖定".into(),
            unlock: "解除鎖定".into(),
            close: "關閉桌面歌詞".into(),
        },
    };
    if is("still") {
        (lyrics.away, lyrics.then) = (None, None);
    }
    oko_float::show(lyrics.clone());
    let start = Instant::now();
    while start.elapsed() < Duration::from_secs(seconds) {
        std::thread::sleep(Duration::from_millis(50));
        for (_, button) in take_presses() {
            println!("pressed {button}");
            match button.as_str() {
                "lock" => lyrics.locked = !lyrics.locked,
                "translation" => lyrics.translated = !lyrics.translated,
                "toggle" => lyrics.playing = !lyrics.playing,
                "close" => return,
                _ => {}
            }
            oko_float::show(lyrics.clone());
        }
    }
}
