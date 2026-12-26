//! The protocol of the Discord status: whether the playing song shows
//! there, under which application, and how the link to Discord stands.

#[bern::protocol(namespace = "discord", version = 1)]
pub mod discord {
    use bern::prelude::*;

    /// How the link to the Discord app on this computer stands.
    #[value]
    pub enum LinkStatus {
        #[label(tr! { "zh-Hans" => "已关闭", "zh-Hant" => "已關閉", "en" => "Off" })]
        Off,
        #[label(tr! { "zh-Hans" => "填入 Application ID 后即可使用", "zh-Hant" => "填入 Application ID 後就能使用", "en" => "Enter an Application ID to start" })]
        NeedsId,
        #[label(tr! { "zh-Hans" => "开始播放后显示", "zh-Hant" => "開始播放後顯示", "en" => "Shows once music plays" })]
        Ready,
        #[label(tr! { "zh-Hans" => "等待 Discord 打开", "zh-Hant" => "等待 Discord 開啟", "en" => "Waiting for Discord" })]
        NoDiscord,
        #[label(tr! { "zh-Hans" => "已连上 Discord", "zh-Hant" => "已連上 Discord", "en" => "Connected to Discord" })]
        Connected,
        #[label(tr! { "zh-Hans" => "Discord 不接受这个 Application ID", "zh-Hant" => "Discord 不接受這個 Application ID", "en" => "Discord does not accept this Application ID" })]
        Refused,
    }

    #[state]
    pub struct State {
        pub enabled: bool,
        /// The user's own application on Discord; its name shows in the status.
        #[content]
        pub app_id: String,
        /// What was entered last is no Application ID; the one before is kept.
        pub id_invalid: bool,
        pub link: LinkStatus,
    }

    #[commands]
    pub trait Commands {
        fn set_enabled(&mut self, on: bool) -> Result<(), CommandError>;
        /// Use this Application ID from now on; empty for none.
        fn set_app_id(&mut self, id: String) -> Result<(), CommandError>;
        /// Open Discord's page where an application is made.
        fn open_developer_page(&mut self) -> Result<(), CommandError>;
    }
}
