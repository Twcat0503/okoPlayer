import Foundation
import Observation

/// The limit and contents of the pictures kept on disk, for the settings.
@MainActor
@Observable
final class PictureCacheSettings {
    static let shared = PictureCacheSettings()

    /// The limits offered, in megabytes.
    nonisolated static let choices = [128, 256, 512, 1024]
    private nonisolated static let defaultLimitMB = 256
    private nonisolated static let key = "oko.cacheLimitMB"

    /// The limit kept, read by the cache from any thread.
    nonisolated static var storedLimitMB: Int {
        let kept = UserDefaults.standard.integer(forKey: key)
        return choices.contains(kept) ? kept : defaultLimitMB
    }

    private(set) var limitMB = PictureCacheSettings.storedLimitMB

    private init() {}

    /// Keeps a new limit; a lower one removes the oldest pictures at once.
    func setLimit(_ megabytes: Int) async {
        guard Self.choices.contains(megabytes), megabytes != limitMB else { return }
        let lowered = megabytes < limitMB
        limitMB = megabytes
        UserDefaults.standard.set(megabytes, forKey: Self.key)
        if lowered {
            await BernPictures.trimDisk()
        }
    }

    /// The bytes the pictures take on disk.
    func size() async -> Int {
        await BernPictures.diskSize()
    }

    /// Removes every picture kept on disk.
    func clear() async {
        await BernPictures.clearDisk()
    }
}
