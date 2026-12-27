## okoPlayer 的第一個版本

okoPlayer 是網易雲音樂的原生播放器，以 [Enji](https://github.com/MCDFsteve/Enji) 0.7.5 為基礎。和 Enji 相比：

- **繁體中文介面**：介面、設定與訊息都有繁體中文，系統語言是繁體中文時自動使用。
- **新的首頁**：每日推薦、私人漫遊與心動模式放在最前面，下方是最近播放。
- **桌面歌詞與迷你視窗**：改成沒有邊框的柔霧樣式。迷你視窗有小、中、大三種大小，並附播放佇列。
- **主題（Windows）**：跟隨系統、淺色、深色，以及用歌曲封面照亮背景的 oko 主題。
- **Discord 狀態**：可以顯示正在聽的歌，預設關閉。
- **輸出裝置與下載音質**：可以指定輸出裝置，下載音質也能和播放音質分開設定。
- **快取**：可以設定上限，也可以清除，不影響登入與設定。Windows 版包含封面、歌單與串流暫存，macOS 版只包含圖片。
- **登入資料**：改存在系統的安全儲存區，不再是明文檔案。
- **移除的功能**：外掛商店、網頁遠端與自動檢查更新。

okoPlayer 有自己的設定與資料夾，可以和 Enji 同時安裝。

### 下載

- **Windows（x64）**：`.msi` 是安裝檔，不需要系統管理員權限；`.zip` 解壓縮後就能執行。
- **macOS 27 以上（Apple 晶片）**：`.dmg`。

### 注意事項

- 目前無法開啟年度聽歌報告。
- 程式不會通知有新版本，請到 GitHub 的發布頁查看。
- Windows 版沒有程式碼簽章，第一次開啟時可能會出現 SmartScreen 警告。
- macOS 版沒有經過 Apple 公證，第一次開啟會被擋下。請先關閉提示，再到「系統設定 → 隱私權與安全性」，往下捲並按「強制打開」。

## First release of okoPlayer

okoPlayer is a native NetEase Cloud Music player based on [Enji](https://github.com/MCDFsteve/Enji) 0.7.5. Compared with Enji:

- **Traditional Chinese**: the interface, settings and messages are available in Traditional Chinese, used automatically when the system is in that language.
- **A new home page**: Daily Songs, Personal FM and Heart Mode come first, with recently played songs below.
- **Desktop lyrics and mini window**: both now sit on a soft, borderless mist. The mini window comes in three sizes, with the play queue beside it.
- **Themes (Windows)**: follow the system, light, dark, or the oko theme, lit by the cover of the current song.
- **Discord status**: shows what you are listening to, off by default.
- **Output device and download quality**: choose an output device, and set the download quality apart from the playback quality.
- **Cache**: set a size limit or clear it, without affecting your sign-in or settings. On Windows it holds covers, playlists and streams; on macOS, pictures only.
- **Sign-in**: kept in the system's secure storage instead of a plain text file.
- **Removed**: the plugin store, the web remote and the automatic update check.

okoPlayer keeps its own settings and folders, so it can be installed alongside Enji.

### Downloads

- **Windows (x64)**: the `.msi` installs the app without administrator rights; the `.zip` runs once extracted.
- **macOS 27 or later (Apple silicon)**: the `.dmg`.

### Good to know

- The annual listening report cannot be opened at the moment.
- The app does not tell you about new versions; check the releases page on GitHub.
- The Windows app is not code-signed, so SmartScreen may show a warning the first time you open it.
- The macOS app is not notarized by Apple, so it is blocked the first time you open it. Dismiss the message, then go to System Settings > Privacy & Security, scroll down and click Open Anyway.
