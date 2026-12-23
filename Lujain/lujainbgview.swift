import SwiftUI

struct HomeView: View {
    @Environment(HabitStore.self) private var store
    @Binding var selectedTab: Int

    // الاسم من صفحة «وش حاب نناديك؟» والمجموعة من صفحة «اختار نجمتك»
    @AppStorage("displayName") private var displayName = ""
    @AppStorage("selectedStarIndex") private var selectedStar = 0

    @State private var selectedDayID: String
    @State private var isShowingStars = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Completed habits go below the unfinished ones (Lamis/HomeHabitOrder.swift).
    // day id -> habit id -> the done state a just-tapped habit is still placed by.
    @State private var heldHabits: [String: [String: Bool]] = [:]
    // Habits whose row is completing or moving: their taps are ignored meanwhile (habit id -> count).
    @State private var busyHabits: [String: Int] = [:]

    init(selectedTab: Binding<Int> = .constant(0)) {
        _selectedTab = selectedTab
        _selectedDayID = State(initialValue: DayKey.key(for: .now))
    }

    // MARK: - Derived state

    // Days in the swipeable row: up to 30 days back (or from the first habit,
    // whichever is later, so there are no empty days) until the end of this week.
    // The week always shows in full (Saturday ... Friday).
    private var days: [DailyDashboard] {
        let calendar = Calendar.current
        let today = store.today
        let todayIndex = Habit.dayIndex(of: today)
        guard let saturday = calendar.date(byAdding: .day, value: -todayIndex, to: today),
              let monthAgo = calendar.date(byAdding: .day, value: -30, to: today) else { return [] }

        let firstHabit = store.habits
            .filter { !$0.isDemoData }
            .compactMap(\.createdAt)
            .min()
            .map { calendar.startOfDay(for: $0) }
        let start = min(saturday, max(monthAgo, firstHabit ?? saturday))
        let count = (calendar.dateComponents([.day], from: start, to: saturday).day ?? 0) + 7

        return (0..<count).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: start).map { dashboard(for: $0) }
        }
    }

    // Habits due that day (its weekdays, after it started, journey not finished before it), in the saved order.
    private func dueHabits(on date: Date) -> [DashboardHabit] {
        let calendar = Calendar.current
        let editable = store.canEditCompletion(on: date)
        let isFuture = calendar.startOfDay(for: date) > store.today
        return store.habits
            .filter { !$0.isDemoData && store.isDue($0, on: date) }
            .map { habit in
                DashboardHabit(
                    id: habit.id.uuidString,
                    title: habit.name,
                    points: StarProgress.pointsPerHabit,
                    isDone: store.isCompleted(habit, on: date),
                    isEditable: editable,
                    isFuture: isFuture
                )
            }
    }

    private func dashboard(for date: Date) -> DailyDashboard {
        let calendar = Calendar.current
        let dayIndex = Habit.dayIndex(of: date)
        // Unfinished first, completed after (Lamis/HomeHabitOrder.swift).
        let habits = HomeHabitOrder.arrange(dueHabits(on: date), held: heldHabits[DayKey.key(for: date)] ?? [:])

        let hour = calendar.component(.hour, from: .now)
        let greeting = hour < 12 ? String(localized: "صباح الخير") : String(localized: "مساء الخير")
        let dayLetters = [String(localized: "س"), String(localized: "ح"), String(localized: "ن"), String(localized: "ث"), String(localized: "ر"), String(localized: "خ"), String(localized: "ج")]

        return DailyDashboard(
            id: DayKey.key(for: date),
            weekdaySymbol: dayLetters[dayIndex],
            dayNumber: arabicNumber(calendar.component(.day, from: date)),
            greeting: displayName.isEmpty ? greeting : String(localized: "\(greeting) يا \(displayName)"),
            dateText: date.formatted(
                .dateTime.weekday(.wide).day().month(.wide).locale(appLocale)
            ),
            // ستريك التطبيق من سجل الإنجازات وبالتاريخ الحقيقي، لا اليوم المعروض.
            streakDays: store.appStreak,
            goalPoints: habits.count * StarProgress.pointsPerHabit,
            habits: habits
        )
    }

    private var selectedDay: DailyDashboard? {
        days.first { $0.id == selectedDayID }
    }

    private var isTodaySelected: Bool { selectedDayID == DayKey.key(for: store.today) }

    // The chosen constellation (from «اختار نجمتك»).
    private var constellationIndex: Int {
        min(max(selectedStar, 0), HabitProgress.constellationCount - 1)
    }

    // Only today's completion can be changed from the home page. The checkmark shows first; about
    // 0.4 s later the habit moves to its place (completed habits below). Meanwhile taps on this row,
    // then on the rows that move, are ignored, so a quick second tap can't undo it or complete the
    // habit sliding into its place. The other rows stay tappable.
    private func toggle(_ row: DashboardHabit) {
        guard row.isEditable, busyHabits[row.id] == nil,
              let habit = store.habits.first(where: { $0.id.uuidString == row.id }) else { return }
        let dayID = DayKey.key(for: store.today)
        busyHabits[row.id, default: 0] += 1
        heldHabits[dayID, default: [:]][row.id] = row.isDone
        store.toggleDone(habit)

        Task {
            try? await Task.sleep(for: HomeHabitOrder.moveDelay)
            let due = dueHabits(on: store.today)
            var held = heldHabits[dayID] ?? [:]
            let before = HomeHabitOrder.arrange(due, held: held)
            held[row.id] = nil
            let moving = HomeHabitOrder.moving(from: before, to: HomeHabitOrder.arrange(due, held: held))
            for id in moving { busyHabits[id, default: 0] += 1 }
            withAnimation(reduceMotion ? nil : .spring(duration: HomeHabitOrder.moveDuration)) {
                heldHabits[dayID]?[row.id] = nil
                if heldHabits[dayID]?.isEmpty == true { heldHabits[dayID] = nil }
            }
            try? await Task.sleep(for: .seconds(HomeHabitOrder.moveDuration))
            for id in moving { release(id) }
            release(row.id)
        }
    }

    private func release(_ id: String) {
        let count = (busyHabits[id] ?? 1) - 1
        busyHabits[id] = count > 0 ? count : nil
    }

    private var constellationProgress: ConstellationProgress {
        ConstellationProgress(totalPoints: store.constellations.total)
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Group {
                if let selectedDay {
                    dashboard(for: selectedDay)
                } else {
                    ContentUnavailableView(
                        String(localized: "ما فيه بيانات"),
                        systemImage: "calendar"
                    )
                    .foregroundStyle(AppTheme.text)
                }
            }
            .background { StarryBackground().environment(\.meteorLane, .home) }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $isShowingStars) {
                // «سمائي»: نفس تجربة تبويب «نجمتي» مع زر رجوع
                MySkyView(selectedTab: $selectedTab, showsBackButton: true)
            }
        }
        .environment(\.layoutDirection, appLayoutDirection)
        // If the app stays open past midnight, move the selection to the new day.
        .onChange(of: store.today) { oldDay, newDay in
            if selectedDayID == DayKey.key(for: oldDay) {
                selectedDayID = DayKey.key(for: newDay)
            }
        }
    }

    private func dashboard(for day: DailyDashboard) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            DashboardHeader(
                greeting: day.greeting,
                dateText: day.dateText,
                streakDays: day.streakDays,
                // Najima's word on today's habits left (Phase 4); only on today, when it has habits.
                habitsLeft: isTodaySelected && !day.habits.isEmpty
                    ? day.habits.filter { !$0.isDone }.count : nil,
                // The same streak card again after a missed day (Lamis/StreakCard.swift); it shows the
                // restore, or that this month's was used, as when it first appeared.
                onRestoreStreak: store.streakRestoreDay != nil ? { store.isStreakCardRequested = true } : nil
            )
            // الإعدادات (المظهر، الحساب وتسجيل الخروج) في الزاوية المقابلة للتحية
            .overlay(alignment: .topTrailing) {
                SettingsButton()
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Button {
                        isShowingStars = true
                    } label: {
                        HomeConstellationCard(
                            index: constellationIndex,
                            points: store.constellationPoints(constellationIndex),
                            nextUnlocked: !store.constellations.openIndices.isEmpty
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    WeekDaysView(days: days, selectedDayID: $selectedDayID)
                        .environment(\.layoutDirection, appLayoutDirection)

                    HabitsSection(
                        habits: day.habits,
                        title: habitsTitle(for: day),
                        note: dayNote(for: day),
                        onToggle: toggle
                    )
                    .padding(.horizontal, -20)
                    .padding(.bottom, 24)
                    .environment(\.layoutDirection, appLayoutDirection)
                }
            }
            .scrollIndicators(.hidden)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        .padding(.horizontal, 20)
        .padding(.top, 25)
        // The tab bar is drawn once by RootView (Lamis/RootView.swift), so it stays still between tabs.
        .padding(.bottom, 8)
    }

    // «عاداتك اليوم» only on today; another day shows its name («عادات الأحد»).
    private func habitsTitle(for day: DailyDashboard) -> String? {
        if isTodaySelected { return String(localized: "عاداتك اليوم") }
        // The day id is "yyyy-MM-dd" in the device's time zone (DayKey).
        let parts = day.id.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3,
              let date = DayKey.calendar().date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
        else { return nil }
        let weekday = date.formatted(.dateTime.weekday(.wide).locale(appLocale))
        return String(localized: "عادات \(weekday)")
    }

    private func dayNote(for day: DailyDashboard) -> String? {
        if day.habits.isEmpty {
            // Never added a single real habit yet, on any day — a different message than
            // "none due today", which already has habits elsewhere (2026-12-23, her request).
            if store.habits.filter({ !$0.isDemoData }).isEmpty {
                return byGender(male: String(localized: "لسى ما ضفت عادات"),
                                 female: String(localized: "لسى ما ضفتي عادات"))
            }
            return String(localized: "ما عندك عادات في هذا اليوم")
        }
        if isTodaySelected { return nil }
        return day.habits.first?.isFuture == true
            ? byGender(male: String(localized: "ما تقدر تنجز عادات يوم ما جاء"), female: String(localized: "ما تقدرين تنجزين عادات يوم ما جاء"))
            : String(localized: "الأيام اللي راحت للعرض بس")
    }
}

// MARK: - Header

struct DashboardHeader: View {
    let greeting: String
    let dateText: String
    let streakDays: Int
    var habitsLeft: Int? = nil
    // Set while a missed day can still be restored: the streak opens the streak card again
    // (Lamis/StreakCard.swift). Otherwise the streak is only shown, as before.
    var onRestoreStreak: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(greeting)
                .font(.title)
                .bold()
                .foregroundStyle(AppTheme.text)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                // يبعد عن زر الإعدادات اللي في نفس السطر
                .padding(.trailing, 52)

            Text(dateText)
                .font(.headline)
                .fontWeight(.medium)
                .foregroundStyle(Theme.pink.opacity(0.8))

            HStack(alignment: .center, spacing: 10) {
                if let onRestoreStreak {
                    Button(action: onRestoreStreak) { streakCapsule }
                        .buttonStyle(.plain)
                        .accessibilityHint(byGender(male: String(localized: "تقدر ترجّع الستريك مرة وحدة في الشهر."),
                                                    female: String(localized: "تقدرين ترجّعين الستريك مرة وحدة في الشهر.")))
                } else {
                    streakCapsule
                }

                Spacer(minLength: 0)

                // Najima with how many of today's habits are left (Lamis/DayCountText.swift).
                if let habitsLeft {
                    HStack(spacing: 6) {
                        Image("starWink")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 30, height: 30)
                            .accessibilityHidden(true)
                        Text(habitsLeftText(habitsLeft))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .padding(.leading, 6)
                    .padding(.trailing, 12)
                    .padding(.vertical, 4)
                    .background(Theme.card, in: Capsule())
                    .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var streakCapsule: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
            Text(streakDaysText(streakDays))   // Lamis/DayCountText.swift
                .font(.subheadline)
            // A restore is waiting: a small gold mark says the streak can be tapped.
            if onRestoreStreak != nil {
                Image(systemName: "arrow.counterclockwise")
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.gold)
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(AppTheme.points)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Theme.card)
        .clipShape(Capsule())
        .overlay {
            Capsule()
                .stroke(Theme.border, lineWidth: 1)
        }
    }
}

#Preview {
    HomeView()
        .environment(HabitStore.preview)
}
