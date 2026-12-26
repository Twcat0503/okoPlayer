// View component: sign_in_picture
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `sign_in_picture` component.
struct AppView_sign_in_picture: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            SwiftUI.VStack(alignment: .leading) {
                SwiftUI.Group {
                    switch bernEngine.module_enji_login {
                        case .waiting:
                            BernImage(url: (bernEngine.module_enji_qr).url, label: BernText.string("sign_in_picture.0.0.0.arm0.0.label"), width: Double(Int64(200)), height: Double(Int64(200)), fit: .contain, aspect: nil, oneSize: true)
                            .bernTransition(insertion: AnyTransition.opacity, insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.fade)
                        case .scanned:
                            SwiftUI.VStack(alignment: .center, spacing: Double(Int64(10))) {
                                SwiftUI.Spacer(minLength: 0)
                                BernImage(url: (bernEngine.module_enji_scannerAvatar).url, label: nil, width: Double(Int64(76)), height: Double(Int64(76)), fit: .cover, aspect: nil, oneSize: true)
                                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: Double(Int64(38)), style: .continuous))
                                SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_scanner))
                                .bernFont(style: "headline")
                                .lineLimit(1)
                                .truncationMode(.tail)
                                SwiftUI.Text(verbatim: BernText.string("sign_in_picture.0.0.0.arm1.0.3.content"))
                                .bernFont(style: "caption")
                                .foregroundStyle(.secondary)
                                SwiftUI.Spacer(minLength: 0)
                            }
                            .frame(width: Double(Int64(200)), height: Double(Int64(200)), alignment: .top)
                            .bernTransition(insertion: AnyTransition.scale(scale: 0.8).combined(with: .opacity), insertionMotion: BernMotion(period: 0.5, damping: 0.62), removal: nil, removalMotion: nil, appear: BernAppear.pop(0.8))
                        case .expired:
                            SwiftUI.ZStack(alignment: .center) {
                                BernImage(url: (bernEngine.module_enji_qr).url, label: nil, width: Double(Int64(200)), height: Double(Int64(200)), fit: .contain, aspect: nil, oneSize: true, decodeMax: 160.0, blur: 10.0)
                                SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                    SwiftUI.Text(verbatim: BernText.string("sign_in_picture.0.0.0.arm2.0.1.0.else.0.content"))
                                    .bernFont(style: "headline")
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiSignIn(from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("sign_in_picture.0.0.0.arm2.0.1.1.label"), systemImage: "arrow.clockwise")
                                    }
                                    .bernButtonLook(.prominent)
                                    .bernControl("sign_in_picture.refresh_code", role: "button", label: BernText.string("sign_in_picture.0.0.0.arm2.0.1.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSignIn(from: bernWindow) }))
                                }
                            }
                        default:
                            SwiftUI.VStack(alignment: .center) {
                                SwiftUI.Spacer(minLength: 0)
                                SwiftUI.ProgressView {
                                    SwiftUI.Text(verbatim: BernText.string("sign_in_picture.0.0.0.arm3.0.1.label"))
                                }
                                .bernAccentTint()
                                SwiftUI.Spacer(minLength: 0)
                            }
                            .frame(width: Double(Int64(200)), height: Double(Int64(200)), alignment: .top)
                    }
                }
                .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: bernEngine.module_enji_login)
            }
            .padding(Double(Int64(16)))
        }
        .modifier(BernSurface(style: BernStyles.stackQr))
        .environment(\.colorScheme, .light)
        .background(BernAppearanceRegion(dark: false))
    }
}

