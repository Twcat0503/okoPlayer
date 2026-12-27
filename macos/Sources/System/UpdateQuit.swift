import AppKit
import Observation

/// Ends the app when the installer of a newer version waits for it, with or
/// without a window open.
@MainActor
enum UpdateQuit {
    private static var started = false

    /// Follows the engine. Call once.
    static func start() {
        guard !started else { return }
        started = true
        Task {
            let changes = Observations { BernEngine.shared.module_enji_updateQuit }
            for await quit in changes where quit {
                // AppKit refuses to terminate under a sheet, and the update
                // sheet may still be on its way out.
                for window in NSApplication.shared.windows {
                    window.preventsApplicationTerminationWhenModal = false
                }
                // From the run loop: a quit that waits for an answer would
                // otherwise hold up the main actor inside this task.
                NSApplication.shared.perform(#selector(NSApplication.terminate(_:)), with: nil, afterDelay: 0)
                return
            }
        }
    }
}
