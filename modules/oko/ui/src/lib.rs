//! The settings of okoPlayer's own additions, among those of the core.

use bern::prelude::*;
use oko_protocol::oko;

/// The quality of downloads and the sound output, below the quality of
/// playing.
#[component]
pub fn sound_settings(oko: oko::Client) -> impl View {
    ui! {
        if !window.watch {
            Column(gap: 0) {
                Watch(value: true) => oko.load_outputs()
                Column(padding_x: 16) { Divider }
                Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                    Column(width: 22, align: center) {
                        Stack(variant: quiet) {
                            Label(title: tr! { "zh-Hans" => "下载音质", "zh-Hant" => "下載音質", "en" => "Download Quality" }, icon: "arrow.down.circle", display: icon, font_size: 15)
                        }
                    }
                    Text(content: tr! { "zh-Hans" => "下载音质", "zh-Hant" => "下載音質", "en" => "Download Quality" })
                    Spacer
                    Picker(id: download_quality, label: tr! { "zh-Hans" => "下载音质", "zh-Hant" => "下載音質", "en" => "Download Quality" }, label_hidden: true, selected: oko.download_quality, style: menu) => oko.set_download_quality(oko.download_quality)
                }
                if oko.output_supported {
                    Column(padding_x: 16) { Divider }
                    Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                        Column(width: 22, align: center) {
                            Stack(variant: quiet) {
                                Label(title: tr! { "zh-Hans" => "输出设备", "zh-Hant" => "輸出裝置", "en" => "Output Device" }, icon: "hifispeaker", display: icon, font_size: 15)
                            }
                        }
                        Column(gap: 2, align: leading) {
                            Text(content: tr! { "zh-Hans" => "输出设备", "zh-Hant" => "輸出裝置", "en" => "Output Device" })
                            if oko.output_missing {
                                Text(content: tr! { "zh-Hans" => "未连接，暂时使用系统默认的设备", "zh-Hant" => "未連接，暫時使用系統預設的裝置", "en" => "Not connected; using the system's default for now" }, style: caption, emphasis: secondary)
                            }
                        }
                        Spacer
                        Picker(id: output_device, label: tr! { "zh-Hans" => "输出设备", "zh-Hant" => "輸出裝置", "en" => "Output Device" }, label_hidden: true, selected: oko.output, items: oko.outputs, key: id, item_label: name, style: menu) => oko.set_output(oko.output)
                    }
                }
            }
        }
    }
}
