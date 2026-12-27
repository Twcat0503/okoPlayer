# 變更紀錄

okoPlayer 對 Enji 0.7.5（288c5ac）的修改，最新的放最上面。

## 2026-12-27 發布 1.1.0

- Windows 與 macOS 的版本號都改成 1.1.0。
- 發布說明改寫成 1.1.0 的內容，並說明 1.0.0 要手動安裝一次，之後才能在程式內更新。

| 檔案 | 用途 |
|---|---|
| `Bern.toml`、`Cargo.toml`、`Cargo.lock` | Windows 版與共用核心的版本號 |
| `macos/Config/okoPlayer.xcconfig`、`macos/rust/glue/` | macOS 版的版本號 |
| `.github/release-notes.md` | 1.1.0 的發布說明 |

## 2026-12-27 程式內更新，並移除海外 IP（macOS）

- 設定的「關於」可以檢查更新，並開關「自動檢查更新」。更新視窗顯示版本說明、下載進度與錯誤訊息。
- 按下重新啟動後，程式照平常的方式結束，由背景的步驟換成新版再打開。換版失敗時還原舊版。
- 準備好新版卻沒有重新啟動時，留下的檔案在下次啟動時清除。
- 更新視窗會說明鑰匙圈可能再次詢問。
- 移除「海外 IP 播放」的設定，欄位與指令的編號跟著共用協定更新。

| 檔案 | 用途 |
|---|---|
| `modules/enji/core/src/update/mac.rs`、`update.rs` | 準備 `.dmg` 裡的新版、程式結束後換版，並清除沒用到的檔案 |
| `macos/Sources/Player/UpdateSheet.swift` | 更新視窗 |
| `macos/Sources/System/UpdateQuit.swift` | 安裝步驟等待時結束程式 |
| `macos/Sources/Player/SettingsWindow.swift`、`Views/PlaybackSettings.swift` | 更新的設定；移除海外 IP |
| `macos/Sources/Models/AppState.swift`、`macos/rust/glue/src/lib.rs` | 更新編號；開啟更新檢查 |
| `macos/Sources/Player/SampleData.swift` | 用假資料顯示更新視窗的各種狀態 |
| `macos/Resources/*.lproj`、`Licenses.txt` | 新文字、新增 `sha2` 的授權 |

## 2026-12-27 程式內更新，並移除海外 IP（共用核心與 Windows）

- 設定最下方可以檢查更新。有新版時顯示版本說明，按「下載並安裝」後在背景下載，準備好再由使用者決定何時重新啟動。
- 啟動後與每 24 小時自動檢查一次，每個版本只提示一次。可以在設定關閉「自動檢查更新」。
- 只接受 okoPlayer 發布頁的檔案，並核對 GitHub 提供的 SHA-256。新版沒有這個平台的檔案時不提示。
- Windows 用 `.msi` 安裝的才能直接更新，從 `.zip` 解壓縮的只提供發布頁的連結。
- 更新中斷或取消時，重新開啟後會說明更新沒有完成。
- 移除「海外 IP 播放」：設定、指令，以及送給網易雲音樂的來源位址標頭都已刪除。舊設定檔裡的項目會被忽略，下次儲存時消失。

| 檔案 | 用途 |
|---|---|
| `modules/enji/core/src/update.rs` | 查詢發布頁、挑選平台的檔案、比較版本、記住已提示的版本 |
| `modules/enji/core/src/update/download.rs` | 下載並核對 SHA-256，限制轉址的主機 |
| `modules/enji/core/src/update/notes.rs` | 把版本說明的 Markdown 轉成純文字 |
| `modules/enji/core/src/update/windows.rs` | 等程式結束後執行 `.msi`，再重新開啟 |
| `modules/enji/core/src/update/quit.rs` | 要求程式照平常的方式結束 |
| `modules/enji/core/src/net.rs`、`state_sync.rs`、`lib.rs` | 更新的流程與狀態；移除海外 IP |
| `modules/enji/protocol/src/lib.rs` | 更新的欄位與指令；移除海外 IP |
| `modules/enji/ui/src/lib.rs` | 設定的更新選項與更新視窗；移除海外 IP |
| `modules/enji/kit/src/lib.rs`、`profile.rs`、`texts.rs` | 移除海外 IP；Windows 開啟更新檢查；繁體中文訊息 |
| `patches/bern-app-quit.patch` | 讓核心可以要求結束程式 |
| `locales/zh-Hant.json`、`docs/licenses/windows.txt` | 新文字的譯文、新增 `sha2` 的授權 |

## 2026-12-27 迷你視窗的位置與備用介面（Windows）

- 系統沒有 Windows App Runtime 2 時，程式會改用 Windows 內建的 XAML 介面。這時迷你視窗、播放佇列與歌詞樣式卡片現在也站在霧上。
- 迷你視窗會照設定換成小、中、大三種尺寸，以前切換大小時視窗不會跟著變，內容可能被切掉。
- 在這個介面可以拖曳左右兩邊換大小；拖曳上下兩邊是移動視窗，與 WinUI 3 不同。
- 重開程式後，迷你視窗會回到上次的位置；第一次開啟時放在螢幕中間偏上。以前視窗還沒放到定位就記下位置，蓋掉了上次的紀錄。這個問題與有沒有 Runtime 2 無關。
- 已用 `BERN_APP_RUNTIME` 測過三種情況：另外安裝的 Runtime 2、Windows 內建的，以及兩者都沒有。

| 檔案 | 用途 |
|---|---|
| `patches/bern-window-mist.patch` | 讓 XAML Islands 的視窗也站在霧上，並告知哪一邊被拖曳；視窗放到定位後才記住位置 |
| `README.md`、`README.en.md` | 更新備用介面的測試狀態 |
| `docs/UI_FLOATING.md` | 說明備用介面的做法 |

## 2026-12-27 準備發布

- 版本號從 Enji 的 0.7.5 改成 okoPlayer 自己的 1.0.0，Windows 與 macOS 使用同一個版本號。
- README 的平台狀態改成 1.0.0，並指向 GitHub 的發布頁。文件不再說 macOS 的程式只在自己的分支。
- 發布流程只建置 Windows 版，並套用 `patches/` 的修正，不再建置 Android、Wear OS 與 Linux 套件。
- 推送版本 tag 時先建立草稿，確認後再手動發布。macOS 版在 Mac 上用 Xcode 建置，再加進同一份草稿。
- `scripts/build-windows.ps1` 加上 `-Package`，產生安裝檔與免安裝的壓縮檔。
- 建置腳本會移除執行檔裡的本機路徑，不再帶出建置者的使用者名稱。
- Windows 版的授權清單跟著程式一起安裝。
- 發布說明從 Enji 0.7.5 的內容換成 okoPlayer 第一個版本的說明。
- 沒有播放歌曲時，迷你視窗與桌面歌詞顯示「okoPlayer」，不再顯示「Enji Music」。匯出執行記錄的預設檔名改成 `okoplayer-runtime.log`。

| 檔案 | 用途 |
|---|---|
| `.github/workflows/release.yml` | 建置 Windows 套件並建立發布草稿 |
| `.github/release-notes.md` | 發布到 GitHub 時使用的說明 |
| `scripts/build-windows.ps1` | 建置或打包 Windows 版 |
| `Bern.toml` | 版本號，並把授權清單列為程式附帶的檔案 |
| `Cargo.toml`、`Cargo.lock` | 引擎與模組的版本號 |
| `README.md`、`README.en.md` | 平台狀態與下載位置 |
| `modules/enji/core/src/net.rs` | 沒有播放歌曲時顯示的名稱 |
| `modules/enji/ui/src/lib.rs` | 匯出執行記錄的預設檔名 |

## 2026-12-27 README、授權與截圖

- README 改寫成 okoPlayer 自己的說明，標明是「NetEase Cloud Music version」。只介紹 Windows 與 macOS，Linux 標示為尚未開發。
- 中文版改用繁體中文，原本 Enji 的簡體中文說明不再保留。
- 補上 okoPlayer 的著作權聲明，保留 Enji 的聲明。致謝新增原本的 okoPlayer 與 SudachiDict，並說明櫻花圖示經原作者同意使用，不在 MIT 授權的範圍內。
- 新增 Windows 版的第三方授權清單，由腳本依實際連結的套件產生。
- 換上新的截圖，畫面中的帳號、歌曲、封面與歌詞都是虛構的。
- 文件移除裝置資訊與其他專案的引用，並更新已完成的項目。
- 新增未來規劃：相容 YouTube Music 版本。

| 檔案 | 用途 |
|---|---|
| `README.md`、`README.en.md` | 繁體中文與英文說明 |
| `LICENSE` | 新增 okoPlayer 的著作權聲明 |
| `scripts/licenses.py` | 產生 Windows 版的授權清單 |
| `docs/licenses/windows.txt` | 第三方元件與授權全文，由腳本產生 |
| `docs/licenses/sudachidict.txt`、`docs/licenses/fluentui-system-icons.txt` | 清單引用的授權聲明 |
| `docs/screenshots/windows-*.png`、`docs/screenshots/macos-*.png` | README 的截圖 |
| `docs/okoPlayer.md`、`docs/SETTINGS.md`、`docs/UI_WINDOWS.md`、`docs/UI_FLOATING.md` | 更新完成狀態與兩個平台的差異 |
| `docs/testing/` | 移除主機名稱與系統組建編號 |

## 2026-12-27 測試不再碰使用者的檔案

- `cargo test` 以前會寫進使用者真正的資料夾，蓋掉播放佇列、播放記錄與設定。現在測試的檔案一律放在系統暫存資料夾的 `okoplayer-tests\<行程編號>`，登入資料照舊只留在記憶體。
- 圖片快取、備用的串流暫存資料夾與下載資料夾，在測試裡也換到同一個位置。
- 新增會用到 `enji-kit` 的模組時，要在它的 `[dev-dependencies]` 開啟 `test-data`，否則單獨測試該模組仍會寫到真正的資料夾。
- 修正搜尋的一個測試：和更新本機歌曲的測試同時執行時，偶爾會失敗。

| 檔案 | 用途 |
|---|---|
| `modules/enji/kit/Cargo.toml`、`src/lib.rs` | 測試專用的 `test-data` 功能 |
| `modules/enji/kit/src/store.rs` | 測試使用的資料夾 |
| `modules/enji/kit/src/cache.rs` | 備用串流資料夾與圖片快取的位置 |
| `modules/enji/core/src/audio.rs`、`downloads.rs` | 改用共用的位置，並檢查測試不會離開暫存資料夾 |
| `modules/*/core/Cargo.toml`、`shell/core/Cargo.toml` | 測試時開啟 `test-data` |
| `modules/search/core/src/lib.rs` | 修正不穩定的測試 |

## 2026-12-27 系統匣圖示

- 櫻花中間的播放三角形往左移，和 macOS 版的新圖示相同。

| 檔案 | 用途 |
|---|---|
| `assets/tray.svg` | 系統匣與選單列的單色圖示，兩個平台共用 |

## 2026-12-27 首頁、帳號頁、播放列與標題列

首頁（電腦版）改成與 Mac 版相同的設計，手機、電視與手錶不變：

- 「為你推薦」四張等寬卡片：每日推薦、私人漫遊、心動模式、第一個推薦歌單。未登入時改顯示登入卡片。
- 每日推薦卡片開啟今天的歌曲清單，卡片上的按鈕直接播放。日期在每天早上 6 點與跨日時更新。
- 「最近播放」橫列顯示最近 20 首，按標題開啟播放記錄；下方是其餘推薦歌單，沒有內容時可以重試。

帳號頁：

- 返回鍵有自己的底色與外框，不再和下方的內容混在一起。
- 勳章改成會換行的格狀並附名稱，先列 12 枚，可以顯示全部（最多 60 枚）。
- 各欄標題對齊；「全部／本週」看得出選了哪一個。
- 年度聽歌報告需要把登入資料寫成檔案，Windows 改用 DPAPI 後無法開啟，所以在 Windows 隱藏入口與設定開關。

播放列放大封面、歌名、歌手、時間與控制鈕。視窗寬度低於 1440 時不顯示音量數字，把空間留給歌名；低於 1024 時不顯示歌手。

操作：

- 標題列顯示 okoPlayer，不再顯示「播放控制」選單。快捷鍵照舊。
- 再按一次側邊欄目前的頁面，會關閉開在上面的帳號頁、歌單或每日推薦清單。
- 主視窗最小高度由 700 改為 720，縮到最小時不再變成手機版面。

封面：

- 播放佇列與播放記錄改存封面的網路網址，清除快取後封面不再空白。以前存下的快取路徑會自動換回網址。
- Discord 狀態也改用網路網址，已經快取的封面不再消失。

協定新增，全部加在最後：

| 協定 | 種類 | 依序 |
|---|---|---|
| `enji` | `State` 欄位 | `annual_report_supported`、`page_visits` |
| `enji` | 指令 | `play_heart` |
| `recommend` | `State` 欄位 | `month`、`day`、`weekday`、`lead`、`more`、`has_picks`、`has_more` |

| 檔案 | 用途 |
|---|---|
| `modules/recommend/ui/src/lib.rs` | 電腦版首頁與每日推薦清單 |
| `modules/recommend/protocol/src/lib.rs`、`modules/recommend/core/src/lib.rs` | 日期、第一個推薦歌單與其餘歌單、每日更新 |
| `modules/enji/ui/src/lib.rs` | 帳號頁、勳章、播放列、最近播放的封面 |
| `modules/enji/protocol/src/lib.rs`、`modules/enji/core/src/lib.rs`、`modules/enji/core/src/state_sync.rs` | 新欄位與指令 |
| `modules/enji/core/src/net.rs` | 從首頁開始心動模式、修復封面、計算選擇頁面的次數 |
| `modules/enji/core/src/covers.rs` | 只在顯示時使用快取的封面，找出並換掉失效的路徑 |
| `modules/enji/core/src/resume.rs` | 封面修復後重新儲存播放佇列 |
| `modules/enji/kit/src/texts.rs` | 新增訊息的譯文 |
| `shell/ui/src/lib.rs` | 卡片與返回鍵的樣式、最小高度 |
| `patches/bern-window-title.patch` | 標題列顯示視窗標題，不顯示選單 |
| `patches/bern-sidebar-again.patch` | 再按一次目前的頁面時通知程式 |
| `locales/zh-Hant.json` | 補上繁體中文譯文 |

## 2026-12-27 清除快取與測試的修正

- 清除快取或自動依上限清理時，不再刪除正在播放歌曲的串流暫存檔，該檔案的大小也不計入快取大小。
- Discord 的測試不再寫入使用者的設定檔。

| 檔案 | 用途 |
|---|---|
| `modules/enji/kit/src/cache.rs` | 略過本次執行使用中的串流暫存檔，統一暫存檔命名 |
| `modules/enji/core/src/audio.rs` | 改用共用的暫存檔名稱，新增測試 |
| `modules/discord/core/src/lib.rs` | 測試不再寫入設定檔 |

## 2026-12-27 登出按鈕的位置

- 側邊欄頭像旁的登出按鈕容易誤觸，已移除。
- 現在只能按頭像開啟帳號頁，在頁面最下方登出。介面為各平台共用，所以所有平台都適用。

| 檔案 | 用途 |
|---|---|
| `modules/enji/ui/src/lib.rs` | 移除側邊欄的登出按鈕 |

## 2026-12-27 Discord 內建 Application ID 與連線改進

- Discord 狀態改用內建的 okoPlayer Application ID（開啟開關即可使用，不再需要手動填寫）。
- 設定頁簡化為單一開關與狀態說明；`discord` 協定欄位與指令維持不變，方便跨平台相容。
- IPC 連線新增 30 秒主動心跳、60 秒逾時斷線重連與 `ERROR` 事件紀錄，並補上 Linux 常見 Flatpak Discord 路徑。

| 檔案 | 用途 |
|---|---|
| `modules/discord/core/src/lib.rs` | 改用內建 `CLIENT_ID` |
| `modules/discord/core/src/link.rs` | 心跳、錯誤紀錄與 Linux 路徑 |
| `modules/discord/ui/src/lib.rs` | 簡化為單一開關 |
| `locales/zh-Hant.json` | 補上繁體中文譯文 |

## 2026-12-27 清除快取與快取上限

- 設定頁新增快取卡片：顯示目前快取大小、提供快取上限（`128 MB`、`256 MB`、`512 MB`、`1 GB`，預設 `256 MB`）與「清除快取」按鈕。
- 管理範圍包含預抓封面、圖片、歌單與串流暫存；不影響登入憑證與設定檔。啟動與預抓封面後會依上限移除最舊的快取檔案。

`oko` 協定新增，全部加在最後：

| 種類 | 依序 |
|---|---|
| 列舉 | `CacheLimit`：`Mb128`、`Mb256`、`Mb512`、`Gb1` |
| `State` 欄位 | `cache_limit`、`cache_size`、`cache_clearing` |
| 指令 | `load_cache`、`set_cache_limit`、`clear_cache` |

| 檔案 | 用途 |
|---|---|
| `modules/enji/kit/src/cache.rs` | 快取上限設定、大小計算、依時間清理與全部清除 |
| `modules/enji/core/src/covers.rs` | 預抓封面後依上限清理 |
| `modules/oko/protocol/src/lib.rs`、`modules/oko/core/src/lib.rs` | 協定欄位、背景清理與狀態回報 |
| `modules/oko/ui/src/lib.rs`、`modules/oko/Bern.toml` | 設定頁快取卡片 |
| `modules/enji/ui/src/lib.rs` | 設定頁插槽 `settings_storage` |
| `locales/zh-Hant.json` | 補上繁體中文譯文 |

## 2026-12-27 登入資料安全儲存（Windows）

- Windows 的登入憑證與多帳號清單改以系統 DPAPI（目前使用者金鑰）加密保存為 `cookie.dpapi` 與 `accounts.dpapi`，不再以明文儲存。
- 既有的明文檔案（`cookie.txt`、`accounts.json`）在讀取時自動遷移加密並移除明文檔；加密失敗時保留原檔，不遺失登入狀態。
- 不需要額外外部套件；因不再保留明文 cookie 檔，Windows 版年度聽歌報告會顯示不支援提示。

| 檔案 | 用途 |
|---|---|
| `modules/enji/kit/src/credentials.rs` | Windows DPAPI 加密讀寫、舊明文檔遷移與測試 |
| `modules/enji/kit/src/texts.rs` | 補上不支援年度聽歌報告的繁體中文訊息 |

## 2026-12-27 歌詞雙語切換與背景播放

- 正在播放頁的歌詞面板右上角新增「音」（假名注音）與「譯」（翻譯）快速切換按鈕，只在歌曲有對應資料時顯示；切換後若使用者沒有手動捲動，會自動將唱到的那一行捲回原本位置。
- Windows 關閉視窗時預設改為「留在背景」（既有設定檔維持使用者原本的選擇）。
- 系統匣（Windows）與選單列（macOS）的狀態項目會顯示目前播放的歌名與歌手。

`enji` 協定新增，全部加在 `State` 最後（無新增指令）：

| 種類 | 依序 |
|---|---|
| `State` 欄位 | `lyrics_translated`、`lyrics_ruby`、`now_title` |

| 檔案 | 用途 |
|---|---|
| `modules/enji/protocol/src/lib.rs` | `State` 尾端新增 `lyrics_translated`、`lyrics_ruby`、`now_title` |
| `modules/enji/core/src/net.rs` | 更新翻譯/假名旗標與狀態列歌名、切換後捲回唱到的行、Windows 預設留在背景 |
| `modules/enji/core/src/state_sync.rs` | 同步三個新欄位 |
| `modules/enji/ui/src/lib.rs` | 新增 `lyric_reading_buttons`（音/譯），歌詞 `ScrollView` 加上 `scroll_to`/`scroll_key` |
| `shell/ui/src/lib.rs` | `Button.letter_on`/`Button.letter_off` 樣式與 `StatusItem` 的 `title` |
| `locales/zh-Hant.json` | 補上六個繁體中文譯文 |

## 2026-12-27 圖示（Windows）

- Enji 的紅色等化器圖示換成 okoPlayer 的櫻花：程式檔、視窗、工作列、系統匣，以及標題列、登入與設定頁裡的標誌。
- 標誌與系統匣圖示和 macOS 版共用同一份檔案。
- iOS、Android 與 Linux 的圖示還是 Enji 的。

| 檔案 | 用途 |
|---|---|
| `assets/icon/okoplayer.svg` | 圖示的原始檔 |
| `assets/icon/okoplayer.ico` | Windows 的程式圖示，16 到 256px |
| `assets/mark.png` | 介面裡的標誌 |
| `assets/tray.svg` | 系統匣的單色圖示，跟著工作列變黑或變白 |
| `Bern.toml` | Windows 改用新的圖示 |

## 2026-12-27 Windows 的迷你視窗

- 迷你視窗改成站在霧上的卡片，有小、中、大三種大小；播放佇列是旁邊的另一張卡片。行為見 `UI_FLOATING.md`。
- 設定裡多了「大小」。半透明背景、外觀與文字效果在 Windows 不再顯示，新的卡片跟著主題。
- 其他平台的迷你視窗不變。

`oko` 協定新增，全部加在最後：

| 種類 | 依序 |
|---|---|
| 列舉 | `MiniSize`：`Small`、`Medium`、`Large` |
| `State` 欄位 | `mini_size` |
| 指令 | `set_mini_size` |

| 檔案 | 用途 |
|---|---|
| `crates/oko-float/src/win/mini.rs` | 三種大小、拖曳邊緣與換大小時的位置 |
| `crates/oko-float/src/win/ground.rs` | 霧上的視窗各自的角色，佇列跟著迷你視窗 |
| `crates/oko-float/src/win/twig.rs` | 細枝的視窗，歌詞與迷你視窗共用 |
| `modules/enji/kit/src/floating.rs` | 儲存迷你視窗的大小 |
| `modules/enji/core/src/net.rs`、`modules/enji/core/src/net/floating.rs` | 開關迷你視窗與佇列，套用霧與大小 |
| `modules/oko/ui/src/mini.rs` | 三種大小、佇列與設定列的畫面 |
| `modules/enji/ui/src/lib.rs` | 設定頁的插槽 `mini_window_size` |
| `shell/ui/src/lib.rs` | `mini_card` 與 `mini_queue` 兩個視窗、卡片按鈕的樣式 |
| `patches/bern-window-mist.patch` | 告訴霧是哪一個視窗、哪一邊被拖曳；記住視窗的高度 |

## 2026-12-27 播放頁右上角的按鈕（Windows）

- 「睡眠計時器」、「歌詞顯示」與「收合」移到視窗按鈕下方。原本上緣有 13px 與最小化、最大化、關閉重疊，可能按成關閉視窗。
- 這三個按鈕的工具提示改在下方出現，不再蓋住視窗按鈕。

| 檔案 | 用途 |
|---|---|
| `shell/ui/src/lib.rs` | `Row.close_now` 在 Windows 的間距 |
| `modules/enji/ui/src/lib.rs` | 三個按鈕的工具提示位置 |

## 2026-12-26 Windows 的桌面歌詞

- 桌面歌詞改成沒有邊框的霧，滑過時出現控制，間奏時淡出，樣式在旁邊的卡片調整。行為見 `UI_FLOATING.md`。
- 其他平台的桌面歌詞不變。

`oko` 協定新增，全部加在最後：

| 種類 | 依序 |
|---|---|
| 列舉 | `LyricSecondLine`：`Translation`、`Next`、`None` |
| `State` 欄位 | `mist_supported`、`lyric_second_line`、`lyric_by_word`、`lyric_breaks`、`lyric_density`、`lyric_own_look` |
| 指令 | `set_lyric_second_line`、`set_lyric_by_word`、`set_lyric_breaks`、`set_lyric_density`、`set_lyric_own_look`、`set_floating_size` |

| 檔案 | 用途 |
|---|---|
| `crates/oko-float/` | 在 Windows 繪製霧、歌詞、控制與細枝 |
| `modules/enji/kit/src/floating.rs` | 儲存第二行、逐字亮起、間奏與霧的選項 |
| `modules/enji/core/src/net/floating.rs` | 決定每一刻顯示的歌詞、間奏與封面的光 |
| `modules/enji/core/src/net.rs`、`modules/enji/core/src/net/desktop_style.rs` | 播放、主題與設定改變時更新桌面歌詞 |
| `modules/enji/ui/src/lib.rs` | 桌面歌詞設定裡的插槽 `desktop_lyrics_style` |
| `modules/oko/core/src/lib.rs`、`modules/oko/ui/src/lib.rs` | 設定頁的選項與樣式卡片 |
| `shell/ui/src/lib.rs` | 樣式卡片的視窗 |
| `patches/bern-window-mist.patch` | 讓 Bern 的視窗可以站在霧上 |
| `patches/bern-escape-close.patch` | 修正用 Esc 關閉視窗後，切換語言會當掉 |

## 2026-12-26 桌面歌詞與小視窗的規劃

- 重新規劃 Windows 與 macOS 的桌面歌詞與小視窗，還沒實作。
- 用小測試確認 Windows 可以把 WinUI 內容與歌詞透明地放在柔邊的霧上。

| 檔案 | 用途 |
|---|---|
| `docs/UI_FLOATING.md`、`docs/ui/floating/` | 規劃、元件對照與示意圖 |
| `spikes/floating/` | Windows 柔邊霧的小測試 |

## 2026-12-26 輸出裝置

- 電腦版可以在「設定 › 播放與音訊」選擇輸出裝置，預設跟隨系統。行為見 `okoPlayer.md`。
- 音訊函式庫只提供裝置名稱，兩個同名的裝置無法分辨。

`oko` 協定新增，全部加在最後：

| 種類 | 依序 |
|---|---|
| 紀錄型別 | `SoundOutput { id, name }` |
| `State` 欄位 | `output_supported`、`outputs`、`output`、`output_missing` |
| 指令 | `set_output`、`load_outputs` |

| 檔案 | 用途 |
|---|---|
| `modules/enji/kit/src/output.rs` | 儲存選擇的裝置，列出與尋找裝置 |
| `modules/enji/core/src/audio.rs` | 播放到選擇的裝置，拔除時改用系統預設 |
| `modules/oko/core/src/lib.rs`、`modules/oko/ui/src/lib.rs` | 裝置清單與設定 |

## 2026-12-26 下載音質

- 下載音質可以和播放音質分開，預設與播放相同。選項是原有的五級，沒有增加更高的音質。
- `modules/oko` 開始有自己的介面，放在播放設定的「音質」下方。

`oko` 協定新增，全部加在最後：

| 種類 | 依序 |
|---|---|
| 列舉 | `DownloadQuality`：`Playback`、`Standard`、`Higher`、`Exhigh`、`Lossless`、`Hires` |
| `State` 欄位 | `download_quality` |
| 指令 | `set_download_quality` |

| 檔案 | 用途 |
|---|---|
| `modules/enji/kit/src/downloads.rs` | 儲存下載的選項 |
| `modules/enji/core/src/net.rs` | 下載時使用選擇的音質 |
| `modules/enji/ui/src/lib.rs` | 播放設定裡的插槽 `playback_quality` |
| `modules/oko/ui/src/lib.rs` | 下載音質的設定 |

## 2026-12-26 Discord 狀態

- 可以在 Discord 顯示正在聽的歌，預設關閉，使用自己的 Application ID。行為見 `okoPlayer.md`。
- 測試使用假的 Discord，還沒有用真正的 Discord 與 Application ID 試過。
- `modules/oko` 補上繁體中文。

新的 `discord` 模組排在 `oko` 之後：

| 種類 | 依序 |
|---|---|
| `State` 欄位 | `enabled`、`app_id`、`id_invalid`、`link` |
| 指令 | `set_enabled`、`set_app_id`、`open_developer_page` |
| `LinkStatus` 選項 | `Off`、`NeedsId`、`Ready`、`NoDiscord`、`Connected`、`Refused` |

| 檔案 | 用途 |
|---|---|
| `modules/discord/core/src/link.rs` | 和 Discord 的連線、限流與重試 |
| `modules/discord/core/src/activity.rs` | 把歌曲轉成 Discord 顯示的內容 |
| `modules/discord/core/src/lib.rs` | 設定與連線狀態 |
| `modules/discord/ui/src/lib.rs` | 「選用功能」裡的設定 |
| `modules/enji/kit/src/playing.rs` | 核心告訴其他模組目前播放的歌 |

## 2026-12-26 設定裡的名稱

- 設定最下方改為 okoPlayer，並註明以 Enji 為基礎。移除「檢查更新」，它檢查的是 Enji 的版本。

## 2026-12-26 移除外掛商店與網頁遠端

- 移除外掛商店、外掛執行環境與區域網路的網頁遠端。程式不再包含 JavaScript 引擎，也不會連到外掛目錄。
- 只給外掛用的部分一併移除：節拍偵測、封面隨節拍跳動、由外掛建議的單曲增益。內建的音量平衡不變。
- 播放時不再對每段音訊計算響度與節拍。
- 已安裝的外掛檔案留在資料夾裡，不會載入，也不會刪除。

`enji` 協定的 `State` 移除 24 個欄位：

`plugins_open`、`plugins`、`has_plugins`、`has_gain_plugins`、`has_track_actions`、`has_player_actions`、`plugin_action_song`、`plugin_action_player`、`plugin_action_token`、`offers`、`has_offers`、`offers_loading`、`cover_pulse_soft`、`cover_pulse`、`cover_pulse_strong`、`loudness_provider`、`web_ui_available`、`web_ui_enabled`、`web_ui_port`、`web_ui_running`、`web_ui_local_url`、`web_ui_lan_url`、`web_ui_can_open`、`web_ui_error`

移除 18 個指令：

`set_loudness_provider`、`set_plugin_enabled`、`set_plugin_bool`、`set_plugin_number_position`、`set_plugin_choice`、`open_plugin_actions`、`close_plugin_actions`、`run_plugin_action`、`remove_plugin`、`open_plugins`、`close_plugins`、`load_offers`、`install_plugin`、`import_plugin`、`set_web_ui_enabled`、`set_web_ui_port`、`open_web_ui`、`copy_web_ui_url`

移除的紀錄型別：`PluginSwitch`、`PluginNumber`、`PluginOption`、`PluginChoice`、`PluginAction`、`Plugin`、`Offer`。沒有新增欄位、指令或列舉選項；其餘項目的順序不變，編號往前遞補。`AppProfile` 移除 `plugins`。

| 檔案 | 用途 |
|---|---|
| `modules/enji/protocol/src/lib.rs` | 移除上列欄位與指令 |
| `modules/enji/core/src/net.rs`、`net/normalization.rs`、`audio.rs` | 移除外掛、網頁遠端與節拍偵測 |
| `modules/enji/ui/src/lib.rs`、`shell/ui/src/lib.rs` | 移除相關頁面、按鈕與選單 |
| `Bern.toml` | 不再包含 JavaScript 引擎，也不要求區域網路權限 |

## 2026-12-26 減少閒置負載

- 正在播放頁的封面底下有一個看不見、也不會停止的載入動畫，暫停時仍讓視窗持續重繪。移除後改為只顯示灰底。

| 檔案 | 用途 |
|---|---|
| `modules/enji/ui/src/lib.rs` | 正在播放頁的封面 |

## 2026-12-26 繁體中文

- 介面、設定與核心訊息都有繁體中文，採台灣用語；系統語言是繁體中文時自動使用。
- 外掛商店與網頁控制的核心訊息沒有翻譯，這兩項功能會移除。
- 中文介面的標題改用真正的粗體；原本是把細體加粗，筆畫粗細不均。
- 整理設定和 Enji、網易雲音樂的差異。

| 檔案 | 用途 |
|---|---|
| `patches/bern-chinese-weights.patch` | 中文介面的標題字重 |
| `scripts/build-windows.ps1` | 可以套用多個修正，已套用的會略過 |
| `docs/SETTINGS.md` | 設定對照 |
| `locales/zh-Hant.json` | 介面文字的譯文 |
| `scripts/apply_zh_hant.py` | 把譯文寫進 `tr!`，並列出缺少的譯文 |
| `modules/enji/kit/src/texts.rs` | 核心訊息的譯文與轉換 |

## 2026-12-26 Windows 的四種主題與標準側邊欄

- 設定只留一個「主題」：跟隨系統（預設）、淺色、深色、oko。取代原本的「外觀」與「封面背景」。
- 改用系統強調色與 WinUI 標準的側邊欄選取樣式。
- 封面環境光只在 oko 主題出現；正在播放頁跟著主題，不再固定深色。
- 名稱、識別碼與資料夾改成 okoPlayer，可以和 Enji 同時執行。
- 建置目標不再包含區域網路遠端介面；相關的 Rust 程式還沒刪除。
- 修正 Bern 在程式與系統深淺色不同時用錯顏色的問題。

| 檔案 | 用途 |
|---|---|
| `modules/enji/protocol/src/lib.rs` | `Theme` 與 `set_theme` |
| `modules/enji/core/src/` | 儲存主題，並推算 `appearance` |
| `modules/enji/kit/src/store.rs` | Windows 的資料夾名稱 |
| `modules/enji/ui/src/lib.rs` | 主題選擇器、正在播放頁 |
| `shell/ui/src/lib.rs` | oko 的顏色與環境光、側邊欄 |
| `patches/bern-theme-colors.patch` | Bern 的修正 |
| `scripts/build-windows.ps1` | 取得並修正 Bern，再建置程式 |
| `docs/okoPlayer.md` | 需求與 Enji 的差異 |
| `docs/UI_WINDOWS.md`、`docs/ui/` | Windows 介面規劃與示意圖 |
