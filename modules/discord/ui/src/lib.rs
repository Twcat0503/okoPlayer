//! The settings of the Discord status, among the optional features.

use bern::prelude::*;
use discord_protocol::discord;

#[bern::session]
pub struct DiscordDraft {
    /// The Application ID in the field.
    pub app_id: String,
}

#[component]
pub fn discord_settings(discord: discord::Client, #[session] draft: DiscordDraft) -> impl View {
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
                        }
                    }
                    Spacer
                    Switch(id: discord_enabled, label: tr! { "zh-Hans" => "Discord 状态", "zh-Hant" => "Discord 狀態", "en" => "Discord Status" }, label_hidden: true, checked: discord.enabled, style: switch) => discord.set_enabled(discord.enabled)
                }
                if discord.enabled {
                    Row(gap: 12, padding_x: 16, padding_y: 10) {
                        Column(width: 22) {}
                        Column(gap: 8, align: leading) {
                            Row(gap: 8, align: center) {
                                Text(content: tr! { "zh-Hans" => "Application ID", "zh-Hant" => "Application ID", "en" => "Application ID" })
                                Spacer
                                Column(width: 220) {
                                    TextInput(id: discord_app_id, label: tr! { "zh-Hans" => "Application ID", "zh-Hant" => "Application ID", "en" => "Application ID" }, label_hidden: true, value: draft.app_id, prompt: tr! { "zh-Hans" => "17 至 20 位数字", "zh-Hant" => "17 到 20 位數字", "en" => "17 to 20 digits" }) => discord.set_app_id(draft.app_id)
                                }
                                Button(id: apply_discord_app_id, label: tr! { "zh-Hans" => "应用", "zh-Hant" => "套用", "en" => "Apply" }, shape: capsule) => discord.set_app_id(draft.app_id)
                            }
                            if discord.id_invalid {
                                Text(content: tr! { "zh-Hans" => "Application ID 应为 17 至 20 位数字", "zh-Hant" => "Application ID 應為 17 到 20 位數字", "en" => "An Application ID has 17 to 20 digits" }, style: caption, color: status.error)
                            }
                            Text(content: tr! { "zh-Hans" => "在 Discord 开发者页面新建应用，把它的 Application ID 贴到这里。应用的名称会显示在状态中。", "zh-Hant" => "在 Discord 開發者頁面建立應用程式，再把它的 Application ID 貼到這裡。應用程式的名稱會顯示在狀態裡。", "en" => "Create an application on Discord's developer page and paste its Application ID here. The application's name shows in your status." }, style: caption, emphasis: secondary)
                            Text(content: tr! { "zh-Hans" => "播放时，歌名、歌手、专辑、封面与进度会传给 Discord；暂停时清除。", "zh-Hant" => "播放時，歌名、歌手、專輯、封面與進度會傳給 Discord；暫停時清除。", "en" => "While music plays, Discord gets its title, artist, album, cover and position. A pause clears them." }, style: caption, emphasis: secondary)
                            Button(id: open_discord_developers, label: tr! { "zh-Hans" => "Discord 开发者页面", "zh-Hant" => "Discord 開發者頁面", "en" => "Discord Developer Page" }, icon: "arrow.up.right.square", shape: capsule) => discord.open_developer_page()
                        }
                    }
                }
                Watch(value: discord.app_id) => draft.app_id.set(discord.app_id)
            }
        }
    }
}
