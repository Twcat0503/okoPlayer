import SwiftUI

/// The newer release found on GitHub, over the Settings window.
struct UpdateSheet: View {
    @Environment(BernEngine.self) private var engine
    @State private var notesHeight: CGFloat = 0

    private var window: BernWindowContext { settingsWindowContext() }

    private var isBusy: Bool { engine.module_enji_updateDownloading || engine.module_enji_updateInstalling }

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.md) {
            VStack(alignment: .leading, spacing: OkoLayout.Space.xxs) {
                wrapped(BernText.format("oko.update.title", ["version": BernText.arg(engine.module_enji_updateVersion)]))
                    .font(.headline)
                wrapped(BernText.format("oko.update.current", ["current": BernText.arg(appVersion)]))
                    .foregroundStyle(.secondary)
            }

            if !engine.module_enji_updateNotes.isEmpty {
                notes
            }

            if !engine.module_enji_updateError.isEmpty {
                Label {
                    wrapped(BernText.text(engine.module_enji_updateError))
                } icon: {
                    Image(systemName: "exclamationmark.triangle")
                }
                .font(.caption)
                .foregroundStyle(.red)
            }

            progress

            footnotes

            buttons
        }
        .padding(OkoLayout.Space.xl)
        .frame(width: 460)
    }

    /// As tall as the notes, up to where they start to scroll.
    private var notes: some View {
        ScrollView {
            wrapped(engine.module_enji_updateNotes)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { notesHeight = $0 }
        }
        .frame(height: min(notesHeight, 220))
    }

    @ViewBuilder private var progress: some View {
        if engine.module_enji_updateDownloading {
            let percent = engine.module_enji_updateProgress.formatted(.percent.precision(.fractionLength(0)).locale(appLocale))
            HStack(spacing: OkoLayout.Space.xs) {
                ProgressView(value: min(max(engine.module_enji_updateProgress, 0), 1))
                    .accessibilityLabel(tr("oko.update.progress"))
                    .accessibilityValue(percent)
                Text(verbatim: percent)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        } else if engine.module_enji_updateInstalling {
            HStack(spacing: OkoLayout.Space.xs) {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityLabel(tr("oko.update.preparing"))
                Text(verbatim: tr("oko.update.preparing"))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
    }

    /// What the restart does, and what macOS may ask after it.
    @ViewBuilder private var footnotes: some View {
        if engine.module_enji_updateReady || engine.module_enji_updateInstallable {
            VStack(alignment: .leading, spacing: OkoLayout.Space.xxs) {
                wrapped(tr(engine.module_enji_updateReady ? "oko.update.readyNote" : "oko.update.installNote"))
                wrapped(tr("oko.update.keychainNote"))
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
    }

    private var buttons: some View {
        HStack(spacing: OkoLayout.Space.xs) {
            Spacer()
            // A download goes on in the background.
            Button(tr("oko.update.later")) {
                engine.enjiDismissUpdateModal(from: window)
            }
            .keyboardShortcut(.cancelAction)

            if engine.module_enji_updateDownloading {
                Button(tr("oko.update.cancel")) {
                    engine.enjiCancelUpdate(from: window)
                }
            }

            if engine.module_enji_updateReady {
                primary("oko.update.restartAndUpdate") { engine.enjiRestartUpdate(from: window) }
            } else if !isBusy {
                if engine.module_enji_updateInstallable {
                    primary("oko.update.install") { engine.enjiInstallUpdate(from: window) }
                } else if engine.module_enji_githubLinkSupported {
                    primary("oko.update.github") { engine.enjiOpenUpdateRelease(from: window) }
                }
            }
        }
    }

    private func primary(_ titleKey: String, action: @escaping () -> Void) -> some View {
        Button(tr(titleKey), action: action)
            .buttonStyle(.borderedProminent)
            .keyboardShortcut(.defaultAction)
    }

    /// Plain text that takes as many lines as it needs.
    private func wrapped(_ text: String) -> some View {
        Text(verbatim: text)
            .fixedSize(horizontal: false, vertical: true)
    }
}
