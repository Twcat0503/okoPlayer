//! The engine of okoPlayer's own additions. It asks NetEase for the songs
//! similar to a few others, away from the engine; `wake` takes them in and
//! hands them to the core, which plays a song of them by its place. It also
//! changes the quality of downloads and how they are named and sorted, which
//! the core reads from `enji_kit::downloads`, and the sound output, which the
//! thread that plays reads from `enji_kit::output`. How the desktop lyrics
//! float is kept in `enji_kit::floating`; the core changes it too, when the
//! lyrics' own control is pressed.

use bern::CommandError;
use enji_kit::{cache, convert, downloads, floating, output};
use enji_protocol::enji::{self, DesktopLyricValue, Song, Source};
use oko_protocol::oko::{
    self, CacheLimit, DownloadFolders, DownloadNaming, DownloadQuality, LyricSecondLine, MiniSize, SoundOutput, State,
};
use serde_json::Value;
use std::{
    collections::HashSet,
    sync::{Arc, Mutex},
};

/// How many songs are asked about at once.
const SEEDS: usize = 4;

/// The second line of the desktop lyrics, of the first one's size.
const SECOND_SIZE: f64 = 16.0 / 28.0;

/// What a load brought back: the songs, or nothing when NetEase answered for
/// none of the seeds.
type Loaded = Option<Vec<Song>>;

pub struct OkoEngine {
    state: State,
    /// What loads brought back, each with its number, for `wake`.
    inbox: Arc<Mutex<Vec<(u64, Loaded)>>>,
    /// Each load gets a new number; what an older one brings is dropped.
    load: u64,
    /// The seeds of the list loaded or loading; none after a failure.
    seeds: Vec<i64>,
    netease: bool,
    /// The core's state was read once, as the engine started.
    started: bool,
    /// The local copies and play counts the songs show.
    dressed: u64,
    /// The names of the outputs plugged in, as last listed, for `wake`.
    listed: Arc<Mutex<Option<Vec<String>>>>,
    /// Lists the outputs again when they change, once they were asked for.
    outputs_watch: Option<bern::audio_output::Subscription>,
    /// How the desktop lyrics float, as last shown.
    floating: floating::Choices,
    /// Bytes left in the managed cache directories, from background work.
    cache_bytes: Arc<Mutex<Option<u64>>>,
    /// The last `wake` changed nothing.
    quiet: bool,
}

impl Default for OkoEngine {
    fn default() -> Self {
        let choices = downloads::choices();
        let lyrics = floating::choices();
        Self {
            state: State {
                similar: Vec::new(),
                similar_loading: false,
                similar_failed: false,
                download_naming: naming_of(choices.naming),
                download_folders: folders_of(choices.folders),
                download_quality: quality_of(choices.quality),
                output_supported: output::SUPPORTED,
                outputs: Vec::new(),
                output: output::chosen().unwrap_or_default(),
                output_missing: false,
                mist_supported: floating::SUPPORTED,
                lyric_second_line: second_line_of(lyrics.second),
                lyric_by_word: lyrics.by_word,
                lyric_breaks: lyrics.breaks,
                lyric_density: lyrics.density,
                lyric_own_look: lyrics.own_look,
                mini_size: mini_size_of(lyrics.mini),
                cache_limit: cache_limit_of(cache::limit()),
                cache_size: String::new(),
                cache_clearing: false,
            },
            inbox: Arc::default(),
            load: 0,
            seeds: Vec::new(),
            netease: enji_kit::netease_on(),
            started: false,
            dressed: enji_kit::dressing(),
            listed: Arc::default(),
            outputs_watch: None,
            floating: lyrics,
            cache_bytes: Arc::default(),
            quiet: false,
        }
    }
}

fn naming_of(naming: downloads::Naming) -> DownloadNaming {
    match naming {
        downloads::Naming::ArtistTitle => DownloadNaming::ArtistTitle,
        downloads::Naming::TitleArtist => DownloadNaming::TitleArtist,
        downloads::Naming::Title => DownloadNaming::Title,
    }
}

fn folders_of(folders: downloads::Folders) -> DownloadFolders {
    match folders {
        downloads::Folders::Flat => DownloadFolders::Flat,
        downloads::Folders::Artist => DownloadFolders::Artist,
        downloads::Folders::ArtistAlbum => DownloadFolders::ArtistAlbum,
    }
}

fn quality_of(quality: Option<downloads::Quality>) -> DownloadQuality {
    match quality {
        None => DownloadQuality::Playback,
        Some(downloads::Quality::Standard) => DownloadQuality::Standard,
        Some(downloads::Quality::Higher) => DownloadQuality::Higher,
        Some(downloads::Quality::Exhigh) => DownloadQuality::Exhigh,
        Some(downloads::Quality::Lossless) => DownloadQuality::Lossless,
        Some(downloads::Quality::Hires) => DownloadQuality::Hires,
    }
}

fn second_line_of(second: floating::SecondLine) -> LyricSecondLine {
    match second {
        floating::SecondLine::Translation => LyricSecondLine::Translation,
        floating::SecondLine::Next => LyricSecondLine::Next,
        floating::SecondLine::None => LyricSecondLine::None,
    }
}

fn mini_size_of(size: floating::MiniSize) -> MiniSize {
    match size {
        floating::MiniSize::Small => MiniSize::Small,
        floating::MiniSize::Medium => MiniSize::Medium,
        floating::MiniSize::Large => MiniSize::Large,
    }
}

fn cache_limit_of(limit: cache::Limit) -> CacheLimit {
    match limit {
        cache::Limit::Mb128 => CacheLimit::Mb128,
        cache::Limit::Mb256 => CacheLimit::Mb256,
        cache::Limit::Mb512 => CacheLimit::Mb512,
        cache::Limit::Gb1 => CacheLimit::Gb1,
    }
}

fn to_kit_cache_limit(limit: &CacheLimit) -> cache::Limit {
    match limit {
        CacheLimit::Mb128 => cache::Limit::Mb128,
        CacheLimit::Mb256 => cache::Limit::Mb256,
        CacheLimit::Mb512 => cache::Limit::Mb512,
        CacheLimit::Gb1 => cache::Limit::Gb1,
    }
}

fn run_cache_work(
    slot: Arc<Mutex<Option<u64>>>,
    waker: Option<bern::wake::Waker>,
    work: impl FnOnce() -> u64 + Send + 'static,
) {
    std::thread::spawn(move || {
        let bytes = work();
        *slot.lock().unwrap_or_else(|e| e.into_inner()) = Some(bytes);
        if let Some(waker) = waker {
            waker.wake();
        }
    });
}

/// The outputs to choose from: the system's default, called `default`, those
/// plugged in, and the one `chosen` even when it is not.
fn outputs_of(default: String, names: &[String], chosen: &str) -> Vec<SoundOutput> {
    let absent = (!chosen.is_empty() && !names.iter().any(|name| name == chosen)).then_some(chosen);
    let named = names.iter().map(String::as_str).chain(absent);
    std::iter::once(SoundOutput { id: String::new(), name: default })
        .chain(named.map(|name| SoundOutput { id: name.to_owned(), name: name.to_owned() }))
        .collect()
}

fn default_output_label() -> String {
    if bern::platform::ui_language().trim().to_ascii_lowercase().starts_with("en") {
        "Follow System".into()
    } else {
        enji_kit::texts::shown("跟随系统")
    }
}

/// List the outputs away from the engine, into `listed`.
fn list_outputs(listed: Arc<Mutex<Option<Vec<String>>>>, waker: Option<bern::wake::Waker>) {
    std::thread::spawn(move || {
        let names = output::names();
        *listed.lock().unwrap_or_else(|e| e.into_inner()) = Some(names);
        if let Some(waker) = waker {
            waker.wake();
        }
    });
}

/// The first few distinct ids of NetEase songs among `seeds`.
fn chosen(seeds: &[i64]) -> Vec<i64> {
    let mut seen = HashSet::new();
    seeds.iter().copied().filter(|&id| id > 0 && seen.insert(id)).take(SEEDS).collect()
}

/// The songs found for each seed, in the seeds' order, each song once and
/// none of the seeds, numbered from the top.
fn joined(seeds: &[i64], found: Vec<Vec<Song>>) -> Vec<Song> {
    let mut seen: HashSet<i64> = seeds.iter().copied().collect();
    let songs = found.into_iter().flatten().filter(|song| seen.insert(song.id));
    let mut songs = enji_kit::renumbered(songs);
    for song in &mut songs {
        song.place = song.index;
    }
    songs
}

impl OkoEngine {
    fn set_similar(&mut self, mut songs: Vec<Song>) {
        enji_kit::dress_all(&mut songs);
        self.dressed = enji_kit::dressing();
        self.state.similar = songs;
        // The core plays them by their place.
        enji::calls::set_songs(Source::Similar, self.state.similar.clone());
    }

    /// Drop the list and whatever is on its way.
    fn forget(&mut self) {
        self.load += 1;
        self.seeds.clear();
        self.state.similar_loading = false;
        self.state.similar_failed = false;
        self.set_similar(Vec::new());
    }

    /// Get ready for a load of `seeds`: its number and the ids to ask about,
    /// or `None` when there is nothing to ask.
    fn begin(&mut self, seeds: &[i64]) -> Option<(u64, Vec<i64>)> {
        let ids = chosen(seeds);
        if ids.is_empty() || !self.netease {
            self.forget();
            return None;
        }
        if ids == self.seeds {
            return None;
        }
        self.load += 1;
        self.seeds = ids.clone();
        self.state.similar_loading = true;
        self.state.similar_failed = false;
        Some((self.load, ids))
    }

    fn show_outputs(&mut self, names: &[String]) {
        self.state.outputs = outputs_of(default_output_label(), names, &self.state.output);
        self.state.output_missing =
            !self.state.output.is_empty() && !names.iter().any(|name| *name == self.state.output);
    }

    /// Show how the desktop lyrics and the mini window float; whether that
    /// changed.
    fn show_floating(&mut self) -> bool {
        let choices = floating::choices();
        if choices == self.floating {
            return false;
        }
        self.floating = choices;
        self.state.lyric_second_line = second_line_of(choices.second);
        self.state.lyric_by_word = choices.by_word;
        self.state.lyric_breaks = choices.breaks;
        self.state.lyric_density = choices.density;
        self.state.lyric_own_look = choices.own_look;
        self.state.mini_size = mini_size_of(choices.mini);
        true
    }

    fn choose_floating(&mut self, change: impl FnOnce(&mut floating::Choices)) -> Result<(), CommandError> {
        floating::choose(change);
        self.show_floating();
        Ok(())
    }

    /// Take in what the loads brought back; whether any of it was current.
    fn take_in(&mut self) -> bool {
        let arrived: Vec<Loaded> = {
            let mut inbox = self.inbox.lock().unwrap_or_else(|e| e.into_inner());
            inbox.drain(..).filter(|(load, _)| *load == self.load).map(|(_, one)| one).collect()
        };
        let any = !arrived.is_empty();
        for one in arrived {
            self.state.similar_loading = false;
            match one {
                Some(songs) => self.set_similar(songs),
                None => {
                    self.state.similar_failed = true;
                    // Asked again, they are tried again.
                    self.seeds.clear();
                }
            }
        }
        any
    }
}

impl oko::Commands for OkoEngine {
    fn load_similar(&mut self, seeds: Vec<i64>) -> Result<(), CommandError> {
        let Some((load, ids)) = self.begin(&seeds) else { return Ok(()) };
        let (inbox, waker) = (self.inbox.clone(), bern::wake::waker());
        enji_kit::runtime().spawn(async move {
            let asked: Vec<_> = ids
                .iter()
                .map(|&id| {
                    enji_kit::runtime().spawn(async move {
                        let query = enji_kit::query().param("id", &id.to_string());
                        let answer = enji_kit::client().simi_song(&query).await.ok()?;
                        Some(convert::songs(&answer.body["songs"], &Value::Null))
                    })
                })
                .collect();
            let mut found = Vec::new();
            for one in asked {
                if let Ok(Some(songs)) = one.await {
                    found.push(songs);
                }
            }
            let loaded = (!found.is_empty()).then(|| joined(&ids, found));
            inbox.lock().unwrap_or_else(|e| e.into_inner()).push((load, loaded));
            if let Some(waker) = waker {
                waker.wake();
            }
        });
        Ok(())
    }

    fn set_download_naming(&mut self, naming: DownloadNaming) -> Result<(), CommandError> {
        let kept = match naming {
            DownloadNaming::ArtistTitle => downloads::Naming::ArtistTitle,
            DownloadNaming::TitleArtist => downloads::Naming::TitleArtist,
            DownloadNaming::Title => downloads::Naming::Title,
        };
        downloads::choose(|choices| choices.naming = kept);
        self.state.download_naming = naming;
        Ok(())
    }

    fn set_download_folders(&mut self, folders: DownloadFolders) -> Result<(), CommandError> {
        let kept = match folders {
            DownloadFolders::Flat => downloads::Folders::Flat,
            DownloadFolders::Artist => downloads::Folders::Artist,
            DownloadFolders::ArtistAlbum => downloads::Folders::ArtistAlbum,
        };
        downloads::choose(|choices| choices.folders = kept);
        self.state.download_folders = folders;
        Ok(())
    }

    fn set_download_quality(&mut self, quality: DownloadQuality) -> Result<(), CommandError> {
        let kept = match quality {
            DownloadQuality::Playback => None,
            DownloadQuality::Standard => Some(downloads::Quality::Standard),
            DownloadQuality::Higher => Some(downloads::Quality::Higher),
            DownloadQuality::Exhigh => Some(downloads::Quality::Exhigh),
            DownloadQuality::Lossless => Some(downloads::Quality::Lossless),
            DownloadQuality::Hires => Some(downloads::Quality::Hires),
        };
        downloads::choose(|choices| choices.quality = kept);
        self.state.download_quality = quality;
        Ok(())
    }

    fn set_output(&mut self, id: String) -> Result<(), CommandError> {
        output::choose(Some(id.clone()));
        self.state.output = id;
        // Whether it is plugged in shows once the outputs are listed again.
        self.state.output_missing = false;
        self.load_outputs()
    }

    fn load_outputs(&mut self) -> Result<(), CommandError> {
        if !output::SUPPORTED {
            return Ok(());
        }
        let (listed, waker) = (self.listed.clone(), bern::wake::waker());
        if self.outputs_watch.is_none() {
            let (listed, waker) = (listed.clone(), waker.clone());
            self.outputs_watch =
                Some(bern::audio_output::subscribe(move |_| list_outputs(listed.clone(), waker.clone())));
        }
        list_outputs(listed, waker);
        Ok(())
    }

    fn set_lyric_second_line(&mut self, line: LyricSecondLine) -> Result<(), CommandError> {
        self.choose_floating(|choices| {
            choices.second = match line {
                LyricSecondLine::Translation => floating::SecondLine::Translation,
                LyricSecondLine::Next => floating::SecondLine::Next,
                LyricSecondLine::None => floating::SecondLine::None,
            }
        })
    }

    fn set_lyric_by_word(&mut self, on: bool) -> Result<(), CommandError> {
        self.choose_floating(|choices| choices.by_word = on)
    }

    fn set_lyric_breaks(&mut self, on: bool) -> Result<(), CommandError> {
        self.choose_floating(|choices| choices.breaks = on)
    }

    fn set_lyric_density(&mut self, percent: f64) -> Result<(), CommandError> {
        if !percent.is_finite() {
            return Ok(());
        }
        self.choose_floating(|choices| choices.density = percent.round().clamp(0.0, 100.0))
    }

    fn set_lyric_own_look(&mut self, on: bool) -> Result<(), CommandError> {
        self.choose_floating(|choices| choices.own_look = on)
    }

    fn set_floating_size(&mut self, points: f64) -> Result<(), CommandError> {
        enji::calls::set_desktop_lyric_value(DesktopLyricValue::PrimarySize, points);
        enji::calls::set_desktop_lyric_value(DesktopLyricValue::SecondarySize, (points * SECOND_SIZE).round());
        Ok(())
    }

    fn set_mini_size(&mut self, size: MiniSize) -> Result<(), CommandError> {
        self.choose_floating(|choices| {
            choices.mini = match size {
                MiniSize::Small => floating::MiniSize::Small,
                MiniSize::Medium => floating::MiniSize::Medium,
                MiniSize::Large => floating::MiniSize::Large,
            }
        })
    }

    fn load_cache(&mut self) -> Result<(), CommandError> {
        run_cache_work(self.cache_bytes.clone(), bern::wake::waker(), cache::size);
        Ok(())
    }

    fn set_cache_limit(&mut self, limit: CacheLimit) -> Result<(), CommandError> {
        let kit_limit = to_kit_cache_limit(&limit);
        cache::set_limit(kit_limit);
        self.state.cache_limit = limit;
        run_cache_work(self.cache_bytes.clone(), bern::wake::waker(), move || cache::trim(kit_limit));
        Ok(())
    }

    fn clear_cache(&mut self) -> Result<(), CommandError> {
        self.state.cache_clearing = true;
        run_cache_work(self.cache_bytes.clone(), bern::wake::waker(), cache::clear);
        Ok(())
    }

    fn netease_changed(&mut self, on: bool) -> Result<(), CommandError> {
        self.netease = on;
        if !on {
            self.forget();
        }
        Ok(())
    }

    fn account_changed(&mut self, _signed_in: bool) -> Result<(), CommandError> {
        // The next load asks as the new account.
        self.forget();
        Ok(())
    }
}

impl oko::Engine for OkoEngine {
    fn state(&self) -> &State {
        &self.state
    }

    fn wake(&mut self) {
        let first = !self.started;
        if first {
            self.started = true;
            if let Some(flags) = enji_kit::core_flags() {
                self.netease = flags.netease;
            } else if let Some(core) = enji::current_state() {
                self.netease = core.netease;
            }
            if let Some(waker) = bern::wake::waker() {
                floating::listen(Box::new(move || {
                    waker.wake();
                }));
            }
            run_cache_work(self.cache_bytes.clone(), bern::wake::waker(), cache::trim_current);
        }
        self.quiet = !self.take_in() && !self.show_floating() && !first;
        let cache_bytes = self.cache_bytes.lock().unwrap_or_else(|e| e.into_inner()).take();
        if let Some(bytes) = cache_bytes {
            self.quiet = false;
            self.state.cache_size = cache::format_bytes(bytes);
            self.state.cache_clearing = false;
        }
        let listed = self.listed.lock().unwrap_or_else(|e| e.into_inner()).take();
        if let Some(names) = listed {
            self.quiet = false;
            self.show_outputs(&names);
        }
        // A copy found or a song played since: shown, and played, so.
        if enji_kit::dressing() != self.dressed {
            self.dressed = enji_kit::dressing();
            if !self.state.similar.is_empty() {
                self.quiet = false;
                let songs = std::mem::take(&mut self.state.similar);
                self.set_similar(songs);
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
    use oko::Engine as _;
    use serde_json::json;

    fn songs(ids: &[i64]) -> Vec<Song> {
        let list: Vec<Value> = ids.iter().map(|id| json!({ "id": id, "name": format!("s{id}") })).collect();
        convert::songs(&Value::Array(list), &Value::Null)
    }

    fn ids(list: &[Song]) -> Vec<i64> {
        list.iter().map(|song| song.id).collect()
    }

    fn engine() -> OkoEngine {
        OkoEngine { netease: true, ..OkoEngine::default() }
    }

    fn answer(engine: &OkoEngine, load: u64, loaded: Loaded) {
        engine.inbox.lock().unwrap().push((load, loaded));
    }

    #[test]
    fn an_output_that_is_not_plugged_in_stays_chosen() {
        let mut engine = engine();
        engine.state.output = "DAC".into();
        let ids = |engine: &OkoEngine| engine.state.outputs.iter().map(|one| one.id.clone()).collect::<Vec<_>>();

        engine.show_outputs(&["Speakers".into()]);
        assert_eq!(ids(&engine), ["", "Speakers", "DAC"]);
        assert!(engine.state.output_missing);

        engine.show_outputs(&["DAC".into(), "Speakers".into()]);
        assert_eq!(ids(&engine), ["", "DAC", "Speakers"]);
        assert!(!engine.state.output_missing);

        engine.state.output.clear();
        engine.show_outputs(&[]);
        assert_eq!(ids(&engine), [""]);
        assert!(!engine.state.output_missing);
    }

    #[test]
    fn the_first_four_distinct_ids_are_asked_about() {
        assert_eq!(chosen(&[0, -3, 5, 5, 6, 7, 8, 9]), [5, 6, 7, 8]);
        assert!(chosen(&[0, -1]).is_empty());
    }

    #[test]
    fn answers_are_joined_in_order_without_repeats_or_seeds() {
        let list = joined(&[1, 2], vec![songs(&[10, 2, 11]), songs(&[11, 1, 12])]);
        assert_eq!(ids(&list), [10, 11, 12]);
        for (place, song) in list.iter().enumerate() {
            assert_eq!((song.index, song.place, song.rank), (place as i64, place as i64, place as i64 + 1));
        }
    }

    #[test]
    fn the_same_seeds_are_asked_once_and_again_after_a_failure() {
        let mut engine = engine();
        let (load, _) = engine.begin(&[1, 2]).unwrap();
        assert!(engine.state().similar_loading);
        assert!(engine.begin(&[1, 2, 2]).is_none());
        answer(&engine, load, Some(songs(&[10])));
        assert!(engine.take_in());
        assert!(!engine.state().similar_loading);
        assert!(engine.begin(&[1, 2]).is_none());

        let (load, _) = engine.begin(&[3]).unwrap();
        answer(&engine, load, None);
        engine.take_in();
        assert!(engine.state().similar_failed);
        assert_eq!(ids(&engine.state().similar), [10]);
        assert!(engine.begin(&[3]).is_some());
        assert!(!engine.state().similar_failed);
    }

    #[test]
    fn no_ids_netease_off_or_another_account_empty_the_list() {
        let mut engine = engine();
        let (load, _) = engine.begin(&[1]).unwrap();
        answer(&engine, load, Some(songs(&[10])));
        engine.take_in();
        assert!(engine.begin(&[]).is_none());
        assert!(engine.state().similar.is_empty());

        let (old, _) = engine.begin(&[1]).unwrap();
        oko::Commands::account_changed(&mut engine, true).unwrap();
        answer(&engine, old, Some(songs(&[10])));
        assert!(!engine.take_in());
        assert!(engine.state().similar.is_empty());
        assert!(engine.begin(&[1]).is_some());

        oko::Commands::netease_changed(&mut engine, false).unwrap();
        assert!(engine.begin(&[1]).is_none());
        assert!(!engine.state().similar_loading);
    }

    #[test]
    fn cache_wake_updates_size_and_clears_busy_flag() {
        let mut engine = engine();
        engine.started = true;
        engine.state.cache_clearing = true;
        *engine.cache_bytes.lock().unwrap() = Some(3 * 1024 * 1024);
        engine.wake();
        assert!(!engine.quiet());
        assert_eq!(engine.state().cache_size, "3.0 MB");
        assert!(!engine.state().cache_clearing);
    }
}
