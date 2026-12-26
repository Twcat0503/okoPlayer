//! The protocol of okoPlayer's own additions: songs similar to the ones
//! just heard, the quality of downloads and how they are named and sorted
//! into folders.

#[bern::protocol(namespace = "oko", version = 1)]
pub mod oko {
    use bern::prelude::*;
    use enji_protocol::enji::Song;

    /// What a downloaded file is called.
    #[value]
    pub enum DownloadNaming {
        #[label(tr! { "zh-Hans" => "歌手 - 歌名", "zh-Hant" => "歌手 - 歌名", "en" => "Artist - Title" })]
        ArtistTitle,
        #[label(tr! { "zh-Hans" => "歌名 - 歌手", "zh-Hant" => "歌名 - 歌手", "en" => "Title - Artist" })]
        TitleArtist,
        #[label(tr! { "zh-Hans" => "歌名", "zh-Hant" => "歌名", "en" => "Title" })]
        Title,
    }

    /// The folders downloads are sorted into.
    #[value]
    pub enum DownloadFolders {
        #[label(tr! { "zh-Hans" => "不分文件夹", "zh-Hant" => "不分資料夾", "en" => "No Folders" })]
        Flat,
        #[label(tr! { "zh-Hans" => "按歌手", "zh-Hant" => "依歌手", "en" => "By Artist" })]
        Artist,
        #[label(tr! { "zh-Hans" => "按歌手和专辑", "zh-Hant" => "依歌手和專輯", "en" => "By Artist and Album" })]
        ArtistAlbum,
    }

    /// The quality downloads are fetched in; above 320k only for members.
    #[value]
    pub enum DownloadQuality {
        #[label(tr! { "zh-Hans" => "与播放相同", "zh-Hant" => "與播放相同", "en" => "Same as Playback" })]
        Playback,
        #[label(tr! { "zh-Hans" => "标准", "zh-Hant" => "標準", "en" => "Standard" })]
        Standard,
        #[label(tr! { "zh-Hans" => "较高", "zh-Hant" => "較高", "en" => "Higher" })]
        Higher,
        #[label(tr! { "zh-Hans" => "极高", "zh-Hant" => "極高", "en" => "Very High" })]
        Exhigh,
        #[label(tr! { "zh-Hans" => "无损", "zh-Hant" => "無損", "en" => "Lossless" })]
        Lossless,
        #[label(tr! { "zh-Hans" => "Hi-Res", "zh-Hant" => "Hi-Res", "en" => "Hi-Res" })]
        Hires,
    }

    #[state]
    pub struct State {
        /// Songs similar to the ones asked about.
        #[keyed(index)]
        pub similar: Vec<Song>,
        pub similar_loading: bool,
        /// Nothing could be asked for; the list is the one from before.
        pub similar_failed: bool,
        pub download_naming: DownloadNaming,
        pub download_folders: DownloadFolders,
        pub download_quality: DownloadQuality,
    }

    #[commands]
    pub trait Commands {
        /// Load songs similar to `seeds`, the ids of NetEase songs.
        fn load_similar(&mut self, seeds: Vec<i64>) -> Result<(), CommandError>;
        /// What files downloaded from now on are called.
        fn set_download_naming(&mut self, naming: DownloadNaming) -> Result<(), CommandError>;
        /// The folders files downloaded from now on are sorted into.
        fn set_download_folders(&mut self, folders: DownloadFolders) -> Result<(), CommandError>;
        /// NetEase was switched on or off.
        #[on(enji::netease_changed)]
        fn netease_changed(&mut self, on: bool) -> Result<(), CommandError>;
        /// An account signed in or out.
        #[on(enji::account_changed)]
        fn account_changed(&mut self, signed_in: bool) -> Result<(), CommandError>;
        /// The quality songs downloaded from now on are fetched in.
        fn set_download_quality(&mut self, quality: DownloadQuality) -> Result<(), CommandError>;
    }
}
