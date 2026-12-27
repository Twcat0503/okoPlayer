<div align="center">

<img src="assets/icon/okoplayer.svg" width="112" alt="okoPlayer 圖示">

<h1>okoPlayer</h1>

<p><b>NetEase Cloud Music version</b></p>

<p>Windows 與 macOS 的原生網易雲音樂播放器</p>

<p><sub>第三方用戶端，與網易雲音樂沒有任何關係。</sub></p>

<p><b>繁體中文</b> · <a href="README.en.md">English</a></p>

</div>

okoPlayer 是在電腦上聽網易雲音樂的原生播放器，不內嵌網頁。它以 [Enji](https://github.com/MCDFsteve/Enji) 0.7.5 為基礎，名稱、圖示與 oko 主題延續自 [okoPlayer](https://github.com/Okowa0814/okoPlayer)。原本的 okoPlayer 播放 YouTube Music，這個版本播放網易雲音樂。

## 平台

| 平台 | 狀態 | 介面 |
|---|---|---|
| Windows | 1.1.0 | WinUI 3 |
| macOS | 1.1.0 | SwiftUI |
| Linux | 尚未開發 | — |

安裝檔會放在 [Releases](https://github.com/Twcat0503/okoPlayer/releases)，也可以從原始碼建置。

## 畫面

圖中的帳號、歌曲、封面與歌詞都是虛構的。

| | 首頁 | 正在播放 |
|---|---|---|
| Windows | <img src="docs/screenshots/windows-home.png" alt="Windows 版首頁"> | <img src="docs/screenshots/windows-now-playing.png" alt="Windows 版正在播放頁與歌詞"> |
| macOS | <img src="docs/screenshots/macos-home.png" alt="macOS 版首頁"> | <img src="docs/screenshots/macos-now-playing.png" alt="macOS 版正在播放頁與歌詞"> |

## 功能

**聽歌**

- 每日推薦、推薦歌單、私人漫遊、心動模式與排行榜。沒有登入也能看排行榜、搜尋，以及播放免費歌曲。
- 用網易雲音樂 App 掃描 QR Code 登入。登入資料只留在你的電腦，Windows 以 DPAPI 加密，macOS 存在鑰匙圈。
- 瀏覽自己建立與收藏的歌單、建立新歌單、加入或移除歌曲、把歌曲加入喜歡，以及查看聽歌紀錄。
- 音質分成標準、較高、極高、無損與 Hi-Res，能選哪些依帳號的會員權益而定。下載音質可以另外設定。
- 播放電腦裡的 MP3、FLAC、M4A、WAV、OGG 等檔案，並和網易雲音樂一起搜尋。

**歌詞**

- 歌詞跟著播放捲動，點一行就跳到那裡。支援翻譯、逐字亮起與日文振假名。
- 桌面歌詞浮在其他視窗上，可以調整大小、霧的濃度與第二行內容，鎖定後點擊會穿到後面的視窗。
- 迷你視窗有小、中、大三種大小，並附播放佇列。

**系統整合**

- 支援媒體鍵、系統媒體控制、全域快速鍵、系統匣與選單列。
- 可以指定輸出裝置，裝置拔除時自動改用系統預設。
- 可以在 Discord 顯示正在聽的歌，預設關閉。
- 程式內更新：檢查、下載並安裝新版。
- 介面有繁體中文、簡體中文與英文，並跟隨系統的淺色與深色。

### 目前只有 Windows 版有

- oko 主題，用目前歌曲的封面照亮背景。
- 在正在播放頁直接開關振假名。macOS 版要到設定裡改。
- 設定直接開啟的歌單。
- 歌單與串流暫存的快取上限與清除。macOS 版目前只管理圖片快取。
- 命令列工具。

## 未來規劃

- 相容 YouTube Music 版本的 [okoPlayer](https://github.com/Okowa0814/okoPlayer)。尚未開始開發。

## 從原始碼建置

兩個平台都需要 Git 與 [rustup](https://rustup.rs/)，Rust 的版本由 `rust-toolchain.toml` 指定。

### Windows

另外需要 Visual Studio 的 C++ 建置工具。程式使用 Windows App Runtime 2 的 WinUI 3；系統沒有時會改用 Windows 內建的 XAML 介面，外觀略有不同。兩種介面都在 Windows 11 測試。

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-windows.ps1
```

腳本會取得指定版本的 [Bern](https://github.com/AimesSoft/Bern)，套用 `patches/` 裡的修正，再建置程式。完成後執行：

```powershell
.\target\bern\windows\Okoplayer\okoplayer.exe
```

### macOS

需要 macOS 27 以上、Apple 晶片與 Xcode，已用 Xcode 27.3 建置過。

```sh
xcodebuild -project macos/okoPlayer.xcodeproj -scheme okoPlayer -configuration Release -derivedDataPath target/xcode build
```

## 命令列工具

Windows 版建置後會附上 `target\bern\windows\bin\okoplayer.exe`，可以控制執行中的 okoPlayer。它和介面使用同一組指令，也適合交給 AI 代理程式操作，說明在 `target\bern\windows\skills\okoplayer\SKILL.md`。

```powershell
okoplayer search search --text "歌名"
okoplayer enji play --source Search --index 0
okoplayer enji toggle
okoplayer state enji.playing
```

## 專案結構

| 路徑 | 用途 |
|---|---|
| `Bern.toml` | 程式名稱、識別碼、圖示與各平台的建置設定 |
| `shell/` | 視窗、側邊欄、樣式，以及啟用哪些模組 |
| `modules/enji/` | 播放核心、歌詞、下載、本機音樂、帳號與主要畫面 |
| `modules/recommend/`、`modules/charts/`、`modules/search/` | 首頁、排行榜與搜尋 |
| `modules/oko/` | okoPlayer 新增的設定與迷你視窗 |
| `modules/discord/` | Discord 狀態 |
| `crates/oko-float/` | Windows 的桌面歌詞與浮動視窗 |
| `crates/enji-probe/` | 檢查網易雲音樂 API 是否可用的工具 |
| `patches/` | 建置 Windows 版時套用在 Bern 的修正 |
| `scripts/` | 建置、譯文與授權清單的腳本 |
| `locales/` | 繁體中文譯文 |
| `docs/` | 說明文件、授權清單、截圖與示意圖 |

## 文件

- [需求與 Enji 的差異](docs/okoPlayer.md)
- [設定對照](docs/SETTINGS.md)
- [Windows 介面](docs/UI_WINDOWS.md)
- [桌面歌詞與迷你視窗](docs/UI_FLOATING.md)
- [更新紀錄](docs/LOG.md)

## 免責聲明

- okoPlayer 是第三方用戶端，不是網易雲音樂的官方程式，與網易公司沒有任何關係。
- 本專案只供學習與技術交流。
- okoPlayer 只透過網易雲音樂的介面播放你的帳號原本就能聽的內容，不提供音樂，也不繞過會員或版權限制。
- 歌曲、歌詞與封面的權利屬於網易雲音樂與各權利人。下載的歌曲請只供自己聽，不要散布。
- 使用時請遵守網易雲音樂的服務條款與所在地的法律，並自行承擔使用的責任。
- 如果你是權利人，認為本專案侵害了你的權利，請開 issue 告知。

## 授權

okoPlayer 的程式碼採用 [MIT 授權](LICENSE)，保留 Enji 作者 MCDFSteve 的著作權聲明。

櫻花圖示由 [Okowa0814](https://github.com/Okowa0814) 設計，經原作者同意使用。圖示的權利屬於原作者，**不在 MIT 授權的範圍內**。

Windows 版使用的第三方元件與授權全文列在 [`docs/licenses/windows.txt`](docs/licenses/windows.txt)。

## 致謝

| 專案 | 用途 | 授權 |
|---|---|---|
| [Enji](https://github.com/MCDFsteve/Enji) | 本專案的基礎：播放核心、API 串接與大部分介面 | MIT |
| [okoPlayer](https://github.com/Okowa0814/okoPlayer) | 名稱、櫻花圖示，以及 oko 主題的設計來源 | 未標示授權 |
| [Bern](https://github.com/AimesSoft/Bern) | 介面框架，Windows 版的 WinUI 3 介面由它產生 | MIT |
| [ncm-api-rs](https://github.com/SPlayer-Dev/ncm-api-rs) | 網易雲音樂 API | WTFPL |
| [Misuzu Music](https://github.com/AimesSoft/MisuzuMusic) | Enji 的隨機播放、本機歌曲比對與封面光暈參考了它的做法 | MIT |
| [Symphonia](https://github.com/pdeljanov/Symphonia) | 音訊解碼 | MPL-2.0 |
| [rodio](https://github.com/RustAudio/rodio) | 音訊播放 | MIT 或 Apache-2.0 |
| [Lofty](https://github.com/Serial-ATA/lofty-rs) | 讀寫音樂檔案的標籤 | MIT 或 Apache-2.0 |
| [SudachiDict](https://github.com/WorksApplications/SudachiDict) | 日文振假名的讀音資料，含 UniDic 與 NEologd 的內容 | Apache-2.0 |
| [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons) | 介面的部分圖示 | MIT |

謝謝以上專案的作者與貢獻者。
