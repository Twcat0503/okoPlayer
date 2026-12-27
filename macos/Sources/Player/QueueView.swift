import SwiftUI

/// What is queued, in the bar's popover and on the playing page.
struct QueueView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: tr("queue_list.0.0.0.content"))
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if engine.module_enji_playNextCount > 0 {
                    Button(tr("oko.clearPlayNext")) { engine.enjiClearPlayNext(from: window) }
                        .okoGlassButton()
                        .controlSize(.small)
                }
            }
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(engine.module_enji_queue, id: \.index) { song in
                            row(song)
                        }
                    }
                }
                .onAppear { proxy.scrollTo(engine.module_enji_queueAt, anchor: .center) }
            }
        }
    }

    private func row(_ song: App_Song) -> some View {
        let current = song.index == engine.module_enji_queueAt
        return Button {
            engine.enjiPlayQueued(song.index, from: window)
        } label: {
            HStack(spacing: OkoLayout.Space.sm) {
                CoverView(url: song.cover.url, side: 32, corner: OkoLayout.Radius.sm)
                VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                    Text(verbatim: BernText.text(song.name))
                        .fontWeight(current ? .semibold : .regular)
                        .foregroundStyle(current ? Color.okoAccent : .primary)
                    Text(verbatim: BernText.text(song.artists)).font(.caption).foregroundStyle(.secondary)
                }
                .lineLimit(1)
                Spacer(minLength: 0)
                if current {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundStyle(Color.okoAccent)
                        .accessibilityLabel(tr("oko.playingNow"))
                }
                Text(verbatim: song.duration).font(.caption).monospacedDigit().foregroundStyle(.secondary)
            }
            .padding(.horizontal, OkoLayout.Space.xs)
            .padding(.vertical, OkoLayout.Space.xxs)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(tr("queue_song_row.0.else.0.1.0.label"), systemImage: "square.on.square") {
                engine.enjiCopyText(.songName, song.name, from: window)
            }
            .disabled(song.name.isEmpty)
            Button(tr("queue_song_row.0.else.0.1.1.label"), systemImage: "square.on.square") {
                engine.enjiCopyText(.artistName, song.artists, from: window)
            }
            .disabled(song.artists.isEmpty)
            Divider()
            Button(tr("queue_song_row.0.else.0.1.3.label"), systemImage: "trash", role: .destructive) {
                engine.enjiRemoveFromQueue(song.index, from: window)
            }
            .disabled(current)
        }
    }
}
