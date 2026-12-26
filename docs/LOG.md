# 變更紀錄

okoPlayer 對 Enji 0.7.5（288c5ac）的修改，最新的放最上面。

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
