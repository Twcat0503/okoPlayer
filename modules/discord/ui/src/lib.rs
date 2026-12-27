//! The settings of the Discord status, among the optional features.

use bern::prelude::*;
use discord_protocol::discord;

#[component]
pub fn discord_settings(discord: discord::Client) -> impl View {
    ui! {
        if !window.watch {
            Column(gap: 0) {
                Column(padding_x: 16) { Divider }
                Row(gap: 12, padding_x: 16, padding_y: 10, align: center) {
                    Column(width: 22, align: center) {
                        Stack(variant: quiet) {
                            Label(title: tr! { "zh-Hans" => "Discord 状态", "zh-Hant" => "Discord 狀態", "en" => "Discord Status" }, icon: "dot.radiowaves.left.and.right", display: icon, font_size: 15)
                        }
                    }
                    Column(gap: 2, align: leading) {
                        Text(content: tr! { "zh-Hans" => "Discord 状态", "zh-Hant" => "Discord 狀態", "en" => "Discord Status" })
                        if discord.enabled {
                            Text(content: tr! { "zh-Hans" => "{status}", "zh-Hant" => "{status}", "en" => "{status}"; status: discord.link }, style: caption, emphasis: secondary)
                            Text(content: tr! { "zh-Hans" => "播放时显示歌名、歌手、专辑、封面与进度，暂停时清除", "zh-Hant" => "播放時顯示歌名、歌手、專輯、封面與進度，暫停時自動清除", "en" => "Shows title, artist, album, cover and progress while playing; clears on pause" }, style: caption, emphasis: secondary)
                        } else {
                            Text(content: tr! { "zh-Hans" => "播放时在 Discord 显示正在听的歌，暂停时清除", "zh-Hant" => "播放時在 Discord 顯示正在聽的歌曲，暫停時自動清除", "en" => "Shows the playing song on Discord and clears on pause" }, style: caption, emphasis: secondary)
                        }
                    }
                    Spacer
                    Switch(id: discord_enabled, label: tr! { "zh-Hans" => "Discord 状态", "zh-Hant" => "Discord 狀態", "en" => "Discord Status" }, label_hidden: true, checked: discord.enabled, style: switch) => discord.set_enabled(discord.enabled)
                }
            }
        }
    }
}
