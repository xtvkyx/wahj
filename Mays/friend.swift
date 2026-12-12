import SwiftUI
import UIKit

// صفحة الرحلة المشتركة: النجمة اللي نكملها سوا، الأعضاء وتقدمهم وستريكهم الحقيقي،
// والدعوات اللي ما انقبلت بعد.
struct FriendsListView: View {
    let state: JourneyState
    let allStates: [JourneyState]
    @Binding var selectedTab: Int
    var onSelectJourney: (String) -> Void = { _ in }
    var onStartNew: () -> Void = {}

    @Environment(JourneyService.self) private var service

    @State private var pendingInvites: [InviteSummary] = []
    @State private var isInviting = false
    @State private var confirmLeave = false
    // إدخال رمز دعوة وصلك من صديق (نفس صفحة «عندك رمز دعوة؟» في أول صفحة الأصدقاء)
    @State private var isEnteringCode = false
    // Encouragements being sent right now (member ids): the button shows it and can't be tapped again.
    @State private var cheering: Set<String> = []
    // Invite codes just copied (shows "Copied" for a moment).
    @State private var copiedCode: String?
    @State private var errorMessage: String?

    private var starName: String {
        StarProgress.names[min(max(state.journey.constellationIndex, 0), StarProgress.names.count - 1)]
    }

    var body: some View {
        ZStack {
            SpaceBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    starCard

                    // تشجيع وصلك اليوم من أصدقائك في هذه الرحلة
                    if let names = service.cheersReceivedToday[state.id], !names.isEmpty {
                        Label(String(localized: "شجّعك اليوم: \(names.joined(separator: appUsesArabic ? "، " : ", "))"),
                              systemImage: "hands.clap.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(AppTheme.accent)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16))
                    }

                    Text("أصدقاؤك")
                        .font(.footnote.bold())
                        .foregroundStyle(AppTheme.textSecondary)

                    // صف لكل عضوة
                    ForEach(state.members) { member in
                        memberRow(member)
                    }

                    // Hidden as soon as the friend's member record arrives (Shared/SharedJourneys.swift).
                    let unaccepted = state.unaccepted(pendingInvites)
                    if !unaccepted.isEmpty {
                        Text("دعوات ما انقبلت بعد")
                            .font(.footnote.bold())
                            .foregroundStyle(AppTheme.textSecondary)
                            .padding(.top, 4)
                        ForEach(unaccepted) { invite in
                            inviteRow(invite)
                        }
                    }

                    // دعوة صديقة لنفس الرحلة
                    Button(action: inviteFriend) {
                        HStack {
                            if isInviting { ProgressView().tint(AppTheme.text) }
                            Text("+ دعوة صديق للانضمام").bold()
                        }
                        .foregroundStyle(AppTheme.text)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .overlay(
                            // اطار منقط
                            Capsule().stroke(AppTheme.accent.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [6]))
                        )
                    }
                    .disabled(isInviting)
                    .padding(.top, 8)

                    // رحلة جديدة مع صديقة
                    Button(action: onStartNew) {
                        Text(byGender(male: String(localized: "ابدأ عادة مع صديق"), female: String(localized: "ابدئي عادة مع صديقة")))
                            .bold()
                            .foregroundStyle(AppTheme.onAccent)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(AppTheme.accent, in: Capsule())
                    }

                    // Journeys nobody else has joined yet (not in the menu): open one to invite
                    // someone or to leave it (Lamis/JourneyMenu.swift).
                    let waiting = JourneyMenu.waitingJourneys(allStates, excluding: state.id, me: service.accountID)
                    if !waiting.isEmpty {
                        Text("بانتظار الأصدقاء")
                            .font(.footnote.bold())
                            .foregroundStyle(AppTheme.textSecondary)
                            .padding(.top, 8)
                        ForEach(waiting) { other in
                            waitingRow(other)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .scrollIndicators(.hidden)
            // The tab bar is drawn once by RootView (Lamis/RootView.swift).
        }
        // الصفحة من اليمين لليسار
        .environment(\.layoutDirection, appLayoutDirection)
        // يجيب آخر تقدم وتشجيع الأصدقاء أول ما تنفتح الصفحة
        .task(id: state.id) {
            service.refresh()
            await loadInvites()
        }
        .sheet(isPresented: $isEnteringCode) {
            InviteCodeEntryView(onJoined: { onSelectJourney($0) })
        }
        .confirmationDialog("مغادرة الرحلة؟", isPresented: $confirmLeave, titleVisibility: .visible) {
            Button("مغادرة الرحلة", role: .destructive) {
                Task {
                    do { try await service.leave(state.id) } catch { errorMessage = friendsErrorMessage(error) }
                }
            }
        } message: {
            // Only this journey: the other journeys and friends aren't affected.
            Text(byGender(male: String(localized: "تغادر رحلة \(state.journey.habitTitle) فقط، وتبقى رحلاتك الثانية. تبقى إنجازاتك السابقة في الرحلة، وتبقى عادتك عندك بدون مشاركة."), female: String(localized: "تغادرين رحلة \(state.journey.habitTitle) فقط، وتبقى رحلاتك الثانية. تبقى إنجازاتك السابقة في الرحلة، وتبقى عادتك عندك بدون مشاركة.")))
        }
        .alert("صار خطأ", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("تمام", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    // MARK: - Parts

    private var header: some View {
        HStack {
            Text("الأصدقاء")
                .font(.title.bold())
                .foregroundStyle(AppTheme.text)
            Spacer()
            Menu {
                // Switching journeys: only the OTHER journeys, under a heading (Lamis/JourneyMenu.swift).
                // Before, every journey was listed by its habit name right above "Leave", which looked
                // like a list of personal habits.
                // Shared journeys only; solo ones are under "Waiting for friends" on the page.
                let others = JourneyMenu.otherJourneys(allStates, excluding: state.id, me: service.accountID)
                if !others.isEmpty {
                    Section("رحلاتك الثانية") {
                        ForEach(others) { other in
                            Button(JourneyMenu.title(of: other, me: service.accountID), systemImage: "person.2") {
                                onSelectJourney(other.id)
                            }
                        }
                    }
                }
                Button("عندك رمز دعوة؟", systemImage: "envelope.open") {
                    isEnteringCode = true
                }
                Section {
                    Button("مغادرة الرحلة", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive) {
                        confirmLeave = true
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.headline)
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 44, height: 44)
                    .background(WahjGlass(shape: Circle()))
            }
            .accessibilityLabel("خيارات الرحلة")
        }
        .padding(.top, 12)
    }

    // بطاقة النجمة اللي نكملها سوا
    private var starCard: some View {
        ZStack {
            ConstellationCardBackground(seed: state.journey.constellationIndex)

            VStack(alignment: .leading, spacing: 8) {
                Text("نجمتنا سوا · \(starName)")
                    .font(.footnote.bold())
                    .foregroundStyle(AppTheme.onSky)

                ConstellationDrawing(
                    index: state.journey.constellationIndex,
                    progress: Double(state.points) / Double(HabitProgress.pointsPerConstellation),
                    locked: false,
                    lightsAlongPath: true
                )
                .frame(height: 120)
                .padding(.horizontal, 24)

                HStack {
                    Label(state.journey.habitTitle, systemImage: state.journey.habitIcon)
                        .font(.footnote)
                        .foregroundStyle(AppTheme.onSkySecondary)
                    Spacer()
                    Text("\(arabicNumber(state.points)) / ١٠٠ نقطة")
                        .font(.footnote.bold())
                        .foregroundStyle(AppTheme.onSkyAccent)
                        .contentTransition(.numericText())
                }
            }
            .padding(16)
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(AppTheme.accent.opacity(0.25), lineWidth: 1))
        .animation(.snappy, value: state.points)
        .accessibilityElement(children: .combine)
    }

    private func memberRow(_ member: JourneyMember) -> some View {
        let isMe = member.id == service.accountID
        return HStack(spacing: 10) {
            // اول حرف من الاسم داخل دائرة
            Text(String(member.displayName.prefix(1)))
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.text)
                .frame(width: 36, height: 36)
                .background(AppTheme.background, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(isMe ? String(localized: "\(member.displayName) (أنت)") : member.displayName)
                    .bold()
                    .foregroundStyle(AppTheme.text)
                Text(member.active
                     ? String(localized: "مساهمة: \(arabicNumber(state.contribution(of: member.id))) نقطة")
                     : String(localized: "غادر الرحلة"))
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                // صديقة ما أنجزت عادة اليوم بعد: وقت التشجيع
                if member.active && state.didCompleteToday(member.id) {
                    Label("أنجز عادة اليوم", systemImage: "checkmark.circle.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(AppTheme.gold)
                } else if !isMe && member.active && state.isWaitingToday(member.id) {
                    Text("ما أنجز عادة اليوم بعد")
                        .font(.caption2.bold())
                        .foregroundStyle(AppTheme.accent)
                }
                if !isMe && service.hasCheered(member.id, in: state.id) {
                    Label("شجّعته اليوم", systemImage: "hands.clap.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(AppTheme.gold)
                        .transition(.opacity)
                }
            }
            Spacer()
            // الستريك الحقيقي من سجل إنجازاتها
            Label {
                Text("\(arabicNumber(member.streak)) يوم")
            } icon: {
                Image(systemName: "flame.fill")
            }
            .font(.footnote.bold())
            .foregroundStyle(AppTheme.gold)

            // تشجيع الصديقة (مرة باليوم)
            if !isMe && member.active {
                cheerButton(member)
            }
        }
        .padding(12)
        .background(AppTheme.surface, in: Capsule())
        .opacity(member.active ? 1 : 0.55)
        .accessibilityElement(children: .contain)
    }

    private func cheerButton(_ member: JourneyMember) -> some View {
        // Sent: only once iCloud saved it (hasCheered changes after the save succeeds).
        let done = service.hasCheered(member.id, in: state.id)
        let sending = cheering.contains(member.id)
        // Stands out when the friend hasn't completed today's habit yet.
        let waiting = !done && !sending && state.isWaitingToday(member.id)
        return Button {
            guard !done, !sending else { return }
            cheering.insert(member.id)
            Task {
                defer { cheering.remove(member.id) }
                do { try await service.cheer(member.id, in: state.id) } catch { errorMessage = friendsErrorMessage(error) }
            }
        } label: {
            ZStack {
                if sending {
                    ProgressView()
                        .controlSize(.small)
                        .tint(AppTheme.accent)
                } else {
                    Image(systemName: done ? "checkmark" : "hands.clap")
                        .font(.subheadline.weight(done ? .bold : .regular))
                        .foregroundStyle(done ? AppTheme.onAccent : waiting ? AppTheme.onAccent : AppTheme.accent)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: 36, height: 36)
            .background(done ? AppTheme.gold : waiting ? AppTheme.accent : AppTheme.background, in: Circle())
            .overlay(Circle().stroke(AppTheme.accent.opacity(done || waiting ? 0 : 0.5), lineWidth: 1))
            .animation(.snappy, value: done)
            .animation(.snappy, value: sending)
        }
        .buttonStyle(CheerPressStyle())
        .disabled(done || sending)
        // A light tap when pressed, a success tap once it's really sent.
        .sensoryFeedback(.impact(weight: .light), trigger: sending) { _, now in now }
        .sensoryFeedback(.success, trigger: done) { _, now in now }
        .accessibilityLabel(done ? String(localized: "تم التشجيع")
                            : sending ? String(localized: "يرسل التشجيع")
                            : String(localized: "شجّع \(member.displayName)"))
    }

    // A journey waiting for friends: opens its page (invite someone or leave from there).
    private func waitingRow(_ other: JourneyState) -> some View {
        Button {
            onSelectJourney(other.id)
        } label: {
            HStack(spacing: 12) {
                // Decorative: VoiceOver read the symbol's name ("Bookmark") before the title.
                Image(systemName: other.journey.habitIcon)
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 24)
                    .accessibilityHidden(true)
                Text(other.journey.habitTitle)
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.text)
                Spacer()
                Image(systemName: "chevron.forward")
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.textSecondary)
                    .accessibilityHidden(true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func inviteRow(_ invite: InviteSummary) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                // Short in the list (Lamis/JourneyMenu.swift); Copy and Share use the full code.
                Text(copiedCode == invite.code ? String(localized: "تم النسخ") : InviteCodeDisplay.short(invite.code))
                    .font(.caption.monospaced())
                    .foregroundStyle(copiedCode == invite.code ? AppTheme.gold : AppTheme.text)
                    .environment(\.layoutDirection, .leftToRight)
                    .accessibilityLabel(InviteCode.formatted(invite.code))
                Text("تنتهي \(invite.expiresAt.formatted(.relative(presentation: .named).locale(appLocale)))")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
            Button {
                UIPasteboard.general.string = InviteCode.formatted(invite.code)
                withAnimation(.snappy) { copiedCode = invite.code }
                Task {
                    try? await Task.sleep(for: .seconds(1.5))
                    withAnimation(.snappy) { if copiedCode == invite.code { copiedCode = nil } }
                }
            } label: {
                Image(systemName: copiedCode == invite.code ? "checkmark" : "doc.on.doc")
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .sensoryFeedback(.success, trigger: copiedCode) { _, now in now == invite.code }
            .accessibilityLabel("نسخ الرمز")
            Button("مشاركة") { share(invite) }
                .font(.caption.bold())
                .foregroundStyle(AppTheme.accent)
            Button("إلغاء") {
                Task {
                    do {
                        try await service.revokeInvite(invite.code)
                        await loadInvites()
                    } catch { errorMessage = friendsErrorMessage(error) }
                }
            }
            .font(.caption.bold())
            .foregroundStyle(AppTheme.error)
            .padding(.leading, 8)
        }
        .padding(12)
        .background(AppTheme.field, in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Actions

    private func inviteFriend() {
        isInviting = true
        Task {
            defer { isInviting = false }
            do {
                share(try await service.createInvite(for: state.id))
            } catch {
                errorMessage = friendsErrorMessage(error)
            }
        }
    }

    // نافذة المشاركة حقت ابل (Lamis/SystemShare.swift)، وبعدها نحدّث قائمة الدعوات
    private func share(_ invite: InviteSummary) {
        SystemShare.present(items: [InviteItem(invite: invite)]) { _ in
            Task { await loadInvites() }
        }
    }

    private func loadInvites() async {
        pendingInvites = (try? await service.activeInvites(for: state.id)) ?? []
    }
}

// The encouragement button sinks a little while pressed: immediate feedback for the tap.
private struct CheerPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.86 : 1)
            .brightness(configuration.isPressed ? 0.08 : 0)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}
