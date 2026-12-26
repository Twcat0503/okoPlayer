import AppKit
import Observation
import UserNotifications

/// A quiet notification when the song changes while the app is not in front.
/// Off until the user turns it on.
@MainActor
@Observable
final class SongNotifier: NSObject {
    static let shared = SongNotifier()

    private static let choiceKey = "oko.notifySongChange"
    /// One identifier, so that each notification replaces the last.
    private nonisolated static let identifier = "oko.song"

    private(set) var isEnabled = false
    /// The system does not allow notifications from this app.
    private(set) var denied = false

    /// The last song that played, and the one left from last time.
    @ObservationIgnored private var previous: String?
    @ObservationIgnored private var restored: String?
    @ObservationIgnored private var seen = false
    @ObservationIgnored private var started = false

    private struct Playback: Sendable {
        let song: App_Song?
        let playing: Bool
        let buffering: Bool
    }

    /// The notification center needs a real app bundle, and sample mode and
    /// previews leave the user's settings alone.
    private var available: Bool {
        #if DEBUG
        if OkoSample.enabled { return false }
        #endif
        return ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1"
            && Bundle.main.bundleIdentifier != nil
            && Bundle.main.bundleURL.pathExtension == "app"
    }

    /// Follows the engine's current song. Call once, before the application
    /// finishes launching, so that a click on a notification arrives.
    func start() {
        guard available, !started else { return }
        started = true
        isEnabled = UserDefaults.standard.bool(forKey: Self.choiceKey)
        UNUserNotificationCenter.current().delegate = self
        NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
            Task { @MainActor in await SongNotifier.shared.refresh() }
        }
        Task {
            await refresh()
        }
        Task {
            let changes = Observations {
                let engine = BernEngine.shared
                return Playback(song: engine.module_enji_current, playing: engine.module_enji_playing, buffering: engine.module_enji_buffering)
            }
            for await now in changes {
                consider(now)
            }
        }
    }

    /// Takes in a permission changed in System Settings.
    func refresh() async {
        guard available else { return }
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        if status == .denied, isEnabled {
            isEnabled = false
            denied = true
            UserDefaults.standard.set(false, forKey: Self.choiceKey)
        } else if status == .authorized {
            denied = false
        }
    }

    /// Turning it on asks for permission; refused, it goes back off.
    func set(_ on: Bool) async {
        guard available else { return }
        isEnabled = on
        guard on else {
            UserDefaults.standard.set(false, forKey: Self.choiceKey)
            UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [Self.identifier])
            return
        }
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert])) ?? false
        // Turned off again while the system was asking.
        guard isEnabled else { return }
        isEnabled = granted
        denied = !granted
        UserDefaults.standard.set(granted, forKey: Self.choiceKey)
    }

    /// Whether the song playing now is to be announced.
    nonisolated static func shouldNotify(enabled: Bool, appActive: Bool, playing: Bool, song: String?, previous: String?, restored: String?) -> Bool {
        guard enabled, !appActive, playing, let song else { return false }
        return song != previous && song != restored
    }

    /// A song of NetEase by its id, which stays when a download gives it a
    /// file; any other by its file.
    private static func key(_ song: App_Song) -> String {
        song.id > 0 ? String(song.id) : "\(song.id) \(song.file)"
    }

    private func consider(_ now: Playback) {
        guard let song = now.song else { return }
        let key = Self.key(song)
        // The song left last time arrives standing still.
        if !seen {
            seen = true
            if !now.playing && !now.buffering { restored = key }
        }
        guard now.playing else { return }
        let notify = Self.shouldNotify(enabled: isEnabled, appActive: NSApp.isActive, playing: now.playing, song: key, previous: previous, restored: restored)
        previous = key
        if key != restored { restored = nil }
        if notify {
            Task { await post(song, key: key) }
        }
    }

    private func post(_ song: App_Song, key: String) async {
        let content = UNMutableNotificationContent()
        content.title = song.name
        content.body = song.artists
        content.interruptionLevel = .passive
        content.sound = nil
        if let cover = await cover(of: song) {
            content.attachments = [cover]
        }
        // Another song, the app in front or the switch off since.
        guard previous == key, isEnabled, !NSApp.isActive else { return }
        let request = UNNotificationRequest(identifier: Self.identifier, content: content, trigger: nil)
        try? await UNUserNotificationCenter.current().add(request)
    }

    /// The song's picture, only if it is on this device already.
    private func cover(of song: App_Song) async -> UNNotificationAttachment? {
        for url in [song.artwork.url, song.cover.url] where !url.isEmpty {
            if let data = await BernPictures.shared.atHand(url) {
                return await Self.attachment(data)
            }
        }
        return nil
    }

    /// The system moves the file it is given into its own store.
    @concurrent
    private nonisolated static func attachment(_ data: Data) async -> UNNotificationAttachment? {
        let kind = data.starts(with: [0x89, 0x50, 0x4E, 0x47]) ? "png" : "jpg"
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("oko-cover-\(UUID().uuidString).\(kind)")
        do {
            try data.write(to: file)
            return try UNNotificationAttachment(identifier: "cover", url: file)
        } catch {
            try? FileManager.default.removeItem(at: file)
            return nil
        }
    }
}

extension SongNotifier: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let clicked = response.notification.request.identifier == Self.identifier
            && response.actionIdentifier == UNNotificationDefaultActionIdentifier
        completionHandler()
        guard clicked else { return }
        Task { @MainActor in
            NSApp.activate()
            BernStatusArea.open("main")
        }
    }
}
