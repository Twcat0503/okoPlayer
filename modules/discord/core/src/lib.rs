//! The engine of the Discord status. A task of its own talks to the Discord
//! app on this computer while the status is on; `wake` takes in how that
//! goes. Off, nothing runs and nothing is connected.

mod activity;
mod link;

use bern::CommandError;
use discord_protocol::discord::{self, LinkStatus, State};
use enji_kit::{playing, store};
use serde_json::json;
use std::sync::{Arc, Mutex};
use tokio::sync::watch;

const FILE: &str = "discord.json";
const DEVELOPER_PAGE: &str = "https://discord.com/developers/applications";

pub struct DiscordEngine {
    state: State,
    /// How the link of this run stands, for `wake`.
    inbox: Arc<Mutex<Option<(u64, LinkStatus)>>>,
    /// Each start gets a new number; what an older one says is dropped.
    run: u64,
    started: bool,
    /// The last `wake` changed nothing.
    quiet: bool,
}

/// Discord's ids are numbers of 17 to 20 digits.
fn is_app_id(id: &str) -> bool {
    (17..=20).contains(&id.len()) && id.bytes().all(|b| b.is_ascii_digit())
}

impl Default for DiscordEngine {
    fn default() -> Self {
        let saved = store::read(FILE);
        let app_id = saved["app_id"].as_str().filter(|id| is_app_id(id)).unwrap_or_default().to_owned();
        Self {
            state: State {
                enabled: saved["enabled"].as_bool().unwrap_or(false),
                app_id,
                id_invalid: false,
                link: LinkStatus::Off,
            },
            inbox: Arc::default(),
            run: 0,
            started: false,
            quiet: false,
        }
    }
}

impl DiscordEngine {
    fn save(&self) {
        store::write(FILE, &json!({ "enabled": self.state.enabled, "app_id": self.state.app_id }));
    }

    /// Start, start over or stop, as the settings are now.
    fn apply(&mut self) {
        self.run += 1;
        // The task of the run before ends when its sender goes.
        playing::listen(None);
        self.state.link = match (self.state.enabled, self.state.app_id.is_empty()) {
            (false, _) => LinkStatus::Off,
            (true, true) => LinkStatus::NeedsId,
            (true, false) => LinkStatus::Ready,
        };
        if self.state.link != LinkStatus::Ready {
            return;
        }
        let (tx, rx) = watch::channel(None);
        let (run, inbox, waker) = (self.run, self.inbox.clone(), bern::wake::waker());
        let tell = move |link: LinkStatus| {
            *inbox.lock().unwrap_or_else(|e| e.into_inner()) = Some((run, link));
            if let Some(waker) = &waker {
                waker.wake();
            }
        };
        enji_kit::runtime().spawn(link::run(self.state.app_id.clone(), link::addresses(), rx, tell));
        playing::listen(Some(Box::new(move |now| {
            tx.send_replace(now);
        })));
    }
}

impl discord::Commands for DiscordEngine {
    fn set_enabled(&mut self, on: bool) -> Result<(), CommandError> {
        self.state.enabled = on;
        self.save();
        self.apply();
        Ok(())
    }

    fn set_app_id(&mut self, id: String) -> Result<(), CommandError> {
        let id = id.trim();
        self.state.id_invalid = !id.is_empty() && !is_app_id(id);
        if self.state.id_invalid || id == self.state.app_id && self.state.link != LinkStatus::Refused {
            return Ok(());
        }
        self.state.app_id = id.to_owned();
        self.save();
        self.apply();
        Ok(())
    }

    fn open_developer_page(&mut self) -> Result<(), CommandError> {
        bern::platform::open_https(DEVELOPER_PAGE)
    }
}

impl discord::Engine for DiscordEngine {
    fn state(&self) -> &State {
        &self.state
    }

    fn wake(&mut self) {
        let first = !self.started;
        if first {
            self.started = true;
            self.apply();
        }
        let heard = self.inbox.lock().unwrap_or_else(|e| e.into_inner()).take();
        let news = heard.filter(|(run, link)| *run == self.run && *link != self.state.link);
        self.quiet = !first && news.is_none();
        if let Some((_, link)) = news {
            self.state.link = link;
        }
    }

    fn quiet(&self) -> bool {
        self.quiet
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_application_id_is_a_long_number() {
        assert!(is_app_id("12345678901234567"));
        assert!(is_app_id("12345678901234567890"));
        for wrong in ["", "1234567890123456", "123456789012345678901", "1234567890123456a", "１２３４５６７８９０１２３４５６７"] {
            assert!(!is_app_id(wrong), "{wrong}");
        }
    }
}
