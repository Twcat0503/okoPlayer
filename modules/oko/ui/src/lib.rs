//! The settings of okoPlayer's own additions, among those of the core.

use bern::prelude::*;
use oko_protocol::oko;

/// The quality of downloads, below the quality of playing.
#[component]
pub fn download_quality_setting(oko: oko::Client) -> impl View {
    ui! {
        if !window.watch {
            Column(gap: 0) {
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
            }
        }
    }
}
