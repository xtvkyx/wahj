import SwiftUI
import TipKit
import UIKit

// A subtle press response for the constellation preview now that it's a button (مدار الأصدقاء
// entry point, 2026-12-23 correction) — a slight scale-down and dim, not a new visual language.
struct OrbitEntryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// صفحة الرحلة المشتركة: النجمة اللي نكملها سوا، الأعضاء وتقدمهم وستريكهم الحقيقي،
// والدعوات اللي ما انقبلت بعد.
struct FriendsListView: View {
    let state: JourneyState
    let allStates: [JourneyState]
    @Binding var selectedTab: Int
    var onSelectJourney: (String) -> Void = { _ in }
    var onStartNew: () -> Void = {}
    // مدار الأصدقاء (Friends Orbit, 2026-12-23): opens the sky of shared-journey stars.
    var onOpenOrbit: () -> Void = {}

    @Environment(JourneyService.self) private var service
    // My own completion checkmark reuses Home's exact logic (HabitStore.toggleDone): same
    // record, same shared-star points, never a second scoring path.
    @Environment(HabitStore.self) private var store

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
    // Read-only: an ended journey opened from «رحلات سابقة».
    var isPast = false
    // Closing a past journey shown in the tab itself (it ended while open); a sheet just closes.
    var onClose: (() -> Void)? = nil
    @State private var pastJourney: JourneyState?
    @Environment(\.dismiss) private var dismiss

    private var starName: String {
        StarProgress.names[min(max(state.journey.constellationIndex, 0), StarProgress.names.count - 1)]
    }

    var body: some View {
        ZStack {
            SpaceBackground()

            ScrollView {
                // One flowing page (approved by Lamis, 2026-12-16): the journey and its star, its
                // people, one line to invite someone into it, other journeys that still need a
                // friend, and starting something new. No nested cards.
                VStack(alignment: .leading, spacing: 0) {
                    header.padding(.bottom, 18)
                    journeyBlock

                    // تشجيع وصلك اليوم من أصدقائك في هذه الرحلة
                    if !isPast, let names = service.cheersReceivedToday[state.id], !names.isEmpty {
                        Label(String(localized: "شجّعك اليوم: \(names.joined(separator: appUsesArabic ? "، " : ", "))"),
                              systemImage: "hands.clap.fill")
                            .font(.footnote.bold())
                            .foregroundStyle(AppTheme.gold)
                            .padding(.top, 10)
                    }

                    membersList.padding(.top, 22)

                    if !isPast {
                        // Hidden as soon as the friend's member record arrives (Shared/SharedJourneys.swift).
                        let unaccepted = state.unaccepted(pendingInvites)
                        if !unaccepted.isEmpty {
                            Text("دعوات ما انقبلت بعد")
                                .font(.footnote.bold())
                                .foregroundStyle(AppTheme.textSecondary)
                                .padding(.top, 12)
                            ForEach(unaccepted) { invite in
                                inviteRow(invite)
                            }
                        }

                        // Three people at most (Lamis/JourneyCapacity.swift): no invite line when full.
                        if JourneyCapacity.isFull(state) {
                            Label(JourneyCapacity.fullText, systemImage: "person.3.fill")
                                .font(.footnote)
                                .foregroundStyle(AppTheme.textSecondary)
                                .padding(.vertical, 8)
                                .padding(.top, 6)
                        } else {
                            inviteLine.padding(.top, 6)
                        }

                        // Other journeys that still need their first friend (ended ones are under «رحلات سابقة»).
                        let waiting = JourneyMenu.waitingJourneys(allStates, excluding: state.id, me: service.accountID)
                        if !waiting.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("تنتظر أول صديق")
                                    .font(.footnote.bold())
                                    .foregroundStyle(AppTheme.textSecondary)
                                ForEach(waiting) { other in
                                    waitingRow(other)
                                }
                            }
                            .padding(.top, 30)
                        }
                    }

                    // A past journey is only looked back on: no new journey from here.
                    if !isPast { newHabit.padding(.top, 34) }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            // The tab bar is drawn once by RootView (Lamis/RootView.swift).
        }
        // الصفحة من اليمين لليسار
        .environment(\.layoutDirection, appLayoutDirection)
        // يجيب آخر تقدم وتشجيع الأصدقاء أول ما تنفتح الصفحة
        .task(id: state.id) {
            guard !isPast else { return }
            service.refresh()
            await loadInvites()
        }
        .sheet(item: $pastJourney) { past in
            FriendsListView(state: past, allStates: [], selectedTab: $selectedTab, isPast: true)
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
        HStack(alignment: .center) {
            Text(isPast ? String(localized: "رحلة سابقة") : String(localized: "الأصدقاء"))
                .font(.title.bold())
                .foregroundStyle(AppTheme.text)
            Spacer()
            if isPast {
                Button { if let onClose { onClose() } else { dismiss() } } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 44, height: 44)
                        .background(WahjGlass(shape: Circle()))
                }
                .accessibilityLabel("إغلاق")
            } else {
                menu
            }
        }
        .padding(.top, 12)
    }

    // ⋯: «رحلاتي» (every active journey, the open one checked), «رحلات سابقة» (ended, read-only),
    // entering an invite code, and leaving the open journey.
    private var menu: some View {
        Menu {
            Section("رحلاتي") {
                ForEach(allStates) { journey in
                    Button {
                        onSelectJourney(journey.id)
                    } label: {
                        Label(JourneyMenu.title(of: journey, me: service.accountID),
                              systemImage: journey.id == state.id ? "checkmark"
                                : JourneyMenu.hasFriends(journey, me: service.accountID) ? "person.2" : "person")
                    }
                }
            }
            if !service.pastStates.isEmpty {
                Section("رحلات سابقة") {
                    ForEach(service.pastStates) { past in
                        Button(past.journey.habitTitle, systemImage: "checkmark.seal") {
                            pastJourney = past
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
        .accessibilityLabel("رحلاتي وخيارات الرحلة")
    }

    // The journey: its name, star and points, the star on Wahj's light-purple constellation
    // background, and one status line.
    private var journeyBlock: some View {
        let friends = state.members.filter { $0.id != service.accountID && $0.active }
        let status: String
        let statusIcon: String
        if isPast {
            status = String(localized: "انتهت الرحلة · نقاطك محفوظة"); statusIcon = "checkmark.seal"
        } else if friends.isEmpty {
            status = String(localized: "بانتظار أول صديق"); statusIcon = "hourglass"
        } else {
            status = String(localized: "مع \(friends.map(\.displayName).joined(separator: appUsesArabic ? "، " : ", "))")
            statusIcon = "person.2.fill"
        }
        return VStack(alignment: .leading, spacing: 6) {
            Label(state.journey.habitTitle, systemImage: state.journey.habitIcon)
                .font(.title2.bold())
                .foregroundStyle(AppTheme.text)
            Text("\(starName) · \(arabicNumber(state.points)) / ١٠٠ نقطة")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .contentTransition(.numericText())
            // This whole card is the primary entrance to مدار الأصدقاء (Friends Orbit, 2026-12-23
            // correction): the one constellation preview people already look at, made tappable,
            // rather than a separate competing button — removed per feedback that a second
            // "مدار الأصدقاء" row felt redundant next to this.
            Button {
                // Discovered: this one tip never needs to show again (Lamis/WahjTips.swift).
                WahjTips.openedFriendsOrbit()
                onOpenOrbit()
            } label: {
                ZStack {
                    ConstellationCardBackground(seed: state.journey.constellationIndex)
                    ConstellationDrawing(
                        index: state.journey.constellationIndex,
                        progress: Double(state.points) / Double(HabitProgress.pointsPerConstellation),
                        locked: false,
                        lightsAlongPath: true,
                        revealsProgressively: true
                    )
                    .padding(.horizontal, 30)
                    .padding(.vertical, 18)
                    .opacity(isPast ? 0.75 : 1)
                }
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
            .buttonStyle(OrbitEntryButtonStyle())
            .padding(.vertical, 8)
            .accessibilityLabel("مدار الأصدقاء")
            .accessibilityHint("يفتح سماء كل رحلاتكم المشتركة")
            // A small, one-time hint that this card now opens مدار الأصدقاء (2026-12-23): people
            // already used to this card just showing progress wouldn't otherwise know it's
            // tappable — same TipKit mechanism as the other first-time hints in Wahj, not a new
            // tutorial or a competing button.
            .popoverTip(FriendsOrbitTip(), arrowEdge: .bottom)
            Label(status, systemImage: statusIcon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(isPast ? AppTheme.textSecondary : AppTheme.accent)
        }
        .animation(.snappy, value: state.points)
    }

    // The people in this journey: a plain list with thin dividers.
    private var membersList: some View {
        let shown = state.members.filter { isPast || $0.active }
        return VStack(spacing: 0) {
            ForEach(Array(shown.enumerated()), id: \.element.id) { index, member in
                memberRow(member)
                if index < shown.count - 1 { Divider().overlay(AppTheme.border) }
            }
        }
    }

    // Inviting someone into THIS journey: one quiet line under its people.
    private var inviteLine: some View {
        let solo = !JourneyMenu.hasFriends(state, me: service.accountID)
        return Button { inviteFriend(to: state.id) } label: {
            HStack(spacing: 8) {
                if isInviting { ProgressView().tint(AppTheme.accent) } else { Image(systemName: "person.badge.plus") }
                Text(solo ? byGender(male: String(localized: "شارك رابط الدعوة"), female: String(localized: "شاركي رابط الدعوة"))
                          : byGender(male: String(localized: "ادعُ صديق لهذي الرحلة"), female: String(localized: "ادعي صديقة لهذي الرحلة")))
            }
            .font(.subheadline.bold())
            .foregroundStyle(AppTheme.accent)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isInviting)
    }

    // Something new: the one filled button on the page.
    private var newHabit: some View {
        VStack(spacing: 8) {
            Button(action: onStartNew) {
                Text(byGender(male: String(localized: "ابدأ عادة مع صديق"), female: String(localized: "ابدئي عادة مع صديقة")))
                    .bold()
                    .foregroundStyle(AppTheme.onAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(AppTheme.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            Text("عادة ونجمة جديدة، ورحلة جديدة بينكم")
                .font(.caption)
                .foregroundStyle(AppTheme.textSecondary)
                .frame(maxWidth: .infinity)
        }
    }

    private func memberRow(_ member: JourneyMember) -> some View {
        let isMe = member.id == service.accountID
        return HStack(spacing: 10) {
            // اول حرف من الاسم داخل دائرة
            Text(String(member.displayName.prefix(1)))
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.text)
                .frame(width: 36, height: 36)
                .background(AppTheme.surface, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(isMe ? String(localized: "\(member.displayName) (أنت)") : member.displayName)
                    .bold()
                    .foregroundStyle(AppTheme.text)
                Text(String(localized: "مساهمة: \(arabicNumber(state.contribution(of: member.id))) نقطة"))
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                // الجملة عن العادة نفسها لا عن الشخص (العادة مؤنثة دايمًا)، عشان ما نفترض جنس صديقة
                // ما نعرف جنسها بعد. وقت التشجيع: الاسم بدل ضمير الغائب، لنفس السبب.
                if !isPast && member.active && state.didCompleteToday(member.id) {
                    Label("تم إنجاز العادة اليوم", systemImage: "checkmark.circle.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(AppTheme.gold)
                } else if !isPast && !isMe && member.active && state.isWaitingToday(member.id) {
                    Text("ما انجزت العادة اليوم بعد")
                        .font(.caption2.bold())
                        .foregroundStyle(AppTheme.accent)
                }
                if !isPast && !isMe && service.hasCheered(member.id, in: state.id) {
                    Label(String(localized: "شجّعت \(member.displayName) اليوم"), systemImage: "hands.clap.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(AppTheme.gold)
                        .transition(.opacity)
                }
            }
            Spacer()
            if !isPast {
            // الستريك الحقيقي من سجل إنجازاتها
            Label {
                Text(dayCountText(member.streak))   // يومين، ٥ أيام / 1 day (Lamis/DayCountText.swift)
            } icon: {
                Image(systemName: "flame.fill")
            }
            .font(.footnote.bold())
            .foregroundStyle(AppTheme.gold)

            // أنا: صح صغيرة لإنجاز العادة اليوم (نفس toggleDone حقت الصفحة الرئيسية بالضبط).
            // صديقة: تشجيع (مرة باليوم).
            if isMe, member.active, let mine = store.habit(forJourney: state.id), store.isDue(mine, on: .now) {
                myCompletionButton(mine)
            } else if !isMe && member.active {
                cheerButton(member)
            }
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .contain)
    }

    // My own shared-habit completion for today. Calls the exact same HabitStore.toggleDone as
    // Home: the shared journey's score and star update through notifyShared either way, Home and
    // Friends stay in sync, and tapping here then on Home (or the reverse) can't double count —
    // toggleDone itself is the single source of truth and is idempotent per day.
    private func myCompletionButton(_ habit: Habit) -> some View {
        let done = habit.isDoneToday
        return Button {
            store.toggleDone(habit)
        } label: {
            Image(systemName: done ? "checkmark" : "circle")
                .font(.subheadline.weight(done ? .bold : .regular))
                .foregroundStyle(done ? AppTheme.onAccent : AppTheme.accent)
                .frame(width: 36, height: 36)
                .background(done ? AppTheme.gold : AppTheme.background, in: Circle())
                .overlay(Circle().stroke(AppTheme.accent.opacity(done ? 0 : 0.5), lineWidth: 1))
                .animation(.snappy, value: done)
        }
        .buttonStyle(CheerPressStyle())
        .sensoryFeedback(.success, trigger: done)
        .accessibilityLabel(done
            ? String(localized: "تم إنجاز العادة اليوم")
            : byGender(male: String(localized: "أنجز العادة اليوم"), female: String(localized: "أنجزي العادة اليوم")))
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
    // A journey that still needs its first friend: open it, or invite someone straight away.
    private func waitingRow(_ other: JourneyState) -> some View {
        HStack {
            Button {
                onSelectJourney(other.id)
            } label: {
                Label(other.journey.habitTitle, systemImage: other.journey.habitIcon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button(byGender(male: String(localized: "ادعُ"), female: String(localized: "ادعي"))) {
                inviteFriend(to: other.id)
            }
            .font(.subheadline.bold())
            .foregroundStyle(AppTheme.accent)
            .disabled(isInviting)
        }
        .padding(.vertical, 6)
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

    private func inviteFriend(to journeyId: String) {
        isInviting = true
        Task {
            defer { isInviting = false }
            do {
                share(try await service.createInvite(for: journeyId))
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
