// The Swift end of the floating windows' C interface.

import CoreGraphics
import Foundation
import Observation
import os

/// A control of the desktop lyrics, named as the engine knows it.
enum FloatingControl: String, Sendable {
    case previous, toggle, next, translation, style, lock, close
}

/// Called by the engine on any thread. The bytes are copied at once; the main
/// queue keeps the messages in order.
private let floatingListener: OkoFloatListener = { bytes, length in
    guard let bytes else { return }
    let data = Data(bytes: bytes, count: length)
    DispatchQueue.main.async {
        MainActor.assumeIsolated { FloatingEngine.shared.receive(data) }
    }
}

/// What the engine shows in the floating windows, and the way back to it.
@MainActor
@Observable
final class FloatingEngine {
    static let shared = FloatingEngine()

    private(set) var look = FloatingLook()
    private(set) var miniSize = FloatingMiniSize.medium
    /// Nil while the desktop lyrics are off.
    private(set) var lyrics: FloatingLyrics?
    /// Set by whoever shows the card with the lyrics' style: they stay for it.
    var styleCardOpen = false
    /// The lyrics with their controls on the screen, for the style card to
    /// stand by; nil while they do not show. Set by the lyrics' panel.
    var lyricsFrame: CGRect?
    /// The mini window card on the screen, for the queue card to stand by;
    /// nil while the mini window is closed.
    var miniFrame: CGRect?

    @ObservationIgnored private var listening = false
    @ObservationIgnored private let log = Logger(subsystem: "io.github.twcat0503.okoplayer", category: "floating")

    /// Hear the engine from now on. Call once, after the engine started.
    func start() {
        guard !listening else { return }
        listening = true
        BernHost.shared.registerCustomWindow(
            id: "lyrics_style",
            open: { LyricsStyleCardController.shared.open() },
            close: { LyricsStyleCardController.shared.close() })
        BernHost.shared.registerCustomWindow(
            id: "mini_card",
            open: { MiniCardController.shared.open() },
            close: { MiniCardController.shared.close() })
        BernHost.shared.registerCustomWindow(
            id: "mini_queue",
            open: { MiniQueueCardController.shared.open() },
            close: { MiniQueueCardController.shared.close() })
        LyricsController.shared.start()
        oko_float_listen(floatingListener)
    }

    func press(_ control: FloatingControl) {
        guard listening else { return }
        Array(control.rawValue.utf8).withUnsafeBufferPointer { oko_float_press($0.baseAddress, $0.count) }
    }

    /// The person dragged the mini window to this size.
    func miniSized(_ size: FloatingMiniSize) {
        miniSize = size
        guard listening else { return }
        switch size {
        case .small: oko_float_mini_sized(0)
        case .medium: oko_float_mini_sized(1)
        case .large: oko_float_mini_sized(2)
        }
    }

    func receive(_ data: Data) {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            apply(try decoder.decode(FloatingMessage.self, from: data))
        } catch {
            // The error names keys and kinds, never the words of a song.
            log.error("unreadable floating message: \(String(describing: error), privacy: .public)")
        }
    }

    func apply(_ message: FloatingMessage) {
        switch message {
        case .show(let next): lyrics = next
        case .hide: lyrics = nil
        case .look(let next): look = next
        case .miniSize(let next): miniSize = next
        }
    }
}
