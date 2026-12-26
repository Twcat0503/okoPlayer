// View component: account_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `account_page` component.
struct AppView_account_page: View {
    let active: Bool
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 18.0) {
                    if bernWindow.tv {
                    }
                    AppView_account_hero()
                    if !(bernWindow.tv) {
                        SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                            BernRow(alignment: .center, spacing: 10.0) {
                                SwiftUI.Button(action: {
                                    BernFiles.pick(".webp .gif .png .jpg .jpeg", then: { url in session_MainDraft.avatarFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiUploadAvatar(session_MainDraft.avatarFile, from: bernWindow) })
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "photo").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.2.if0.0.0.0.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .disabled(!(!(bernEngine.module_enji_accountBusy)))
                                .bernControl("account_page.pick_avatar", role: "button", label: BernText.string("account_page.0.else.0.0.2.if0.0.0.0.label"), enabled: !(bernEngine.module_enji_accountBusy), actions: BernControlActions(activate: { BernFiles.pick(".webp .gif .png .jpg .jpeg", then: { url in session_MainDraft.avatarFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiUploadAvatar(session_MainDraft.avatarFile, from: bernWindow) }) }, value: { session_MainDraft.avatarFile.url }, setFile: { url in session_MainDraft.avatarFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiUploadAvatar(session_MainDraft.avatarFile, from: bernWindow) }, fileKinds: ".webp .gif .png .jpg .jpeg"))
                                SwiftUI.Button(action: {
                                    bernEngine.enjiBeginEditProfile(from: bernWindow)
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "square.and.pencil").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.2.if0.0.0.1.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .disabled(!(!(bernEngine.module_enji_accountBusy)))
                                .bernControl("account_page.edit_profile", role: "button", label: BernText.string("account_page.0.else.0.0.2.if0.0.0.1.label"), enabled: !(bernEngine.module_enji_accountBusy), actions: BernControlActions(activate: { bernEngine.enjiBeginEditProfile(from: bernWindow) }))
                            }
                            if bernEngine.module_enji_accountBusy {
                                BernRow(alignment: .center, spacing: 8.0) {
                                    SwiftUI.ProgressView()
                                    .bernAccentTint()
                                    if (bernEngine.module_enji_accountNotice) != ("") {
                                        SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_accountNotice))
                                        .bernFont(style: "caption")
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                        .foregroundStyle(.secondary)
                                    }
                                }
                            } else if (bernEngine.module_enji_accountNotice) != ("") {
                                SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_accountNotice))
                                .bernFont(style: "caption")
                                .lineLimit(2)
                                .truncationMode(.tail)
                                .fixedSize(horizontal: false, vertical: true)
                                .foregroundStyle(.secondary)
                            }
                        }
                    }
                    if let profile = bernEngine.module_enji_profile {
                        SwiftUI.VStack(alignment: .leading, spacing: 10.0) {
                            BernRow(alignment: .center, spacing: 10.0) {
                                SwiftUI.ZStack(alignment: .center) {
                                    BernRow(alignment: .center) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                BernRow(alignment: .firstTextBaseline, spacing: 3.0) {
                                                    SwiftUI.Text(verbatim: BernText.text(profile.hours))
                                                    .bernFont(style: "title2")
                                                    .bold(true)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.0.0.0.0.0.1.content"))
                                                    .bernFont(style: "caption")
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    .foregroundStyle(.secondary)
                                                }
                                                SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.0.0.0.0.1.content"))
                                                .bernFont(style: "caption")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 14.0)
                                    .padding(.vertical, 12.0)
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                                SwiftUI.ZStack(alignment: .center) {
                                    BernRow(alignment: .center) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                BernRow(alignment: .firstTextBaseline, spacing: 3.0) {
                                                    SwiftUI.Text(verbatim: BernText.text(profile.songs))
                                                    .bernFont(style: "title2")
                                                    .bold(true)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.0.1.0.0.0.1.content"))
                                                    .bernFont(style: "caption")
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    .foregroundStyle(.secondary)
                                                }
                                                SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.0.1.0.0.1.content"))
                                                .bernFont(style: "caption")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 14.0)
                                    .padding(.vertical, 12.0)
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                                SwiftUI.ZStack(alignment: .center) {
                                    BernRow(alignment: .center) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                BernRow(alignment: .firstTextBaseline, spacing: 3.0) {
                                                    SwiftUI.Text(verbatim: BernText.text(profile.years))
                                                    .bernFont(style: "title2")
                                                    .bold(true)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.0.2.0.0.0.1.content"))
                                                    .bernFont(style: "caption")
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    .foregroundStyle(.secondary)
                                                }
                                                SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.0.2.0.0.1.content"))
                                                .bernFont(style: "caption")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 14.0)
                                    .padding(.vertical, 12.0)
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                            }
                            BernRow(alignment: .center, spacing: 10.0) {
                                SwiftUI.ZStack(alignment: .center) {
                                    BernRow(alignment: .center) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                BernRow(alignment: .firstTextBaseline, spacing: 3.0) {
                                                    SwiftUI.Text(verbatim: BernText.text(profile.ownPlaylists))
                                                    .bernFont(style: "title2")
                                                    .bold(true)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                }
                                                SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.1.0.0.0.1.content"))
                                                .bernFont(style: "caption")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 14.0)
                                    .padding(.vertical, 12.0)
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                                SwiftUI.ZStack(alignment: .center) {
                                    BernRow(alignment: .center) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                BernRow(alignment: .firstTextBaseline, spacing: 3.0) {
                                                    SwiftUI.Text(verbatim: BernText.text(profile.savedPlaylists))
                                                    .bernFont(style: "title2")
                                                    .bold(true)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                }
                                                SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.1.1.0.0.1.content"))
                                                .bernFont(style: "caption")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 14.0)
                                    .padding(.vertical, 12.0)
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                                SwiftUI.ZStack(alignment: .center) {
                                    BernRow(alignment: .center) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                BernRow(alignment: .firstTextBaseline, spacing: 3.0) {
                                                    SwiftUI.Text(verbatim: BernText.text(profile.artists))
                                                    .bernFont(style: "title2")
                                                    .bold(true)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                }
                                                SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.3.then.0.1.2.0.0.1.content"))
                                                .bernFont(style: "caption")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 14.0)
                                    .padding(.vertical, 12.0)
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                            }
                        }
                        if (profile.levelGoal) != ("0") {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                    BernRow(alignment: .center, spacing: 8.0) {
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: BernText.format("account_page.0.else.0.0.3.then.1.if0.0.0.0.0.content", ["level": BernText.arg(profile.level)]))
                                            .bernFont(style: "subheadline")
                                            .bold(true)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.Text(verbatim: BernText.format("account_page.0.else.0.0.3.then.1.if0.0.0.0.2.content", ["now": BernText.arg(profile.levelSongs), "goal": BernText.arg(profile.levelGoal)]))
                                        .bernFont(style: "caption")
                                        .foregroundStyle(.secondary)
                                    }
                                    SwiftUI.ProgressView(value: min(max(Double(profile.levelProgress), 0), 1.0), total: 1.0)
                                    .bernAccentTint()
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 14.0)
                            }
                            .modifier(BernSurface(style: BernStyles.stackCard))
                        }
                    }
                    BernAdaptiveGrid(minimum: 340.0, gap: 18.0, rowGap: 18.0, motion: nil) {
                        if bernEngine.module_enji_hasListenYears {
                            AppView_account_years()
                        }
                        if bernEngine.module_enji_hasTopSongs {
                            AppView_account_top()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if bernEngine.module_enji_hasMedals {
                        SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.5.if0.0.0.0.content"))
                                    .bernFont(style: "footnote")
                                    .bold(true)
                                    .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Text(verbatim: BernText.format("account_page.0.else.0.0.5.if0.0.0.2.content", ["n": BernText.arg(bernEngine.module_enji_medalCount)]))
                                .bernFont(style: "footnote")
                                .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 16.0)
                            SwiftUI.ScrollView(.horizontal) {
                                SwiftUI.LazyHStack(alignment: .center, spacing: 10.0) {
                                    SwiftUI.ForEach(bernEngine.module_enji_medals, id: \.id) { medal in
                                        SwiftUI.Group {
                                            BernImage(url: (medal.picture).url, label: BernText.text(medal.name), width: 64.0, height: 64.0, fit: .contain, aspect: nil, oneSize: true)
                                        }
                                        .bernItemKey(medal.id)
                                    }
                                }
                                .padding(.horizontal, 8.0)
                            }
                            .scrollClipDisabled()
                            .scrollIndicators(.never)
                        }
                    }
                    SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                        SwiftUI.VStack(alignment: .leading) {
                            SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.6.0.0.content"))
                            .bernFont(style: "footnote")
                            .bold(true)
                            .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16.0)
                        SwiftUI.ZStack(alignment: .center) {
                            BernScrollColumn(alignment: .leading, spacing: 0.0, lazy: ((bernEngine.module_enji_accounts).count) > 80) {
                                SwiftUI.ForEach(bernEngine.module_enji_accounts, id: \.uid) { acc in
                                    SwiftUI.Group {
                                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                            if acc.active {
                                                BernRow(alignment: .center, spacing: 12.0) {
                                                    BernImage(url: (acc.avatar).url, label: nil, width: 34.0, height: 34.0, fit: .cover, aspect: nil, oneSize: true)
                                                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 17.0, style: .continuous))
                                                    SwiftUI.Group {
                                                        SwiftUI.Text(verbatim: BernText.text(acc.nickname))
                                                        .bernFont(style: "subheadline")
                                                        .bold(true)
                                                        .lineLimit(1)
                                                        .truncationMode(.tail)
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    SwiftUI.ZStack(alignment: .center) {
                                                        SwiftUI.Label(BernText.string("account_page.0.else.0.0.6.1.0.0.0.if0.0.3.0.title"), systemImage: "checkmark")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 14.0))
                                                    }
                                                    .modifier(BernSurface(style: BernStyles.stackTint))
                                                }
                                                .padding(.horizontal, 16.0)
                                                .padding(.vertical, 10.0)
                                            } else {
                                                BernRow(alignment: .center, spacing: 6.0) {
                                                    SwiftUI.Button(action: {
                                                        bernEngine.enjiSwitchAccount(acc.uid, from: bernWindow)
                                                    }) {
                                                        BernRow(alignment: .center, spacing: 12.0) {
                                                            BernImage(url: (acc.avatar).url, label: nil, width: 34.0, height: 34.0, fit: .cover, aspect: nil, oneSize: true)
                                                            .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 17.0, style: .continuous))
                                                            SwiftUI.Group {
                                                                SwiftUI.Text(verbatim: BernText.text(acc.nickname))
                                                                .bernFont(style: "subheadline")
                                                                .lineLimit(1)
                                                                .truncationMode(.tail)
                                                            }
                                                            .frame(maxWidth: .infinity, alignment: .leading)
                                                        }
                                                        .padding(.horizontal, 8.0)
                                                        .padding(.vertical, 6.0)
                                                        .frame(maxWidth: .infinity)
                                                    }
                                                    .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                                                    .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(acc.nickname)))
                                                    .bernControl("account_page.switch_account", role: "button", label: BernText.text(acc.nickname), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSwitchAccount(acc.uid, from: bernWindow) }))
                                                    SwiftUI.Button(action: {
                                                        bernEngine.enjiRemoveAccount(acc.uid, from: bernWindow)
                                                    }) {
                                                        SwiftUI.Label(BernText.string("account_page.0.else.0.0.6.1.0.0.0.else.0.1.label"), systemImage: "trash")
                                                        .labelStyle(.iconOnly)
                                                    }
                                                    .bernButtonLook(.flat)
                                                    .bernDefaultTooltip(BernText.string("account_page.0.else.0.0.6.1.0.0.0.else.0.1.label"))
                                                    .bernFeedback(BernStyles.iconButton)
                                                    .bernControl("account_page.remove_acc", role: "button", label: BernText.string("account_page.0.else.0.0.6.1.0.0.0.else.0.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRemoveAccount(acc.uid, from: bernWindow) }))
                                                }
                                                .padding(.horizontal, 8.0)
                                                .padding(.vertical, 4.0)
                                            }
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.Divider()
                                            }
                                            .padding(.horizontal, 16.0)
                                        }
                                    }
                                    .bernItemKey(acc.uid)
                                }
                                SwiftUI.Button(action: {
                                    bernEngine.enjiAddAccount(from: bernWindow)
                                }) {
                                    BernRow(alignment: .center, spacing: 10.0) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("account_page.0.else.0.0.6.1.0.1.0.0.0.title"), systemImage: "plus")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackTint))
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.6.1.0.1.0.1.content"))
                                            .bernFont()
                                            .foregroundStyle(BernColor.role("accent").color)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 12.0)
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.6.1.0.1.label")))
                                .bernControl("account_page.add_account", role: "button", label: BernText.string("account_page.0.else.0.0.6.1.0.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiAddAccount(from: bernWindow) }))
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    }
                    SwiftUI.VStack(alignment: .leading) {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.Button(action: {
                                bernEngine.enjiSignOut(from: bernWindow)
                            }) {
                                BernRow(alignment: .center) {
                                    SwiftUI.Spacer(minLength: 0)
                                    .layoutValue(key: BernRowSpacer.self, value: true)
                                    SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.7.0.0.0.1.content"))
                                    .bernFont()
                                    .foregroundStyle(BernColor.role("accent").color)
                                    SwiftUI.Spacer(minLength: 0)
                                    .layoutValue(key: BernRowSpacer.self, value: true)
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 13.0)
                            }
                            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("account_page.0.else.0.0.7.0.0.label")))
                            .bernControl("account_page.settings_sign_out", role: "button", label: BernText.string("account_page.0.else.0.0.7.0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSignOut(from: bernWindow) }))
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    }
                    .padding(.vertical, 8.0)
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(8)) : (Int64(12)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(((active) ? (bernEngine.module_enji_accountScrollKey) : ("")), axis: .vertical, hasPosition: false)
    }
}

