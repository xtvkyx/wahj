//
//  AccountMenu.swift
//  Wahj
//
//  Settings entry on the home page, and Settings → الحساب: the name (editable),
//  signing out of Wahj (Sign in with Apple, see AppIdentity) and the iCloud sync status.
//

import SwiftUI

// Gear button on the home page that opens Lamis's Settings page.
struct SettingsButton: View {
    // Settings stays open across the redraw after changing the color theme or the language.
    @SceneStorage("wahj.settingsOpen") private var isOpen = false

    var body: some View {
        Button {
            isOpen = true
        } label: {
            Image(systemName: "gearshape")
                .font(.title3)
                .foregroundStyle(Theme.pink)
                .frame(width: 44, height: 44)
                .background(WahjGlass(shape: Circle()))   // the same glass as the other round buttons
        }
        .accessibilityLabel("الإعدادات")
        .navigationDestination(isPresented: $isOpen) {
            SettingsView()
        }
    }
}

// The account section in Settings: the name, sign out (or sign in with Apple) and iCloud sync.
struct AccountSection: View {
    @AppStorage("displayName") private var displayName = ""

    @State private var iCloudConnected = true
    @State private var isConfirmingSignOut = false
    // Permanent account deletion (Lamis/AccountDeletion.swift), separate from signing out.
    @Environment(HabitStore.self) private var store
    @Environment(JourneyService.self) private var journeys
    @State private var isConfirmingDelete = false
    @State private var isDeleting = false
    @State private var deleteError: String?
    private enum SignInProvider { case apple, google, none }
    private var signInProvider: SignInProvider {
        if AppIdentity.isSignedInWithApple { return .apple }
        if AppIdentity.isSignedInWithGoogle { return .google }
        return .none
    }
    private var isSignedIn: Bool { signInProvider != .none }
    private var iCloudStorageFull: Bool { store.personalSyncIssue == .iCloudStorageFull }
    // Changing the name: only the name changes; the account and its progress stay the same.
    @State private var isEditingName = false
    @State private var newName = ""

    static let maxNameLength = 30

    var body: some View {
        VStack(spacing: 0) {
            Button {
                newName = displayName
                isEditingName = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "person.crop.circle")
                        .foregroundStyle(Theme.pink)
                        .frame(width: 32, height: 32)
                        .background(Theme.pink.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                    Text(displayName.isEmpty ? byGender(male: String(localized: "أضف اسمك"), female: String(localized: "أضيفي اسمك")) : displayName)
                        .foregroundStyle(Theme.text)
                    Spacer()
                    Image(systemName: "pencil")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(displayName.isEmpty ? byGender(male: String(localized: "أضف اسمك"), female: String(localized: "أضيفي اسمك")) : String(localized: "اسمك: \(displayName)"))
            .accessibilityHint("تغيير الاسم")

            Divider().overlay(Theme.border)

            // The Wahj account (Sign in with Apple or Sign in with Google) and the way out of
            // it. Signing out ends only the Wahj session: the data stays in the account, and
            // iCloud (or the Google account) stays signed in.
            Button {
                if isSignedIn { isConfirmingSignOut = true } else { AppIdentity.signOut() }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isSignedIn ? "rectangle.portrait.and.arrow.right" : "person.badge.key.fill")
                        .foregroundStyle(isSignedIn ? AppTheme.error : Theme.pink)
                        .frame(width: 32, height: 32)
                        .background((isSignedIn ? AppTheme.error : Theme.pink).opacity(0.15),
                                    in: RoundedRectangle(cornerRadius: 10))
                    Text(isSignedIn ? String(localized: "تسجيل الخروج") : byGender(male: String(localized: "سجّل دخولك"), female: String(localized: "سجّلي دخولك")))
                        .foregroundStyle(isSignedIn ? AppTheme.error : Theme.text)
                    Spacer()
                }
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(isSignedIn ? String(localized: "عاداتك ونقاطك تبقى محفوظة في حسابك")
                                                 : String(localized: "عاداتك على هذا الجهاز تنتقل لحسابك"))

            // Where the data syncs (the iPhone's iCloud account).
            Text(iCloudConnected
                 ? String(localized: "تتزامن عاداتك مع أجهزتك عن طريق iCloud.")
                 // Starts with an Arabic word, so the paragraph is laid out right to left.
                 : byGender(male: String(localized: "هذا الجهاز مو متصل بـ iCloud: عاداتك محفوظة عليه، وتتزامن لما تسجل دخولك إلى iCloud من الإعدادات."), female: String(localized: "هذا الجهاز مو متصل بـ iCloud: عاداتك محفوظة عليه، وتتزامن لما تسجلين دخولك إلى iCloud من الإعدادات.")))
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, iCloudStorageFull ? 0 : 6)

            // مساحة iCloud ممتلئة: نفس رسالة الأصدقاء (Lamis/FriendsErrorMessage.swift)، لأن
            // السبب والحل نفسه. تختفي تلقائيًا أول ما تنجح مزامنة بعدها (HabitStore.personalSyncIssue).
            if iCloudStorageFull {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "exclamationmark.icloud")
                        .foregroundStyle(AppTheme.error)
                        .frame(width: 32, height: 32)
                        .background(AppTheme.error.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                    Text(String(localized: "مساحة iCloud ممتلئة. فضّي مساحة من إعدادات الجوال وحاول مرة ثانية."))
                        .font(.caption)
                        .foregroundStyle(AppTheme.error)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.bottom, 6)
            }

            // Delete Account only exists for a real Apple or Google account — a guest has no
            // account to delete, and `AccountDeletion.deleteAccount` can touch Friends/CloudKit
            // data that belongs to the device's iCloud account rather than to "local" (2026-12-24
            // fix: the button used to only check `store.accountID == nil`, which guest mode never
            // is, so it showed and worked for guests too).
            if isSignedIn {
                Divider().overlay(Theme.border)

                // حذف الحساب نهائيًا (منفصل عن تسجيل الخروج)
                Button { isConfirmingDelete = true } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "trash")
                            .foregroundStyle(AppTheme.error)
                            .frame(width: 32, height: 32)
                            .background(AppTheme.error.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                        Text("حذف الحساب")
                            .foregroundStyle(AppTheme.error)
                        Spacer()
                        if isDeleting { ProgressView() }
                    }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isDeleting || !AppIdentity.isAccountOwner(store.accountID ?? ""))
                .accessibilityHint("يحذف حسابك وبياناتك نهائيًا")
            }
        }
        .task { iCloudConnected = await AppIdentity.iCloudRecordName() != nil }
        .confirmationDialog("حذف الحساب نهائيًا؟", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("حذف الحساب نهائيًا", role: .destructive, action: deleteAccount)
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text("ينحذف حسابك وبياناته نهائيًا من هذا الجهاز ومن iCloud، ولا يمكن التراجع عنه. بيانات أصدقائك ما تتأثر.")
        }
        .alert("ما اكتمل الحذف", isPresented: Binding(
            get: { deleteError != nil },
            set: { if !$0 { deleteError = nil } }
        )) {
            Button("تمام", role: .cancel) {}
        } message: {
            Text(deleteError ?? "")
        }
        .confirmationDialog("تسجيل الخروج من وهج؟", isPresented: $isConfirmingSignOut, titleVisibility: .visible) {
            Button("تسجيل الخروج", role: .destructive) { AppIdentity.signOut() }
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text(signOutMessage)
        }
        .alert("تغيير الاسم", isPresented: $isEditingName) {
            TextField("اسمك", text: $newName)
                .textInputAutocapitalization(.words)
            Button("حفظ", action: saveName)
                .disabled(Self.cleaned(newName).isEmpty)
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text("يظهر اسمك في الصفحة الرئيسية وعند أصدقائك في الرحلات المشتركة.")
        }
    }

    // One short message regardless of provider: naming Apple/Google explicitly isn't needed
    // to reassure someone their data is safe.
    private var signOutMessage: String {
        byGender(male: String(localized: "عاداتك ونقاطك محفوظة في حسابك في وهج، وترجع لك لما تدخل بنفس طريقة تسجيل الدخول."),
                 female: String(localized: "عاداتك ونقاطك محفوظة في حسابك في وهج، وترجع لك لما تدخلين بنفس طريقة تسجيل الدخول."))
    }

    private func deleteAccount() {
        guard let owner = store.accountID, AppIdentity.isAccountOwner(owner) else { return }
        isDeleting = true
        Task {
            defer { isDeleting = false }
            do {
                try await AccountDeletion.deleteAccount(owner: owner, journeys: journeys)
                // Signed out: the welcome screen explains nothing is left (ContentView's
                // accountJustDeleted alert), and points to Apple's or Google's own account
                // settings for removing Wahj's access there.
            } catch {
                deleteError = error.localizedDescription
            }
        }
    }

    // Trimmed, single spaces, at most 30 characters.
    static func cleaned(_ name: String) -> String {
        let words = name.split(whereSeparator: \.isWhitespace)
        return String(words.joined(separator: " ").prefix(maxNameLength))
    }

    // Saved in the account's settings: the iCloud profile carries it to the user's other
    // devices, and the friends' journeys pick it up on their next refresh.
    private func saveName() {
        let name = Self.cleaned(newName)
        guard !name.isEmpty, name != displayName else { return }
        displayName = name
        JourneyService.active?.refresh()
    }
}
