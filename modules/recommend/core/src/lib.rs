//! The engine of the For You page. While NetEase is on it loads today's
//! songs for the account and the playlists NetEase recommends, away from
//! the engine; `wake` takes them in and hands today's songs to the core,
//! which plays a song of them by its place.

use bern::CommandError;
use chrono::{Datelike, NaiveDateTime, Timelike};
use enji_kit::{convert, list};
use enji_protocol::enji::{self, Login, Playlist, Song, Source};
use recommend_protocol::recommend::{self, DayPart, State};
use serde_json::Value;
use std::sync::{Arc, Mutex};
use std::time::Duration;

/// The hour NetEase renews the songs of the day.
const RENEWAL_HOUR: i64 = 6;

/// What a load brought back.
enum Loaded {
    Picks(Vec<Playlist>),
    Daily(Vec<Song>),
    /// NetEase could not be reached.
    Failed,
}

pub struct RecommendEngine {
    state: State,
    /// What loads brought back, each with its number, for `wake`.
    inbox: Arc<Mutex<Vec<(u64, Loaded)>>>,
    /// Each load gets a new number; what an older one brings is dropped.
    load: u64,
    signed_in: bool,
    /// The core's state was read once, as the engine started.
    started: bool,
    /// The local copies and play counts today's songs show.
    dressed: u64,
    /// The last `wake` changed nothing.
    quiet: bool,
    /// When the page was last asked for.
    loaded_at: Option<NaiveDateTime>,
    /// The timer that wakes the engine as the day goes on runs.
    clock: bool,
}

impl Default for RecommendEngine {
    fn default() -> Self {
        let now = now();
        let (month, day, weekday) = date_of(now);
        Self {
            state: State {
                available: enji_kit::netease_on(),
                day_part: day_part(now),
                daily: Vec::new(),
                has_daily: false,
                picks: Vec::new(),
                loading: false,
                month,
                day,
                weekday,
                lead: None,
                more: Vec::new(),
                has_picks: false,
                has_more: false,
            },
            inbox: Arc::default(),
            load: 0,
            signed_in: false,
            started: false,
            dressed: enji_kit::dressing(),
            quiet: false,
            loaded_at: None,
            clock: false,
        }
    }
}

fn now() -> NaiveDateTime {
    chrono::Local::now().naive_local()
}

/// The part of the day at this device's hour.
fn day_part(now: NaiveDateTime) -> DayPart {
    match now.hour() {
        5..=10 => DayPart::Morning,
        11..=12 => DayPart::Noon,
        13..=17 => DayPart::Afternoon,
        _ => DayPart::Evening,
    }
}

/// Month, day of the month and day of the week, Sunday being 0.
fn date_of(now: NaiveDateTime) -> (i64, i64, i64) {
    (now.month().into(), now.day().into(), now.weekday().num_days_from_sunday().into())
}

/// NetEase renewed the songs of the day between `loaded` and `now`.
fn renewed(loaded: NaiveDateTime, now: NaiveDateTime) -> bool {
    let day = |at: NaiveDateTime| (at - chrono::Duration::hours(RENEWAL_HOUR)).date();
    day(now) > day(loaded)
}

/// What the page shows of the time: it wakes the engine when this changes.
fn shown_time(now: NaiveDateTime) -> (chrono::NaiveDate, DayPart) {
    (now.date(), day_part(now))
}

/// The list shown large, for an account, and the others.
fn split(picks: &[Playlist], signed_in: bool) -> (Option<Playlist>, Vec<Playlist>) {
    match picks.split_first() {
        Some((first, rest)) if signed_in => (Some(first.clone()), rest.to_vec()),
        _ => (None, picks.to_vec()),
    }
}

impl RecommendEngine {
    fn arrange(&mut self) {
        (self.state.lead, self.state.more) = split(&self.state.picks, self.signed_in);
        self.state.has_picks = !self.state.picks.is_empty();
        self.state.has_more = !self.state.more.is_empty();
    }

    /// The date and the greeting as of `now`, and the page again once NetEase
    /// renewed it; whether anything changed.
    fn keep_time(&mut self, now: NaiveDateTime) -> bool {
        let (month, day, weekday) = date_of(now);
        let part = day_part(now);
        let mut changed = (self.state.month, self.state.day, self.state.weekday) != (month, day, weekday)
            || self.state.day_part != part;
        (self.state.month, self.state.day, self.state.weekday) = (month, day, weekday);
        self.state.day_part = part;
        if self.state.available && self.loaded_at.is_some_and(|loaded| renewed(loaded, now)) {
            self.reload();
            changed = true;
        }
        changed
    }

    /// `wake` comes only when something calls it, and nothing does at
    /// midnight: look each minute, as a timer set for then would be late after
    /// the computer slept.
    fn start_clock(&mut self) {
        let Some(waker) = bern::wake::waker() else { return };
        self.clock = true;
        let engine = Arc::downgrade(&self.inbox);
        std::thread::spawn(move || {
            let mut shown = shown_time(now());
            while engine.strong_count() > 0 {
                std::thread::sleep(Duration::from_secs(60));
                let time = shown_time(now());
                if time != shown {
                    shown = time;
                    waker.wake();
                }
            }
        });
    }

    /// Load the page again, the songs of the day only for an account.
    fn reload(&mut self) {
        self.load += 1;
        self.state.loading = true;
        self.loaded_at = Some(now());
        let (load, inbox, waker, signed_in) = (self.load, self.inbox.clone(), bern::wake::waker(), self.signed_in);
        enji_kit::runtime().spawn(async move {
            let client = enji_kit::client();
            let picks = client.personalized(&enji_kit::query().param("limit", "18")).await;
            let daily = if signed_in { client.recommend_songs(&enji_kit::query()).await.ok() } else { None };
            let mut arrived = vec![match picks {
                Ok(r) => Loaded::Picks(list(&r.body["result"], convert::playlist)),
                Err(_) => Loaded::Failed,
            }];
            if let Some(r) = daily {
                arrived.push(Loaded::Daily(convert::songs(&r.body["data"]["dailySongs"], &Value::Null)));
            }
            inbox.lock().unwrap_or_else(|e| e.into_inner()).extend(arrived.into_iter().map(|one| (load, one)));
            if let Some(waker) = waker {
                waker.wake();
            }
        });
    }

    fn set_daily(&mut self, mut songs: Vec<Song>) {
        enji_kit::dress_all(&mut songs);
        self.dressed = enji_kit::dressing();
        self.state.has_daily = !songs.is_empty();
        self.state.daily = songs;
        // The core plays them by their place.
        enji::calls::set_songs(Source::Daily, self.state.daily.clone());
    }
}

impl recommend::Commands for RecommendEngine {
    fn refresh(&mut self) -> Result<(), CommandError> {
        if self.state.available {
            self.reload();
        }
        Ok(())
    }

    fn netease_changed(&mut self, on: bool) -> Result<(), CommandError> {
        self.state.available = on;
        if on {
            self.reload();
        } else {
            self.load += 1;
            self.state.loading = false;
            self.state.picks.clear();
            self.arrange();
            self.set_daily(Vec::new());
        }
        Ok(())
    }

    fn account_changed(&mut self, signed_in: bool) -> Result<(), CommandError> {
        self.signed_in = signed_in;
        self.arrange();
        if !signed_in {
            self.set_daily(Vec::new());
        }
        if self.state.available {
            self.reload();
        }
        Ok(())
    }
}

impl recommend::Engine for RecommendEngine {
    fn state(&self) -> &State {
        &self.state
    }

    fn wake(&mut self) {
        let first = !self.started;
        if first {
            self.started = true;
            if let Some(flags) = enji_kit::core_flags() {
                self.state.available = flags.netease;
                self.signed_in = flags.signed_in;
            } else if let Some(core) = enji::current_state() {
                self.state.available = core.netease;
                self.signed_in = core.login == Login::In;
            }
            self.arrange();
            if self.state.available {
                self.reload();
            }
        }
        if !self.clock {
            self.start_clock();
        }
        let dated = self.keep_time(now());
        let arrived: Vec<Loaded> = {
            let mut inbox = self.inbox.lock().unwrap_or_else(|e| e.into_inner());
            inbox.drain(..).filter(|(load, _)| *load == self.load).map(|(_, one)| one).collect()
        };
        self.quiet = !first && !dated && arrived.is_empty();
        if !arrived.is_empty() {
            self.state.loading = false;
        }
        for one in arrived {
            match one {
                Loaded::Picks(picks) => {
                    self.state.picks = picks;
                    self.arrange();
                }
                Loaded::Daily(songs) => self.set_daily(songs),
                Loaded::Failed => enji::calls::show_error("连不上网易云音乐，检查一下网络".into()),
            }
        }
        // A copy found or a song played since: shown, and played, so.
        if enji_kit::dressing() != self.dressed {
            self.dressed = enji_kit::dressing();
            self.quiet = false;
            if self.state.has_daily {
                let songs = std::mem::take(&mut self.state.daily);
                self.set_daily(songs);
            }
        }
    }

    fn quiet(&self) -> bool {
        self.quiet
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn at(text: &str) -> NaiveDateTime {
        NaiveDateTime::parse_from_str(text, "%Y-%m-%d %H:%M").unwrap()
    }

    #[test]
    fn the_date_is_counted_from_sunday() {
        assert_eq!(date_of(at("2026-12-27 12:00")), (12, 27, 0));
        assert_eq!(date_of(at("2027-01-02 00:00")), (1, 2, 6));
    }

    #[test]
    fn the_page_is_loaded_again_once_netease_renewed_it() {
        let loaded = at("2026-12-27 20:00");
        assert!(!renewed(loaded, at("2026-12-27 23:59")));
        assert!(!renewed(loaded, at("2026-12-28 05:59")));
        assert!(renewed(loaded, at("2026-12-28 06:00")));
        assert!(renewed(loaded, at("2027-01-03 05:00")));
        // Loaded in the small hours, it is renewed that same morning.
        assert!(renewed(at("2026-12-28 02:00"), at("2026-12-28 06:00")));
        assert!(!renewed(at("2026-12-28 06:00"), at("2026-12-29 05:59")));
    }

    #[test]
    fn midnight_and_the_parts_of_the_day_wake_the_page() {
        assert_ne!(shown_time(at("2026-12-27 23:59")), shown_time(at("2026-12-28 00:00")));
        assert_ne!(shown_time(at("2026-12-27 10:59")), shown_time(at("2026-12-27 11:00")));
        assert_eq!(shown_time(at("2026-12-27 14:00")), shown_time(at("2026-12-27 17:59")));
    }

    #[test]
    fn only_an_account_has_a_leading_list() {
        let list = |id| Playlist {
            id,
            name: String::new(),
            cover: bern::media::MediaSource::new(""),
            detail: String::new(),
            owned: false,
            liked: false,
        };
        let picks = [list(1), list(2)];
        let ids = |lists: &[Playlist]| lists.iter().map(|one| one.id).collect::<Vec<_>>();
        let (lead, more) = split(&picks, true);
        assert_eq!((lead.map(|one| one.id), ids(&more)), (Some(1), vec![2]));
        let (lead, more) = split(&picks, false);
        assert_eq!((lead.is_some(), ids(&more)), (false, vec![1, 2]));
        assert!(split(&[], true).0.is_none());

        let mut engine = RecommendEngine::default();
        let mut flags = |picks: &[Playlist], signed_in| {
            engine.state.picks = picks.to_vec();
            engine.signed_in = signed_in;
            engine.arrange();
            (engine.state.has_picks, engine.state.has_more)
        };
        assert_eq!(flags(&picks, true), (true, true));
        assert_eq!(flags(&picks[..1], true), (true, false));
        assert_eq!(flags(&picks[..1], false), (true, true));
        assert_eq!(flags(&[], false), (false, false));
    }
}
