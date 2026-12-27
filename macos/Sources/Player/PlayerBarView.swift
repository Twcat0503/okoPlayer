import SwiftUI

/// The glass capsule floating over the pages.
struct FloatingPlayerBar: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_MainDraft.self) private var main

    var body: some View {
        HStack(spacing: OkoLayout.Space.md) {
            TransportControls()
            song
            HStack(spacing: OkoLayout.Space.xs) {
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
                        .padding(OkoLayout.Space.sm)
                        .frame(width: 380, height: 460)
                }
                VolumeControl(width: 68)
            }
        }
        .padding(.horizontal, OkoLayout.Space.xl)
        .padding(.vertical, OkoLayout.Space.xs)
        // Tinted toward the window's color, so that text holds over saturated artwork.
        .glassEffect(.regular.tint(Color(nsColor: .windowBackgroundColor).opacity(0.6)), in: .capsule)
        .accessibilityElement(children: .contain)
    }

    /// Secondary text on the glass, which the vibrant `.secondary` washes out.
    private var detail: Color { .primary.opacity(0.8) }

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
            VStack(spacing: OkoLayout.Space.xxxs) {
                HStack(spacing: OkoLayout.Space.xs) {
                    Text(verbatim: BernText.text(current.name)).fontWeight(.semibold)
                    Text(verbatim: BernText.text(current.artists)).foregroundStyle(detail)
                    Spacer(minLength: 0)
                    badge
                }
                .font(.callout)
                .lineLimit(1)
                HStack(spacing: OkoLayout.Space.xs) {
                    ElapsedText()
                    SeekSlider()
                    RemainingText()
                }
                .font(.caption)
                .foregroundStyle(detail)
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
                .foregroundStyle(detail)
                .padding(.horizontal, OkoLayout.Space.xs)
                .padding(.vertical, OkoLayout.Space.xxxs)
                .background(.fill.tertiary, in: .capsule)
                .help(engine.module_enji_format)
        }
    }
}
