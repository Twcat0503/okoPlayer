<div align="center">

<img src="assets/icon/okoplayer.svg" width="112" alt="okoPlayer icon">

<h1>okoPlayer</h1>

<p><b>NetEase Cloud Music version</b></p>

<p>A native NetEase Cloud Music player for Windows and macOS</p>

<p><sub>A third-party client. Not made by or affiliated with NetEase.</sub></p>

<p><a href="README.md">繁體中文</a> · <b>English</b></p>

</div>

okoPlayer plays NetEase Cloud Music on your computer as a native app, with no embedded web page. It is based on [Enji](https://github.com/MCDFsteve/Enji) 0.7.5, and takes its name, icon and oko theme from [okoPlayer](https://github.com/Okowa0814/okoPlayer). The original okoPlayer plays YouTube Music; this version plays NetEase Cloud Music.

## Platforms

| Platform | Status | Interface |
|---|---|---|
| Windows | 1.0.0 | WinUI 3 |
| macOS | 1.0.0 | SwiftUI |
| Linux | Not developed yet | — |

Installers will be on the [Releases](https://github.com/Twcat0503/okoPlayer/releases) page, and you can also build from source.

## Screenshots

The account, songs, covers and lyrics shown are invented.

| | Home | Now playing |
|---|---|---|
| Windows | <img src="docs/screenshots/windows-home.png" alt="Home on Windows"> | <img src="docs/screenshots/windows-now-playing.png" alt="The playing page with lyrics on Windows"> |
| macOS | <img src="docs/screenshots/macos-home.png" alt="Home on macOS"> | <img src="docs/screenshots/macos-now-playing.png" alt="The playing page with lyrics on macOS"> |

## Features

**Listening**

- Daily songs, recommended playlists, Personal FM, Heart Mode and charts. Without signing in you can still browse charts, search and play free songs.
- Sign in by scanning a QR code with the NetEase Cloud Music app. Your sign-in stays on your computer, encrypted with DPAPI on Windows and kept in the Keychain on macOS.
- Browse the playlists you made or saved, create new ones, add or remove songs, like songs, and look back at what you played.
- Standard, higher, extreme, lossless or Hi-Res quality, depending on what your account may play. Downloads can use a quality of their own.
- Play MP3, FLAC, M4A, WAV, OGG and other files on your computer, and search them together with NetEase Cloud Music.

**Lyrics**

- Lyrics scroll with the song; click a line to jump there. Translations, word-by-word highlighting and Japanese furigana are supported.
- Desktop lyrics float above other windows. You can adjust their size, the density of the mist and the second line; once locked, clicks go through them.
- The mini window comes in three sizes, with the play queue beside it.

**System integration**

- Media keys, the system's media controls, global shortcuts, the notification area and the menu bar.
- Choose an output device; if it is unplugged, playback moves to the system default.
- Show what you are listening to on Discord, off by default.
- Updating from within the app: check, download and install a new version.
- Traditional Chinese, Simplified Chinese and English, in light or dark to match the system.

### Only on Windows so far

- The oko theme, lit by the cover of the current song.
- Turning furigana on or off from the playing page. On macOS this is in Settings.
- Choosing a playlist to open by default.
- A size limit and clearing for cached playlists and streams. On macOS only the picture cache is managed.
- The command line tool.

## Plans

- Compatibility with the YouTube Music version of [okoPlayer](https://github.com/Okowa0814/okoPlayer). Work has not started yet.

## Build from source

Both platforms need Git and [rustup](https://rustup.rs/). `rust-toolchain.toml` sets the Rust version.

### Windows

You also need the Visual Studio C++ build tools. The app uses WinUI 3 from Windows App Runtime 2; without it, the app falls back to the XAML built into Windows, which looks slightly different. Both are tested on Windows 11.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-windows.ps1
```

The script gets the pinned version of [Bern](https://github.com/AimesSoft/Bern), applies the fixes in `patches/` and builds the app. Then run:

```powershell
.\target\bern\windows\Okoplayer\okoplayer.exe
```

### macOS

You need macOS 27 or later, Apple silicon and Xcode; it has been built with Xcode 27.3.

```sh
xcodebuild -project macos/okoPlayer.xcodeproj -scheme okoPlayer -configuration Release -derivedDataPath target/xcode build
```

## Command line

The Windows build comes with `target\bern\windows\bin\okoplayer.exe`, which controls the running okoPlayer. It uses the same commands as the interface, so AI agents can drive the app with it too; its guide is `target\bern\windows\skills\okoplayer\SKILL.md`.

```powershell
okoplayer search search --text "song name"
okoplayer enji play --source Search --index 0
okoplayer enji toggle
okoplayer state enji.playing
```

## Project layout

| Path | What it is |
|---|---|
| `Bern.toml` | App name, identifier, icons and build settings for each platform |
| `shell/` | Windows, sidebar, styles, and which modules are on |
| `modules/enji/` | Playback, lyrics, downloads, local music, accounts and the main screens |
| `modules/recommend/`, `modules/charts/`, `modules/search/` | Home, charts and search |
| `modules/oko/` | Settings added by okoPlayer, and the mini window |
| `modules/discord/` | Discord status |
| `crates/oko-float/` | Desktop lyrics and floating windows on Windows |
| `crates/enji-probe/` | A tool that checks whether the NetEase Cloud Music API still answers |
| `patches/` | Fixes applied to Bern when building for Windows |
| `scripts/` | Scripts for building, translations and the licence list |
| `locales/` | Traditional Chinese translations |
| `docs/` | Documentation, licence list, screenshots and mockups |

## Documentation

These are in Traditional Chinese.

- [Requirements and differences from Enji](docs/okoPlayer.md)
- [Settings compared](docs/SETTINGS.md)
- [Windows interface](docs/UI_WINDOWS.md)
- [Desktop lyrics and mini window](docs/UI_FLOATING.md)
- [Change log](docs/LOG.md)

## Disclaimer

- okoPlayer is a third-party client, not an official NetEase Cloud Music app, and has no affiliation with NetEase.
- This project is for learning and technical exchange only.
- okoPlayer only plays, through NetEase Cloud Music's own interfaces, what your account could already listen to. It provides no music and does not get around membership or copyright restrictions.
- Songs, lyrics and covers belong to NetEase Cloud Music and their respective rights holders. Keep downloaded songs for your own listening and don't share them.
- Follow NetEase Cloud Music's terms of service and the laws where you live; you are responsible for how you use this project.
- If you hold rights and believe this project infringes them, please open an issue.

## License

okoPlayer's code is under the [MIT License](LICENSE), which keeps the copyright notice of Enji's author, MCDFSteve.

The cherry blossom icon is by [Okowa0814](https://github.com/Okowa0814) and is used with permission. It belongs to its author and is **not covered by the MIT License**.

The third-party components of the Windows app and their full licences are in [`docs/licenses/windows.txt`](docs/licenses/windows.txt).

## Thanks

| Project | Used for | License |
|---|---|---|
| [Enji](https://github.com/MCDFsteve/Enji) | What this project is based on: playback, the API integration and most of the interface | MIT |
| [okoPlayer](https://github.com/Okowa0814/okoPlayer) | The name, the cherry blossom icon and the design behind the oko theme | None stated |
| [Bern](https://github.com/AimesSoft/Bern) | The UI framework, which generates the WinUI 3 interface on Windows | MIT |
| [ncm-api-rs](https://github.com/SPlayer-Dev/ncm-api-rs) | The NetEase Cloud Music API | WTFPL |
| [Misuzu Music](https://github.com/AimesSoft/MisuzuMusic) | Enji's shuffle, local song matching and cover glow follow how it works | MIT |
| [Symphonia](https://github.com/pdeljanov/Symphonia) | Audio decoding | MPL-2.0 |
| [rodio](https://github.com/RustAudio/rodio) | Audio playback | MIT or Apache-2.0 |
| [Lofty](https://github.com/Serial-ATA/lofty-rs) | Reading and writing tags in music files | MIT or Apache-2.0 |
| [SudachiDict](https://github.com/WorksApplications/SudachiDict) | Readings for Japanese furigana, including parts of UniDic and NEologd | Apache-2.0 |
| [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons) | Some of the interface's icons | MIT |

Thank you to the authors and contributors of all of these projects.
