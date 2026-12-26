import SwiftUI

/// The glass capsule floating over the pages.
struct FloatingPlayerBar: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_MainDraft.self) private var main

    var body: some View {
        HStack(spacing: 16) {
            TransportControls()
            song
            HStack(spacing: 8) {
                LikeControl()
                IconButton(title: tr("now_playing.0.0.then.3.0.4.3.if0.0.label"), systemImage: "quote.bubble") {
                    main.now = true
                }
                .disabled(engine.module_enji_current == nil)
                IconButton(title: tr("player_bar.0.0.5.label"), systemImage: "list.bullet") {
                    main.barQueueOpen.toggle()
                }
                .popover(isPresented: Binding(get: { main.barQueueOpen }, set: { main.barQueueOpen = $0 }), arrowEdge: .top) {
                    QueueView()
                        .padding(12)
                        .frame(width: 380, height: 460)
                }
                VolumeControl(width: 68)
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 9)
        .glassEffect(.regular, in: .capsule)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var song: some View {
        if let current = engine.module_enji_current {
            Button {
                main.now = true
            } label: {
                CoverView(url: current.cover.url, side: 40, corner: 6)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(BernText.format("player_bar.0.1.0.then.0.label", ["name": BernText.arg(current.name)]))
            .help(BernText.format("player_bar.0.1.0.then.0.label", ["name": BernText.arg(current.name)]))
            VStack(spacing: 1) {
                HStack(spacing: 8) {
                    Text(verbatim: BernText.text(current.name)).fontWeight(.semibold)
                    Text(verbatim: BernText.text(current.artists)).foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                    badge
                }
                .font(.callout)
                .lineLimit(1)
                HStack(spacing: 8) {
                    ElapsedText()
                    SeekSlider()
                    RemainingText()
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .frame(minWidth: 150, maxWidth: .infinity)
        } else {
            CoverView(url: "", side: 40, corner: 6)
            Text(verbatim: tr("player_bar.0.1.1.0.0.else.0.content"))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder private var badge: some View {
        if let text = engine.module_enji_preview ? tr("player_bar.0.1.1.0.0.then.0.2.if0.0.content") : SongQuality.label(engine.module_enji_format) {
            Text(verbatim: text)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 1)
                .background(.fill.tertiary, in: .capsule)
                .help(engine.module_enji_format)
        }
    }
}
