// Engine and session state
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

// MARK: - Engine state

/// Read-only state of the `shell` engine, mirrored from Rust.
@MainActor
@Observable
final class BernEngine {
    static let shared = BernEngine()

    private(set) var module_enji_login: App_Login = App_Login.out
    private(set) var module_enji_nickname: String = ""
    private(set) var module_enji_avatar: App_MediaSource = App_MediaSource(url: "")
    /// The QR code to scan with the NetEase app while signing in, and who scanned it.
    private(set) var module_enji_qr: App_MediaSource = App_MediaSource(url: "")
    private(set) var module_enji_scanner: String = ""
    private(set) var module_enji_scannerAvatar: App_MediaSource = App_MediaSource(url: "")
    /// The code can be saved to this phone's photos, for the NetEase app on it to scan from the album; whether this one was, and why it was not.
    private(set) var module_enji_savesCode: Bool = false
    private(set) var module_enji_codeSaved: Bool = false
    private(set) var module_enji_saveError: String = ""
    /// Accounts saved on this device, for switching without signing in again.
    private(set) var module_enji_accounts: [App_SavedAccount] = []
    /// Number of accounts saved on this device.
    private(set) var module_enji_accountsCount: Int64 = Int64(0)
    /// Editing the signed-in account's profile.
    private(set) var module_enji_profileEditOpen: Bool = false
    private(set) var module_enji_profileGender: Int64 = Int64(0)
    private(set) var module_enji_accountBusy: Bool = false
    private(set) var module_enji_accountNotice: String = ""
    /// Editing the currently open owned playlist.
    private(set) var module_enji_playlistEditOpen: Bool = false
    private(set) var module_enji_playlistEditBusy: Bool = false
    private(set) var module_enji_playlistEditNotice: String = ""
    /// The account's own and saved playlists.
    private(set) var module_enji_mine: [App_Playlist] = []
    /// Of them: the songs the account likes, those it made, and those it saved from others.
    private(set) var module_enji_likedList: Optional<App_Playlist> = nil
    private(set) var module_enji_created: [App_Playlist] = []
    private(set) var module_enji_hasCreated: Bool = false
    private(set) var module_enji_collected: [App_Playlist] = []
    private(set) var module_enji_hasCollected: Bool = false
    /// Albums the account saved.
    private(set) var module_enji_collectedAlbums: [App_Album] = []
    private(set) var module_enji_hasCollectedAlbums: Bool = false
    /// The playlist the account's page opens straight into; 0 for none.
    private(set) var module_enji_defaultPlaylist: Int64 = Int64(0)
    /// What shows over the page.
    private(set) var module_enji_detail: App_Detail = App_Detail.page
    /// What shows over a full-screen overlay (such as phone search), kept apart from the page beneath it.
    private(set) var module_enji_overlayDetail: App_Detail = App_Detail.page
    /// A full-screen overlay currently owns detail navigation over the pages.
    private(set) var module_enji_detailOverlay: Bool = false
    /// An open album: its songs, what it says about itself, who sang it.
    private(set) var module_enji_album: Optional<App_Album> = nil
    /// Scroll restore key (`"album:{id}"`), empty when no album is open.
    private(set) var module_enji_albumScrollKey: String = ""
    private(set) var module_enji_albumSongs: [App_Song] = []
    private(set) var module_enji_albumDescription: String = ""
    private(set) var module_enji_albumArtist: String = ""
    /// When it came out, how many songs, which company.
    private(set) var module_enji_albumMeta: String = ""
    private(set) var module_enji_albumLoading: Bool = false
    /// An open singer: about them, their top songs and their albums.
    private(set) var module_enji_artist: Optional<App_Artist> = nil
    /// Scroll restore key (`"artist:{id}"`), empty when no artist is open.
    private(set) var module_enji_artistScrollKey: String = ""
    private(set) var module_enji_artistSongs: [App_Song] = []
    private(set) var module_enji_artistAlbums: [App_Album] = []
    private(set) var module_enji_artistDescription: String = ""
    private(set) var module_enji_artistLoading: Bool = false
    /// An open user: their profile, playlists and public listening rank.
    private(set) var module_enji_user: Optional<App_User> = nil
    /// Scroll restore key (`"user:{id}"`), empty when no user is open.
    private(set) var module_enji_userScrollKey: String = ""
    private(set) var module_enji_userLevel: Int64 = Int64(0)
    private(set) var module_enji_userFollows: String = ""
    private(set) var module_enji_userFolloweds: String = ""
    private(set) var module_enji_userListenSongs: String = ""
    private(set) var module_enji_userYears: String = ""
    private(set) var module_enji_userCreatedPlaylists: [App_Playlist] = []
    private(set) var module_enji_userHasCreatedPlaylists: Bool = false
    private(set) var module_enji_userSubscribedPlaylists: [App_Playlist] = []
    private(set) var module_enji_userHasSubscribedPlaylists: Bool = false
    private(set) var module_enji_userTopSongs: [App_Song] = []
    private(set) var module_enji_userHasTopSongs: Bool = false
    private(set) var module_enji_userLoading: Bool = false
    private(set) var module_enji_userError: String = ""
    /// The playlist open in the main area, its songs and its description.
    private(set) var module_enji_opened: Optional<App_Playlist> = nil
    /// Scroll restore key (`"playlist:{id}"`), empty when no playlist is open.
    private(set) var module_enji_openedScrollKey: String = ""
    private(set) var module_enji_openedSongs: [App_Song] = []
    private(set) var module_enji_openedDescription: String = ""
    private(set) var module_enji_openedLoading: Bool = false
    /// More songs of the open playlist are still loading in the background.
    private(set) var module_enji_openedMore: Bool = false
    private(set) var module_enji_openedLoaded: Int64 = Int64(0)
    private(set) var module_enji_openedTotal: Int64 = Int64(0)
    /// Who made the open playlist, and how many songs and plays it has.
    private(set) var module_enji_openedOwnerId: Int64 = Int64(0)
    private(set) var module_enji_openedOwner: String = ""
    private(set) var module_enji_openedOwnerAvatar: App_MediaSource = App_MediaSource(url: "")
    private(set) var module_enji_openedMeta: String = ""
    private(set) var module_enji_openedOwned: Bool = false
    /// The open playlist is the one the account's page opens into.
    private(set) var module_enji_openedIsDefault: Bool = false
    /// The current base detail is the default playlist pinned to the Library page.
    private(set) var module_enji_detailDefaultLibrary: Bool = false
    /// The engine has caught up with the shell being on the Library page.
    private(set) var module_enji_libraryPageActive: Bool = false
    /// The playing song appears in the open playlist (already loaded or in its track list).
    private(set) var module_enji_openedHasCurrent: Bool = false
    /// Row index of the playing song to scroll to in the open playlist.
    private(set) var module_enji_openedLocateIndex: Int64 = Int64(0)
    /// Incremented on each locate request to drive `ScrollView(scroll_key:)`.
    private(set) var module_enji_openedLocateTick: Int64 = Int64(0)
    /// A locate request is waiting for background playlist batches or final sorting.
    private(set) var module_enji_openedLocating: Bool = false
    /// How the songs of a playlist and of the local folders are ordered.
    private(set) var module_enji_order: App_SongOrder = App_SongOrder.`default`
    /// The chosen song order is reversed.
    private(set) var module_enji_orderReversed: Bool = false
    /// Rows show how many times each song was played.
    private(set) var module_enji_showPlays: Bool = false
    /// The local library: its songs, the newest first, how long they play together, and the folders they are found in.
    private(set) var module_enji_local: [App_Song] = []
    private(set) var module_enji_hasLocal: Bool = false
    private(set) var module_enji_localCount: Int64 = Int64(0)
    private(set) var module_enji_localHours: Int64 = Int64(0)
    private(set) var module_enji_localMinutes: Int64 = Int64(0)
    private(set) var module_enji_folders: [App_Folder] = []
    private(set) var module_enji_hasFolders: Bool = false
    /// The folders are being read; how many of how many files to read have been read.
    private(set) var module_enji_scanning: Bool = false
    private(set) var module_enji_scanDone: Int64 = Int64(0)
    private(set) var module_enji_scanTotal: Int64 = Int64(0)
    /// Local songs being matched with NetEase's, how many of how many.
    private(set) var module_enji_autoMatching: Bool = false
    private(set) var module_enji_matchDone: Int64 = Int64(0)
    private(set) var module_enji_matchTotal: Int64 = Int64(0)
    /// A local song whose NetEase song is being chosen by hand, and the songs NetEase found for it.
    private(set) var module_enji_matching: Optional<App_Song> = nil
    private(set) var module_enji_matchCandidates: [App_Song] = []
    private(set) var module_enji_matchLoading: Bool = false
    private(set) var module_enji_hasMatchCandidates: Bool = false
    /// Where a phone looks for music: the app's folder in Files.
    private(set) var module_enji_phoneFolder: String = ""
    /// What was played, the latest first.
    private(set) var module_enji_history: [App_Played] = []
    private(set) var module_enji_hasHistory: Bool = false
    /// A song being added to one of the account's playlists, while the list of them shows; a playlist to delete, while that is asked.
    private(set) var module_enji_adding: Optional<App_Song> = nil
    private(set) var module_enji_deleting: Optional<App_Playlist> = nil
    /// A downloaded local audio file to delete, while confirmation is asked.
    private(set) var module_enji_deleteDownloadUrl: String = ""
    private(set) var module_enji_deleteDownloadTitle: String = ""
    private(set) var module_enji_deleteDownloadOpen: Bool = false
    /// A new playlist is being named.
    private(set) var module_enji_naming: Bool = false
    private(set) var module_enji_current: Optional<App_Song> = nil
    /// The playing song's id, 0 without one, to mark its row in a list.
    private(set) var module_enji_currentId: Int64 = Int64(0)
    /// The account likes the playing song.
    private(set) var module_enji_currentLiked: Bool = false
    /// What is played, in order, and the place of the playing song in it.
    private(set) var module_enji_queue: [App_Song] = []
    private(set) var module_enji_queueAt: Int64 = Int64(0)
    private(set) var module_enji_mode: App_PlayMode = App_PlayMode.repeatAll
    private(set) var module_enji_playing: Bool = false
    /// The song is being fetched before it can play.
    private(set) var module_enji_buffering: Bool = false
    /// Only a short preview: the song is for members.
    private(set) var module_enji_preview: Bool = false
    /// Whether a sleep timer (countdown or end-of-track) is active.
    private(set) var module_enji_sleepTimerActive: Bool = false
    /// Stop playback once the current track finishes instead of using a countdown.
    private(set) var module_enji_sleepTimerEndOfTrack: Bool = false
    /// Configured countdown duration in minutes; 0 when inactive or in end-of-track mode.
    private(set) var module_enji_sleepTimerMinutes: Int64 = Int64(0)
    /// Remaining countdown (`M:SS` or `H:MM:SS`); empty when inactive or in end-of-track mode.
    private(set) var module_enji_sleepTimerCountdown: String = ""
    /// The account page's profile, once read.
    private(set) var module_enji_profile: Optional<App_Profile> = nil
    /// Scroll restore key (`"account:{uid}"`), empty when signed out.
    private(set) var module_enji_accountScrollKey: String = ""
    /// The account's years of listening, the latest first.
    private(set) var module_enji_listenYears: [App_ListenYear] = []
    private(set) var module_enji_hasListenYears: Bool = false
    /// What it listened to most, in `top_range`.
    private(set) var module_enji_topSongs: [App_Song] = []
    private(set) var module_enji_hasTopSongs: Bool = false
    private(set) var module_enji_topRange: App_TopRange = App_TopRange.all
    /// Its medals, the first of them, and how many it has.
    private(set) var module_enji_medals: [App_Medal] = []
    private(set) var module_enji_hasMedals: Bool = false
    private(set) var module_enji_medalCount: Int64 = Int64(0)
    /// The annual reports are offered at all.
    private(set) var module_enji_annualReport: Bool = false
    /// What closing the window does.
    private(set) var module_enji_onClose: App_CloseAction = App_CloseAction.quit
    /// A computer, where windows close and a status area can keep the application.
    private(set) var module_enji_desktop: Bool = false
    /// The annual report's page, shown when not empty; the file of the account's cookies it signs in with, on which domain, and how it is told it is in NetEase's app.
    private(set) var module_enji_reportUrl: String = ""
    private(set) var module_enji_cookieFile: String = ""
    private(set) var module_enji_cookieDomain: String = ""
    private(set) var module_enji_reportAgent: String = ""
    /// The report's own close button, as a CSS selector.
    private(set) var module_enji_reportClose: String = ""
    /// The songs being downloaded, the first started first.
    private(set) var module_enji_downloads: [App_Download] = []
    private(set) var module_enji_hasDownloads: Bool = false
    /// The playing song is downloading, and how far it is, from 0 to 1.
    private(set) var module_enji_currentDownloading: Bool = false
    private(set) var module_enji_currentDownload: Double = Double(0.0)
    /// How the playing song is encoded, such as `FLAC · 921 kbps · 44.1 kHz · 16 bit`; empty until it is known.
    private(set) var module_enji_format: String = ""
    /// The line being sung, its translation and the line after it, for the cover on a phone; empty without lyrics.
    private(set) var module_enji_lyricNow: String = ""
    /// How the words of `lyric_now` light up.
    private(set) var module_enji_lyricNowPath: String = ""
    private(set) var module_enji_lyricNowRuby: String = ""
    private(set) var module_enji_lyricNowTranslation: String = ""
    private(set) var module_enji_lyricNext: String = ""
    private(set) var module_enji_lyricNextRuby: String = ""
    private(set) var module_enji_total: String = ""
    /// How far the song is, from 0 to 1.
    private(set) var module_enji_progress: Double = Double(0.0)
    private(set) var module_enji_elapsed: String = ""
    /// Zero while the sung line lights up word by word; below zero when it is not timed by the word.
    private(set) var module_enji_lyricLit: Double = Double(0.0)
    /// The second of the song the words were last set by.
    private(set) var module_enji_lyricClock: Double = Double(0.0)
    /// When that was, in seconds since the Unix epoch; zero while the song stands still.
    private(set) var module_enji_lyricSince: Double = Double(0.0)
    /// Player volume as a percentage (0–100).
    private(set) var module_enji_volume: Double = Double(0.0)
    private(set) var module_enji_lyrics: [App_LyricLine] = []
    /// The sung line and those around it, for a TV to show large.
    private(set) var module_enji_lyricsNear: [App_LyricLine] = []
    private(set) var module_enji_hasLyrics: Bool = false
    /// The key of the line being sung.
    private(set) var module_enji_line: Int64 = Int64(0)
    /// The key of the line the lyrics scroll to, the sung one, and a count that changes each time they should scroll there.
    private(set) var module_enji_scrollTo: Int64 = Int64(0)
    private(set) var module_enji_scrollTick: Int64 = Int64(0)
    /// The lyrics are scrolled by hand: no line is blurred and they stay where they are, until three seconds after the scrolling, or until the music plays on.
    private(set) var module_enji_browsing: Bool = false
    /// Beside the playing cover: lyrics, comments or details.
    private(set) var module_enji_panel: App_Panel = App_Panel.lyrics
    /// On a phone, the panel shows in place of the cover.
    private(set) var module_enji_panelOpen: Bool = false
    /// Comments and song information are offered in the player.
    private(set) var module_enji_commentsEnabled: Bool = false
    private(set) var module_enji_detailsEnabled: Bool = false
    private(set) var module_enji_comments: [App_Comment] = []
    private(set) var module_enji_commentsTotal: Int64 = Int64(0)
    private(set) var module_enji_commentsLoading: Bool = false
    /// More comments can be loaded.
    private(set) var module_enji_commentsMore: Bool = false
    private(set) var module_enji_details: Optional<App_Details> = nil
    private(set) var module_enji_detailsLoading: Bool = false
    /// Match the loudness of songs for ordinary playback, off by default.
    private(set) var module_enji_loudnessEnabled: Bool = false
    /// The NetEase Cloud Music module; off, Enji plays local music only.
    private(set) var module_enji_netease: Bool = false
    /// Lyrics and covers looked up on NetEase for local songs without them.
    private(set) var module_enji_onlineInfo: Bool = false
    /// What is listened to goes to the account's listening record on NetEase, as in its own apps.
    private(set) var module_enji_reportListening: Bool = false
    /// The heart mode joins the play modes.
    private(set) var module_enji_heartMode: Bool = false
    /// Songs NetEase picks for the account play, with no end.
    private(set) var module_enji_fm: Bool = false
    /// That starts by itself with the app.
    private(set) var module_enji_fmOnStart: Bool = false
    /// Grows as it starts by itself: the playing page opens for it.
    private(set) var module_enji_fmOpened: Int64 = Int64(0)
    /// This is Android, whose tablets have a bar across the bottom.
    private(set) var module_enji_android: Bool = false
    /// This is Windows, whose icon buttons keep room around the icon.
    private(set) var module_enji_windows: Bool = false
    /// A USB DAC plays each song alone, at the song's own rate.
    private(set) var module_enji_usbExclusive: Bool = false
    /// Whether this system can do that.
    private(set) var module_enji_usbAvailable: Bool = false
    /// A USB output is plugged in, while it is wanted.
    private(set) var module_enji_usbPlugged: Bool = false
    /// It is plugged in, and the song plays without it.
    private(set) var module_enji_usbRefused: Bool = false
    /// How the DAC plays right now; empty while the song is not on it.
    private(set) var module_enji_usbFormat: String = ""
    /// Listening together shows beside the player.
    private(set) var module_enji_together: Bool = false
    /// Its window is open.
    private(set) var module_enji_togetherOpen: Bool = false
    /// The room listened in; empty outside one.
    private(set) var module_enji_togetherRoom: String = ""
    /// A room is being entered or left.
    private(set) var module_enji_togetherBusy: Bool = false
    /// The room cannot be reached for now.
    private(set) var module_enji_togetherStruggling: Bool = false
    private(set) var module_enji_togetherUsers: [App_TogetherUser] = []
    /// Nobody else is in the room yet.
    private(set) var module_enji_togetherAlone: Bool = false
    /// The link that invites someone to the room.
    private(set) var module_enji_togetherLink: String = ""
    private(set) var module_enji_quality: App_Quality = App_Quality.standard
    private(set) var module_enji_showTranslation: Bool = false
    /// Readings above Japanese characters in lyrics.
    private(set) var module_enji_showFurigana: Bool = false
    /// Full-screen player lyric size preset.
    private(set) var module_enji_lyricSize: App_LyricSize = App_LyricSize.extraSmall
    /// Full-screen player lyric horizontal alignment.
    private(set) var module_enji_lyricAlign: App_LyricAlign = App_LyricAlign.leading
    /// Derived font sizes and row padding for `lyric_size`.
    private(set) var module_enji_lyricMetrics: App_LyricMetrics = App_LyricMetrics(desktopCurrent: Int64(0), desktopOther: Int64(0), desktopTrCurrent: Int64(0), desktopTrOther: Int64(0), compactCurrent: Int64(0), compactOther: Int64(0), compactTr: Int64(0), paddingY: Int64(0))
    /// Pointer-following highlight glow over album, playlist and playing covers.
    private(set) var module_enji_coverGlow: Bool = false
    /// Low performance mode: `Auto` follows `window.low_ram`, `Off`/`On` override it.
    private(set) var module_enji_lowPower: App_LowPowerMode = App_LowPowerMode.auto
    /// The playing song's encoding under its name.
    private(set) var module_enji_showFormat: Bool = false
    /// On a phone, the sung line under the cover.
    private(set) var module_enji_coverLyrics: Bool = false
    /// Lines timed word by word light up word by word.
    private(set) var module_enji_wordLyrics: Bool = false
    /// The search page shows what is searched most on NetEase.
    private(set) var module_enji_hotSearch: Bool = false
    /// The sung line floating over everything else on the screen.
    private(set) var module_enji_desktopLyrics: Bool = false
    /// Clicks go through the desktop lyrics; unlocked, they can be moved.
    private(set) var module_enji_desktopLyricsLocked: Bool = false
    /// This system shows desktop lyrics.
    private(set) var module_enji_desktopLyricsSupported: Bool = false
    private(set) var module_enji_desktopStyleSupported: Bool = false
    private(set) var module_enji_desktopStyle: App_DesktopLyricStyle = App_DesktopLyricStyle(primarySize: Double(0.0), secondarySize: Double(0.0), primaryRgb: Int64(0), secondaryRgb: Int64(0), opacity: Double(0.0), effect: App_DesktopLyricEffect.none)
    /// Show "Proudly built with Bern" below the app version.
    private(set) var module_enji_bernCredit: Bool = false
    private(set) var module_enji_bernLinkSupported: Bool = false
    /// Whether this platform can open GitHub links in an external browser.
    private(set) var module_enji_githubLinkSupported: Bool = false
    /// Whether this build exposes a local `SKILL.md` for external AI assistants.
    private(set) var module_enji_externalAiAvailable: Bool = false
    /// This build asks GitHub for newer versions.
    private(set) var module_enji_updateSupported: Bool = false
    /// Checking GitHub releases for a newer version of okoPlayer.
    private(set) var module_enji_updateChecking: Bool = false
    /// Look for newer versions without being asked.
    private(set) var module_enji_updateAuto: Bool = false
    /// A newer version is known of, its dialog open or not.
    private(set) var module_enji_updateAvailable: Bool = false
    /// A newer version was found and its modal is open.
    private(set) var module_enji_updateModalOpen: Bool = false
    private(set) var module_enji_updateVersion: String = ""
    private(set) var module_enji_updateNotes: String = ""
    private(set) var module_enji_updateUrl: String = ""
    /// This copy can download that version and install it itself.
    private(set) var module_enji_updateInstallable: Bool = false
    private(set) var module_enji_updateDownloading: Bool = false
    /// How much of the download is here, 0 to 1.
    private(set) var module_enji_updateProgress: Double = 0
    /// The download is done and being checked and prepared.
    private(set) var module_enji_updateInstalling: Bool = false
    /// Prepared: it waits for the restart.
    private(set) var module_enji_updateReady: Bool = false
    /// The installer waits for the app to end.
    private(set) var module_enji_updateQuit: Bool = false
    /// Why the last check, download or installation failed, or empty.
    private(set) var module_enji_updateError: String = ""
    /// On Windows, the sung line on a connected speaker with a screen.
    private(set) var module_enji_speakerLyrics: Bool = false
    /// A phone: its playing page can show the sung line under the cover, and its desktop lyrics, with no pointer over them, unlock in Settings.
    private(set) var module_enji_phone: Bool = false
    private(set) var module_enji_theme: App_Theme = App_Theme.system
    /// Follows `theme`.
    private(set) var module_enji_appearance: App_Appearance = App_Appearance.system
    /// A short word that something went well, such as a welcome.
    private(set) var module_enji_notice: String = ""
    private(set) var module_enji_noticeKey: Int64 = Int64(0)
    private(set) var module_enji_hasNotice: Bool = false
    private(set) var module_enji_error: String = ""
    private(set) var module_enji_errorKey: Int64 = Int64(0)
    private(set) var module_enji_hasError: Bool = false
    /// A folder was not added: it cannot be read here.
    private(set) var module_enji_folderRefused: Bool = false
    private(set) var module_enji_folderRefusedKey: Int64 = Int64(0)
    /// Number of unplayed Play Next entries immediately after the current row.
    private(set) var module_enji_playNextCount: Int64 = Int64(0)
    /// Desktop platform supports the floating Mini window.
    private(set) var module_enji_miniWindowSupported: Bool = false
    /// Whether the Mini window is currently open (not persisted across launches).
    private(set) var module_enji_miniWindow: Bool = false
    /// Translucent acrylic/material backdrop on the Mini window (persisted).
    private(set) var module_enji_miniWindowBlur: Bool = false
    /// Appearance override for the Mini window (persisted).
    private(set) var module_enji_miniWindowTheme: App_MiniWindowTheme = App_MiniWindowTheme.follow
    /// Lyric text effect for the Mini window main bar and top strip (persisted).
    private(set) var module_enji_miniWindowLyricEffect: App_DesktopLyricEffect = App_DesktopLyricEffect.none
    /// Inline volume strip expanded below the Mini main bar.
    private(set) var module_enji_miniVolumeOpen: Bool = false
    /// 10-row queue drawer expanded below the Mini main bar / volume strip.
    private(set) var module_enji_miniPlaylistOpen: Bool = false
    /// Incremented when opening the playlist drawer to scroll to the active row.
    private(set) var module_enji_miniPlaylistScrollTick: Int64 = Int64(0)
    /// Dynamic logical height of the Mini window (`48` / `82` / `348` / `382`).
    private(set) var module_enji_miniHeight: Double = Double(0.0)
    /// Resolved Bern backdrop token (`"acrylic"` or `"solid"`).
    private(set) var module_enji_miniBackdrop: String = ""
    /// Resolved Bern appearance token (`"system"`, `"light"`, or `"dark"`).
    private(set) var module_enji_miniAppearance: String = ""
    /// Resolved Bern Text effect token (`"none"`, `"shadow"`, or `"outline"`).
    private(set) var module_enji_miniLyricEffectName: String = ""
    /// Lyric font size mapped from `desktop_style.primary_size` (`11.5..=15.5`).
    private(set) var module_enji_miniLyricSize: Double = Double(0.0)
    /// Lyric opacity mapped from `desktop_style.opacity` (`0.35..=1.0`).
    private(set) var module_enji_miniLyricOpacity: Double = Double(0.0)
    /// Current lyric line with fallback `lyric_now -> title -> "Enji Music"`.
    private(set) var module_enji_miniLyricText: String = ""
    /// Target scroll duration (seconds) for an overflowing Mini lyric line, derived from the active lyric line span (`2.5..=16.0`, fallback `8.0`).
    private(set) var module_enji_miniLyricDuration: Double = Double(0.0)
    /// Change key resetting the Mini lyric overflow marquee when the active song, lyric line index, or fallback text changes.
    private(set) var module_enji_miniLyricKey: String = ""
    /// Compact rows backing the Mini window's 10-row queue drawer.
    private(set) var module_enji_miniQueue: [App_MiniQueueRow] = []
    /// Whether the Mini window's queue has at least one track.
    private(set) var module_enji_miniHasQueue: Bool = false
    private(set) var module_enji_uiFont: String = ""
    private(set) var module_enji_lyricFont: String = ""
    private(set) var module_enji_trackFont: String = ""
    /// System or custom font selection is supported on this platform.
    private(set) var module_enji_fontsAvailable: Bool = false
    private(set) var module_enji_fontOptions: [App_FontOption] = []
    private(set) var module_enji_customFonts: [App_CustomFont] = []
    private(set) var module_enji_hasCustomFonts: Bool = false
    private(set) var module_enji_runtimeLogRevision: Int64 = Int64(0)
    private(set) var module_enji_runtimeLogLevel: App_RuntimeLogLevel = App_RuntimeLogLevel.trace
    private(set) var module_enji_keys: App_KeyBindings = App_KeyBindings(playPause: "", previousSong: "", nextSong: "", volumeUp: "", volumeDown: "", mute: "", nextMode: "", toggleLike: "", desktopLyrics: "", miniWindow: "", lyricLarger: "", lyricSmaller: "", lyricReset: "")
    private(set) var module_enji_defaultKeys: App_KeyBindings = App_KeyBindings(playPause: "", previousSong: "", nextSong: "", volumeUp: "", volumeDown: "", mute: "", nextMode: "", toggleLike: "", desktopLyrics: "", miniWindow: "", lyricLarger: "", lyricSmaller: "", lyricReset: "")
    private(set) var module_enji_keysChanged: Bool = false
    private(set) var module_enji_globalShortcutsSupported: Bool = false
    private(set) var module_enji_globalShortcutsEnabled: Bool = false
    private(set) var module_enji_globalKeys: App_GlobalKeyBindings = App_GlobalKeyBindings(playPause: "", previousSong: "", nextSong: "", volumeUp: "", volumeDown: "", mute: "", nextMode: "", toggleLike: "", desktopLyrics: "", miniWindow: "")
    private(set) var module_enji_defaultGlobalKeys: App_GlobalKeyBindings = App_GlobalKeyBindings(playPause: "", previousSong: "", nextSong: "", volumeUp: "", volumeDown: "", mute: "", nextMode: "", toggleLike: "", desktopLyrics: "", miniWindow: "")
    private(set) var module_enji_globalKeysChanged: Bool = false
    private(set) var module_enji_shortcutNotice: Optional<App_ShortcutNotice> = nil
    private(set) var module_enji_shortcutNoticeKey: Int64 = Int64(0)
    /// The song's lyrics bring a translation, or kana over their words.
    private(set) var module_enji_lyricsTranslated: Bool = false
    private(set) var module_enji_lyricsRuby: Bool = false
    /// The song that is on and who sings it, for the status area; empty without one.
    private(set) var module_enji_nowTitle: String = ""
    /// NetEase's annual reports can open here: they need the login handed on in a file.
    private(set) var module_enji_annualReportSupported: Bool = false
    /// Counts each choice of a page, the same one again included.
    private(set) var module_enji_pageVisits: Int64 = Int64(0)
    /// NetEase is on, so the page has something to show.
    private(set) var module_recommend_available: Bool = false
    /// The part of the day the page greets in.
    private(set) var module_recommend_dayPart: App_DayPart = App_DayPart.morning
    /// Today's songs for the account.
    private(set) var module_recommend_daily: [App_Song] = []
    private(set) var module_recommend_hasDaily: Bool = false
    /// The playlists NetEase recommends.
    private(set) var module_recommend_picks: [App_Playlist] = []
    private(set) var module_recommend_loading: Bool = false
    /// Today at this device: month 1-12, day 1-31.
    private(set) var module_recommend_month: Int64 = Int64(0)
    private(set) var module_recommend_day: Int64 = Int64(0)
    /// 0 is Sunday, 6 Saturday.
    private(set) var module_recommend_weekday: Int64 = Int64(0)
    /// The first recommended playlist while signed in, shown large.
    private(set) var module_recommend_lead: Optional<App_Playlist> = nil
    /// The recommended playlists without `lead`.
    private(set) var module_recommend_more: [App_Playlist] = []
    /// `picks` has something in it.
    private(set) var module_recommend_hasPicks: Bool = false
    /// `more` has something in it.
    private(set) var module_recommend_hasMore: Bool = false
    /// NetEase is on, so the page has something to show.
    private(set) var module_charts_available: Bool = false
    /// The charts, each with how often it is updated.
    private(set) var module_charts_charts: [App_Playlist] = []
    private(set) var module_charts_loading: Bool = false
    /// NetEase is on, so it is searched too.
    private(set) var module_search_netease: Bool = false
    /// What a search looks for on NetEase.
    private(set) var module_search_kind: App_SearchKind = App_SearchKind.songs
    /// What was searched last, and a count that changes with each search, for the field to show it.
    private(set) var module_search_searched: String = ""
    private(set) var module_search_searchTick: Int64 = Int64(0)
    /// Scroll restore key for the active search result list (`"search:{search_tick}:{kind}"`), empty until a search is submitted.
    private(set) var module_search_resultsScrollKey: String = ""
    private(set) var module_search_searching: Bool = false
    /// The songs, albums, singers or playlists NetEase found.
    private(set) var module_search_results: [App_Song] = []
    private(set) var module_search_albumResults: [App_Album] = []
    private(set) var module_search_artistResults: [App_Artist] = []
    private(set) var module_search_playlistResults: [App_Playlist] = []
    private(set) var module_search_userResults: [App_User] = []
    /// The songs of the local music that match.
    private(set) var module_search_localResults: [App_Song] = []
    private(set) var module_search_hasLocalResults: Bool = false
    /// A search found nothing.
    private(set) var module_search_noResults: Bool = false
    /// What was searched here before, the latest first, and what is searched most on NetEase now.
    private(set) var module_search_recent: [App_SearchWord] = []
    private(set) var module_search_hasRecent: Bool = false
    private(set) var module_search_hot: [App_SearchWord] = []
    private(set) var module_search_hasHot: Bool = false
    /// The most searched words are loading.
    private(set) var module_search_loading: Bool = false
    /// The selected NetEase category could not be loaded and can be retried.
    private(set) var module_search_searchFailed: Bool = false
    /// Songs similar to the ones asked about.
    private(set) var module_oko_similar: [App_Song] = []
    private(set) var module_oko_similarLoading: Bool = false
    /// Nothing could be asked for; the list is the one from before.
    private(set) var module_oko_similarFailed: Bool = false
    private(set) var module_oko_downloadNaming: App_DownloadNaming = App_DownloadNaming.artistTitle
    private(set) var module_oko_downloadFolders: App_DownloadFolders = App_DownloadFolders.flat
    private(set) var module_oko_downloadQuality: App_DownloadQuality = App_DownloadQuality.playback
    /// This system lets an app choose its sound output.
    private(set) var module_oko_outputSupported: Bool = false
    /// The outputs to choose from, once `load_outputs` asked for them.
    private(set) var module_oko_outputs: [App_SoundOutput] = []
    /// The `id` of the output chosen.
    private(set) var module_oko_output: String = ""
    /// The output chosen is not plugged in; the system's default plays.
    private(set) var module_oko_outputMissing: Bool = false
    /// The desktop lyrics stand on a mist here; what follows is theirs.
    private(set) var module_oko_mistSupported: Bool = false
    private(set) var module_oko_lyricSecondLine: App_LyricSecondLine = App_LyricSecondLine.translation
    /// Words light up as they are sung.
    private(set) var module_oko_lyricByWord: Bool = false
    /// The lyrics dissolve where nothing is sung.
    private(set) var module_oko_lyricBreaks: Bool = false
    /// How thick the mist is, from 0 to 100.
    private(set) var module_oko_lyricDensity: Double = Double(0.0)
    /// In the colours and the effect of the core's style, not the theme's.
    private(set) var module_oko_lyricOwnLook: Bool = false
    private(set) var module_oko_miniSize: App_MiniSize = App_MiniSize.small
    /// Disk cache size limit.
    private(set) var module_oko_cacheLimit: App_CacheLimit = App_CacheLimit.mb128
    private(set) var module_oko_cacheSize: String = ""
    private(set) var module_oko_cacheClearing: Bool = false
    private(set) var module_discord_enabled: Bool = false
    /// The user's own application on Discord; its name shows in the status.
    private(set) var module_discord_appId: String = ""
    /// What was entered last is no Application ID; the one before is kept.
    private(set) var module_discord_idInvalid: Bool = false
    private(set) var module_discord_link: App_LinkStatus = App_LinkStatus.off
    /// Whether the `recommend` module runs.
    private(set) var module_modules_recommend: Bool = false
    /// Whether the `charts` module runs.
    private(set) var module_modules_charts: Bool = false
    /// Whether the `search` module runs.
    private(set) var module_modules_search: Bool = false

    func bernApply(_ field: UInt32, _ reader: inout BernReader) throws {
        switch field {
            case 0: module_enji_login = try App_Login(bern: &reader)
            case 1: module_enji_nickname = try String(bern: &reader)
            case 2: module_enji_avatar = try App_MediaSource(bern: &reader)
            case 3: module_enji_qr = try App_MediaSource(bern: &reader)
            case 4: module_enji_scanner = try String(bern: &reader)
            case 5: module_enji_scannerAvatar = try App_MediaSource(bern: &reader)
            case 6: module_enji_savesCode = try Bool(bern: &reader)
            case 7: module_enji_codeSaved = try Bool(bern: &reader)
            case 8: module_enji_saveError = try String(bern: &reader)
            case 9: module_enji_accounts = try reader.keyedList(module_enji_accounts) { try App_SavedAccount(bern: &$0) }
            case 10: module_enji_accountsCount = try Int64(bern: &reader)
            case 11: module_enji_profileEditOpen = try Bool(bern: &reader)
            case 12: module_enji_profileGender = try Int64(bern: &reader)
            case 13: module_enji_accountBusy = try Bool(bern: &reader)
            case 14: module_enji_accountNotice = try String(bern: &reader)
            case 15: module_enji_playlistEditOpen = try Bool(bern: &reader)
            case 16: module_enji_playlistEditBusy = try Bool(bern: &reader)
            case 17: module_enji_playlistEditNotice = try String(bern: &reader)
            case 18: module_enji_mine = try reader.keyedList(module_enji_mine) { try App_Playlist(bern: &$0) }
            case 19: module_enji_likedList = try Optional<App_Playlist>(bern: &reader)
            case 20: module_enji_created = try reader.keyedList(module_enji_created) { try App_Playlist(bern: &$0) }
            case 21: module_enji_hasCreated = try Bool(bern: &reader)
            case 22: module_enji_collected = try reader.keyedList(module_enji_collected) { try App_Playlist(bern: &$0) }
            case 23: module_enji_hasCollected = try Bool(bern: &reader)
            case 24: module_enji_collectedAlbums = try reader.keyedList(module_enji_collectedAlbums) { try App_Album(bern: &$0) }
            case 25: module_enji_hasCollectedAlbums = try Bool(bern: &reader)
            case 26: module_enji_defaultPlaylist = try Int64(bern: &reader)
            case 27: module_enji_detail = try App_Detail(bern: &reader)
            case 28: module_enji_overlayDetail = try App_Detail(bern: &reader)
            case 29: module_enji_detailOverlay = try Bool(bern: &reader)
            case 30: module_enji_album = try Optional<App_Album>(bern: &reader)
            case 31: module_enji_albumScrollKey = try String(bern: &reader)
            case 32: module_enji_albumSongs = try reader.keyedList(module_enji_albumSongs) { try App_Song(bern: &$0) }
            case 33: module_enji_albumDescription = try String(bern: &reader)
            case 34: module_enji_albumArtist = try String(bern: &reader)
            case 35: module_enji_albumMeta = try String(bern: &reader)
            case 36: module_enji_albumLoading = try Bool(bern: &reader)
            case 37: module_enji_artist = try Optional<App_Artist>(bern: &reader)
            case 38: module_enji_artistScrollKey = try String(bern: &reader)
            case 39: module_enji_artistSongs = try reader.keyedList(module_enji_artistSongs) { try App_Song(bern: &$0) }
            case 40: module_enji_artistAlbums = try reader.keyedList(module_enji_artistAlbums) { try App_Album(bern: &$0) }
            case 41: module_enji_artistDescription = try String(bern: &reader)
            case 42: module_enji_artistLoading = try Bool(bern: &reader)
            case 43: module_enji_user = try Optional<App_User>(bern: &reader)
            case 44: module_enji_userScrollKey = try String(bern: &reader)
            case 45: module_enji_userLevel = try Int64(bern: &reader)
            case 46: module_enji_userFollows = try String(bern: &reader)
            case 47: module_enji_userFolloweds = try String(bern: &reader)
            case 48: module_enji_userListenSongs = try String(bern: &reader)
            case 49: module_enji_userYears = try String(bern: &reader)
            case 50: module_enji_userCreatedPlaylists = try reader.keyedList(module_enji_userCreatedPlaylists) { try App_Playlist(bern: &$0) }
            case 51: module_enji_userHasCreatedPlaylists = try Bool(bern: &reader)
            case 52: module_enji_userSubscribedPlaylists = try reader.keyedList(module_enji_userSubscribedPlaylists) { try App_Playlist(bern: &$0) }
            case 53: module_enji_userHasSubscribedPlaylists = try Bool(bern: &reader)
            case 54: module_enji_userTopSongs = try reader.keyedList(module_enji_userTopSongs) { try App_Song(bern: &$0) }
            case 55: module_enji_userHasTopSongs = try Bool(bern: &reader)
            case 56: module_enji_userLoading = try Bool(bern: &reader)
            case 57: module_enji_userError = try String(bern: &reader)
            case 58: module_enji_opened = try Optional<App_Playlist>(bern: &reader)
            case 59: module_enji_openedScrollKey = try String(bern: &reader)
            case 60: module_enji_openedSongs = try reader.keyedList(module_enji_openedSongs) { try App_Song(bern: &$0) }
            case 61: module_enji_openedDescription = try String(bern: &reader)
            case 62: module_enji_openedLoading = try Bool(bern: &reader)
            case 63: module_enji_openedMore = try Bool(bern: &reader)
            case 64: module_enji_openedLoaded = try Int64(bern: &reader)
            case 65: module_enji_openedTotal = try Int64(bern: &reader)
            case 66: module_enji_openedOwnerId = try Int64(bern: &reader)
            case 67: module_enji_openedOwner = try String(bern: &reader)
            case 68: module_enji_openedOwnerAvatar = try App_MediaSource(bern: &reader)
            case 69: module_enji_openedMeta = try String(bern: &reader)
            case 70: module_enji_openedOwned = try Bool(bern: &reader)
            case 71: module_enji_openedIsDefault = try Bool(bern: &reader)
            case 72: module_enji_detailDefaultLibrary = try Bool(bern: &reader)
            case 73: module_enji_libraryPageActive = try Bool(bern: &reader)
            case 74: module_enji_openedHasCurrent = try Bool(bern: &reader)
            case 75: module_enji_openedLocateIndex = try Int64(bern: &reader)
            case 76: module_enji_openedLocateTick = try Int64(bern: &reader)
            case 77: module_enji_openedLocating = try Bool(bern: &reader)
            case 78: module_enji_order = try App_SongOrder(bern: &reader)
            case 79: module_enji_orderReversed = try Bool(bern: &reader)
            case 80: module_enji_showPlays = try Bool(bern: &reader)
            case 81: module_enji_local = try reader.keyedList(module_enji_local) { try App_Song(bern: &$0) }
            case 82: module_enji_hasLocal = try Bool(bern: &reader)
            case 83: module_enji_localCount = try Int64(bern: &reader)
            case 84: module_enji_localHours = try Int64(bern: &reader)
            case 85: module_enji_localMinutes = try Int64(bern: &reader)
            case 86: module_enji_folders = try reader.keyedList(module_enji_folders) { try App_Folder(bern: &$0) }
            case 87: module_enji_hasFolders = try Bool(bern: &reader)
            case 88: module_enji_scanning = try Bool(bern: &reader)
            case 89: module_enji_scanDone = try Int64(bern: &reader)
            case 90: module_enji_scanTotal = try Int64(bern: &reader)
            case 91: module_enji_autoMatching = try Bool(bern: &reader)
            case 92: module_enji_matchDone = try Int64(bern: &reader)
            case 93: module_enji_matchTotal = try Int64(bern: &reader)
            case 94: module_enji_matching = try Optional<App_Song>(bern: &reader)
            case 95: module_enji_matchCandidates = try reader.keyedList(module_enji_matchCandidates) { try App_Song(bern: &$0) }
            case 96: module_enji_matchLoading = try Bool(bern: &reader)
            case 97: module_enji_hasMatchCandidates = try Bool(bern: &reader)
            case 98: module_enji_phoneFolder = try String(bern: &reader)
            case 99: module_enji_history = try reader.keyedList(module_enji_history) { try App_Played(bern: &$0) }
            case 100: module_enji_hasHistory = try Bool(bern: &reader)
            case 101: module_enji_adding = try Optional<App_Song>(bern: &reader)
            case 102: module_enji_deleting = try Optional<App_Playlist>(bern: &reader)
            case 103: module_enji_deleteDownloadUrl = try String(bern: &reader)
            case 104: module_enji_deleteDownloadTitle = try String(bern: &reader)
            case 105: module_enji_deleteDownloadOpen = try Bool(bern: &reader)
            case 106: module_enji_naming = try Bool(bern: &reader)
            case 107: module_enji_current = try Optional<App_Song>(bern: &reader)
            case 108: module_enji_currentId = try Int64(bern: &reader)
            case 109: module_enji_currentLiked = try Bool(bern: &reader)
            case 110: module_enji_queue = try reader.keyedList(module_enji_queue) { try App_Song(bern: &$0) }
            case 111: module_enji_queueAt = try Int64(bern: &reader)
            case 112: module_enji_mode = try App_PlayMode(bern: &reader)
            case 113: module_enji_playing = try Bool(bern: &reader)
            case 114: module_enji_buffering = try Bool(bern: &reader)
            case 115: module_enji_preview = try Bool(bern: &reader)
            case 116: module_enji_sleepTimerActive = try Bool(bern: &reader)
            case 117: module_enji_sleepTimerEndOfTrack = try Bool(bern: &reader)
            case 118: module_enji_sleepTimerMinutes = try Int64(bern: &reader)
            case 119: module_enji_sleepTimerCountdown = try String(bern: &reader)
            case 120: module_enji_profile = try Optional<App_Profile>(bern: &reader)
            case 121: module_enji_accountScrollKey = try String(bern: &reader)
            case 122: module_enji_listenYears = try reader.keyedList(module_enji_listenYears) { try App_ListenYear(bern: &$0) }
            case 123: module_enji_hasListenYears = try Bool(bern: &reader)
            case 124: module_enji_topSongs = try reader.keyedList(module_enji_topSongs) { try App_Song(bern: &$0) }
            case 125: module_enji_hasTopSongs = try Bool(bern: &reader)
            case 126: module_enji_topRange = try App_TopRange(bern: &reader)
            case 127: module_enji_medals = try reader.keyedList(module_enji_medals) { try App_Medal(bern: &$0) }
            case 128: module_enji_hasMedals = try Bool(bern: &reader)
            case 129: module_enji_medalCount = try Int64(bern: &reader)
            case 130: module_enji_annualReport = try Bool(bern: &reader)
            case 131: module_enji_onClose = try App_CloseAction(bern: &reader)
            case 132: module_enji_desktop = try Bool(bern: &reader)
            case 133: module_enji_reportUrl = try String(bern: &reader)
            case 134: module_enji_cookieFile = try String(bern: &reader)
            case 135: module_enji_cookieDomain = try String(bern: &reader)
            case 136: module_enji_reportAgent = try String(bern: &reader)
            case 137: module_enji_reportClose = try String(bern: &reader)
            case 138: module_enji_downloads = try reader.keyedList(module_enji_downloads) { try App_Download(bern: &$0) }
            case 139: module_enji_hasDownloads = try Bool(bern: &reader)
            case 140: module_enji_currentDownloading = try Bool(bern: &reader)
            case 141: module_enji_currentDownload = try Double(bern: &reader)
            case 142: module_enji_format = try String(bern: &reader)
            case 143: module_enji_lyricNow = try String(bern: &reader)
            case 144: module_enji_lyricNowPath = try String(bern: &reader)
            case 145: module_enji_lyricNowRuby = try String(bern: &reader)
            case 146: module_enji_lyricNowTranslation = try String(bern: &reader)
            case 147: module_enji_lyricNext = try String(bern: &reader)
            case 148: module_enji_lyricNextRuby = try String(bern: &reader)
            case 149: module_enji_total = try String(bern: &reader)
            case 150: module_enji_progress = try Double(bern: &reader)
            case 151: module_enji_elapsed = try String(bern: &reader)
            case 152: module_enji_lyricLit = try Double(bern: &reader)
            case 153: module_enji_lyricClock = try Double(bern: &reader)
            case 154: module_enji_lyricSince = try Double(bern: &reader)
            case 155: module_enji_volume = try Double(bern: &reader)
            case 156: module_enji_lyrics = try reader.keyedList(module_enji_lyrics) { try App_LyricLine(bern: &$0) }
            case 157: module_enji_lyricsNear = try reader.keyedList(module_enji_lyricsNear) { try App_LyricLine(bern: &$0) }
            case 158: module_enji_hasLyrics = try Bool(bern: &reader)
            case 159: module_enji_line = try Int64(bern: &reader)
            case 160: module_enji_scrollTo = try Int64(bern: &reader)
            case 161: module_enji_scrollTick = try Int64(bern: &reader)
            case 162: module_enji_browsing = try Bool(bern: &reader)
            case 163: module_enji_panel = try App_Panel(bern: &reader)
            case 164: module_enji_panelOpen = try Bool(bern: &reader)
            case 165: module_enji_commentsEnabled = try Bool(bern: &reader)
            case 166: module_enji_detailsEnabled = try Bool(bern: &reader)
            case 167: module_enji_comments = try reader.keyedList(module_enji_comments) { try App_Comment(bern: &$0) }
            case 168: module_enji_commentsTotal = try Int64(bern: &reader)
            case 169: module_enji_commentsLoading = try Bool(bern: &reader)
            case 170: module_enji_commentsMore = try Bool(bern: &reader)
            case 171: module_enji_details = try Optional<App_Details>(bern: &reader)
            case 172: module_enji_detailsLoading = try Bool(bern: &reader)
            case 173: module_enji_loudnessEnabled = try Bool(bern: &reader)
            case 174: module_enji_netease = try Bool(bern: &reader)
            case 175: module_enji_onlineInfo = try Bool(bern: &reader)
            case 176: module_enji_reportListening = try Bool(bern: &reader)
            case 177: module_enji_heartMode = try Bool(bern: &reader)
            case 178: module_enji_fm = try Bool(bern: &reader)
            case 179: module_enji_fmOnStart = try Bool(bern: &reader)
            case 180: module_enji_fmOpened = try Int64(bern: &reader)
            case 181: module_enji_android = try Bool(bern: &reader)
            case 182: module_enji_windows = try Bool(bern: &reader)
            case 183: module_enji_usbExclusive = try Bool(bern: &reader)
            case 184: module_enji_usbAvailable = try Bool(bern: &reader)
            case 185: module_enji_usbPlugged = try Bool(bern: &reader)
            case 186: module_enji_usbRefused = try Bool(bern: &reader)
            case 187: module_enji_usbFormat = try String(bern: &reader)
            case 188: module_enji_together = try Bool(bern: &reader)
            case 189: module_enji_togetherOpen = try Bool(bern: &reader)
            case 190: module_enji_togetherRoom = try String(bern: &reader)
            case 191: module_enji_togetherBusy = try Bool(bern: &reader)
            case 192: module_enji_togetherStruggling = try Bool(bern: &reader)
            case 193: module_enji_togetherUsers = try reader.keyedList(module_enji_togetherUsers) { try App_TogetherUser(bern: &$0) }
            case 194: module_enji_togetherAlone = try Bool(bern: &reader)
            case 195: module_enji_togetherLink = try String(bern: &reader)
            case 196: module_enji_quality = try App_Quality(bern: &reader)
            case 197: module_enji_showTranslation = try Bool(bern: &reader)
            case 198: module_enji_showFurigana = try Bool(bern: &reader)
            case 199: module_enji_lyricSize = try App_LyricSize(bern: &reader)
            case 200: module_enji_lyricAlign = try App_LyricAlign(bern: &reader)
            case 201: module_enji_lyricMetrics = try App_LyricMetrics(bern: &reader)
            case 202: module_enji_coverGlow = try Bool(bern: &reader)
            case 203: module_enji_lowPower = try App_LowPowerMode(bern: &reader)
            case 204: module_enji_showFormat = try Bool(bern: &reader)
            case 205: module_enji_coverLyrics = try Bool(bern: &reader)
            case 206: module_enji_wordLyrics = try Bool(bern: &reader)
            case 207: module_enji_hotSearch = try Bool(bern: &reader)
            case 208: module_enji_desktopLyrics = try Bool(bern: &reader)
            case 209: module_enji_desktopLyricsLocked = try Bool(bern: &reader)
            case 210: module_enji_desktopLyricsSupported = try Bool(bern: &reader)
            case 211: module_enji_desktopStyleSupported = try Bool(bern: &reader)
            case 212: module_enji_desktopStyle = try App_DesktopLyricStyle(bern: &reader)
            case 213: module_enji_bernCredit = try Bool(bern: &reader)
            case 214: module_enji_bernLinkSupported = try Bool(bern: &reader)
            case 215: module_enji_githubLinkSupported = try Bool(bern: &reader)
            case 216: module_enji_externalAiAvailable = try Bool(bern: &reader)
            case 217: module_enji_updateSupported = try Bool(bern: &reader)
            case 218: module_enji_updateChecking = try Bool(bern: &reader)
            case 219: module_enji_updateAuto = try Bool(bern: &reader)
            case 220: module_enji_updateAvailable = try Bool(bern: &reader)
            case 221: module_enji_updateModalOpen = try Bool(bern: &reader)
            case 222: module_enji_updateVersion = try String(bern: &reader)
            case 223: module_enji_updateNotes = try String(bern: &reader)
            case 224: module_enji_updateUrl = try String(bern: &reader)
            case 225: module_enji_updateInstallable = try Bool(bern: &reader)
            case 226: module_enji_updateDownloading = try Bool(bern: &reader)
            case 227: module_enji_updateProgress = try Double(bern: &reader)
            case 228: module_enji_updateInstalling = try Bool(bern: &reader)
            case 229: module_enji_updateReady = try Bool(bern: &reader)
            case 230: module_enji_updateQuit = try Bool(bern: &reader)
            case 231: module_enji_updateError = try String(bern: &reader)
            case 232: module_enji_speakerLyrics = try Bool(bern: &reader)
            case 233: module_enji_phone = try Bool(bern: &reader)
            case 234: module_enji_theme = try App_Theme(bern: &reader)
            case 235: module_enji_appearance = try App_Appearance(bern: &reader)
            case 236: module_enji_notice = try String(bern: &reader)
            case 237: module_enji_noticeKey = try Int64(bern: &reader)
            case 238: module_enji_hasNotice = try Bool(bern: &reader)
            case 239: module_enji_error = try String(bern: &reader)
            case 240: module_enji_errorKey = try Int64(bern: &reader)
            case 241: module_enji_hasError = try Bool(bern: &reader)
            case 242: module_enji_folderRefused = try Bool(bern: &reader)
            case 243: module_enji_folderRefusedKey = try Int64(bern: &reader)
            case 244: module_enji_playNextCount = try Int64(bern: &reader)
            case 245: module_enji_miniWindowSupported = try Bool(bern: &reader)
            case 246: module_enji_miniWindow = try Bool(bern: &reader)
            case 247: module_enji_miniWindowBlur = try Bool(bern: &reader)
            case 248: module_enji_miniWindowTheme = try App_MiniWindowTheme(bern: &reader)
            case 249: module_enji_miniWindowLyricEffect = try App_DesktopLyricEffect(bern: &reader)
            case 250: module_enji_miniVolumeOpen = try Bool(bern: &reader)
            case 251: module_enji_miniPlaylistOpen = try Bool(bern: &reader)
            case 252: module_enji_miniPlaylistScrollTick = try Int64(bern: &reader)
            case 253: module_enji_miniHeight = try Double(bern: &reader)
            case 254: module_enji_miniBackdrop = try String(bern: &reader)
            case 255: module_enji_miniAppearance = try String(bern: &reader)
            case 256: module_enji_miniLyricEffectName = try String(bern: &reader)
            case 257: module_enji_miniLyricSize = try Double(bern: &reader)
            case 258: module_enji_miniLyricOpacity = try Double(bern: &reader)
            case 259: module_enji_miniLyricText = try String(bern: &reader)
            case 260: module_enji_miniLyricDuration = try Double(bern: &reader)
            case 261: module_enji_miniLyricKey = try String(bern: &reader)
            case 262: module_enji_miniQueue = try reader.keyedList(module_enji_miniQueue) { try App_MiniQueueRow(bern: &$0) }
            case 263: module_enji_miniHasQueue = try Bool(bern: &reader)
            case 264: module_enji_uiFont = try String(bern: &reader)
            case 265: module_enji_lyricFont = try String(bern: &reader)
            case 266: module_enji_trackFont = try String(bern: &reader)
            case 267: module_enji_fontsAvailable = try Bool(bern: &reader)
            case 268: module_enji_fontOptions = try reader.keyedList(module_enji_fontOptions) { try App_FontOption(bern: &$0) }
            case 269: module_enji_customFonts = try reader.keyedList(module_enji_customFonts) { try App_CustomFont(bern: &$0) }
            case 270: module_enji_hasCustomFonts = try Bool(bern: &reader)
            case 271: module_enji_runtimeLogRevision = try Int64(bern: &reader)
            case 272: module_enji_runtimeLogLevel = try App_RuntimeLogLevel(bern: &reader)
            case 273: module_enji_keys = try App_KeyBindings(bern: &reader)
            case 274: module_enji_defaultKeys = try App_KeyBindings(bern: &reader)
            case 275: module_enji_keysChanged = try Bool(bern: &reader)
            case 276: module_enji_globalShortcutsSupported = try Bool(bern: &reader)
            case 277: module_enji_globalShortcutsEnabled = try Bool(bern: &reader)
            case 278: module_enji_globalKeys = try App_GlobalKeyBindings(bern: &reader)
            case 279: module_enji_defaultGlobalKeys = try App_GlobalKeyBindings(bern: &reader)
            case 280: module_enji_globalKeysChanged = try Bool(bern: &reader)
            case 281: module_enji_shortcutNotice = try Optional<App_ShortcutNotice>(bern: &reader)
            case 282: module_enji_shortcutNoticeKey = try Int64(bern: &reader)
            case 283: module_enji_lyricsTranslated = try Bool(bern: &reader)
            case 284: module_enji_lyricsRuby = try Bool(bern: &reader)
            case 285: module_enji_nowTitle = try String(bern: &reader)
            case 286: module_enji_annualReportSupported = try Bool(bern: &reader)
            case 287: module_enji_pageVisits = try Int64(bern: &reader)
            case 288: module_recommend_available = try Bool(bern: &reader)
            case 289: module_recommend_dayPart = try App_DayPart(bern: &reader)
            case 290: module_recommend_daily = try reader.keyedList(module_recommend_daily) { try App_Song(bern: &$0) }
            case 291: module_recommend_hasDaily = try Bool(bern: &reader)
            case 292: module_recommend_picks = try reader.keyedList(module_recommend_picks) { try App_Playlist(bern: &$0) }
            case 293: module_recommend_loading = try Bool(bern: &reader)
            case 294: module_recommend_month = try Int64(bern: &reader)
            case 295: module_recommend_day = try Int64(bern: &reader)
            case 296: module_recommend_weekday = try Int64(bern: &reader)
            case 297: module_recommend_lead = try Optional<App_Playlist>(bern: &reader)
            case 298: module_recommend_more = try reader.keyedList(module_recommend_more) { try App_Playlist(bern: &$0) }
            case 299: module_recommend_hasPicks = try Bool(bern: &reader)
            case 300: module_recommend_hasMore = try Bool(bern: &reader)
            case 301: module_charts_available = try Bool(bern: &reader)
            case 302: module_charts_charts = try reader.keyedList(module_charts_charts) { try App_Playlist(bern: &$0) }
            case 303: module_charts_loading = try Bool(bern: &reader)
            case 304: module_search_netease = try Bool(bern: &reader)
            case 305: module_search_kind = try App_SearchKind(bern: &reader)
            case 306: module_search_searched = try String(bern: &reader)
            case 307: module_search_searchTick = try Int64(bern: &reader)
            case 308: module_search_resultsScrollKey = try String(bern: &reader)
            case 309: module_search_searching = try Bool(bern: &reader)
            case 310: module_search_results = try reader.keyedList(module_search_results) { try App_Song(bern: &$0) }
            case 311: module_search_albumResults = try reader.keyedList(module_search_albumResults) { try App_Album(bern: &$0) }
            case 312: module_search_artistResults = try reader.keyedList(module_search_artistResults) { try App_Artist(bern: &$0) }
            case 313: module_search_playlistResults = try reader.keyedList(module_search_playlistResults) { try App_Playlist(bern: &$0) }
            case 314: module_search_userResults = try reader.keyedList(module_search_userResults) { try App_User(bern: &$0) }
            case 315: module_search_localResults = try reader.keyedList(module_search_localResults) { try App_Song(bern: &$0) }
            case 316: module_search_hasLocalResults = try Bool(bern: &reader)
            case 317: module_search_noResults = try Bool(bern: &reader)
            case 318: module_search_recent = try reader.keyedList(module_search_recent) { try App_SearchWord(bern: &$0) }
            case 319: module_search_hasRecent = try Bool(bern: &reader)
            case 320: module_search_hot = try reader.keyedList(module_search_hot) { try App_SearchWord(bern: &$0) }
            case 321: module_search_hasHot = try Bool(bern: &reader)
            case 322: module_search_loading = try Bool(bern: &reader)
            case 323: module_search_searchFailed = try Bool(bern: &reader)
            case 324: module_oko_similar = try reader.keyedList(module_oko_similar) { try App_Song(bern: &$0) }
            case 325: module_oko_similarLoading = try Bool(bern: &reader)
            case 326: module_oko_similarFailed = try Bool(bern: &reader)
            case 327: module_oko_downloadNaming = try App_DownloadNaming(bern: &reader)
            case 328: module_oko_downloadFolders = try App_DownloadFolders(bern: &reader)
            case 329: module_oko_downloadQuality = try App_DownloadQuality(bern: &reader)
            case 330: module_oko_outputSupported = try Bool(bern: &reader)
            case 331: module_oko_outputs = try reader.keyedList(module_oko_outputs) { try App_SoundOutput(bern: &$0) }
            case 332: module_oko_output = try String(bern: &reader)
            case 333: module_oko_outputMissing = try Bool(bern: &reader)
            case 334: module_oko_mistSupported = try Bool(bern: &reader)
            case 335: module_oko_lyricSecondLine = try App_LyricSecondLine(bern: &reader)
            case 336: module_oko_lyricByWord = try Bool(bern: &reader)
            case 337: module_oko_lyricBreaks = try Bool(bern: &reader)
            case 338: module_oko_lyricDensity = try Double(bern: &reader)
            case 339: module_oko_lyricOwnLook = try Bool(bern: &reader)
            case 340: module_oko_miniSize = try App_MiniSize(bern: &reader)
            case 341: module_oko_cacheLimit = try App_CacheLimit(bern: &reader)
            case 342: module_oko_cacheSize = try String(bern: &reader)
            case 343: module_oko_cacheClearing = try Bool(bern: &reader)
            case 344: module_discord_enabled = try Bool(bern: &reader)
            case 345: module_discord_appId = try String(bern: &reader)
            case 346: module_discord_idInvalid = try Bool(bern: &reader)
            case 347: module_discord_link = try App_LinkStatus(bern: &reader)
            case 348: module_modules_recommend = try Bool(bern: &reader)
            case 349: module_modules_charts = try Bool(bern: &reader)
            case 350: module_modules_search = try Bool(bern: &reader)
            default: throw BernDecodeError(message: "unknown state field \(field)")
        }
    }

    /// Switch an optional module on or off: `recommend` (For You), `charts` or `search`.
    func setModule(_ id: String, _ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(0, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Load the account's playlists again.
    func enjiRefresh(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(1, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Show a QR code to sign in with the NetEase Cloud Music app.
    func enjiSignIn(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(2, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCancelSignIn(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(3, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Save the sign-in QR code to this phone's photos, for the NetEase app on it to scan from the album.
    func enjiSaveSignInCode(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(4, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Forget the account on this computer.
    func enjiSignOut(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(5, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Sign in to an additional NetEase account while keeping saved ones.
    func enjiAddAccount(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(6, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Switch to another saved NetEase account.
    func enjiSwitchAccount(_ uid: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(7, window: window?.id, encode: { writer in
            uid.encode(bern: &writer)
        }, completion: completion)
    }

    /// Remove a saved NetEase account from this device.
    func enjiRemoveAccount(_ uid: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(8, window: window?.id, encode: { writer in
            uid.encode(bern: &writer)
        }, completion: completion)
    }

    /// Open the profile editor for the signed-in account.
    func enjiBeginEditProfile(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(9, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCancelEditProfile(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(10, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Save the signed-in account's nickname, signature and gender.
    func enjiUpdateProfile(_ nickname: String, _ signature: String, _ gender: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(11, window: window?.id, encode: { writer in
            nickname.encode(bern: &writer)
            signature.encode(bern: &writer)
            gender.encode(bern: &writer)
        }, completion: completion)
    }

    /// Upload a new avatar directly to NOS (preserving animated WebP/GIF).
    func enjiUploadAvatar(_ file: App_MediaSource, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(12, window: window?.id, encode: { writer in
            file.encode(bern: &writer)
        }, completion: completion)
    }

    /// Open the editor for the currently open owned playlist.
    func enjiBeginEditPlaylist(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(13, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCancelEditPlaylist(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(14, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Update the currently open owned playlist's name and description.
    func enjiUpdatePlaylistInfo(_ name: String, _ description: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(15, window: window?.id, encode: { writer in
            name.encode(bern: &writer)
            description.encode(bern: &writer)
        }, completion: completion)
    }

    /// Upload a new cover for the currently open owned playlist directly to NOS.
    func enjiUploadPlaylistCover(_ file: App_MediaSource, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(16, window: window?.id, encode: { writer in
            file.encode(bern: &writer)
        }, completion: completion)
    }

    /// Open a playlist in the main area and load its songs.
    func enjiOpenPlaylist(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(17, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    /// Open a playlist shown as a card: its name and cover show at once, while its songs load.
    func enjiShowPlaylist(_ list: App_Playlist, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(18, window: window?.id, encode: { writer in
            list.encode(bern: &writer)
        }, completion: completion)
    }

    /// Close everything opened over the page.
    func enjiClosePlaylist(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(19, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Scroll the open playlist to the currently playing song (or queue the jump until its batch arrives).
    func enjiLocateCurrentInPlaylist(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(20, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiOpenAlbum(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(21, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiOpenArtist(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(22, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiOpenUser(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(23, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    /// Close what was opened last, showing what was under it.
    func enjiBack(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(24, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Switch detail navigation between the pages and a full-screen overlay (such as phone search), keeping the page's detail stack intact beneath it.
    func enjiSetDetailOverlay(_ active: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(25, window: window?.id, encode: { writer in
            active.encode(bern: &writer)
        }, completion: completion)
    }

    /// Add a folder's music to the local library.
    func enjiAddFolder(_ folder: App_MediaSource, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(26, window: window?.id, encode: { writer in
            folder.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiRemoveFolder(_ key: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(27, window: window?.id, encode: { writer in
            key.encode(bern: &writer)
        }, completion: completion)
    }

    /// Automatically scan device music folders (shared storage on Android, home directory on desktop).
    func enjiAutoScanLocal(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(28, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Read the local folders again.
    func enjiRescan(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(29, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Choose by hand which NetEase song the local song at `index` of a list is.
    func enjiBeginMatching(_ source: App_Source, _ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(30, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
            index.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiCancelMatching(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(31, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Search NetEase with other words for the song being matched.
    func enjiSearchMatching(_ text: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(32, window: window?.id, encode: { writer in
            text.encode(bern: &writer)
        }, completion: completion)
    }

    /// The song being matched is the NetEase song `id`.
    func enjiChooseMatch(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(33, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    /// The song being matched is on NetEase under no song.
    func enjiUnmatch(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(34, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Play the song at `index` of a list after the playing one.
    func enjiPlayNext(_ source: App_Source, _ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(35, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
            index.encode(bern: &writer)
        }, completion: completion)
    }

    /// Put the song at `index` of a list at the end of the queue.
    func enjiAddToQueue(_ source: App_Source, _ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(36, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
            index.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiRemoveFromQueue(_ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(37, window: window?.id, encode: { writer in
            index.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiRemoveHistory(_ key: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(38, window: window?.id, encode: { writer in
            key.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiClearHistory(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(39, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Choose one of the account's playlists for the song at `index` of a list.
    func enjiChoosePlaylist(_ source: App_Source, _ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(40, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
            index.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiCancelChoosing(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(41, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Add the song being chosen for to the playlist `id`.
    func enjiAddToPlaylist(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(42, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    /// Take the song at `index` out of the open playlist.
    func enjiRemoveFromPlaylist(_ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(43, window: window?.id, encode: { writer in
            index.encode(bern: &writer)
        }, completion: completion)
    }

    /// Ask for a new playlist's name; `create_playlist` makes it.
    func enjiBeginNaming(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(44, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCancelNaming(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(45, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCreatePlaylist(_ name: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(46, window: window?.id, encode: { writer in
            name.encode(bern: &writer)
        }, completion: completion)
    }

    /// Ask before deleting the playlist `id`; `confirm_delete` deletes it.
    func enjiAskDeletePlaylist(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(47, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiConfirmDelete(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(48, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCancelDelete(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(49, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Ask before deleting a downloaded local file; `confirm_delete_download` deletes it.
    func enjiAskDeleteDownload(_ url: String, _ title: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(50, window: window?.id, encode: { writer in
            url.encode(bern: &writer)
            title.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiConfirmDeleteDownload(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(51, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCancelDeleteDownload(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(52, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Open the playlist `id` and play it from its first song.
    func enjiPlayPlaylist(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(53, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetNetease(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(54, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetOnlineInfo(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(55, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Play the song at `index` of a list, then the rest of the list.
    func enjiPlay(_ source: App_Source, _ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(56, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
            index.encode(bern: &writer)
        }, completion: completion)
    }

    /// Pause, or play on.
    func enjiToggle(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(57, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiNextSong(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(58, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiPreviousSong(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(59, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Go to a point of the song, as a fraction of its length.
    func enjiSeek(_ progress: Double, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(60, window: window?.id, encode: { writer in
            progress.encode(bern: &writer)
        }, completion: completion)
    }

    /// Go to where a lyric line is sung.
    func enjiSeekLine(_ key: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(61, window: window?.id, encode: { writer in
            key.encode(bern: &writer)
        }, completion: completion)
    }

    /// Set the player volume as a percentage (0–100).
    func enjiSetVolume(_ volume: Double, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(62, window: window?.id, encode: { writer in
            volume.encode(bern: &writer)
        }, completion: completion)
    }

    /// Apply loudness normalization starting with the next playback.
    func enjiSetLoudnessEnabled(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(63, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// No sound, or the volume from before again.
    func enjiToggleMute(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(64, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Like the playing song, or no longer; it needs an account.
    func enjiToggleLike(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(65, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Play a list from a random song, shuffling.
    func enjiShuffle(_ source: App_Source, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(66, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
        }, completion: completion)
    }

    /// The lyrics are being scrolled by hand, or no longer.
    func enjiBrowseLyrics(_ active: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(67, window: window?.id, encode: { writer in
            active.encode(bern: &writer)
        }, completion: completion)
    }

    /// Play the song at `index` of the queue.
    func enjiPlayQueued(_ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(68, window: window?.id, encode: { writer in
            index.encode(bern: &writer)
        }, completion: completion)
    }

    /// Repeat all, repeat one, shuffle, and round again.
    func enjiNextMode(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(69, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Show `panel` beside the cover; shown already, the lyrics again.
    func enjiShowPanel(_ panel: App_Panel, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(70, window: window?.id, encode: { writer in
            panel.encode(bern: &writer)
        }, completion: completion)
    }

    /// On a phone: show `panel` in place of the cover; shown already, the cover again.
    func enjiTogglePanel(_ panel: App_Panel, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(71, window: window?.id, encode: { writer in
            panel.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetCommentsEnabled(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(72, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetDetailsEnabled(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(73, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// The next page of comments.
    func enjiMoreComments(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(74, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiSetQuality(_ quality: App_Quality, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(75, window: window?.id, encode: { writer in
            quality.encode(bern: &writer)
        }, completion: completion)
    }

    /// Order the songs of the open playlist and of the local folders.
    func enjiSetOrder(_ order: App_SongOrder, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(76, window: window?.id, encode: { writer in
            order.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetOrderReversed(_ reversed: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(77, window: window?.id, encode: { writer in
            reversed.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetShowPlays(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(78, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    /// Send what is listened to to the account's listening record on NetEase, or stop.
    func enjiSetReportListening(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(79, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Show listening together beside the player, or leave it and hide it.
    func enjiSetUsbExclusive(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(80, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiPlayFm(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(81, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiFmDislike(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(82, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiSetFmOnStart(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(83, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetTogether(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(84, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiOpenTogether(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(85, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCloseTogether(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(86, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Start a room with what plays now, or go back to the account's room.
    func enjiCreateTogether(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(87, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Join the room of an invitation link from NetEase.
    func enjiJoinTogether(_ link: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(88, window: window?.id, encode: { writer in
            link.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiLeaveTogether(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(89, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCopyTogetherLink(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(90, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Let the play modes include NetEase's heart mode, or not.
    func enjiSetHeartMode(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(91, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// The playlist the account's page opens straight into; 0 for none.
    func enjiSetDefaultPlaylist(_ id: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(92, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    /// Another page was chosen: close what was open over the page; on the account's page (`library`), open its playlist, if it has one.
    func enjiPageChanged(_ library: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(93, window: window?.id, encode: { writer in
            library.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetShowTranslation(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(94, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetShowFurigana(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(95, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetLyricSize(_ size: App_LyricSize, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(96, window: window?.id, encode: { writer in
            size.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiStepLyricSize(_ larger: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(97, window: window?.id, encode: { writer in
            larger.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetLyricAlign(_ align: App_LyricAlign, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(98, window: window?.id, encode: { writer in
            align.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetCoverGlow(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(99, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetLowPower(_ enabled: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(100, window: window?.id, encode: { writer in
            enabled.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetShowFormat(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(101, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    /// Download the song at `index` of a list from NetEase: the full song, tagged, with its lyrics beside it.
    func enjiDownload(_ source: App_Source, _ index: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(102, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
            index.encode(bern: &writer)
        }, completion: completion)
    }

    /// Download the playing song.
    func enjiDownloadCurrent(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(103, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Show what NetEase says of the account.
    func enjiOpenAccount(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(104, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Rank what the account listened to over `range`.
    func enjiSetTopRange(_ range: App_TopRange, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(105, window: window?.id, encode: { writer in
            range.encode(bern: &writer)
        }, completion: completion)
    }

    /// Quit when the window closes, or stay in the status area.
    func enjiSetOnClose(_ action: App_CloseAction, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(106, window: window?.id, encode: { writer in
            action.encode(bern: &writer)
        }, completion: completion)
    }

    /// Offer the annual listening reports, or not.
    func enjiSetAnnualReport(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(107, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Show NetEase's annual listening report of the account for `year`.
    func enjiOpenReport(_ year: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(108, window: window?.id, encode: { writer in
            year.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiCloseReport(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(109, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiSetCoverLyrics(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(110, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetWordLyrics(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(111, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetHotSearch(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(112, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetDesktopLyrics(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(113, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetDesktopLyricsLocked(_ locked: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(114, window: window?.id, encode: { writer in
            locked.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetDesktopLyricValue(_ field: App_DesktopLyricValue, _ value: Double, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(115, window: window?.id, encode: { writer in
            field.encode(bern: &writer)
            value.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetDesktopLyricColor(_ primary: Bool, _ rgb: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(116, window: window?.id, encode: { writer in
            primary.encode(bern: &writer)
            rgb.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetDesktopLyricEffect(_ effect: App_DesktopLyricEffect, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(117, window: window?.id, encode: { writer in
            effect.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetBernCredit(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(118, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiOpenBernHomepage(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(119, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Check GitHub releases for a newer version of okoPlayer.
    func enjiCheckUpdate(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(120, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiSetUpdateAuto(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(121, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Open the dialog of the newer version again.
    func enjiShowUpdate(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(122, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiDismissUpdateModal(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(123, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiOpenUpdateRelease(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(124, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Download the newer version and prepare it; the app keeps running.
    func enjiInstallUpdate(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(125, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiCancelUpdate(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(126, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Quit for the prepared version to be installed.
    func enjiRestartUpdate(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(127, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiOpenGithubRepo(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(128, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Copy a localized prompt pointing external AI assistants to this build's `SKILL.md`.
    func enjiCopyExternalAiPrompt(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(129, window: window?.id, encode: { _ in }, completion: completion)
    }

    func enjiSetSpeakerLyrics(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(130, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiSetTheme(_ theme: App_Theme, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(131, window: window?.id, encode: { writer in
            theme.encode(bern: &writer)
        }, completion: completion)
    }

    /// Copy a song name, artist name, lyric line, or lyric translation to the clipboard.
    func enjiCopyText(_ kind: App_CopyKind, _ text: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(132, window: window?.id, encode: { writer in
            kind.encode(bern: &writer)
            text.encode(bern: &writer)
        }, completion: completion)
    }

    func enjiDismissError(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(133, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// The songs a module lists under `source`, so the commands that take a song by its place in a list find it: today's songs, what a search found.
    func enjiSetSongs(_ source: App_Source, _ songs: [App_Song], from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(134, window: window?.id, encode: { writer in
            source.encode(bern: &writer)
            songs.encode(bern: &writer)
        }, completion: completion)
    }

    /// Show `message` as a failure, as the core shows its own; for the modules.
    func enjiShowError(_ message: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(135, window: window?.id, encode: { writer in
            message.encode(bern: &writer)
        }, completion: completion)
    }

    /// Remove only pending Play Next requests, keeping the current track.
    func enjiClearPlayNext(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(136, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Raise or lower the player volume by five percentage points.
    func enjiStepVolume(_ up: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(137, window: window?.id, encode: { writer in
            up.encode(bern: &writer)
        }, completion: completion)
    }

    /// Enter Mini window mode: open `"mini"` first, then close `"main"`.
    func enjiEnterMiniWindow(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(138, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Settings switch: open `"mini"` without closing `"main"`, or close `"mini"`.
    func enjiSetMiniWindow(_ shown: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(139, window: window?.id, encode: { writer in
            shown.encode(bern: &writer)
        }, completion: completion)
    }

    /// Toggle Mini window: restore main if open, otherwise enter Mini mode.
    func enjiToggleMiniWindow(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(140, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Restore main window from Mini window: open `"main"`, then close `"mini"`.
    func enjiRestoreFromMini(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(141, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Close only `"mini"` (platform close policy applies if `"main"` is closed).
    func enjiCloseMiniWindow(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(142, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Expand or collapse the Mini window's inline volume strip.
    func enjiToggleMiniVolume(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(143, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Expand or collapse the Mini window's 10-row queue drawer.
    func enjiToggleMiniPlaylist(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(144, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Toggle translucent backdrop on the Mini window.
    func enjiSetMiniWindowBlur(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(145, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Change the Mini window appearance override.
    func enjiSetMiniWindowTheme(_ theme: App_MiniWindowTheme, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(146, window: window?.id, encode: { writer in
            theme.encode(bern: &writer)
        }, completion: completion)
    }

    /// Change the Mini window lyric text effect.
    func enjiSetMiniWindowLyricEffect(_ effect: App_DesktopLyricEffect, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(147, window: window?.id, encode: { writer in
            effect.encode(bern: &writer)
        }, completion: completion)
    }

    /// Set the global interface font family (empty string follows system default).
    func enjiSetUiFont(_ family: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(148, window: window?.id, encode: { writer in
            family.encode(bern: &writer)
        }, completion: completion)
    }

    /// Set the lyrics font family (empty string follows interface/system default).
    func enjiSetLyricFont(_ family: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(149, window: window?.id, encode: { writer in
            family.encode(bern: &writer)
        }, completion: completion)
    }

    /// Set the track title and artist font family (empty string follows interface/system default).
    func enjiSetTrackFont(_ family: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(150, window: window?.id, encode: { writer in
            family.encode(bern: &writer)
        }, completion: completion)
    }

    /// Import a `.ttf`, `.otf`, or `.ttc` font file into the app's fonts directory.
    func enjiImportFont(_ file: App_MediaSource, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(151, window: window?.id, encode: { writer in
            file.encode(bern: &writer)
        }, completion: completion)
    }

    /// Remove an imported custom font file and reset any slot using its family.
    func enjiRemoveCustomFont(_ file: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(152, window: window?.id, encode: { writer in
            file.encode(bern: &writer)
        }, completion: completion)
    }

    /// Start a sleep timer countdown for `minutes` minutes (1..=480).
    func enjiSetSleepTimer(_ minutes: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(153, window: window?.id, encode: { writer in
            minutes.encode(bern: &writer)
        }, completion: completion)
    }

    /// Parse a custom sleep timer duration in minutes (1..=480) and start the countdown.
    func enjiSetSleepTimerCustom(_ text: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(154, window: window?.id, encode: { writer in
            text.encode(bern: &writer)
        }, completion: completion)
    }

    /// Pause playback when the currently playing track finishes.
    func enjiSetSleepTimerEndOfTrack(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(155, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Cancel any active sleep timer.
    func enjiClearSleepTimer(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(156, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Lazily enumerate system-installed fonts when font settings are opened.
    func enjiEnsureFonts(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(157, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Lazily load (and optionally scan) the local music library when needed.
    func enjiEnsureLocal(_ scan: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(158, window: window?.id, encode: { writer in
            scan.encode(bern: &writer)
        }, completion: completion)
    }

    /// Lazily load play history when the history page is opened.
    func enjiEnsureHistory(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(159, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Lazily load deferred lyrics and panel data for a restored track.
    func enjiEnsureLyrics(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(160, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Lazily prefetch upcoming queue covers when a queue popover opens.
    func enjiEnsureQueueCovers(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(161, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Lazily verify and synchronize the saved NetEase account session.
    func enjiEnsureOnline(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(162, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Lazily fetch the signed-in account's playlists when the library page opens.
    func enjiEnsurePlaylists(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(163, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Change the minimum runtime log capture level without restarting.
    func enjiSetRuntimeLogLevel(_ level: App_RuntimeLogLevel, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(164, window: window?.id, encode: { writer in
            level.encode(bern: &writer)
        }, completion: completion)
    }

    /// Clear buffered runtime log entries in memory.
    func enjiClearRuntimeLogs(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(165, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Copy filtered runtime log lines to the clipboard.
    func enjiCopyRuntimeLogs(_ level: App_RuntimeLogLevel, _ keyword: String, _ limit: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(166, window: window?.id, encode: { writer in
            level.encode(bern: &writer)
            keyword.encode(bern: &writer)
            limit.encode(bern: &writer)
        }, completion: completion)
    }

    /// Copy a single formatted runtime log line to the clipboard.
    func enjiCopyRuntimeLogLine(_ line: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(167, window: window?.id, encode: { writer in
            line.encode(bern: &writer)
        }, completion: completion)
    }

    /// Export filtered runtime log lines to the chosen file path or URL.
    func enjiExportRuntimeLogs(_ target: String, _ level: App_RuntimeLogLevel, _ keyword: String, _ limit: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(168, window: window?.id, encode: { writer in
            target.encode(bern: &writer)
            level.encode(bern: &writer)
            keyword.encode(bern: &writer)
            limit.encode(bern: &writer)
        }, completion: completion)
    }

    /// Bind `action` to `keys` (as Bern writes shortcuts, empty for none).
    func enjiSetShortcut(_ action: App_KeyAction, _ keys: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(169, window: window?.id, encode: { writer in
            action.encode(bern: &writer)
            keys.encode(bern: &writer)
        }, completion: completion)
    }

    /// Restore `action`'s shortcut to its default.
    func enjiResetShortcut(_ action: App_KeyAction, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(170, window: window?.id, encode: { writer in
            action.encode(bern: &writer)
        }, completion: completion)
    }

    /// Restore every shortcut to its default.
    func enjiResetShortcuts(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(171, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Enable or disable system-wide global keyboard shortcuts.
    func enjiSetGlobalShortcutsEnabled(_ enabled: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(172, window: window?.id, encode: { writer in
            enabled.encode(bern: &writer)
        }, completion: completion)
    }

    /// Bind global `action` to `keys` (must contain a modifier; empty for none).
    func enjiSetGlobalShortcut(_ action: App_GlobalKeyAction, _ keys: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(173, window: window?.id, encode: { writer in
            action.encode(bern: &writer)
            keys.encode(bern: &writer)
        }, completion: completion)
    }

    /// Restore global `action`'s shortcut to its default.
    func enjiResetGlobalShortcut(_ action: App_GlobalKeyAction, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(174, window: window?.id, encode: { writer in
            action.encode(bern: &writer)
        }, completion: completion)
    }

    /// Restore every global shortcut to its default.
    func enjiResetGlobalShortcuts(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(175, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Play the liked songs in heart mode.
    func enjiPlayHeart(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(176, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Read buffered runtime logs filtered by minimum level and keyword.
    func enjiRuntimeLogs(_ level: App_RuntimeLogLevel, _ keyword: String, _ limit: Int64, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(177, window: window?.id, encode: { writer in
            level.encode(bern: &writer)
            keyword.encode(bern: &writer)
            limit.encode(bern: &writer)
        }, completion: completion)
    }

    /// Load today's songs and the recommended playlists again.
    func recommendRefresh(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(178, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// NetEase was switched on or off.
    func recommendNeteaseChanged(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(179, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// An account signed in or out.
    func recommendAccountChanged(_ signedIn: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(180, window: window?.id, encode: { writer in
            signedIn.encode(bern: &writer)
        }, completion: completion)
    }

    /// Load the charts on first page activation if not already loaded.
    func chartsEnsureLoaded(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(181, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Load the charts again.
    func chartsRefresh(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(182, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// NetEase was switched on or off.
    func chartsNeteaseChanged(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(183, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Load trending search words on first activation of the search surface.
    func searchEnsureHot(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(184, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Search songs by name, singer or album: the local music, and NetEase while it is on.
    func searchSearch(_ text: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(185, window: window?.id, encode: { writer in
            text.encode(bern: &writer)
        }, completion: completion)
    }

    /// Look for songs, albums, singers or playlists on NetEase.
    func searchSetKind(_ kind: App_SearchKind, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(186, window: window?.id, encode: { writer in
            kind.encode(bern: &writer)
        }, completion: completion)
    }

    /// Forget what was searched before.
    func searchClearRecent(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(187, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// NetEase was switched on or off.
    func searchNeteaseChanged(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(188, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// The list of what is searched most was switched on or off.
    func searchHotSearchChanged(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(189, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Retry the failed category of the submitted search.
    func searchRetry(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(190, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Load songs similar to `seeds`, the ids of NetEase songs.
    func okoLoadSimilar(_ seeds: [Int64], from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(191, window: window?.id, encode: { writer in
            seeds.encode(bern: &writer)
        }, completion: completion)
    }

    /// What files downloaded from now on are called.
    func okoSetDownloadNaming(_ naming: App_DownloadNaming, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(192, window: window?.id, encode: { writer in
            naming.encode(bern: &writer)
        }, completion: completion)
    }

    /// The folders files downloaded from now on are sorted into.
    func okoSetDownloadFolders(_ folders: App_DownloadFolders, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(193, window: window?.id, encode: { writer in
            folders.encode(bern: &writer)
        }, completion: completion)
    }

    /// NetEase was switched on or off.
    func okoNeteaseChanged(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(194, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// An account signed in or out.
    func okoAccountChanged(_ signedIn: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(195, window: window?.id, encode: { writer in
            signedIn.encode(bern: &writer)
        }, completion: completion)
    }

    /// The quality songs downloaded from now on are fetched in.
    func okoSetDownloadQuality(_ quality: App_DownloadQuality, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(196, window: window?.id, encode: { writer in
            quality.encode(bern: &writer)
        }, completion: completion)
    }

    /// Play on the output of this `id`, or on the system's default.
    func okoSetOutput(_ id: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(197, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    /// List the outputs, and again whenever they change.
    func okoLoadOutputs(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(198, window: window?.id, encode: { _ in }, completion: completion)
    }

    func okoSetLyricSecondLine(_ line: App_LyricSecondLine, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(199, window: window?.id, encode: { writer in
            line.encode(bern: &writer)
        }, completion: completion)
    }

    func okoSetLyricByWord(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(200, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func okoSetLyricBreaks(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(201, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    func okoSetLyricDensity(_ percent: Double, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(202, window: window?.id, encode: { writer in
            percent.encode(bern: &writer)
        }, completion: completion)
    }

    func okoSetLyricOwnLook(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(203, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// The sung line of the desktop lyrics in points, and the second one along with it.
    func okoSetFloatingSize(_ points: Double, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(204, window: window?.id, encode: { writer in
            points.encode(bern: &writer)
        }, completion: completion)
    }

    func okoSetMiniSize(_ size: App_MiniSize, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(205, window: window?.id, encode: { writer in
            size.encode(bern: &writer)
        }, completion: completion)
    }

    func okoLoadCache(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(206, window: window?.id, encode: { _ in }, completion: completion)
    }

    func okoSetCacheLimit(_ limit: App_CacheLimit, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(207, window: window?.id, encode: { writer in
            limit.encode(bern: &writer)
        }, completion: completion)
    }

    func okoClearCache(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(208, window: window?.id, encode: { _ in }, completion: completion)
    }

    func discordSetEnabled(_ on: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(209, window: window?.id, encode: { writer in
            on.encode(bern: &writer)
        }, completion: completion)
    }

    /// Use this Application ID from now on; empty for none.
    func discordSetAppId(_ id: String, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(210, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
        }, completion: completion)
    }

    /// Open Discord's page where an application is made.
    func discordOpenDeveloperPage(from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(211, window: window?.id, encode: { _ in }, completion: completion)
    }

    /// Switch an optional module on or off. Switching one on switches on the modules it depends on; switching one off switches off the modules depending on it. Returns the ids of every module switched.
    func modulesSetEnabled(_ id: String, _ enabled: Bool, from window: BernWindowContext?, completion: (@MainActor (BernCommandFailure?) -> Void)? = nil) {
        BernHost.shared.dispatch(212, window: window?.id, encode: { writer in
            id.encode(bern: &writer)
            enabled.encode(bern: &writer)
        }, completion: completion)
    }
}

// MARK: - Session state

/// Drafts of `ShellDraft`, one instance per hosting window.
@MainActor
@Observable
final class App_ShellDraft: BernSessionState {
    static let bernIndex: UInt32 = 0
    @ObservationIgnored weak var window: BernWindowContext?

    private var bern_page: App_Page = App_Page.home
    var page: App_Page {
        get { bern_page }
        set {
            guard window?.set(session: 0, field: 0, { newValue.encode(bern: &$0) }) == true else { return }
            bern_page = newValue
        }
    }

    func load(_ reader: inout BernReader) throws {
        bern_page = try App_Page(bern: &reader)
    }
}

/// Drafts of `MiniDraft`, one instance per hosting window.
@MainActor
@Observable
final class App_MiniDraft: BernSessionState {
    static let bernIndex: UInt32 = 1
    @ObservationIgnored weak var window: BernWindowContext?

    private var bern_queue_pos: Int64 = Int64(0)
    var queuePos: Int64 {
        get { bern_queue_pos }
        set {
            guard window?.set(session: 1, field: 0, { newValue.encode(bern: &$0) }) == true else { return }
            bern_queue_pos = newValue
        }
    }

    func load(_ reader: inout BernReader) throws {
        bern_queue_pos = try Int64(bern: &reader)
    }
}

/// Drafts of `MainDraft`, one instance per hosting window.
@MainActor
@Observable
final class App_MainDraft: BernSessionState {
    static let bernIndex: UInt32 = 2
    @ObservationIgnored weak var window: BernWindowContext?

    private var bern_now: Bool = false
    var now: Bool {
        get { bern_now }
        set {
            guard window?.set(session: 2, field: 0, { newValue.encode(bern: &$0) }) == true else { return }
            bern_now = newValue
        }
    }

    private var bern_bar_queue_open: Bool = false
    var barQueueOpen: Bool {
        get { bern_bar_queue_open }
        set {
            guard window?.set(session: 2, field: 1, { newValue.encode(bern: &$0) }) == true else { return }
            bern_bar_queue_open = newValue
        }
    }

    private var bern_now_queue_open: Bool = false
    var nowQueueOpen: Bool {
        get { bern_now_queue_open }
        set {
            guard window?.set(session: 2, field: 2, { newValue.encode(bern: &$0) }) == true else { return }
            bern_now_queue_open = newValue
        }
    }

    private var bern_lyric_display_open: Bool = false
    var lyricDisplayOpen: Bool {
        get { bern_lyric_display_open }
        set {
            guard window?.set(session: 2, field: 3, { newValue.encode(bern: &$0) }) == true else { return }
            bern_lyric_display_open = newValue
        }
    }

    private var bern_sleep_timer_open: Bool = false
    var sleepTimerOpen: Bool {
        get { bern_sleep_timer_open }
        set {
            guard window?.set(session: 2, field: 4, { newValue.encode(bern: &$0) }) == true else { return }
            bern_sleep_timer_open = newValue
        }
    }

    private var bern_sleep_timer_settings_open: Bool = false
    var sleepTimerSettingsOpen: Bool {
        get { bern_sleep_timer_settings_open }
        set {
            guard window?.set(session: 2, field: 5, { newValue.encode(bern: &$0) }) == true else { return }
            bern_sleep_timer_settings_open = newValue
        }
    }

    private var bern_sleep_timer_custom: String = ""
    var sleepTimerCustom: String {
        get { bern_sleep_timer_custom }
        set {
            guard window?.set(session: 2, field: 6, { newValue.encode(bern: &$0) }) == true else { return }
            bern_sleep_timer_custom = newValue
        }
    }

    private var bern_line: Int64 = Int64(0)
    var line: Int64 {
        get { bern_line }
        set {
            guard window?.set(session: 2, field: 7, { newValue.encode(bern: &$0) }) == true else { return }
            bern_line = newValue
        }
    }

    private var bern_browsing: Bool = false
    var browsing: Bool {
        get { bern_browsing }
        set {
            guard window?.set(session: 2, field: 8, { newValue.encode(bern: &$0) }) == true else { return }
            bern_browsing = newValue
        }
    }

    private var bern_shelf: App_Shelf = App_Shelf.mine
    var shelf: App_Shelf {
        get { bern_shelf }
        set {
            guard window?.set(session: 2, field: 9, { newValue.encode(bern: &$0) }) == true else { return }
            bern_shelf = newValue
        }
    }

    private var bern_settings_path: [App_SettingsRoute] = []
    var settingsPath: [App_SettingsRoute] {
        get { bern_settings_path }
        set {
            guard window?.set(session: 2, field: 10, { newValue.encode(bern: &$0) }) == true else { return }
            bern_settings_path = newValue
        }
    }

    private var bern_folder: App_MediaSource = App_MediaSource(url: "")
    var folder: App_MediaSource {
        get { bern_folder }
        set {
            guard window?.set(session: 2, field: 11, { newValue.encode(bern: &$0) }) == true else { return }
            bern_folder = newValue
        }
    }

    private var bern_plugin_file: App_MediaSource = App_MediaSource(url: "")
    var pluginFile: App_MediaSource {
        get { bern_plugin_file }
        set {
            guard window?.set(session: 2, field: 12, { newValue.encode(bern: &$0) }) == true else { return }
            bern_plugin_file = newValue
        }
    }

    private var bern_font_file: App_MediaSource = App_MediaSource(url: "")
    var fontFile: App_MediaSource {
        get { bern_font_file }
        set {
            guard window?.set(session: 2, field: 13, { newValue.encode(bern: &$0) }) == true else { return }
            bern_font_file = newValue
        }
    }

    private var bern_new_name: String = ""
    var newName: String {
        get { bern_new_name }
        set {
            guard window?.set(session: 2, field: 14, { newValue.encode(bern: &$0) }) == true else { return }
            bern_new_name = newValue
        }
    }

    private var bern_match_words: String = ""
    var matchWords: String {
        get { bern_match_words }
        set {
            guard window?.set(session: 2, field: 15, { newValue.encode(bern: &$0) }) == true else { return }
            bern_match_words = newValue
        }
    }

    private var bern_together_link: String = ""
    var togetherLink: String {
        get { bern_together_link }
        set {
            guard window?.set(session: 2, field: 16, { newValue.encode(bern: &$0) }) == true else { return }
            bern_together_link = newValue
        }
    }

    private var bern_web_ui_port: String = ""
    var webUiPort: String {
        get { bern_web_ui_port }
        set {
            guard window?.set(session: 2, field: 17, { newValue.encode(bern: &$0) }) == true else { return }
            bern_web_ui_port = newValue
        }
    }

    private var bern_edit_nickname: String = ""
    var editNickname: String {
        get { bern_edit_nickname }
        set {
            guard window?.set(session: 2, field: 18, { newValue.encode(bern: &$0) }) == true else { return }
            bern_edit_nickname = newValue
        }
    }

    private var bern_edit_signature: String = ""
    var editSignature: String {
        get { bern_edit_signature }
        set {
            guard window?.set(session: 2, field: 19, { newValue.encode(bern: &$0) }) == true else { return }
            bern_edit_signature = newValue
        }
    }

    private var bern_edit_gender: Int64 = Int64(0)
    var editGender: Int64 {
        get { bern_edit_gender }
        set {
            guard window?.set(session: 2, field: 20, { newValue.encode(bern: &$0) }) == true else { return }
            bern_edit_gender = newValue
        }
    }

    private var bern_avatar_file: App_MediaSource = App_MediaSource(url: "")
    var avatarFile: App_MediaSource {
        get { bern_avatar_file }
        set {
            guard window?.set(session: 2, field: 21, { newValue.encode(bern: &$0) }) == true else { return }
            bern_avatar_file = newValue
        }
    }

    private var bern_edit_playlist_name: String = ""
    var editPlaylistName: String {
        get { bern_edit_playlist_name }
        set {
            guard window?.set(session: 2, field: 22, { newValue.encode(bern: &$0) }) == true else { return }
            bern_edit_playlist_name = newValue
        }
    }

    private var bern_edit_playlist_desc: String = ""
    var editPlaylistDesc: String {
        get { bern_edit_playlist_desc }
        set {
            guard window?.set(session: 2, field: 23, { newValue.encode(bern: &$0) }) == true else { return }
            bern_edit_playlist_desc = newValue
        }
    }

    private var bern_cover_file: App_MediaSource = App_MediaSource(url: "")
    var coverFile: App_MediaSource {
        get { bern_cover_file }
        set {
            guard window?.set(session: 2, field: 24, { newValue.encode(bern: &$0) }) == true else { return }
            bern_cover_file = newValue
        }
    }

    private var bern_log_keyword: String = ""
    var logKeyword: String {
        get { bern_log_keyword }
        set {
            guard window?.set(session: 2, field: 25, { newValue.encode(bern: &$0) }) == true else { return }
            bern_log_keyword = newValue
        }
    }

    private var bern_log_auto_scroll: Bool = true
    var logAutoScroll: Bool {
        get { bern_log_auto_scroll }
        set {
            guard window?.set(session: 2, field: 26, { newValue.encode(bern: &$0) }) == true else { return }
            bern_log_auto_scroll = newValue
        }
    }

    private var bern_log_export_path: String = ""
    var logExportPath: String {
        get { bern_log_export_path }
        set {
            guard window?.set(session: 2, field: 27, { newValue.encode(bern: &$0) }) == true else { return }
            bern_log_export_path = newValue
        }
    }

    private var bern_watch_logs_open: Bool = false
    var watchLogsOpen: Bool {
        get { bern_watch_logs_open }
        set {
            guard window?.set(session: 2, field: 28, { newValue.encode(bern: &$0) }) == true else { return }
            bern_watch_logs_open = newValue
        }
    }

    func load(_ reader: inout BernReader) throws {
        bern_now = try Bool(bern: &reader)
        bern_bar_queue_open = try Bool(bern: &reader)
        bern_now_queue_open = try Bool(bern: &reader)
        bern_lyric_display_open = try Bool(bern: &reader)
        bern_sleep_timer_open = try Bool(bern: &reader)
        bern_sleep_timer_settings_open = try Bool(bern: &reader)
        bern_sleep_timer_custom = try String(bern: &reader)
        bern_line = try Int64(bern: &reader)
        bern_browsing = try Bool(bern: &reader)
        bern_shelf = try App_Shelf(bern: &reader)
        bern_settings_path = try [App_SettingsRoute](bern: &reader)
        bern_folder = try App_MediaSource(bern: &reader)
        bern_plugin_file = try App_MediaSource(bern: &reader)
        bern_font_file = try App_MediaSource(bern: &reader)
        bern_new_name = try String(bern: &reader)
        bern_match_words = try String(bern: &reader)
        bern_together_link = try String(bern: &reader)
        bern_web_ui_port = try String(bern: &reader)
        bern_edit_nickname = try String(bern: &reader)
        bern_edit_signature = try String(bern: &reader)
        bern_edit_gender = try Int64(bern: &reader)
        bern_avatar_file = try App_MediaSource(bern: &reader)
        bern_edit_playlist_name = try String(bern: &reader)
        bern_edit_playlist_desc = try String(bern: &reader)
        bern_cover_file = try App_MediaSource(bern: &reader)
        bern_log_keyword = try String(bern: &reader)
        bern_log_auto_scroll = try Bool(bern: &reader)
        bern_log_export_path = try String(bern: &reader)
        bern_watch_logs_open = try Bool(bern: &reader)
    }
}

/// Drafts of `SearchDraft`, one instance per hosting window.
@MainActor
@Observable
final class App_SearchDraft: BernSessionState {
    static let bernIndex: UInt32 = 3
    @ObservationIgnored weak var window: BernWindowContext?

    private var bern_query: String = ""
    var query: String {
        get { bern_query }
        set {
            guard window?.set(session: 3, field: 0, { newValue.encode(bern: &$0) }) == true else { return }
            bern_query = newValue
        }
    }

    private var bern_finding: Bool = false
    var finding: Bool {
        get { bern_finding }
        set {
            guard window?.set(session: 3, field: 1, { newValue.encode(bern: &$0) }) == true else { return }
            bern_finding = newValue
        }
    }

    func load(_ reader: inout BernReader) throws {
        bern_query = try String(bern: &reader)
        bern_finding = try Bool(bern: &reader)
    }
}


#if DEBUG
// MARK: - Sample state

// State setters are private, so the sample loader has to live in this file.

extension App_ShellDraft {
    /// Set the page without an engine to tell.
    func showSample(page: App_Page) {
        bern_page = page
    }
}

extension App_SearchDraft {
    func showSample(query: String) {
        bern_query = query
    }
}

extension App_MainDraft {
    func showSample(now: Bool) {
        bern_now = now
    }
}

extension BernEngine {
    /// Fill the state with invented content; see `OkoSample`.
    func loadSample() {
        let covers = OkoSample.covers
        func cover(_ index: Int) -> App_MediaSource { App_MediaSource(url: covers[index % covers.count]) }
        let titles = ["潮汐練習", "月亮請假", "收訊良好", "雨停以前", "編譯中", "低軌道", "凌晨三點的燈", "迴廊", "靜置", "末班公車", "翻過這座山"]
        let singers = ["林間電台", "沈默", "藍色頻率", "何日晴", "方格子", "遠地點", "沈默", "老城區", "木質調", "周以南", "野地樂團"]
        let albums = ["近岸", "夜間模式", "長波", "積雨雲", "第零版", "繞行", "夜間模式", "磚與光", "午後", "轉乘", "山線"]
        let songs = titles.indices.map { index in
            App_Song(id: Int64(index + 1), index: Int64(index), rank: Int64(index + 1), name: titles[index], artists: singers[index], album: albums[index], cover: cover(index), artwork: cover(index), seconds: 245, duration: "4:05", unavailable: index == 8, albumId: 1, artistId: 1, file: "", plays: 0, added: 0, place: Int64(index), downloaded: false)
        }
        func list(_ id: Int64, _ name: String, _ art: Int, owned: Bool, liked: Bool = false) -> App_Playlist {
            App_Playlist(id: id, name: name, cover: cover(art), detail: "56 首", owned: owned, liked: liked)
        }

        module_enji_appearance = OkoSample.appearance
        module_enji_onClose = .background
        if OkoSample.screen == "settings" {
            module_enji_keys.playPause = "Space"
            module_enji_defaultKeys.playPause = "Space"
            module_enji_globalShortcutsSupported = true
            module_enji_globalShortcutsEnabled = true
            module_enji_globalKeysChanged = true
            module_enji_fontsAvailable = true
            module_enji_customFonts = [App_CustomFont(file: "a.ttf", family: "Menlo", families: ["Menlo"])]
            module_enji_hasCustomFonts = true
            module_enji_usbAvailable = true
            module_enji_usbExclusive = true
            module_oko_lyricOwnLook = true
            module_enji_externalAiAvailable = true
            module_enji_updateSupported = true
            module_enji_updateAuto = true
        }
        if let state = OkoSample.update {
            loadSampleUpdate(state)
        }
        module_enji_netease = true
        module_enji_login = .in
        module_enji_nickname = "你的帳號"
        module_enji_avatar = cover(3)
        module_modules_recommend = true
        module_modules_charts = true
        module_modules_search = true
        module_recommend_available = true
        module_charts_available = true
        module_recommend_daily = songs
        module_recommend_hasDaily = true
        module_oko_similar = songs.dropFirst().enumerated().map { index, song in
            var similar = song
            similar.index = Int64(index)
            similar.rank = Int64(index + 1)
            similar.place = Int64(index)
            return similar
        }
        module_recommend_picks = [list(100, "適合專心的電子樂", 1, owned: false)] + (0..<6).map { list(Int64(101 + $0), titles[$0 + 2], $0 + 2, owned: false) }
        module_enji_likedList = list(1, "我喜歡的音樂", 0, owned: true, liked: true)
        module_enji_created = [list(2, "通勤路上", 2, owned: true), list(3, "深夜寫程式", 1, owned: true), list(4, "週末跑步", 4, owned: true)]
        module_enji_hasCreated = true
        module_enji_collected = [list(5, "海邊的下午", 0, owned: false), list(6, "城市民謠", 3, owned: false), list(7, "安靜的鋼琴", 5, owned: false)]
        module_enji_hasCollected = true
        module_enji_history = songs.enumerated().map { App_Played(key: Int64($0.offset), song: $0.element, when: "", plays: 1) }
        module_enji_hasHistory = true

        module_enji_current = songs[OkoSample.song % songs.count]
        module_enji_currentId = songs[OkoSample.song % songs.count].id
        module_enji_currentLiked = true
        module_enji_queue = songs
        module_enji_queueAt = 0
        module_enji_playing = true
        module_enji_progress = 0.38
        module_enji_elapsed = "1:32"
        module_enji_total = "4:05"
        module_enji_volume = 70
        module_enji_format = "FLAC · 921 kbps · 48 kHz · 16 bit"
        module_enji_showFormat = true

        let words = ["路燈一盞一盞睡著", "潮水退到看不見的地方", "我把昨天摺成一艘船", "風一吹，就往你那邊偏", "海面亮了一下，又暗", "我還在練習怎麼靠岸", "等下一次漲潮", "再把名字還給你"]
        let translations = ["Streetlights fall asleep one by one", "The tide goes out of sight", "I fold yesterday into a boat", "One breath of wind and it leans your way", "The sea lights up, then darkens", "I am still learning how to land", "When the tide comes in again", "I will give you back your name"]
        module_enji_showTranslation = !UserDefaults.standard.bool(forKey: "okoNoTranslation")
        module_enji_lyrics = words.enumerated().map { index, text in
            App_LyricLine(key: Int64(index), time: Double(index) * 12, text: text, translation: translations[index], translated: true, current: index == 3, wordPath: "", ruby: "", blur: 0)
        }
        module_enji_hasLyrics = true
        module_enji_line = 3
        module_enji_scrollTo = 3
        module_enji_scrollTick = 1
        module_enji_lyricLit = -1
        module_enji_lyricMetrics = App_LyricMetrics(desktopCurrent: 28, desktopOther: 24, desktopTrCurrent: 16, desktopTrOther: 15, compactCurrent: 22, compactOther: 18, compactTr: 13, paddingY: 10)
        module_enji_lyricNow = "夜航的人不問終點"
        module_enji_lyricsNear = Array(module_enji_lyrics.prefix(5))
        module_enji_miniHasQueue = true
        module_oko_mistSupported = true
        module_oko_lyricDensity = 62
        module_oko_lyricSecondLine = .next
        module_oko_lyricByWord = true
        module_oko_lyricBreaks = true
        module_enji_desktopStyle = App_DesktopLyricStyle(primarySize: 28, secondarySize: 16, primaryRgb: 0xffffff, secondaryRgb: 0xffffff, opacity: 100, effect: .outline)

        if OkoSample.screen == "playlist" {
            module_enji_detail = .playlist
            module_enji_opened = module_enji_created[1]
            module_enji_openedSongs = songs
            module_enji_openedOwned = true
            module_enji_openedOwner = "你的帳號"
            module_enji_openedMeta = "48 首・3 小時 12 分"
            module_enji_openedDescription = "專心的時候放的，人聲少一點。"
        } else if OkoSample.screen == "album" {
            let album = App_Album(id: 1, name: "夜間模式", cover: cover(1), detail: "2024 年 6 月 14 日・11 首", artistId: 1)
            module_enji_detail = .album
            module_enji_album = album
            module_enji_albumArtist = "沈默"
            module_enji_albumMeta = "2024 年 6 月 14 日・11 首・45 分"
            module_enji_albumSongs = songs
        } else if OkoSample.screen == "artist" {
            let artist = App_Artist(id: 1, name: "沈默", picture: cover(1), detail: "32 首歌・6 張專輯")
            module_enji_detail = .artist
            module_enji_artist = artist
            module_enji_artistSongs = songs
            var sampleAlbums: [App_Album] = []
            for i in 0..<6 {
                sampleAlbums.append(App_Album(id: Int64(i + 1), name: albums[i % albums.count], cover: cover(i + 1), detail: "\(2025 - i) 年", artistId: 1))
            }
            module_enji_artistAlbums = sampleAlbums + sampleAlbums.prefix(2).map { album in
                var older = album
                older.id += 6
                older.detail = "2018 年"
                return older
            }
            module_enji_artistDescription = "獨立創作歌手，作品多在夜裡寫成。早期以木吉他與人聲為主，近年加入合成器與環境音，描寫城市裡睡不著的人。曾與多位樂手合作，並持續在小型展演空間巡迴。"
        } else if OkoSample.screen == "account" {
            module_enji_detail = .account
            module_enji_profile = App_Profile(id: 1, signature: "把喜歡的歌留在夜裡。", level: 8, songs: "12,480", hours: "830", years: "6", follows: "42", fans: "128", events: "19", ownPlaylists: "14", savedPlaylists: "9", artists: "23", levelSongs: "12480", levelGoal: "20000", levelProgress: 0.62, vipBadge: App_MediaSource(url: ""), vipUntil: "2027-03-01")
            module_enji_topSongs = songs
            module_enji_hasTopSongs = true
            module_enji_created += (0..<5).map { list(Int64(200 + $0), titles[$0], $0, owned: true) }
            module_enji_annualReport = true
            module_enji_hasListenYears = true
            module_enji_listenYears = [
                App_ListenYear(year: 2026, name: "2026 年", hours: "214", share: 1, hasReport: true),
                App_ListenYear(year: 2025, name: "2025 年", hours: "176", share: 0.82, hasReport: true),
                App_ListenYear(year: 2024, name: "2024 年", hours: "98", share: 0.46, hasReport: false),
            ]
            module_enji_hasMedals = true
            module_enji_medalCount = 5
            module_enji_medals = (0..<5).map { App_Medal(id: Int64($0 + 1), name: titles[$0], picture: cover($0)) }
            module_enji_accounts = [
                App_SavedAccount(uid: 1, nickname: "你的帳號", avatar: cover(3), active: true),
                App_SavedAccount(uid: 2, nickname: "備用帳號", avatar: cover(5), active: false),
            ]
        } else if OkoSample.screen == "user" {
            module_enji_detail = .user
            module_enji_user = App_User(id: 7, nickname: "夜航電台", avatar: cover(2), signature: "下班路上聽的歌都放在這裡。")
            module_enji_userLevel = 9
            module_enji_userFollows = "87"
            module_enji_userFolloweds = "1,204"
            module_enji_userListenSongs = "18,302"
            module_enji_userYears = "7"
            module_enji_userCreatedPlaylists = (0..<8).map { list(Int64(300 + $0), titles[$0 + 1], $0 + 1, owned: false) }
            module_enji_userHasCreatedPlaylists = true
            module_enji_userSubscribedPlaylists = (0..<3).map { list(Int64(320 + $0), titles[$0 + 6], $0 + 3, owned: false) }
            module_enji_userHasSubscribedPlaylists = true
            module_enji_userTopSongs = songs
            module_enji_userHasTopSongs = true
        } else if OkoSample.screen == "results" {
            module_search_netease = true
            module_search_searched = "夜"
            module_search_searchTick = 1
            module_search_kind = switch OkoSample.segment {
            case "albums": .albums
            case "artists": .artists
            case "playlists": .playlists
            case "users": .users
            default: .songs
            }
            module_search_results = songs
            module_search_artistResults = (0..<8).map { App_Artist(id: Int64($0 + 1), name: singers[$0], picture: cover($0 + 1), detail: "") }
            module_search_albumResults = (0..<8).map { App_Album(id: Int64($0 + 1), name: albums[$0], cover: cover($0 + 1), detail: singers[$0], artistId: 1) }
            module_search_playlistResults = (0..<8).map { list(Int64(400 + $0), titles[$0 + 3], $0, owned: false) }
            module_search_userResults = (0..<5).map { App_User(id: Int64($0 + 1), nickname: singers[$0 + 2], avatar: cover($0), signature: "") }
            module_search_localResults = Array(songs.prefix(4))
            module_search_hasLocalResults = true
        } else if OkoSample.screen == "local" {
            module_enji_local = songs.map { song in
                var local = song
                local.file = "/sample/\(song.id).flac"
                local.unavailable = false
                return local
            }
            module_enji_hasLocal = true
            module_enji_localCount = Int64(songs.count)
            module_enji_localMinutes = 45
            module_enji_scanning = true
            module_enji_scanDone = 128
            module_enji_scanTotal = 512
        } else if OkoSample.screen == "search" {
            module_search_netease = true
            module_enji_hotSearch = true
            module_search_hasRecent = true
            module_search_recent = [App_SearchWord(key: 1, rank: 1, word: "夜間模式", note: "", top: false), App_SearchWord(key: 2, rank: 2, word: "沈默", note: "", top: false), App_SearchWord(key: 3, rank: 3, word: "潮汐練習", note: "", top: false)]
            module_search_hasHot = true
            module_search_hot = titles.prefix(8).enumerated().map { idx, t in
                App_SearchWord(key: Int64(idx + 1), rank: Int64(idx + 1), word: t, note: singers[idx], top: idx < 3)
            }
            module_search_results = songs
        }
        module_enji_desktopLyricsSupported = true
        module_enji_miniWindowSupported = true
        module_oko_outputSupported = true
        module_discord_enabled = OkoSample.screen == "settings"
        module_discord_link = module_discord_enabled ? .connected : .off
        if OkoSample.screen.hasPrefix("sidebar") {
            let names = ["雨天通勤時適合循環播放的慢板器樂與環境音樂精選合輯", "A very long playlist name for late night drives along the coast", "晨間咖啡", "讀書用"]
            module_enji_collected = (0..<20).map { list(Int64(200 + $0), names[$0 % names.count], $0, owned: false) }
        }
    }

    /// A newer version with its dialog open, in one of the states of `-okoUpdate`.
    private func loadSampleUpdate(_ state: String) {
        module_enji_updateSupported = true
        module_enji_updateAuto = true
        module_enji_updateAvailable = true
        module_enji_updateModalOpen = true
        module_enji_updateVersion = "1.1.0"
        module_enji_updateNotes = """
        - 可以在 App 內更新 okoPlayer
        - 播放清單捲動更順暢
        - 修正迷你視窗偶爾跑位的問題
        """
        module_enji_updateInstallable = state != "github"
        module_enji_githubLinkSupported = true
        module_enji_updateDownloading = state == "downloading"
        module_enji_updateProgress = state == "downloading" ? 0.42 : 0
        module_enji_updateReady = state == "ready"
        module_enji_updateError = state == "error" ? "下載更新失敗：連線逾時" : ""
    }

    func loadSampleFloating(desktopLyricsOn: Bool, queueOpen: Bool) {
        module_enji_desktopLyrics = desktopLyricsOn
        module_enji_miniPlaylistOpen = queueOpen
        module_enji_miniWindow = true
        module_enji_miniHasQueue = true
    }
}
#endif
