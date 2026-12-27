import SwiftUI

/// Songs downloading now and the downloaded files of the local library.
struct DownloadsPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    var body: some View {
        let songs = engine.module_enji_local.filter(\.downloaded)
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
                HStack(spacing: OkoLayout.Space.sm) {
                    Text(verbatim: tr("oko.downloads"))
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                }
                if engine.module_enji_hasDownloads {
                    active
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)

            if !songs.isEmpty {
                SongTable(songs: songs, source: .local)
            } else if !engine.module_enji_hasDownloads {
                ContentUnavailableView {
                    Label(tr("oko.downloads.empty"), systemImage: "arrow.down.to.line")
                } description: {
                    Text(verbatim: tr("oko.downloads.emptyNote"))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Spacer(minLength: 0)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .onAppear { engine.enjiEnsureLocal(false, from: window) }
    }

    private var active: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.xs) {
            Text(verbatim: tr("local_page.0.else.0.0.3.if0.0.0.content")).font(.headline)
            ForEach(engine.module_enji_downloads, id: \.id) { download in
                HStack(spacing: OkoLayout.Space.sm) {
                    VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                        Text(verbatim: BernText.text(download.name))
                        Text(verbatim: BernText.text(download.artists)).font(.caption).foregroundStyle(.secondary)
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    ProgressView(value: min(max(download.progress, 0), 1))
                        .frame(width: 200)
                        .accessibilityLabel(tr("local_page.0.else.0.0.3.if0.0.1.0.2.0.label"))
                }
            }
        }
    }
}
