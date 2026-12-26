// View component: mini_playlist_drawer
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_playlist_drawer` component.
struct AppView_mini_playlist_drawer: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MiniDraft.self) private var session_MiniDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            SwiftUI.Divider()
            if bernEngine.module_enji_miniHasQueue {
                SwiftUI.ScrollView(.vertical) {
                    SwiftUI.Group {
                        SwiftUI.LazyVStack(alignment: .leading, spacing: 0.0) {
                            SwiftUI.ForEach(bernEngine.module_enji_miniQueue, id: \.index) { row in
                                SwiftUI.Group {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiPlayQueued(row.index, from: bernWindow)
                                    }) {
                                        BernLayers(alignment: .center, height: 30.0, fillsWidth: true) {
                                            if row.current {
                                                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                                                    let _ = (v0, v1)
                                                    BernDraw.shape(&context, "rect", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 8.0, fill: .role("accent"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.18)
                                                }
                                                .frame(width: nil, height: nil).frame(maxWidth: .infinity, maxHeight: .infinity)
                                                .accessibilityHidden(true)
                                                .bernFillsLayers()
                                            } else if row.alt {
                                                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                                                    let _ = (v0, v1)
                                                    BernDraw.shape(&context, "rect", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 8.0, fill: .role("fill.subtle"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.42)
                                                }
                                                .frame(width: nil, height: nil).frame(maxWidth: .infinity, maxHeight: .infinity)
                                                .accessibilityHidden(true)
                                                .bernFillsLayers()
                                            }
                                            BernRow(alignment: .center, spacing: 0.0, fillsHeight: true) {
                                                SwiftUI.VStack(alignment: .center) {
                                                    if row.current {
                                                        SwiftUI.Label(BernText.string("mini_playlist_drawer.0.1.if0.0.0.0.0.0.1.0.0.if0.0.title"), systemImage: "play.fill")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 8.0))
                                                        .foregroundStyle(BernColor.role("accent").color)
                                                    }
                                                }
                                                .frame(width: 22.0, height: nil, alignment: .top)
                                                SwiftUI.Group {
                                                    BernRow(alignment: .center, spacing: 6.0) {
                                                        SwiftUI.Text(verbatim: BernText.text(row.name))
                                                        .bernFont(style: "body", size: 12.0, family: bernEngine.module_enji_trackFont)
                                                        .bold(row.current)
                                                        .lineLimit(1)
                                                        .truncationMode(.tail)
                                                        if (row.artists) != ("") {
                                                            SwiftUI.Text(verbatim: BernText.text(row.artists))
                                                            .bernFont(style: "body", size: 11.0, family: bernEngine.module_enji_trackFont)
                                                            .lineLimit(1)
                                                            .truncationMode(.tail)
                                                            .foregroundStyle(.secondary)
                                                        }
                                                    }
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                SwiftUI.VStack(alignment: .trailing) {
                                                    SwiftUI.Text(verbatim: BernText.text(row.duration))
                                                    .bernFont(style: "body", size: 11.0)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    .foregroundStyle(.tertiary)
                                                }
                                                .padding(.horizontal, 10.0)
                                                .frame(width: 46.0, height: nil, alignment: .topTrailing)
                                            }
                                            .frame(width: nil, height: 30.0, alignment: .leading)
                                        }
                                        .frame(width: nil, height: 30.0)
                                        .frame(maxWidth: .infinity)
                                    }
                                    .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonMiniRow))
                                    .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(row.name)))
                                    .bernControl("mini_playlist_drawer.mini_win_queue_row", role: "button", label: BernText.text(row.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlayQueued(row.index, from: bernWindow) }))
                                }
                                .bernItemKey(row.index)
                                .bernScrollItem(row.index)
                            }
                        }
                    }
                    .scrollTargetLayout()
                    .coordinateSpace(.named(bernScrollContentOriginSpace))
                }
                .bernScrollPosition(SwiftUI.Binding(get: { session_MiniDraft.queuePos }, set: { session_MiniDraft.queuePos = $0 }), anchor: UnitPoint(x: 0.5, y: 0.33), motion: BernMotion(period: 0.45, damping: 1.0))
            } else {
                SwiftUI.ZStack(alignment: .center) {
                    SwiftUI.Text(verbatim: BernText.string("mini_playlist_drawer.0.1.else.0.0.content"))
                    .bernFont(style: "body", size: 12.0)
                    .foregroundStyle(.secondary)
                }
                .frame(width: nil, height: 299.0)
            }
        }
        .frame(width: nil, height: 300.0, alignment: .topLeading)
    }
}

