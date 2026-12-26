# 桌面歌詞與小視窗規劃

狀態：Windows 的霧、桌面歌詞與小視窗已實作，macOS 還沒開始。示意圖在 `docs/ui/floating/`，封面、歌名與歌詞都是為示意圖虛構的。小視窗在介面上叫「迷你視窗」。

## 方向

桌面歌詞與小視窗改成「桌面上的霧」，以 te.agent 的桌面卡片為基礎：沒有邊框與標題列，底是模糊的霧，邊緣約 40px 淡進桌面。只有底會模糊，文字、圖示與封面永遠清楚。

Windows 與 macOS 的版面、大小和行為相同，控制項用各自系統的樣式。

| 場景 | 示意圖 |
|---|---|
| Windows 深色、淺色、oko | `windows-dark`、`windows-light`、`windows-oko` |
| macOS 深色、淺色 | `macos-dark`、`macos-light` |
| 桌面歌詞的狀態 | `lyrics-states` |
| 小視窗的三種大小 | `mini-sizes` |
| 元件對照 | `parts-windows`、`parts-macos` |

## 桌面歌詞

第一行 28px 粗體，唱到哪裡亮到哪裡；第二行 16px，顯示翻譯或下一句，也可以不顯示。

| 狀態 | 行為 |
|---|---|
| 平常 | 只有歌詞與霧 |
| 滑過 | 霧往下長出一列控制：上一首、暫停、下一首、翻譯、樣式、鎖定、關閉。下方會碰到工作列時改往上長 |
| 鎖定 | 點擊會穿到後面的視窗；滑鼠經過時變淡，只留解鎖鈕 |
| 間奏超過 5 秒 | 歌詞和霧一起散掉，開口前再聚回來 |
| 沒有歌詞 | 顯示歌名與歌手，幾秒後散掉 |
| 日文 | 漢字上方顯示振假名 |
| 系統關閉透明效果 | 霧換成實色，版面不變 |

「樣式」會開一張獨立的卡片，用一條靜止的細枝連著：大小、霧的濃度、第二行、逐字亮起、間奏時淡出。再按一次「樣式」或按 Esc 關閉。

- 卡片優先放在歌詞上方，放不下時依序改放下方、右側、左側。拖曳歌詞時卡片跟著移動。
- 設定頁有相同的選項，另外可以開啟「自訂顏色與效果」。預設關閉，顏色跟著主題、沒有文字效果。
- 霧的濃度預設 62%。低於 62% 時，歌詞的描邊與按鈕的底色會逐漸加深，文字在任何背景上都讀得到。樣式卡片的霧不低於 62%。
- 歌詞視窗不取得焦點，不會打斷正在輸入的程式。鍵盤操作使用設定頁與全域快速鍵，螢幕閱讀器可以讀到每個按鈕的名稱並按下。

## 小視窗

| 大小 | 尺寸 | 內容 |
|---|---|---|
| 小 | 256 × 72 | 封面、歌名、歌手、進度；滑過時文字換成播放控制 |
| 中（預設） | 320 × 144 | 加上喜歡、播放佇列、可拖曳的進度 |
| 大 | 288 × 432 | 大封面；點封面換成歌詞，再點一次換回 |

- 拖曳邊緣、右鍵選單或設定頁都能切換大小，只停在這三種。用選單切換時，離螢幕角落最近的那一角不動。
- 關閉與回到主視窗只在滑過時出現，Windows 在右上，macOS 在左上。小尺寸空間不足，兩個系統都放在右側。
- 播放佇列開在旁邊的獨立卡片（288 × 320），用細枝連著，不撐大小視窗。先放在下面，放不下才換到上面或左右。
- 在小視窗上轉動滾輪調整音量。
- 桌面歌詞關閉時，中尺寸的第二行改為目前這句歌詞。
- 在 Windows 取代原本的橫條，以及附在上下的迷你歌詞與迷你資訊；其他平台暫時沿用。

## 共用規則

- 顏色跟著四種主題。oko 主題的霧由目前歌曲的封面照亮，強調色是櫻花粉。
- 一個畫面只有一個填色的主要按鈕，就是播放。Liquid Glass 不填色。
- 播放中的歌同時用底色、粗體與文字標示，不只靠顏色。
- 文字對比至少 4.5:1，正在淡出的狀態除外。示意圖已照這個標準量過。
- 只有圖示的按鈕都要有名稱與工具提示，也能用鍵盤操作。
- 開啟「減少動態效果」時，霧的聚散改為直接出現與消失，歌詞改為整行亮起。
- 高對比模式使用系統顏色與實色底。

## 元件

### Windows

官方文件查到的 Windows App SDK 最新穩定版是 2.7.2，這一版沒有專為柔邊浮動視窗設計的元件。

| 部分 | 元件 | 說明 |
|---|---|---|
| 霧 | `Compositor.CreateHostBackdropBrush`、`CompositionMaskBrush` | 用遮罩做柔邊，失去焦點仍然模糊。不用 `DesktopAcrylicBackdrop`：預設失去焦點會變成實色，也沒有柔邊 |
| 視窗 | `AppWindow`、`OverlappedPresenter` | 置頂、沒有邊框。不用 `CompactOverlayPresenter`：大小與比例固定 |
| 歌詞 | Direct2D、DirectWrite | 沿用現有的繪製與逐字亮起 |
| 播放控制 | `Button`、`ToggleButton` | |
| 進度、大小、濃度 | `Slider` | 把手一直顯示；滑過才換元件會中斷拖曳。小尺寸只顯示進度，用 `ProgressBar` |
| 播放佇列 | Bern 現有的清單 | |
| 第二行 | Bern 現有的分段選項 | 在 Windows 是 `SelectorBar`，與程式其他頁面的分段選項相同 |
| 逐字亮起、間奏時淡出 | `ToggleSwitch` | |
| 右鍵選單 | `MenuFlyout` | |

#### 霧和內容分成兩個視窗

![WinUI 內容與歌詞疊在霧上的小測試](ui/floating/spike-windows.png)

1. 霧是一個獨立的視窗，點擊會穿過去，比內容四邊各大 40px。
2. 內容是透明的視窗，以霧為擁有者，永遠在霧的上面。WinUI 視窗用一個透明的 `SystemBackdrop` 筆刷；桌面歌詞沿用現在的分層視窗，不用改寫。
3. 內容移動或換大小時，霧跟著改變；遮罩要照新的大小重畫，不能拉伸。

實作分成兩部分：

- 歌詞由 `crates/oko-float` 在自己的執行緒上繪製，包含霧、歌詞、控制與細枝。其他平台沿用 Bern 的浮動視窗。
- 樣式卡片是 Bern 的 WinUI 視窗，宣告 `backdrop: "mist"` 就會站在同一種霧上。Bern 沒有這個選項，由 `patches/bern-window-mist.patch` 加入。小視窗與播放佇列是同樣的做法。
- 小視窗的大小由 `crates/oko-float/src/win/mini.rs` 決定。Bern 告知哪一邊被拖了多遠，視窗直接換成最接近的大小。

也試過只用一個視窗，把霧直接設成 `SystemBackdrop`。畫面相同，但 40px 的柔邊會擋住後面的程式，歌詞也不能共用，所以不採用。

### macOS 27

| 部分 | 元件 | 說明 |
|---|---|---|
| 霧 | `NSVisualEffectView`、`maskImage` | `state` 設為 `.active`，失去焦點仍然模糊 |
| 視窗 | `NSPanel`、`.nonactivatingPanel` | 層級 `.floating`；加上 `.canJoinAllSpaces` 與 `.fullScreenAuxiliary`，全螢幕時也看得到 |
| 歌詞 | SwiftUI `Text` 加遮罩 | |
| 播放控制 | `GlassEffectContainer`、`glassEffect(.regular.interactive())` | macOS 26 起提供；27 會自動套用新的外觀與互動效果 |
| 關閉與回到主視窗 | `.buttonStyle(.glass)` | |
| 進度、音量、大小、濃度 | `Slider` | |
| 接下來播放 | `List` | |
| 第二行 | `Picker` 的 `.segmented` | |
| 逐字亮起、間奏時淡出 | `Toggle` | |

Liquid Glass 只用在控制項，不當霧的底。Apple 的設計指南要求不要把它用在內容層；te.agent 實測也是模糊太淺，字不好讀。

## 低負載

- 逐字亮起由程式每秒更新 30 次，目前是約 60 次。沒有逐字時間的歌只在換行時更新。
- 暫停、間奏、鎖定螢幕或歌詞被關閉時，停止更新。
- 霧、細枝與 oko 的光都是靜止的；光在換歌時算一次。
- 不用系統合成器播放持續的動畫。te.agent 在 Windows 高更新率螢幕上量到 `dwm` 用掉 43–53% 的一顆核心，改由程式每秒更新 30 次是 14%。
- 完成後在同一台電腦比較修改前後的用量。

## 驗證程度

| 項目 | 程度 |
|---|---|
| 上面列出的元件與系統版本 | 官方文件 |
| Windows：柔邊的霧、失去焦點仍模糊、關閉透明效果時變實色 | te.agent 實測，視窗內容是網頁 |
| macOS：柔邊的霧、不搶焦點、點擊穿透、蓋在全螢幕上、減少透明度 | te.agent 實測，單一螢幕 60 Hz |
| Windows：WinUI 內容透明地放在霧上，沒有焦點時仍模糊，深色與淺色 | 小測試實測，縮放 100% |
| Windows：移動時霧和內容的位置差 | 小測試實測，每輪讀 90 格，都是 0px |
| Windows：三種大小互換 | 小測試實測，沒有一格少了霧 |
| Windows：點柔邊會點到後面；歌詞鎖定時點擊會穿過去 | 小測試以 `WindowFromPoint` 判斷，沒有實際按下滑鼠 |
| 桌面歌詞：每個按鈕的名稱與動作、鎖定後點擊穿透、間奏淡出再回來 | 程式實測，透過 UI Automation 操作，沒有使用滑鼠 |
| 樣式卡片：開關、Esc 關閉、拖曳時跟著移動、歌詞在螢幕頂端與底部時的位置 | 程式實測，縮放 100% |
| 淡霧上的描邊與按鈕底色，三種主題配白、黑、灰底 | 繪製結果實測，不含霧的模糊 |
| 小視窗：三種大小、滑過時的版面、選單、佇列卡片的位置與細枝、Esc、回到主視窗 | 程式實測，透過 UI Automation 與視窗訊息操作，縮放 100% |
| 小視窗：拖曳邊緣換大小 | 直接呼叫處理拖曳的函式實測，沒有使用滑鼠 |
| 用滑鼠實際拖曳、滑過與點擊 | **未驗證** |
| 高對比、系統關閉透明效果、鎖定螢幕 | **未驗證** |
| CPU 用量 | **沒有結論**：量測時桌面有其他動畫，`dwm` 在沒開任何視窗時就在 5–44% 之間。完成後重量 |
| 多螢幕、其他縮放比例 | **未驗證** |

## 實作順序

1. ~~Windows 小測試~~：完成，程式在 `spikes/floating/`。
2. ~~共用的霧（Windows）~~：完成，跟著內容移動、換大小、淡入淡出，並支援四種主題。
3. ~~桌面歌詞（Windows）~~：完成，包含滑過的控制、間奏淡出與樣式卡片。
4. ~~小視窗（Windows）~~：完成，三種大小與播放佇列的卡片。
5. macOS：在 macOS 分支上依同一份規格製作。

電腦不支援或霧建立失敗時，改用現有的 Acrylic 加上 8px 圓角，版面與控制項不變。

桌面歌詞的設定與小視窗的大小已加在 `oko` 協定的最後，清單見 `LOG.md`。macOS 在 `mist_supported` 為 `false` 時維持原本的樣式設定與迷你視窗。

霧的濃度是新的設定，與原本的「整體不透明度」分開儲存，文字不會跟著變淡。

## 參考資料

- [Acrylic](https://learn.microsoft.com/en-us/windows/apps/design/style/acrylic)、[OverlappedPresenter](https://learn.microsoft.com/en-us/windows/windows-app-sdk/api/winrt/microsoft.ui.windowing.overlappedpresenter)、[CreateHostBackdropBrush](https://learn.microsoft.com/en-us/uwp/api/windows.ui.composition.compositor.createhostbackdropbrush)、[Windows App SDK 2.x 版本資訊](https://learn.microsoft.com/en-us/windows/apps/windows-app-sdk/release-notes/windows-app-sdk-2-0)
- [NSVisualEffectView](https://developer.apple.com/documentation/appkit/nsvisualeffectview)、[GlassEffectContainer](https://developer.apple.com/documentation/swiftui/glasseffectcontainer)、[Materials 設計指南](https://developer.apple.com/design/human-interface-guidelines/materials)、[WWDC26 269](https://developer.apple.com/videos/play/wwdc2026/269/)、[WWDC26 289](https://developer.apple.com/videos/play/wwdc2026/289/)
