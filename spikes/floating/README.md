# 柔邊的霧（Windows）

確認 WinUI 的內容能不能透明地放在模糊、柔邊的霧上。結論與畫面見 [`docs/UI_FLOATING.md`](../../docs/UI_FLOATING.md)。

先建置過一次 okoPlayer，再執行：

```powershell
cmd /c spikes\floating\build.bat
cd target\spike-floating
.\spike.exe                 # 約 5 秒後自己關閉，結果在 shot.txt 與 shot.bmp
.\spike.exe --light         # 淺色
.\spike.exe --wall a.bmp    # 換成 1280 × 640 的背景，並測試移動與換尺寸
```

畫面中央會出現一個花紋視窗與四個浮動視窗，只截取花紋視窗的範圍。測試時不要截圖，系統的暗幕會影響讀數。

| 檔案 | 用途 |
|---|---|
| `spike.cpp` | 霧、透明的 WinUI 視窗、歌詞視窗，以及量測 |
| `pch.h`、`pch.cpp` | 預先編譯的標頭 |
| `usage.ps1` | 量 CPU 用量；要在桌面沒有其他動畫時執行 |
