//! The protocol of okoPlayer's own additions: songs similar to the ones
//! just heard, the quality of downloads and how they are named and sorted
//! into folders, the sound output to play on, and how the desktop lyrics
//! float on a mist.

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

    /// A sound output to choose.
    #[value]
    pub struct SoundOutput {
        /// Empty for the system's default.
        pub id: String,
        #[content]
        pub name: String,
    }

    /// What the line below the sung one of the desktop lyrics says.
    #[value]
    pub enum LyricSecondLine {
        #[label(tr! { "zh-Hans" => "翻译", "zh-Hant" => "翻譯", "en" => "Translation" })]
        Translation,
        #[label(tr! { "zh-Hans" => "下一句", "zh-Hant" => "下一句", "en" => "Next Line" })]
        Next,
        #[label(tr! { "zh-Hans" => "不显示", "zh-Hant" => "不顯示", "en" => "None" })]
        None,
    }

    /// How large the mini window is.
    #[value]
    pub enum MiniSize {
        #[label(tr! { "zh-Hans" => "小", "zh-Hant" => "小", "en" => "Small" })]
        Small,
        #[label(tr! { "zh-Hans" => "中", "zh-Hant" => "中", "en" => "Medium" })]
        Medium,
        #[label(tr! { "zh-Hans" => "大", "zh-Hant" => "大", "en" => "Large" })]
        Large,
    }

    /// Disk cache size limit.
    #[value]
    pub enum CacheLimit {
        #[label(tr! { "zh-Hans" => "128 MB", "zh-Hant" => "128 MB", "en" => "128 MB" })]
        Mb128,
        #[label(tr! { "zh-Hans" => "256 MB", "zh-Hant" => "256 MB", "en" => "256 MB" })]
        Mb256,
        #[label(tr! { "zh-Hans" => "512 MB", "zh-Hant" => "512 MB", "en" => "512 MB" })]
        Mb512,
        #[label(tr! { "zh-Hans" => "1 GB", "zh-Hant" => "1 GB", "en" => "1 GB" })]
        Gb1,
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
        /// This system lets an app choose its sound output.
        pub output_supported: bool,
        /// The outputs to choose from, once `load_outputs` asked for them.
        #[keyed(id)]
        pub outputs: Vec<SoundOutput>,
        /// The `id` of the output chosen.
        pub output: String,
        /// The output chosen is not plugged in; the system's default plays.
        pub output_missing: bool,
        /// The desktop lyrics stand on a mist here; what follows is theirs.
        pub mist_supported: bool,
        pub lyric_second_line: LyricSecondLine,
        /// Words light up as they are sung.
        pub lyric_by_word: bool,
        /// The lyrics dissolve where nothing is sung.
        pub lyric_breaks: bool,
        /// How thick the mist is, from 0 to 100.
        pub lyric_density: f64,
        /// In the colours and the effect of the core's style, not the theme's.
        pub lyric_own_look: bool,
        pub mini_size: MiniSize,
        pub cache_limit: CacheLimit,
        #[content]
        pub cache_size: String,
        pub cache_clearing: bool,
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
        /// Play on the output of this `id`, or on the system's default.
        fn set_output(&mut self, id: String) -> Result<(), CommandError>;
        /// List the outputs, and again whenever they change.
        fn load_outputs(&mut self) -> Result<(), CommandError>;
        fn set_lyric_second_line(&mut self, line: LyricSecondLine) -> Result<(), CommandError>;
        fn set_lyric_by_word(&mut self, on: bool) -> Result<(), CommandError>;
        fn set_lyric_breaks(&mut self, on: bool) -> Result<(), CommandError>;
        fn set_lyric_density(&mut self, percent: f64) -> Result<(), CommandError>;
        fn set_lyric_own_look(&mut self, on: bool) -> Result<(), CommandError>;
        /// The sung line of the desktop lyrics in points, and the second one
        /// along with it.
        fn set_floating_size(&mut self, points: f64) -> Result<(), CommandError>;
        fn set_mini_size(&mut self, size: MiniSize) -> Result<(), CommandError>;
        fn load_cache(&mut self) -> Result<(), CommandError>;
        fn set_cache_limit(&mut self, limit: CacheLimit) -> Result<(), CommandError>;
        fn clear_cache(&mut self) -> Result<(), CommandError>;
    }
}
