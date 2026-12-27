// Protocol value types
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

enum App_Detail: Hashable, Sendable, BernCodable, CaseIterable {
    case page
    case playlist
    case album
    case artist
    case account
    case user

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .page
            case 1: self = .playlist
            case 2: self = .album
            case 3: self = .artist
            case 4: self = .account
            case 5: self = .user
            default: throw BernDecodeError(message: "invalid Detail")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .page: writer.u32(0)
            case .playlist: writer.u32(1)
            case .album: writer.u32(2)
            case .artist: writer.u32(3)
            case .account: writer.u32(4)
            case .user: writer.u32(5)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .page: "Page"
            case .playlist: "Playlist"
            case .album: "Album"
            case .artist: "Artist"
            case .account: "Account"
            case .user: "User"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Page": self = .page
            case "Playlist": self = .playlist
            case "Album": self = .album
            case "Artist": self = .artist
            case "Account": self = .account
            case "User": self = .user
            default: return nil
        }
    }
}

extension App_Detail: BernLabeled {
    var bernLabel: String {
        switch self {
            case .page: BernText.string("Detail.Page")
            case .playlist: BernText.string("Detail.Playlist")
            case .album: BernText.string("Detail.Album")
            case .artist: BernText.string("Detail.Artist")
            case .account: BernText.string("Detail.Account")
            case .user: BernText.string("Detail.User")
        }
    }
}

enum App_PlayMode: Hashable, Sendable, BernCodable, CaseIterable {
    case repeatAll
    case repeatOne
    case shuffle
    case heart

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .repeatAll
            case 1: self = .repeatOne
            case 2: self = .shuffle
            case 3: self = .heart
            default: throw BernDecodeError(message: "invalid PlayMode")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .repeatAll: writer.u32(0)
            case .repeatOne: writer.u32(1)
            case .shuffle: writer.u32(2)
            case .heart: writer.u32(3)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .repeatAll: "RepeatAll"
            case .repeatOne: "RepeatOne"
            case .shuffle: "Shuffle"
            case .heart: "Heart"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "RepeatAll": self = .repeatAll
            case "RepeatOne": self = .repeatOne
            case "Shuffle": self = .shuffle
            case "Heart": self = .heart
            default: return nil
        }
    }
}

extension App_PlayMode: BernLabeled {
    var bernLabel: String {
        switch self {
            case .repeatAll: BernText.string("PlayMode.RepeatAll")
            case .repeatOne: BernText.string("PlayMode.RepeatOne")
            case .shuffle: BernText.string("PlayMode.Shuffle")
            case .heart: BernText.string("PlayMode.Heart")
        }
    }
}

enum App_Panel: Hashable, Sendable, BernCodable, CaseIterable {
    case lyrics
    case comments
    case details

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .lyrics
            case 1: self = .comments
            case 2: self = .details
            default: throw BernDecodeError(message: "invalid Panel")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .lyrics: writer.u32(0)
            case .comments: writer.u32(1)
            case .details: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .lyrics: "Lyrics"
            case .comments: "Comments"
            case .details: "Details"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Lyrics": self = .lyrics
            case "Comments": self = .comments
            case "Details": self = .details
            default: return nil
        }
    }
}

extension App_Panel: BernLabeled {
    var bernLabel: String {
        switch self {
            case .lyrics: BernText.string("Panel.Lyrics")
            case .comments: BernText.string("Panel.Comments")
            case .details: BernText.string("Panel.Details")
        }
    }
}

enum App_SongOrder: Hashable, Sendable, BernCodable, CaseIterable {
    case `default`
    case plays
    case name
    case artist
    case added

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .`default`
            case 1: self = .plays
            case 2: self = .name
            case 3: self = .artist
            case 4: self = .added
            default: throw BernDecodeError(message: "invalid SongOrder")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .`default`: writer.u32(0)
            case .plays: writer.u32(1)
            case .name: writer.u32(2)
            case .artist: writer.u32(3)
            case .added: writer.u32(4)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .`default`: "Default"
            case .plays: "Plays"
            case .name: "Name"
            case .artist: "Artist"
            case .added: "Added"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Default": self = .`default`
            case "Plays": self = .plays
            case "Name": self = .name
            case "Artist": self = .artist
            case "Added": self = .added
            default: return nil
        }
    }
}

extension App_SongOrder: BernLabeled {
    var bernLabel: String {
        switch self {
            case .`default`: BernText.string("SongOrder.Default")
            case .plays: BernText.string("SongOrder.Plays")
            case .name: BernText.string("SongOrder.Name")
            case .artist: BernText.string("SongOrder.Artist")
            case .added: BernText.string("SongOrder.Added")
        }
    }
}

enum App_Quality: Hashable, Sendable, BernCodable, CaseIterable {
    case standard
    case higher
    case exhigh
    case lossless
    case hires

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .standard
            case 1: self = .higher
            case 2: self = .exhigh
            case 3: self = .lossless
            case 4: self = .hires
            default: throw BernDecodeError(message: "invalid Quality")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .standard: writer.u32(0)
            case .higher: writer.u32(1)
            case .exhigh: writer.u32(2)
            case .lossless: writer.u32(3)
            case .hires: writer.u32(4)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .standard: "Standard"
            case .higher: "Higher"
            case .exhigh: "Exhigh"
            case .lossless: "Lossless"
            case .hires: "Hires"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Standard": self = .standard
            case "Higher": self = .higher
            case "Exhigh": self = .exhigh
            case "Lossless": self = .lossless
            case "Hires": self = .hires
            default: return nil
        }
    }
}

extension App_Quality: BernLabeled {
    var bernLabel: String {
        switch self {
            case .standard: BernText.string("Quality.Standard")
            case .higher: BernText.string("Quality.Higher")
            case .exhigh: BernText.string("Quality.Exhigh")
            case .lossless: BernText.string("Quality.Lossless")
            case .hires: BernText.string("Quality.Hires")
        }
    }
}

enum App_CloseAction: Hashable, Sendable, BernCodable, CaseIterable {
    case quit
    case background

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .quit
            case 1: self = .background
            default: throw BernDecodeError(message: "invalid CloseAction")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .quit: writer.u32(0)
            case .background: writer.u32(1)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .quit: "Quit"
            case .background: "Background"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Quit": self = .quit
            case "Background": self = .background
            default: return nil
        }
    }
}

extension App_CloseAction: BernLabeled {
    var bernLabel: String {
        switch self {
            case .quit: BernText.string("CloseAction.Quit")
            case .background: BernText.string("CloseAction.Background")
        }
    }
}

enum App_DesktopLyricEffect: Hashable, Sendable, BernCodable, CaseIterable {
    case none
    case shadow
    case outline

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .none
            case 1: self = .shadow
            case 2: self = .outline
            default: throw BernDecodeError(message: "invalid DesktopLyricEffect")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .none: writer.u32(0)
            case .shadow: writer.u32(1)
            case .outline: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .none: "None"
            case .shadow: "Shadow"
            case .outline: "Outline"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "None": self = .none
            case "Shadow": self = .shadow
            case "Outline": self = .outline
            default: return nil
        }
    }
}

extension App_DesktopLyricEffect: BernLabeled {
    var bernLabel: String {
        switch self {
            case .none: BernText.string("DesktopLyricEffect.None")
            case .shadow: BernText.string("DesktopLyricEffect.Shadow")
            case .outline: BernText.string("DesktopLyricEffect.Outline")
        }
    }
}

enum App_DesktopLyricValue: Hashable, Sendable, BernCodable, CaseIterable {
    case primarySize
    case secondarySize
    case opacity

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .primarySize
            case 1: self = .secondarySize
            case 2: self = .opacity
            default: throw BernDecodeError(message: "invalid DesktopLyricValue")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .primarySize: writer.u32(0)
            case .secondarySize: writer.u32(1)
            case .opacity: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .primarySize: "PrimarySize"
            case .secondarySize: "SecondarySize"
            case .opacity: "Opacity"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "PrimarySize": self = .primarySize
            case "SecondarySize": self = .secondarySize
            case "Opacity": self = .opacity
            default: return nil
        }
    }
}

enum App_Theme: Hashable, Sendable, BernCodable, CaseIterable {
    case system
    case light
    case dark
    case oko

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .system
            case 1: self = .light
            case 2: self = .dark
            case 3: self = .oko
            default: throw BernDecodeError(message: "invalid Theme")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .system: writer.u32(0)
            case .light: writer.u32(1)
            case .dark: writer.u32(2)
            case .oko: writer.u32(3)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .system: "System"
            case .light: "Light"
            case .dark: "Dark"
            case .oko: "Oko"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "System": self = .system
            case "Light": self = .light
            case "Dark": self = .dark
            case "Oko": self = .oko
            default: return nil
        }
    }
}

extension App_Theme: BernLabeled {
    var bernLabel: String {
        switch self {
            case .system: BernText.string("Theme.System")
            case .light: BernText.string("Theme.Light")
            case .dark: BernText.string("Theme.Dark")
            case .oko: BernText.string("Theme.Oko")
        }
    }
}

enum App_Appearance: Hashable, Sendable, BernCodable, CaseIterable {
    case system
    case light
    case dark

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .system
            case 1: self = .light
            case 2: self = .dark
            default: throw BernDecodeError(message: "invalid Appearance")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .system: writer.u32(0)
            case .light: writer.u32(1)
            case .dark: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .system: "System"
            case .light: "Light"
            case .dark: "Dark"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "System": self = .system
            case "Light": self = .light
            case "Dark": self = .dark
            default: return nil
        }
    }
}

extension App_Appearance: BernLabeled {
    var bernLabel: String {
        switch self {
            case .system: BernText.string("Appearance.System")
            case .light: BernText.string("Appearance.Light")
            case .dark: BernText.string("Appearance.Dark")
        }
    }
}

enum App_MiniWindowTheme: Hashable, Sendable, BernCodable, CaseIterable {
    case follow
    case light
    case dark

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .follow
            case 1: self = .light
            case 2: self = .dark
            default: throw BernDecodeError(message: "invalid MiniWindowTheme")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .follow: writer.u32(0)
            case .light: writer.u32(1)
            case .dark: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .follow: "Follow"
            case .light: "Light"
            case .dark: "Dark"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Follow": self = .follow
            case "Light": self = .light
            case "Dark": self = .dark
            default: return nil
        }
    }
}

extension App_MiniWindowTheme: BernLabeled {
    var bernLabel: String {
        switch self {
            case .follow: BernText.string("MiniWindowTheme.Follow")
            case .light: BernText.string("MiniWindowTheme.Light")
            case .dark: BernText.string("MiniWindowTheme.Dark")
        }
    }
}

enum App_RuntimeLogLevel: Hashable, Sendable, BernCodable, CaseIterable {
    case trace
    case debug
    case info
    case warn
    case error

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .trace
            case 1: self = .debug
            case 2: self = .info
            case 3: self = .warn
            case 4: self = .error
            default: throw BernDecodeError(message: "invalid RuntimeLogLevel")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .trace: writer.u32(0)
            case .debug: writer.u32(1)
            case .info: writer.u32(2)
            case .warn: writer.u32(3)
            case .error: writer.u32(4)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .trace: "Trace"
            case .debug: "Debug"
            case .info: "Info"
            case .warn: "Warn"
            case .error: "Error"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Trace": self = .trace
            case "Debug": self = .debug
            case "Info": self = .info
            case "Warn": self = .warn
            case "Error": self = .error
            default: return nil
        }
    }
}

extension App_RuntimeLogLevel: BernLabeled {
    var bernLabel: String {
        switch self {
            case .trace: BernText.string("RuntimeLogLevel.Trace")
            case .debug: BernText.string("RuntimeLogLevel.Debug")
            case .info: BernText.string("RuntimeLogLevel.Info")
            case .warn: BernText.string("RuntimeLogLevel.Warn")
            case .error: BernText.string("RuntimeLogLevel.Error")
        }
    }
}

enum App_LowPowerMode: Hashable, Sendable, BernCodable, CaseIterable {
    case auto
    case off
    case on

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .auto
            case 1: self = .off
            case 2: self = .on
            default: throw BernDecodeError(message: "invalid LowPowerMode")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .auto: writer.u32(0)
            case .off: writer.u32(1)
            case .on: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .auto: "Auto"
            case .off: "Off"
            case .on: "On"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Auto": self = .auto
            case "Off": self = .off
            case "On": self = .on
            default: return nil
        }
    }
}

enum App_LyricSize: Hashable, Sendable, BernCodable, CaseIterable {
    case extraSmall
    case small
    case standard
    case large
    case extraLarge

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .extraSmall
            case 1: self = .small
            case 2: self = .standard
            case 3: self = .large
            case 4: self = .extraLarge
            default: throw BernDecodeError(message: "invalid LyricSize")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .extraSmall: writer.u32(0)
            case .small: writer.u32(1)
            case .standard: writer.u32(2)
            case .large: writer.u32(3)
            case .extraLarge: writer.u32(4)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .extraSmall: "ExtraSmall"
            case .small: "Small"
            case .standard: "Standard"
            case .large: "Large"
            case .extraLarge: "ExtraLarge"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "ExtraSmall": self = .extraSmall
            case "Small": self = .small
            case "Standard": self = .standard
            case "Large": self = .large
            case "ExtraLarge": self = .extraLarge
            default: return nil
        }
    }
}

extension App_LyricSize: BernLabeled {
    var bernLabel: String {
        switch self {
            case .extraSmall: BernText.string("LyricSize.ExtraSmall")
            case .small: BernText.string("LyricSize.Small")
            case .standard: BernText.string("LyricSize.Standard")
            case .large: BernText.string("LyricSize.Large")
            case .extraLarge: BernText.string("LyricSize.ExtraLarge")
        }
    }
}

enum App_CopyKind: Hashable, Sendable, BernCodable, CaseIterable {
    case songName
    case artistName
    case lyricText
    case lyricTranslation

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .songName
            case 1: self = .artistName
            case 2: self = .lyricText
            case 3: self = .lyricTranslation
            default: throw BernDecodeError(message: "invalid CopyKind")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .songName: writer.u32(0)
            case .artistName: writer.u32(1)
            case .lyricText: writer.u32(2)
            case .lyricTranslation: writer.u32(3)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .songName: "SongName"
            case .artistName: "ArtistName"
            case .lyricText: "LyricText"
            case .lyricTranslation: "LyricTranslation"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "SongName": self = .songName
            case "ArtistName": self = .artistName
            case "LyricText": self = .lyricText
            case "LyricTranslation": self = .lyricTranslation
            default: return nil
        }
    }
}

enum App_LyricAlign: Hashable, Sendable, BernCodable, CaseIterable {
    case leading
    case center
    case trailing

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .leading
            case 1: self = .center
            case 2: self = .trailing
            default: throw BernDecodeError(message: "invalid LyricAlign")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .leading: writer.u32(0)
            case .center: writer.u32(1)
            case .trailing: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .leading: "Leading"
            case .center: "Center"
            case .trailing: "Trailing"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Leading": self = .leading
            case "Center": self = .center
            case "Trailing": self = .trailing
            default: return nil
        }
    }
}

extension App_LyricAlign: BernLabeled {
    var bernLabel: String {
        switch self {
            case .leading: BernText.string("LyricAlign.Leading")
            case .center: BernText.string("LyricAlign.Center")
            case .trailing: BernText.string("LyricAlign.Trailing")
        }
    }
}

enum App_TopRange: Hashable, Sendable, BernCodable, CaseIterable {
    case all
    case week

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .all
            case 1: self = .week
            default: throw BernDecodeError(message: "invalid TopRange")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .all: writer.u32(0)
            case .week: writer.u32(1)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .all: "All"
            case .week: "Week"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "All": self = .all
            case "Week": self = .week
            default: return nil
        }
    }
}

extension App_TopRange: BernLabeled {
    var bernLabel: String {
        switch self {
            case .all: BernText.string("TopRange.All")
            case .week: BernText.string("TopRange.Week")
        }
    }
}

enum App_Source: Hashable, Sendable, BernCodable, CaseIterable {
    case daily
    case playlist
    case search
    case local
    case localResults
    case history
    case album
    case top
    case artist
    case userTop
    case similar

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .daily
            case 1: self = .playlist
            case 2: self = .search
            case 3: self = .local
            case 4: self = .localResults
            case 5: self = .history
            case 6: self = .album
            case 7: self = .top
            case 8: self = .artist
            case 9: self = .userTop
            case 10: self = .similar
            default: throw BernDecodeError(message: "invalid Source")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .daily: writer.u32(0)
            case .playlist: writer.u32(1)
            case .search: writer.u32(2)
            case .local: writer.u32(3)
            case .localResults: writer.u32(4)
            case .history: writer.u32(5)
            case .album: writer.u32(6)
            case .top: writer.u32(7)
            case .artist: writer.u32(8)
            case .userTop: writer.u32(9)
            case .similar: writer.u32(10)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .daily: "Daily"
            case .playlist: "Playlist"
            case .search: "Search"
            case .local: "Local"
            case .localResults: "LocalResults"
            case .history: "History"
            case .album: "Album"
            case .top: "Top"
            case .artist: "Artist"
            case .userTop: "UserTop"
            case .similar: "Similar"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Daily": self = .daily
            case "Playlist": self = .playlist
            case "Search": self = .search
            case "Local": self = .local
            case "LocalResults": self = .localResults
            case "History": self = .history
            case "Album": self = .album
            case "Top": self = .top
            case "Artist": self = .artist
            case "UserTop": self = .userTop
            case "Similar": self = .similar
            default: return nil
        }
    }
}

extension App_Source: BernLabeled {
    var bernLabel: String {
        switch self {
            case .daily: BernText.string("Source.Daily")
            case .playlist: BernText.string("Source.Playlist")
            case .search: BernText.string("Source.Search")
            case .local: BernText.string("Source.Local")
            case .localResults: BernText.string("Source.LocalResults")
            case .history: BernText.string("Source.History")
            case .album: BernText.string("Source.Album")
            case .top: BernText.string("Source.Top")
            case .artist: BernText.string("Source.Artist")
            case .userTop: BernText.string("Source.UserTop")
            case .similar: BernText.string("Source.Similar")
        }
    }
}

enum App_Login: Hashable, Sendable, BernCodable, CaseIterable {
    case out
    case loading
    case waiting
    case scanned
    case expired
    case `in`

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .out
            case 1: self = .loading
            case 2: self = .waiting
            case 3: self = .scanned
            case 4: self = .expired
            case 5: self = .`in`
            default: throw BernDecodeError(message: "invalid Login")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .out: writer.u32(0)
            case .loading: writer.u32(1)
            case .waiting: writer.u32(2)
            case .scanned: writer.u32(3)
            case .expired: writer.u32(4)
            case .`in`: writer.u32(5)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .out: "Out"
            case .loading: "Loading"
            case .waiting: "Waiting"
            case .scanned: "Scanned"
            case .expired: "Expired"
            case .`in`: "In"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Out": self = .out
            case "Loading": self = .loading
            case "Waiting": self = .waiting
            case "Scanned": self = .scanned
            case "Expired": self = .expired
            case "In": self = .`in`
            default: return nil
        }
    }
}

extension App_Login: BernLabeled {
    var bernLabel: String {
        switch self {
            case .out: BernText.string("Login.Out")
            case .loading: BernText.string("Login.Loading")
            case .waiting: BernText.string("Login.Waiting")
            case .scanned: BernText.string("Login.Scanned")
            case .expired: BernText.string("Login.Expired")
            case .`in`: BernText.string("Login.In")
        }
    }
}

enum App_KeyAction: Hashable, Sendable, BernCodable, CaseIterable {
    case playPause
    case previousSong
    case nextSong
    case volumeUp
    case volumeDown
    case mute
    case nextMode
    case toggleLike
    case desktopLyrics
    case miniWindow
    case lyricLarger
    case lyricSmaller
    case lyricReset

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .playPause
            case 1: self = .previousSong
            case 2: self = .nextSong
            case 3: self = .volumeUp
            case 4: self = .volumeDown
            case 5: self = .mute
            case 6: self = .nextMode
            case 7: self = .toggleLike
            case 8: self = .desktopLyrics
            case 9: self = .miniWindow
            case 10: self = .lyricLarger
            case 11: self = .lyricSmaller
            case 12: self = .lyricReset
            default: throw BernDecodeError(message: "invalid KeyAction")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .playPause: writer.u32(0)
            case .previousSong: writer.u32(1)
            case .nextSong: writer.u32(2)
            case .volumeUp: writer.u32(3)
            case .volumeDown: writer.u32(4)
            case .mute: writer.u32(5)
            case .nextMode: writer.u32(6)
            case .toggleLike: writer.u32(7)
            case .desktopLyrics: writer.u32(8)
            case .miniWindow: writer.u32(9)
            case .lyricLarger: writer.u32(10)
            case .lyricSmaller: writer.u32(11)
            case .lyricReset: writer.u32(12)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .playPause: "PlayPause"
            case .previousSong: "PreviousSong"
            case .nextSong: "NextSong"
            case .volumeUp: "VolumeUp"
            case .volumeDown: "VolumeDown"
            case .mute: "Mute"
            case .nextMode: "NextMode"
            case .toggleLike: "ToggleLike"
            case .desktopLyrics: "DesktopLyrics"
            case .miniWindow: "MiniWindow"
            case .lyricLarger: "LyricLarger"
            case .lyricSmaller: "LyricSmaller"
            case .lyricReset: "LyricReset"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "PlayPause": self = .playPause
            case "PreviousSong": self = .previousSong
            case "NextSong": self = .nextSong
            case "VolumeUp": self = .volumeUp
            case "VolumeDown": self = .volumeDown
            case "Mute": self = .mute
            case "NextMode": self = .nextMode
            case "ToggleLike": self = .toggleLike
            case "DesktopLyrics": self = .desktopLyrics
            case "MiniWindow": self = .miniWindow
            case "LyricLarger": self = .lyricLarger
            case "LyricSmaller": self = .lyricSmaller
            case "LyricReset": self = .lyricReset
            default: return nil
        }
    }
}

extension App_KeyAction: BernLabeled {
    var bernLabel: String {
        switch self {
            case .playPause: BernText.string("KeyAction.PlayPause")
            case .previousSong: BernText.string("KeyAction.PreviousSong")
            case .nextSong: BernText.string("KeyAction.NextSong")
            case .volumeUp: BernText.string("KeyAction.VolumeUp")
            case .volumeDown: BernText.string("KeyAction.VolumeDown")
            case .mute: BernText.string("KeyAction.Mute")
            case .nextMode: BernText.string("KeyAction.NextMode")
            case .toggleLike: BernText.string("KeyAction.ToggleLike")
            case .desktopLyrics: BernText.string("KeyAction.DesktopLyrics")
            case .miniWindow: BernText.string("KeyAction.MiniWindow")
            case .lyricLarger: BernText.string("KeyAction.LyricLarger")
            case .lyricSmaller: BernText.string("KeyAction.LyricSmaller")
            case .lyricReset: BernText.string("KeyAction.LyricReset")
        }
    }
}

enum App_GlobalKeyAction: Hashable, Sendable, BernCodable, CaseIterable {
    case playPause
    case previousSong
    case nextSong
    case volumeUp
    case volumeDown
    case mute
    case nextMode
    case toggleLike
    case desktopLyrics
    case miniWindow

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .playPause
            case 1: self = .previousSong
            case 2: self = .nextSong
            case 3: self = .volumeUp
            case 4: self = .volumeDown
            case 5: self = .mute
            case 6: self = .nextMode
            case 7: self = .toggleLike
            case 8: self = .desktopLyrics
            case 9: self = .miniWindow
            default: throw BernDecodeError(message: "invalid GlobalKeyAction")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .playPause: writer.u32(0)
            case .previousSong: writer.u32(1)
            case .nextSong: writer.u32(2)
            case .volumeUp: writer.u32(3)
            case .volumeDown: writer.u32(4)
            case .mute: writer.u32(5)
            case .nextMode: writer.u32(6)
            case .toggleLike: writer.u32(7)
            case .desktopLyrics: writer.u32(8)
            case .miniWindow: writer.u32(9)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .playPause: "PlayPause"
            case .previousSong: "PreviousSong"
            case .nextSong: "NextSong"
            case .volumeUp: "VolumeUp"
            case .volumeDown: "VolumeDown"
            case .mute: "Mute"
            case .nextMode: "NextMode"
            case .toggleLike: "ToggleLike"
            case .desktopLyrics: "DesktopLyrics"
            case .miniWindow: "MiniWindow"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "PlayPause": self = .playPause
            case "PreviousSong": self = .previousSong
            case "NextSong": self = .nextSong
            case "VolumeUp": self = .volumeUp
            case "VolumeDown": self = .volumeDown
            case "Mute": self = .mute
            case "NextMode": self = .nextMode
            case "ToggleLike": self = .toggleLike
            case "DesktopLyrics": self = .desktopLyrics
            case "MiniWindow": self = .miniWindow
            default: return nil
        }
    }
}

extension App_GlobalKeyAction: BernLabeled {
    var bernLabel: String {
        switch self {
            case .playPause: BernText.string("GlobalKeyAction.PlayPause")
            case .previousSong: BernText.string("GlobalKeyAction.PreviousSong")
            case .nextSong: BernText.string("GlobalKeyAction.NextSong")
            case .volumeUp: BernText.string("GlobalKeyAction.VolumeUp")
            case .volumeDown: BernText.string("GlobalKeyAction.VolumeDown")
            case .mute: BernText.string("GlobalKeyAction.Mute")
            case .nextMode: BernText.string("GlobalKeyAction.NextMode")
            case .toggleLike: BernText.string("GlobalKeyAction.ToggleLike")
            case .desktopLyrics: BernText.string("GlobalKeyAction.DesktopLyrics")
            case .miniWindow: BernText.string("GlobalKeyAction.MiniWindow")
        }
    }
}

enum App_ShortcutNotice: Hashable, Sendable, BernCodable {
    case taken(keys: String, action: App_KeyAction)
    case reset
    case globalTaken(keys: String, action: App_GlobalKeyAction)
    case globalSystemTaken(keys: String)
    case globalNeedsModifier
    case globalReset

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .taken(keys: try String(bern: &reader), action: try App_KeyAction(bern: &reader))
            case 1: self = .reset
            case 2: self = .globalTaken(keys: try String(bern: &reader), action: try App_GlobalKeyAction(bern: &reader))
            case 3: self = .globalSystemTaken(keys: try String(bern: &reader))
            case 4: self = .globalNeedsModifier
            case 5: self = .globalReset
            default: throw BernDecodeError(message: "invalid ShortcutNotice")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .taken(let keys, let action):
                writer.u32(0)
                keys.encode(bern: &writer)
                action.encode(bern: &writer)
            case .reset: writer.u32(1)
            case .globalTaken(let keys, let action):
                writer.u32(2)
                keys.encode(bern: &writer)
                action.encode(bern: &writer)
            case .globalSystemTaken(let keys):
                writer.u32(3)
                keys.encode(bern: &writer)
            case .globalNeedsModifier: writer.u32(4)
            case .globalReset: writer.u32(5)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .taken: "Taken"
            case .reset: "Reset"
            case .globalTaken: "GlobalTaken"
            case .globalSystemTaken: "GlobalSystemTaken"
            case .globalNeedsModifier: "GlobalNeedsModifier"
            case .globalReset: "GlobalReset"
        }
    }
}

extension App_ShortcutNotice: BernLabeled {
    var bernLabel: String {
        switch self {
            case .taken(let v0, let v1): BernText.format("ShortcutNotice.Taken", ["keys": BernText.arg(v0), "action": BernText.arg(v1)])
            case .reset: BernText.string("ShortcutNotice.Reset")
            case .globalTaken(let v0, let v1): BernText.format("ShortcutNotice.GlobalTaken", ["keys": BernText.arg(v0), "action": BernText.arg(v1)])
            case .globalSystemTaken(let v0): BernText.format("ShortcutNotice.GlobalSystemTaken", ["keys": BernText.arg(v0)])
            case .globalNeedsModifier: BernText.string("ShortcutNotice.GlobalNeedsModifier")
            case .globalReset: BernText.string("ShortcutNotice.GlobalReset")
        }
    }
}

enum App_DayPart: Hashable, Sendable, BernCodable, CaseIterable {
    case morning
    case noon
    case afternoon
    case evening

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .morning
            case 1: self = .noon
            case 2: self = .afternoon
            case 3: self = .evening
            default: throw BernDecodeError(message: "invalid DayPart")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .morning: writer.u32(0)
            case .noon: writer.u32(1)
            case .afternoon: writer.u32(2)
            case .evening: writer.u32(3)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .morning: "Morning"
            case .noon: "Noon"
            case .afternoon: "Afternoon"
            case .evening: "Evening"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Morning": self = .morning
            case "Noon": self = .noon
            case "Afternoon": self = .afternoon
            case "Evening": self = .evening
            default: return nil
        }
    }
}

enum App_SearchKind: Hashable, Sendable, BernCodable, CaseIterable {
    case songs
    case albums
    case artists
    case playlists
    case users

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .songs
            case 1: self = .albums
            case 2: self = .artists
            case 3: self = .playlists
            case 4: self = .users
            default: throw BernDecodeError(message: "invalid SearchKind")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .songs: writer.u32(0)
            case .albums: writer.u32(1)
            case .artists: writer.u32(2)
            case .playlists: writer.u32(3)
            case .users: writer.u32(4)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .songs: "Songs"
            case .albums: "Albums"
            case .artists: "Artists"
            case .playlists: "Playlists"
            case .users: "Users"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Songs": self = .songs
            case "Albums": self = .albums
            case "Artists": self = .artists
            case "Playlists": self = .playlists
            case "Users": self = .users
            default: return nil
        }
    }
}

extension App_SearchKind: BernLabeled {
    var bernLabel: String {
        switch self {
            case .songs: BernText.string("SearchKind.Songs")
            case .albums: BernText.string("SearchKind.Albums")
            case .artists: BernText.string("SearchKind.Artists")
            case .playlists: BernText.string("SearchKind.Playlists")
            case .users: BernText.string("SearchKind.Users")
        }
    }
}

enum App_DownloadNaming: Hashable, Sendable, BernCodable, CaseIterable {
    case artistTitle
    case titleArtist
    case title

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .artistTitle
            case 1: self = .titleArtist
            case 2: self = .title
            default: throw BernDecodeError(message: "invalid DownloadNaming")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .artistTitle: writer.u32(0)
            case .titleArtist: writer.u32(1)
            case .title: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .artistTitle: "ArtistTitle"
            case .titleArtist: "TitleArtist"
            case .title: "Title"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "ArtistTitle": self = .artistTitle
            case "TitleArtist": self = .titleArtist
            case "Title": self = .title
            default: return nil
        }
    }
}

extension App_DownloadNaming: BernLabeled {
    var bernLabel: String {
        switch self {
            case .artistTitle: BernText.string("DownloadNaming.ArtistTitle")
            case .titleArtist: BernText.string("DownloadNaming.TitleArtist")
            case .title: BernText.string("DownloadNaming.Title")
        }
    }
}

enum App_DownloadFolders: Hashable, Sendable, BernCodable, CaseIterable {
    case flat
    case artist
    case artistAlbum

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .flat
            case 1: self = .artist
            case 2: self = .artistAlbum
            default: throw BernDecodeError(message: "invalid DownloadFolders")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .flat: writer.u32(0)
            case .artist: writer.u32(1)
            case .artistAlbum: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .flat: "Flat"
            case .artist: "Artist"
            case .artistAlbum: "ArtistAlbum"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Flat": self = .flat
            case "Artist": self = .artist
            case "ArtistAlbum": self = .artistAlbum
            default: return nil
        }
    }
}

extension App_DownloadFolders: BernLabeled {
    var bernLabel: String {
        switch self {
            case .flat: BernText.string("DownloadFolders.Flat")
            case .artist: BernText.string("DownloadFolders.Artist")
            case .artistAlbum: BernText.string("DownloadFolders.ArtistAlbum")
        }
    }
}

enum App_DownloadQuality: Hashable, Sendable, BernCodable, CaseIterable {
    case playback
    case standard
    case higher
    case exhigh
    case lossless
    case hires

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .playback
            case 1: self = .standard
            case 2: self = .higher
            case 3: self = .exhigh
            case 4: self = .lossless
            case 5: self = .hires
            default: throw BernDecodeError(message: "invalid DownloadQuality")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .playback: writer.u32(0)
            case .standard: writer.u32(1)
            case .higher: writer.u32(2)
            case .exhigh: writer.u32(3)
            case .lossless: writer.u32(4)
            case .hires: writer.u32(5)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .playback: "Playback"
            case .standard: "Standard"
            case .higher: "Higher"
            case .exhigh: "Exhigh"
            case .lossless: "Lossless"
            case .hires: "Hires"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Playback": self = .playback
            case "Standard": self = .standard
            case "Higher": self = .higher
            case "Exhigh": self = .exhigh
            case "Lossless": self = .lossless
            case "Hires": self = .hires
            default: return nil
        }
    }
}

extension App_DownloadQuality: BernLabeled {
    var bernLabel: String {
        switch self {
            case .playback: BernText.string("DownloadQuality.Playback")
            case .standard: BernText.string("DownloadQuality.Standard")
            case .higher: BernText.string("DownloadQuality.Higher")
            case .exhigh: BernText.string("DownloadQuality.Exhigh")
            case .lossless: BernText.string("DownloadQuality.Lossless")
            case .hires: BernText.string("DownloadQuality.Hires")
        }
    }
}

enum App_LyricSecondLine: Hashable, Sendable, BernCodable, CaseIterable {
    case translation
    case next
    case none

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .translation
            case 1: self = .next
            case 2: self = .none
            default: throw BernDecodeError(message: "invalid LyricSecondLine")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .translation: writer.u32(0)
            case .next: writer.u32(1)
            case .none: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .translation: "Translation"
            case .next: "Next"
            case .none: "None"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Translation": self = .translation
            case "Next": self = .next
            case "None": self = .none
            default: return nil
        }
    }
}

extension App_LyricSecondLine: BernLabeled {
    var bernLabel: String {
        switch self {
            case .translation: BernText.string("LyricSecondLine.Translation")
            case .next: BernText.string("LyricSecondLine.Next")
            case .none: BernText.string("LyricSecondLine.None")
        }
    }
}

enum App_MiniSize: Hashable, Sendable, BernCodable, CaseIterable {
    case small
    case medium
    case large

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .small
            case 1: self = .medium
            case 2: self = .large
            default: throw BernDecodeError(message: "invalid MiniSize")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .small: writer.u32(0)
            case .medium: writer.u32(1)
            case .large: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .small: "Small"
            case .medium: "Medium"
            case .large: "Large"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Small": self = .small
            case "Medium": self = .medium
            case "Large": self = .large
            default: return nil
        }
    }
}

extension App_MiniSize: BernLabeled {
    var bernLabel: String {
        switch self {
            case .small: BernText.string("MiniSize.Small")
            case .medium: BernText.string("MiniSize.Medium")
            case .large: BernText.string("MiniSize.Large")
        }
    }
}

enum App_CacheLimit: Hashable, Sendable, BernCodable, CaseIterable {
    case mb128
    case mb256
    case mb512
    case gb1

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .mb128
            case 1: self = .mb256
            case 2: self = .mb512
            case 3: self = .gb1
            default: throw BernDecodeError(message: "invalid CacheLimit")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .mb128: writer.u32(0)
            case .mb256: writer.u32(1)
            case .mb512: writer.u32(2)
            case .gb1: writer.u32(3)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .mb128: "Mb128"
            case .mb256: "Mb256"
            case .mb512: "Mb512"
            case .gb1: "Gb1"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Mb128": self = .mb128
            case "Mb256": self = .mb256
            case "Mb512": self = .mb512
            case "Gb1": self = .gb1
            default: return nil
        }
    }
}

extension App_CacheLimit: BernLabeled {
    var bernLabel: String {
        switch self {
            case .mb128: BernText.string("CacheLimit.Mb128")
            case .mb256: BernText.string("CacheLimit.Mb256")
            case .mb512: BernText.string("CacheLimit.Mb512")
            case .gb1: BernText.string("CacheLimit.Gb1")
        }
    }
}

enum App_LinkStatus: Hashable, Sendable, BernCodable, CaseIterable {
    case off
    case needsId
    case ready
    case noDiscord
    case connected
    case refused

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .off
            case 1: self = .needsId
            case 2: self = .ready
            case 3: self = .noDiscord
            case 4: self = .connected
            case 5: self = .refused
            default: throw BernDecodeError(message: "invalid LinkStatus")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .off: writer.u32(0)
            case .needsId: writer.u32(1)
            case .ready: writer.u32(2)
            case .noDiscord: writer.u32(3)
            case .connected: writer.u32(4)
            case .refused: writer.u32(5)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .off: "Off"
            case .needsId: "NeedsId"
            case .ready: "Ready"
            case .noDiscord: "NoDiscord"
            case .connected: "Connected"
            case .refused: "Refused"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Off": self = .off
            case "NeedsId": self = .needsId
            case "Ready": self = .ready
            case "NoDiscord": self = .noDiscord
            case "Connected": self = .connected
            case "Refused": self = .refused
            default: return nil
        }
    }
}

extension App_LinkStatus: BernLabeled {
    var bernLabel: String {
        switch self {
            case .off: BernText.string("LinkStatus.Off")
            case .needsId: BernText.string("LinkStatus.NeedsId")
            case .ready: BernText.string("LinkStatus.Ready")
            case .noDiscord: BernText.string("LinkStatus.NoDiscord")
            case .connected: BernText.string("LinkStatus.Connected")
            case .refused: BernText.string("LinkStatus.Refused")
        }
    }
}

enum App_Accent: Hashable, Sendable, BernCodable, CaseIterable {
    case enji

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .enji
            default: throw BernDecodeError(message: "invalid Accent")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .enji: writer.u32(0)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .enji: "Enji"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Enji": self = .enji
            default: return nil
        }
    }
}

extension App_Accent: BernLabeled {
    var bernLabel: String {
        switch self {
            case .enji: BernText.string("Accent.Enji")
        }
    }
}

enum App_Page: Hashable, Sendable, BernCodable, CaseIterable {
    case home
    case library
    case local
    case history
    case settings
    case playing
    case charts
    case search

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .home
            case 1: self = .library
            case 2: self = .local
            case 3: self = .history
            case 4: self = .settings
            case 5: self = .playing
            case 6: self = .charts
            case 7: self = .search
            default: throw BernDecodeError(message: "invalid Page")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .home: writer.u32(0)
            case .library: writer.u32(1)
            case .local: writer.u32(2)
            case .history: writer.u32(3)
            case .settings: writer.u32(4)
            case .playing: writer.u32(5)
            case .charts: writer.u32(6)
            case .search: writer.u32(7)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .home: "Home"
            case .library: "Library"
            case .local: "Local"
            case .history: "History"
            case .settings: "Settings"
            case .playing: "Playing"
            case .charts: "Charts"
            case .search: "Search"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Home": self = .home
            case "Library": self = .library
            case "Local": self = .local
            case "History": self = .history
            case "Settings": self = .settings
            case "Playing": self = .playing
            case "Charts": self = .charts
            case "Search": self = .search
            default: return nil
        }
    }
}

extension App_Page: BernLabeled {
    var bernLabel: String {
        switch self {
            case .home: BernText.string("Page.Home")
            case .library: BernText.string("Page.Library")
            case .local: BernText.string("Page.Local")
            case .history: BernText.string("Page.History")
            case .settings: BernText.string("Page.Settings")
            case .playing: BernText.string("Page.Playing")
            case .charts: BernText.string("Page.Charts")
            case .search: BernText.string("Page.Search")
        }
    }
}

enum App_Shelf: Hashable, Sendable, BernCodable, CaseIterable {
    case mine
    case local
    case history

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .mine
            case 1: self = .local
            case 2: self = .history
            default: throw BernDecodeError(message: "invalid Shelf")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .mine: writer.u32(0)
            case .local: writer.u32(1)
            case .history: writer.u32(2)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .mine: "Mine"
            case .local: "Local"
            case .history: "History"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Mine": self = .mine
            case "Local": self = .local
            case "History": self = .history
            default: return nil
        }
    }
}

extension App_Shelf: BernLabeled {
    var bernLabel: String {
        switch self {
            case .mine: BernText.string("Shelf.Mine")
            case .local: BernText.string("Shelf.Local")
            case .history: BernText.string("Shelf.History")
        }
    }
}

enum App_SettingsRoute: Hashable, Sendable, BernCodable, CaseIterable {
    case playback
    case lyrics
    case desktopLyrics
    case localMusic
    case appearance
    case fonts
    case miniWindow
    case keys
    case features
    case plugins
    case webUi
    case runtimeLogs

    init(bern reader: inout BernReader) throws {
        switch try reader.u32() {
            case 0: self = .playback
            case 1: self = .lyrics
            case 2: self = .desktopLyrics
            case 3: self = .localMusic
            case 4: self = .appearance
            case 5: self = .fonts
            case 6: self = .miniWindow
            case 7: self = .keys
            case 8: self = .features
            case 9: self = .plugins
            case 10: self = .webUi
            case 11: self = .runtimeLogs
            default: throw BernDecodeError(message: "invalid SettingsRoute")
        }
    }

    func encode(bern writer: inout BernWriter) {
        switch self {
            case .playback: writer.u32(0)
            case .lyrics: writer.u32(1)
            case .desktopLyrics: writer.u32(2)
            case .localMusic: writer.u32(3)
            case .appearance: writer.u32(4)
            case .fonts: writer.u32(5)
            case .miniWindow: writer.u32(6)
            case .keys: writer.u32(7)
            case .features: writer.u32(8)
            case .plugins: writer.u32(9)
            case .webUi: writer.u32(10)
            case .runtimeLogs: writer.u32(11)
        }
    }

    /// The declared variant name, used by external entries.
    var bernName: String {
        switch self {
            case .playback: "Playback"
            case .lyrics: "Lyrics"
            case .desktopLyrics: "DesktopLyrics"
            case .localMusic: "LocalMusic"
            case .appearance: "Appearance"
            case .fonts: "Fonts"
            case .miniWindow: "MiniWindow"
            case .keys: "Keys"
            case .features: "Features"
            case .plugins: "Plugins"
            case .webUi: "WebUi"
            case .runtimeLogs: "RuntimeLogs"
        }
    }

    init?(bernName: String) {
        switch bernName {
            case "Playback": self = .playback
            case "Lyrics": self = .lyrics
            case "DesktopLyrics": self = .desktopLyrics
            case "LocalMusic": self = .localMusic
            case "Appearance": self = .appearance
            case "Fonts": self = .fonts
            case "MiniWindow": self = .miniWindow
            case "Keys": self = .keys
            case "Features": self = .features
            case "Plugins": self = .plugins
            case "WebUi": self = .webUi
            case "RuntimeLogs": self = .runtimeLogs
            default: return nil
        }
    }
}

struct App_MediaSource: Hashable, Sendable {
    var url: String
}

extension App_MediaSource: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(url: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        url.encode(bern: &writer)
    }
}

struct App_Song: Hashable, Sendable {
    var id: Int64
    var index: Int64
    var rank: Int64
    var name: String
    var artists: String
    var album: String
    var cover: App_MediaSource
    var artwork: App_MediaSource
    var seconds: Double
    var duration: String
    var unavailable: Bool
    var albumId: Int64
    var artistId: Int64
    var file: String
    var plays: Int64
    var added: Int64
    var place: Int64
    var downloaded: Bool
}

extension App_Song: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), index: try Int64(bern: &reader), rank: try Int64(bern: &reader), name: try String(bern: &reader), artists: try String(bern: &reader), album: try String(bern: &reader), cover: try App_MediaSource(bern: &reader), artwork: try App_MediaSource(bern: &reader), seconds: try Double(bern: &reader), duration: try String(bern: &reader), unavailable: try Bool(bern: &reader), albumId: try Int64(bern: &reader), artistId: try Int64(bern: &reader), file: try String(bern: &reader), plays: try Int64(bern: &reader), added: try Int64(bern: &reader), place: try Int64(bern: &reader), downloaded: try Bool(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        index.encode(bern: &writer)
        rank.encode(bern: &writer)
        name.encode(bern: &writer)
        artists.encode(bern: &writer)
        album.encode(bern: &writer)
        cover.encode(bern: &writer)
        artwork.encode(bern: &writer)
        seconds.encode(bern: &writer)
        duration.encode(bern: &writer)
        unavailable.encode(bern: &writer)
        albumId.encode(bern: &writer)
        artistId.encode(bern: &writer)
        file.encode(bern: &writer)
        plays.encode(bern: &writer)
        added.encode(bern: &writer)
        place.encode(bern: &writer)
        downloaded.encode(bern: &writer)
    }
}

struct App_Album: Hashable, Sendable {
    var id: Int64
    var name: String
    var cover: App_MediaSource
    var detail: String
    var artistId: Int64
}

extension App_Album: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), name: try String(bern: &reader), cover: try App_MediaSource(bern: &reader), detail: try String(bern: &reader), artistId: try Int64(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        name.encode(bern: &writer)
        cover.encode(bern: &writer)
        detail.encode(bern: &writer)
        artistId.encode(bern: &writer)
    }
}

struct App_Artist: Hashable, Sendable {
    var id: Int64
    var name: String
    var picture: App_MediaSource
    var detail: String
}

extension App_Artist: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), name: try String(bern: &reader), picture: try App_MediaSource(bern: &reader), detail: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        name.encode(bern: &writer)
        picture.encode(bern: &writer)
        detail.encode(bern: &writer)
    }
}

struct App_User: Hashable, Sendable {
    var id: Int64
    var nickname: String
    var avatar: App_MediaSource
    var signature: String
}

extension App_User: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), nickname: try String(bern: &reader), avatar: try App_MediaSource(bern: &reader), signature: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        nickname.encode(bern: &writer)
        avatar.encode(bern: &writer)
        signature.encode(bern: &writer)
    }
}

struct App_SavedAccount: Hashable, Sendable {
    var uid: Int64
    var nickname: String
    var avatar: App_MediaSource
    var active: Bool
}

extension App_SavedAccount: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(uid: try Int64(bern: &reader), nickname: try String(bern: &reader), avatar: try App_MediaSource(bern: &reader), active: try Bool(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        uid.encode(bern: &writer)
        nickname.encode(bern: &writer)
        avatar.encode(bern: &writer)
        active.encode(bern: &writer)
    }
}

struct App_Folder: Hashable, Sendable {
    var key: Int64
    var path: String
    var name: String
    var count: Int64
}

extension App_Folder: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(key: try Int64(bern: &reader), path: try String(bern: &reader), name: try String(bern: &reader), count: try Int64(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        key.encode(bern: &writer)
        path.encode(bern: &writer)
        name.encode(bern: &writer)
        count.encode(bern: &writer)
    }
}

struct App_Played: Hashable, Sendable {
    var key: Int64
    var song: App_Song
    var when: String
    var plays: Int64
}

extension App_Played: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(key: try Int64(bern: &reader), song: try App_Song(bern: &reader), when: try String(bern: &reader), plays: try Int64(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        key.encode(bern: &writer)
        song.encode(bern: &writer)
        when.encode(bern: &writer)
        plays.encode(bern: &writer)
    }
}

struct App_Comment: Hashable, Sendable {
    var id: Int64
    var user: String
    var avatar: App_MediaSource
    var content: String
    var likes: String
    var time: String
}

extension App_Comment: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), user: try String(bern: &reader), avatar: try App_MediaSource(bern: &reader), content: try String(bern: &reader), likes: try String(bern: &reader), time: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        user.encode(bern: &writer)
        avatar.encode(bern: &writer)
        content.encode(bern: &writer)
        likes.encode(bern: &writer)
        time.encode(bern: &writer)
    }
}

struct App_Details: Hashable, Sendable {
    var album: String
    var albumCover: App_MediaSource
    var released: String
    var company: String
    var albumDescription: String
    var artist: String
    var artistPicture: App_MediaSource
    var artistDescription: String
}

extension App_Details: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(album: try String(bern: &reader), albumCover: try App_MediaSource(bern: &reader), released: try String(bern: &reader), company: try String(bern: &reader), albumDescription: try String(bern: &reader), artist: try String(bern: &reader), artistPicture: try App_MediaSource(bern: &reader), artistDescription: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        album.encode(bern: &writer)
        albumCover.encode(bern: &writer)
        released.encode(bern: &writer)
        company.encode(bern: &writer)
        albumDescription.encode(bern: &writer)
        artist.encode(bern: &writer)
        artistPicture.encode(bern: &writer)
        artistDescription.encode(bern: &writer)
    }
}

struct App_DesktopLyricStyle: Hashable, Sendable {
    var primarySize: Double
    var secondarySize: Double
    var primaryRgb: Int64
    var secondaryRgb: Int64
    var opacity: Double
    var effect: App_DesktopLyricEffect
}

extension App_DesktopLyricStyle: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(primarySize: try Double(bern: &reader), secondarySize: try Double(bern: &reader), primaryRgb: try Int64(bern: &reader), secondaryRgb: try Int64(bern: &reader), opacity: try Double(bern: &reader), effect: try App_DesktopLyricEffect(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        primarySize.encode(bern: &writer)
        secondarySize.encode(bern: &writer)
        primaryRgb.encode(bern: &writer)
        secondaryRgb.encode(bern: &writer)
        opacity.encode(bern: &writer)
        effect.encode(bern: &writer)
    }
}

struct App_FontOption: Hashable, Sendable {
    var family: String
    var label: String
}

extension App_FontOption: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(family: try String(bern: &reader), label: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        family.encode(bern: &writer)
        label.encode(bern: &writer)
    }
}

struct App_CustomFont: Hashable, Sendable {
    var file: String
    var family: String
    var families: [String]
}

extension App_CustomFont: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(file: try String(bern: &reader), family: try String(bern: &reader), families: try [String](bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        file.encode(bern: &writer)
        family.encode(bern: &writer)
        families.encode(bern: &writer)
    }
}

struct App_RuntimeLogEntry: Hashable, Sendable {
    var seq: Int64
    var time: String
    var level: App_RuntimeLogLevel
    var levelLabel: String
    var source: String
    var target: String
    var message: String
    var rawLine: String
}

extension App_RuntimeLogEntry: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(seq: try Int64(bern: &reader), time: try String(bern: &reader), level: try App_RuntimeLogLevel(bern: &reader), levelLabel: try String(bern: &reader), source: try String(bern: &reader), target: try String(bern: &reader), message: try String(bern: &reader), rawLine: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        seq.encode(bern: &writer)
        time.encode(bern: &writer)
        level.encode(bern: &writer)
        levelLabel.encode(bern: &writer)
        source.encode(bern: &writer)
        target.encode(bern: &writer)
        message.encode(bern: &writer)
        rawLine.encode(bern: &writer)
    }
}

struct App_RuntimeLogSnapshot: Hashable, Sendable {
    var entries: [App_RuntimeLogEntry]
    var latestSeq: Int64
    var dropped: Int64
    var hasEntries: Bool
}

extension App_RuntimeLogSnapshot: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(entries: try [App_RuntimeLogEntry](bern: &reader), latestSeq: try Int64(bern: &reader), dropped: try Int64(bern: &reader), hasEntries: try Bool(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        entries.encode(bern: &writer)
        latestSeq.encode(bern: &writer)
        dropped.encode(bern: &writer)
        hasEntries.encode(bern: &writer)
    }
}

struct App_MiniQueueRow: Hashable, Sendable {
    var index: Int64
    var name: String
    var artists: String
    var duration: String
    var alt: Bool
    var current: Bool
}

extension App_MiniQueueRow: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(index: try Int64(bern: &reader), name: try String(bern: &reader), artists: try String(bern: &reader), duration: try String(bern: &reader), alt: try Bool(bern: &reader), current: try Bool(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        index.encode(bern: &writer)
        name.encode(bern: &writer)
        artists.encode(bern: &writer)
        duration.encode(bern: &writer)
        alt.encode(bern: &writer)
        current.encode(bern: &writer)
    }
}

struct App_LyricMetrics: Hashable, Sendable {
    var desktopCurrent: Int64
    var desktopOther: Int64
    var desktopTrCurrent: Int64
    var desktopTrOther: Int64
    var compactCurrent: Int64
    var compactOther: Int64
    var compactTr: Int64
    var paddingY: Int64
}

extension App_LyricMetrics: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(desktopCurrent: try Int64(bern: &reader), desktopOther: try Int64(bern: &reader), desktopTrCurrent: try Int64(bern: &reader), desktopTrOther: try Int64(bern: &reader), compactCurrent: try Int64(bern: &reader), compactOther: try Int64(bern: &reader), compactTr: try Int64(bern: &reader), paddingY: try Int64(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        desktopCurrent.encode(bern: &writer)
        desktopOther.encode(bern: &writer)
        desktopTrCurrent.encode(bern: &writer)
        desktopTrOther.encode(bern: &writer)
        compactCurrent.encode(bern: &writer)
        compactOther.encode(bern: &writer)
        compactTr.encode(bern: &writer)
        paddingY.encode(bern: &writer)
    }
}

struct App_Playlist: Hashable, Sendable {
    var id: Int64
    var name: String
    var cover: App_MediaSource
    var detail: String
    var owned: Bool
    var liked: Bool
}

extension App_Playlist: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), name: try String(bern: &reader), cover: try App_MediaSource(bern: &reader), detail: try String(bern: &reader), owned: try Bool(bern: &reader), liked: try Bool(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        name.encode(bern: &writer)
        cover.encode(bern: &writer)
        detail.encode(bern: &writer)
        owned.encode(bern: &writer)
        liked.encode(bern: &writer)
    }
}

struct App_LyricLine: Hashable, Sendable {
    var key: Int64
    var time: Double
    var text: String
    var translation: String
    var translated: Bool
    var current: Bool
    var wordPath: String
    var ruby: String
    var blur: Double
}

extension App_LyricLine: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(key: try Int64(bern: &reader), time: try Double(bern: &reader), text: try String(bern: &reader), translation: try String(bern: &reader), translated: try Bool(bern: &reader), current: try Bool(bern: &reader), wordPath: try String(bern: &reader), ruby: try String(bern: &reader), blur: try Double(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        key.encode(bern: &writer)
        time.encode(bern: &writer)
        text.encode(bern: &writer)
        translation.encode(bern: &writer)
        translated.encode(bern: &writer)
        current.encode(bern: &writer)
        wordPath.encode(bern: &writer)
        ruby.encode(bern: &writer)
        blur.encode(bern: &writer)
    }
}

struct App_Profile: Hashable, Sendable {
    var id: Int64
    var signature: String
    var level: Int64
    var songs: String
    var hours: String
    var years: String
    var follows: String
    var fans: String
    var events: String
    var ownPlaylists: String
    var savedPlaylists: String
    var artists: String
    var levelSongs: String
    var levelGoal: String
    var levelProgress: Double
    var vipBadge: App_MediaSource
    var vipUntil: String
}

extension App_Profile: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), signature: try String(bern: &reader), level: try Int64(bern: &reader), songs: try String(bern: &reader), hours: try String(bern: &reader), years: try String(bern: &reader), follows: try String(bern: &reader), fans: try String(bern: &reader), events: try String(bern: &reader), ownPlaylists: try String(bern: &reader), savedPlaylists: try String(bern: &reader), artists: try String(bern: &reader), levelSongs: try String(bern: &reader), levelGoal: try String(bern: &reader), levelProgress: try Double(bern: &reader), vipBadge: try App_MediaSource(bern: &reader), vipUntil: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        signature.encode(bern: &writer)
        level.encode(bern: &writer)
        songs.encode(bern: &writer)
        hours.encode(bern: &writer)
        years.encode(bern: &writer)
        follows.encode(bern: &writer)
        fans.encode(bern: &writer)
        events.encode(bern: &writer)
        ownPlaylists.encode(bern: &writer)
        savedPlaylists.encode(bern: &writer)
        artists.encode(bern: &writer)
        levelSongs.encode(bern: &writer)
        levelGoal.encode(bern: &writer)
        levelProgress.encode(bern: &writer)
        vipBadge.encode(bern: &writer)
        vipUntil.encode(bern: &writer)
    }
}

struct App_ListenYear: Hashable, Sendable {
    var year: Int64
    var name: String
    var hours: String
    var share: Double
    var hasReport: Bool
}

extension App_ListenYear: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(year: try Int64(bern: &reader), name: try String(bern: &reader), hours: try String(bern: &reader), share: try Double(bern: &reader), hasReport: try Bool(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        year.encode(bern: &writer)
        name.encode(bern: &writer)
        hours.encode(bern: &writer)
        share.encode(bern: &writer)
        hasReport.encode(bern: &writer)
    }
}

struct App_Medal: Hashable, Sendable {
    var id: Int64
    var name: String
    var picture: App_MediaSource
}

extension App_Medal: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), name: try String(bern: &reader), picture: try App_MediaSource(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        name.encode(bern: &writer)
        picture.encode(bern: &writer)
    }
}

struct App_TogetherUser: Hashable, Sendable {
    var id: Int64
    var name: String
    var avatar: App_MediaSource
}

extension App_TogetherUser: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), name: try String(bern: &reader), avatar: try App_MediaSource(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        name.encode(bern: &writer)
        avatar.encode(bern: &writer)
    }
}

struct App_Download: Hashable, Sendable {
    var id: Int64
    var name: String
    var artists: String
    var progress: Double
}

extension App_Download: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try Int64(bern: &reader), name: try String(bern: &reader), artists: try String(bern: &reader), progress: try Double(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        name.encode(bern: &writer)
        artists.encode(bern: &writer)
        progress.encode(bern: &writer)
    }
}

struct App_KeyBindings: Hashable, Sendable {
    var playPause: String
    var previousSong: String
    var nextSong: String
    var volumeUp: String
    var volumeDown: String
    var mute: String
    var nextMode: String
    var toggleLike: String
    var desktopLyrics: String
    var miniWindow: String
    var lyricLarger: String
    var lyricSmaller: String
    var lyricReset: String
}

extension App_KeyBindings: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(playPause: try String(bern: &reader), previousSong: try String(bern: &reader), nextSong: try String(bern: &reader), volumeUp: try String(bern: &reader), volumeDown: try String(bern: &reader), mute: try String(bern: &reader), nextMode: try String(bern: &reader), toggleLike: try String(bern: &reader), desktopLyrics: try String(bern: &reader), miniWindow: try String(bern: &reader), lyricLarger: try String(bern: &reader), lyricSmaller: try String(bern: &reader), lyricReset: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        playPause.encode(bern: &writer)
        previousSong.encode(bern: &writer)
        nextSong.encode(bern: &writer)
        volumeUp.encode(bern: &writer)
        volumeDown.encode(bern: &writer)
        mute.encode(bern: &writer)
        nextMode.encode(bern: &writer)
        toggleLike.encode(bern: &writer)
        desktopLyrics.encode(bern: &writer)
        miniWindow.encode(bern: &writer)
        lyricLarger.encode(bern: &writer)
        lyricSmaller.encode(bern: &writer)
        lyricReset.encode(bern: &writer)
    }
}

struct App_GlobalKeyBindings: Hashable, Sendable {
    var playPause: String
    var previousSong: String
    var nextSong: String
    var volumeUp: String
    var volumeDown: String
    var mute: String
    var nextMode: String
    var toggleLike: String
    var desktopLyrics: String
    var miniWindow: String
}

extension App_GlobalKeyBindings: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(playPause: try String(bern: &reader), previousSong: try String(bern: &reader), nextSong: try String(bern: &reader), volumeUp: try String(bern: &reader), volumeDown: try String(bern: &reader), mute: try String(bern: &reader), nextMode: try String(bern: &reader), toggleLike: try String(bern: &reader), desktopLyrics: try String(bern: &reader), miniWindow: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        playPause.encode(bern: &writer)
        previousSong.encode(bern: &writer)
        nextSong.encode(bern: &writer)
        volumeUp.encode(bern: &writer)
        volumeDown.encode(bern: &writer)
        mute.encode(bern: &writer)
        nextMode.encode(bern: &writer)
        toggleLike.encode(bern: &writer)
        desktopLyrics.encode(bern: &writer)
        miniWindow.encode(bern: &writer)
    }
}

struct App_SearchWord: Hashable, Sendable {
    var key: Int64
    var rank: Int64
    var word: String
    var note: String
    var top: Bool
}

extension App_SearchWord: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(key: try Int64(bern: &reader), rank: try Int64(bern: &reader), word: try String(bern: &reader), note: try String(bern: &reader), top: try Bool(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        key.encode(bern: &writer)
        rank.encode(bern: &writer)
        word.encode(bern: &writer)
        note.encode(bern: &writer)
        top.encode(bern: &writer)
    }
}

struct App_SoundOutput: Hashable, Sendable {
    var id: String
    var name: String
}

extension App_SoundOutput: BernCodable {
    init(bern reader: inout BernReader) throws {
        self.init(id: try String(bern: &reader), name: try String(bern: &reader))
    }

    func encode(bern writer: inout BernWriter) {
        id.encode(bern: &writer)
        name.encode(bern: &writer)
    }
}
