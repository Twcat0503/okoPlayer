//! The link to the Discord app on this computer: a named pipe on Windows, a
//! socket elsewhere. A frame is a code, a length and JSON.

use crate::activity::{activity, same};
use discord_protocol::discord::LinkStatus;
use enji_kit::playing::Playing;
use serde_json::{Value, json};
use std::{future::Future, io, time::Duration};
use tokio::{
    io::{AsyncRead, AsyncReadExt, AsyncWrite, AsyncWriteExt, ReadHalf, WriteHalf},
    sync::{mpsc, watch},
    task::JoinHandle,
    time::{Instant, sleep, sleep_until, timeout},
};

const HANDSHAKE: u32 = 0;
const FRAME: u32 = 1;
const CLOSE: u32 = 2;
const PING: u32 = 3;
const PONG: u32 = 4;

/// Discord accepts about five updates in 20 seconds.
const MIN_INTERVAL: Duration = Duration::from_secs(4);
/// How often Discord is looked for while a song plays and it is not open.
const RETRY: Duration = Duration::from_secs(15);
/// How long Discord, or NetEase for a cover, may take to answer.
const PATIENCE: Duration = Duration::from_secs(5);
/// Interval for proactive IPC keepalive pings.
const HEARTBEAT: Duration = Duration::from_secs(30);
/// Drop the connection when no frame arrives for this long.
const STALE: Duration = Duration::from_secs(60);
/// No answer of Discord's is near this long.
const LONGEST: usize = 1 << 20;

trait Wire: AsyncRead + AsyncWrite + Send + Unpin {}
impl<T: AsyncRead + AsyncWrite + Send + Unpin> Wire for T {}

/// Where Discord may be listening. `OKOPLAYER_DISCORD_PIPE` names another
/// place, to try the status without the real Discord.
pub fn addresses() -> Vec<String> {
    let numbered = |base: &str| (0..10).map(|n| format!("{base}-{n}")).collect::<Vec<_>>();
    if let Ok(base) = std::env::var("OKOPLAYER_DISCORD_PIPE") {
        return numbered(&base);
    }
    #[cfg(windows)]
    {
        numbered(r"\\.\pipe\discord-ipc")
    }
    #[cfg(not(windows))]
    {
        let folder = ["XDG_RUNTIME_DIR", "TMPDIR", "TMP", "TEMP"].iter().find_map(|name| std::env::var(name).ok()).unwrap_or_else(|| "/tmp".into());
        let folder = folder.trim_end_matches('/');
        [
            "",
            "/app/com.discordapp.Discord",
            "/app/com.discordapp.DiscordCanary",
            "/app/com.discordapp.DiscordPTB",
            "/app/dev.vencord.Vesktop",
            "/snap.discord",
        ]
        .iter()
        .flat_map(|inner| numbered(&format!("{folder}{inner}/discord-ipc")))
        .collect()
    }
}

#[cfg(windows)]
async fn dial(address: &str) -> io::Result<Box<dyn Wire>> {
    Ok(Box::new(tokio::net::windows::named_pipe::ClientOptions::new().open(address)?))
}

#[cfg(unix)]
async fn dial(address: &str) -> io::Result<Box<dyn Wire>> {
    Ok(Box::new(tokio::net::UnixStream::connect(address).await?))
}

#[cfg(not(any(windows, unix)))]
async fn dial(_: &str) -> io::Result<Box<dyn Wire>> {
    Err(io::ErrorKind::Unsupported.into())
}

async fn write(out: &mut (impl AsyncWrite + Unpin), code: u32, payload: &Value) -> io::Result<()> {
    let body = payload.to_string();
    let mut frame = Vec::with_capacity(8 + body.len());
    frame.extend_from_slice(&code.to_le_bytes());
    frame.extend_from_slice(&(body.len() as u32).to_le_bytes());
    frame.extend_from_slice(body.as_bytes());
    out.write_all(&frame).await?;
    out.flush().await
}

async fn read(from: &mut (impl AsyncRead + Unpin)) -> io::Result<(u32, Value)> {
    let (code, length) = (from.read_u32_le().await?, from.read_u32_le().await? as usize);
    if length > LONGEST {
        return Err(io::ErrorKind::InvalidData.into());
    }
    let mut body = vec![0; length];
    from.read_exact(&mut body).await?;
    Ok((code, serde_json::from_slice(&body).unwrap_or(Value::Null)))
}

async fn patiently<T>(work: impl Future<Output = io::Result<T>>) -> io::Result<T> {
    timeout(PATIENCE, work).await.unwrap_or_else(|_| Err(io::ErrorKind::TimedOut.into()))
}

enum Unlinked {
    /// Discord is not open.
    Missing,
    /// Discord does not know the application.
    Refused,
}

/// What Discord says is read apart from what it is told: a frame half read
/// must not be given up.
struct Link {
    out: WriteHalf<Box<dyn Wire>>,
    frames: mpsc::Receiver<(u32, Value)>,
    reader: JoinHandle<()>,
}

impl Drop for Link {
    fn drop(&mut self) {
        self.reader.abort();
    }
}

async fn listen(mut from: ReadHalf<Box<dyn Wire>>, frames: mpsc::Sender<(u32, Value)>) {
    while let Ok(frame) = read(&mut from).await {
        if frames.send(frame).await.is_err() {
            return;
        }
    }
}

impl Link {
    async fn open(id: &str, addresses: &[String]) -> Result<Self, Unlinked> {
        for address in addresses {
            let Ok(wire) = patiently(dial(address)).await else { continue };
            let (mut from, mut out) = tokio::io::split(wire);
            let answer = patiently(async {
                write(&mut out, HANDSHAKE, &json!({ "v": 1, "client_id": id })).await?;
                read(&mut from).await
            });
            match answer.await {
                Ok((FRAME, answer)) if answer["evt"] == "READY" => {
                    let (tx, frames) = mpsc::channel(8);
                    return Ok(Self { out, frames, reader: tokio::spawn(listen(from, tx)) });
                }
                Ok((CLOSE | FRAME, _)) => return Err(Unlinked::Refused),
                _ => continue,
            }
        }
        Err(Unlinked::Missing)
    }

    async fn send(&mut self, code: u32, payload: &Value) -> io::Result<()> {
        patiently(write(&mut self.out, code, payload)).await
    }

    /// Show an activity, or nothing.
    async fn show(&mut self, shown: Option<Value>) -> io::Result<()> {
        let nonce = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map_or(0, |since| since.as_nanos());
        self.send(FRAME, &json!({
            "cmd": "SET_ACTIVITY",
            "args": { "pid": std::process::id(), "activity": shown },
            "nonce": nonce.to_string(),
        }))
        .await
    }
}

/// The web address of the last song's cover, asked of NetEase when this
/// device only has a copy of the picture.
#[derive(Default)]
struct Covers {
    last: Option<(i64, String)>,
}

impl Covers {
    async fn of(&mut self, song: &Playing) -> Option<String> {
        if song.cover.starts_with("https://") {
            return Some(song.cover.clone());
        }
        if song.id <= 0 {
            return None;
        }
        if let Some((_, url)) = self.last.as_ref().filter(|(id, _)| *id == song.id) {
            return Some(url.clone());
        }
        let client = enji_kit::client();
        let query = enji_kit::query().param("ids", &song.id.to_string());
        let answer = timeout(PATIENCE, client.song_detail(&query)).await.ok()?.ok()?;
        let url = enji_kit::convert::cover(answer.body["songs"][0]["al"]["picUrl"].as_str()?, 200).url;
        self.last = Some((song.id, url.clone()));
        Some(url)
    }
}

fn button() -> &'static str {
    match bern::platform::ui_language().as_str() {
        tag if tag.starts_with("zh-Hant") => "在網易雲音樂開啟",
        tag if tag.starts_with("zh") => "在网易云音乐打开",
        _ => "Open in NetEase Music",
    }
}

enum End {
    /// Discord went away.
    Lost,
    /// The status was turned off, or starts over.
    Stopped,
}

async fn keep_showing(link: &mut Link, wanted: &mut watch::Receiver<Option<Playing>>, covers: &mut Covers) -> End {
    let mut shown: Option<Playing> = None;
    let mut next_send = Instant::now();
    let mut last_seen = Instant::now();
    let mut heartbeat = tokio::time::interval_at(Instant::now() + HEARTBEAT, HEARTBEAT);
    heartbeat.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Delay);
    loop {
        let target = wanted.borrow_and_update().clone();
        tokio::select! {
            frame = link.frames.recv() => match frame {
                Some((PING, payload)) => {
                    last_seen = Instant::now();
                    if link.send(PONG, &payload).await.is_err() { return End::Lost }
                }
                Some((FRAME, payload)) => {
                    last_seen = Instant::now();
                    if payload["evt"] == "ERROR" {
                        eprintln!("discord: {}", payload["data"]);
                    }
                }
                None | Some((CLOSE, _)) => return End::Lost,
                Some(_) => last_seen = Instant::now(),
            },
            _ = heartbeat.tick() => {
                if last_seen.elapsed() >= STALE {
                    return End::Lost;
                }
                if link.send(PING, &json!({})).await.is_err() {
                    return End::Lost;
                }
            }
            _ = sleep_until(next_send), if !same(&shown, &target) => {
                let what = match &target {
                    Some(song) => {
                        let cover = covers.of(song).await;
                        Some(activity(song, cover.as_deref(), button()))
                    }
                    None => None,
                };
                if link.show(what).await.is_err() {
                    return End::Lost;
                }
                shown = target;
                next_send = Instant::now() + MIN_INTERVAL;
            }
            changed = wanted.changed() => if changed.is_err() {
                if shown.is_some() && link.show(None).await.is_ok() {
                    // Closing at once could take the last frame with it.
                    let _ = timeout(Duration::from_secs(1), link.frames.recv()).await;
                }
                return End::Stopped;
            },
        }
    }
}

/// Show what `wanted` holds until its sender goes.
pub async fn run(id: String, addresses: Vec<String>, mut wanted: watch::Receiver<Option<Playing>>, tell: impl Fn(LinkStatus) + Send) {
    let mut covers = Covers::default();
    loop {
        // Discord is not looked for before there is something to show.
        if wanted.wait_for(Option::is_some).await.is_err() {
            return;
        }
        match Link::open(&id, &addresses).await {
            Ok(mut link) => {
                tell(LinkStatus::Connected);
                if let End::Stopped = keep_showing(&mut link, &mut wanted, &mut covers).await {
                    return;
                }
                tell(LinkStatus::NoDiscord);
            }
            Err(Unlinked::Missing) => tell(LinkStatus::NoDiscord),
            Err(Unlinked::Refused) => return tell(LinkStatus::Refused),
        }
        let retry = sleep(RETRY);
        tokio::pin!(retry);
        loop {
            tokio::select! {
                _ = &mut retry => break,
                changed = wanted.changed() => if changed.is_err() { return },
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::activity::sample;
    use std::sync::{Arc, Mutex};

    /// A stand-in for Discord, at an address no other test uses.
    #[cfg(windows)]
    struct Stand {
        address: String,
        next: tokio::net::windows::named_pipe::NamedPipeServer,
    }

    #[cfg(windows)]
    impl Stand {
        fn new(name: &str) -> Self {
            let address = format!(r"\\.\pipe\okoplayer-test-{}-{name}", std::process::id());
            let next = tokio::net::windows::named_pipe::ServerOptions::new().first_pipe_instance(true).create(&address).unwrap();
            Self { address, next }
        }

        async fn accept(&mut self) -> Box<dyn Wire> {
            self.next.connect().await.unwrap();
            let next = tokio::net::windows::named_pipe::ServerOptions::new().create(&self.address).unwrap();
            Box::new(std::mem::replace(&mut self.next, next))
        }
    }

    #[cfg(unix)]
    struct Stand {
        address: String,
        listener: tokio::net::UnixListener,
    }

    #[cfg(unix)]
    impl Stand {
        fn new(name: &str) -> Self {
            let address = std::env::temp_dir().join(format!("oko-{}-{name}", std::process::id()));
            let _ = std::fs::remove_file(&address);
            let listener = tokio::net::UnixListener::bind(&address).unwrap();
            Self { address: address.to_string_lossy().into_owned(), listener }
        }

        async fn accept(&mut self) -> Box<dyn Wire> {
            Box::new(self.listener.accept().await.unwrap().0)
        }
    }

    async fn greet(wire: &mut Box<dyn Wire>) {
        let (code, hello) = read(wire).await.unwrap();
        assert_eq!((code, &hello["client_id"]), (HANDSHAKE, &json!("12345678901234567")));
        write(wire, FRAME, &json!({ "cmd": "DISPATCH", "evt": "READY" })).await.unwrap();
    }

    async fn hear(wire: &mut Box<dyn Wire>) -> Value {
        let (code, said) = timeout(Duration::from_secs(10), read(wire)).await.unwrap().unwrap();
        assert_eq!((code, &said["cmd"]), (FRAME, &json!("SET_ACTIVITY")));
        write(wire, FRAME, &json!({ "cmd": "SET_ACTIVITY", "nonce": said["nonce"] })).await.unwrap();
        said["args"]["activity"].clone()
    }

    type Said = Arc<Mutex<Vec<LinkStatus>>>;

    fn start(address: String, playing: Option<Playing>) -> (watch::Sender<Option<Playing>>, Said, JoinHandle<()>) {
        let (tx, rx) = watch::channel(playing);
        let said = Said::default();
        let heard = said.clone();
        let task = tokio::spawn(run("12345678901234567".into(), vec![address], rx, move |link| heard.lock().unwrap().push(link)));
        (tx, said, task)
    }

    #[tokio::test]
    async fn a_song_shows_changes_and_clears() {
        let mut discord = Stand::new("shows");
        let (tx, said, task) = start(discord.address.clone(), Some(sample("第一首")));
        let mut wire = discord.accept().await;
        greet(&mut wire).await;
        assert_eq!(hear(&mut wire).await["details"], "第一首");

        // Only the last of several quick changes goes out, and not at once.
        let asked = Instant::now();
        tx.send_replace(Some(sample("第二首")));
        tokio::task::yield_now().await;
        tx.send_replace(Some(sample("第三首")));
        assert_eq!(hear(&mut wire).await["details"], "第三首");
        assert!(asked.elapsed() > Duration::from_secs(3));

        // A ping is answered while nothing changes.
        write(&mut wire, PING, &json!({ "n": 1 })).await.unwrap();
        assert_eq!(read(&mut wire).await.unwrap(), (PONG, json!({ "n": 1 })));

        // Turned off: cleared right away.
        drop(tx);
        assert_eq!(hear(&mut wire).await, Value::Null);
        task.await.unwrap();
        assert_eq!(*said.lock().unwrap(), [LinkStatus::Connected]);
    }

    #[tokio::test]
    async fn a_pause_clears_the_status() {
        let mut discord = Stand::new("pause");
        let (tx, _, _) = start(discord.address.clone(), Some(sample("歌名")));
        let mut wire = discord.accept().await;
        greet(&mut wire).await;
        hear(&mut wire).await;
        tx.send_replace(None);
        assert_eq!(hear(&mut wire).await, Value::Null);
    }

    #[tokio::test]
    async fn an_unknown_application_is_refused_and_not_tried_again() {
        let mut discord = Stand::new("refused");
        let (_tx, said, task) = start(discord.address.clone(), Some(sample("歌名")));
        let mut wire = discord.accept().await;
        read(&mut wire).await.unwrap();
        write(&mut wire, CLOSE, &json!({ "code": 4000, "message": "Invalid Client ID" })).await.unwrap();
        task.await.unwrap();
        assert_eq!(*said.lock().unwrap(), [LinkStatus::Refused]);
    }

    #[tokio::test(start_paused = true)]
    async fn discord_is_looked_for_only_while_a_song_plays() {
        let (tx, said, _task) = start("/nowhere/discord".into(), None);
        sleep(Duration::from_secs(60)).await;
        assert!(said.lock().unwrap().is_empty());
        tx.send_replace(Some(sample("歌名")));
        sleep(Duration::from_secs(40)).await;
        assert_eq!(said.lock().unwrap().len(), 3);
        tx.send_replace(None);
        sleep(Duration::from_secs(300)).await;
        assert_eq!(said.lock().unwrap().len(), 3);
    }

    #[tokio::test]
    async fn it_says_when_discord_goes_away() {
        let mut discord = Stand::new("away");
        let (_tx, said, _task) = start(discord.address.clone(), Some(sample("歌名")));
        let mut wire = discord.accept().await;
        greet(&mut wire).await;
        hear(&mut wire).await;
        drop(wire);
        for _ in 0..100 {
            if said.lock().unwrap().len() == 2 { break; }
            sleep(Duration::from_millis(20)).await;
        }
        assert_eq!(*said.lock().unwrap(), [LinkStatus::Connected, LinkStatus::NoDiscord]);
    }
}
