import SwiftUI
import TipKit

struct LamisView: View {
    @Environment(HabitStore.self) private var store
    @Binding var selectedTab: Int
    @State private var editingHabit: Habit?
    @State private var isAddingHabit = false
    // Asked before deleting; past completions (and their points) stay in the log.
    @State private var deletingHabit: Habit?
    // The one-time swipe tip (Lamis/WahjTips.swift) and whether TipKit shows it now.
    private let swipeTip = SwipeHabitTip()
    @State private var isSwipeTipAvailable = false

    // Today's habits: favorites (starred) first, then the rest;
    // inside each group, not-done habits come before done ones.
    private var todayHabits: [Habit] {
        Self.todayOrder(store.habits.filter { $0.isScheduledToday && !$0.isFinished })
    }

    // What the comment above has said since 2026-11-19. The code put not-done before done first
    // and favorites first only inside each, so a starred habit already done today stayed under
    // every unfinished one. Now a starred habit is at the top of Today, done or not (Lamis,
    // 2026-12-18). Priority only orders inside a section: it never moves a habit to another one.
    static func todayOrder(_ today: [Habit]) -> [Habit] {
        let notDoneFirst = { (habits: [Habit]) in habits.filter { !$0.isDoneToday } + habits.filter(\.isDoneToday) }
        return notDoneFirst(today.filter(\.isFavorite)) + notDoneFirst(today.filter { !$0.isFavorite })
    }
    private var otherHabits: [Habit] {
        favoritesFirst(store.habits.filter { !$0.isScheduledToday && !$0.isFinished })
    }
    private var finishedHabits: [Habit] { favoritesFirst(store.habits.filter(\.isFinished)) }

    private func favoritesFirst(_ habits: [Habit]) -> [Habit] {
        habits.filter(\.isFavorite) + habits.filter { !$0.isFavorite }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("عاداتي")
                            .font(.largeTitle).bold()
                            .foregroundStyle(AppTheme.text)
                        // Every habit on this page, in all its sections (like the date under
                        // Home's greeting); follows store.habits as habits are added or deleted.
                        if !store.habits.isEmpty {
                            Text(habitsTotalText(store.habits.count))   // Lamis/DayCountText.swift
                                .font(.headline)
                                .fontWeight(.medium)
                                .foregroundStyle(Theme.pink.opacity(0.8))
                        }
                    }
                    Spacer()

                    Button {
                        WahjTips.usedAddHabit()
                        isAddingHabit = true
                    } label: {
                        // Same theme-tinted glass as the other secondary controls.
                        Image(systemName: "plus")
                            .font(.headline)
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 48, height: 48)
                            .background(WahjGlass(shape: Circle()))
                    }
                    .accessibilityLabel(byGender(male: String(localized: "أضف عادة"), female: String(localized: "أضيفي عادة")))
                    .popoverTip(AddHabitTip())
                }

                if store.habits.isEmpty {
                    emptyState
                } else {
                    // A plain, see-through List (same cards and spacing as before) so each card has
                    // native swipe actions on every supported iOS: swipe actions outside a List
                    // need iOS 27 (swipeActionsContainer), and Wahj supports iOS 17.
                    List {
                        // Once: a habit can be swiped to edit or delete it (Lamis/WahjTips.swift).
                        // Only while TipKit says it's available, so no empty row stays behind.
                        if isSwipeTipAvailable {
                            row(TipView(swipeTip).tipBackground(AppTheme.surface))
                        }

                        ForEach(todayHabits) { habit in
                            row(card(for: habit))
                        }

                        if !otherHabits.isEmpty {
                            row(sectionTitle(String(localized: "مو اليوم")))
                            ForEach(otherHabits) { habit in
                                row(card(for: habit).opacity(0.55))
                            }
                        }

                        if !finishedHabits.isEmpty {
                            row(sectionTitle(String(localized: "مكتملة")))
                            ForEach(finishedHabits) { habit in
                                row(card(for: habit))
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .environment(\.defaultMinListRowHeight, 0)
                    .animation(.snappy, value: store.habits.map(\.todayCount))
                    .scrollIndicators(.hidden)
                }
            }
            .padding()
            .background { StarryBackground().environment(\.meteorLane, .myHabits) }
            // Add and Edit Habit open as a bottom sheet (over the page and the tab bar).
            .sheet(item: $editingHabit) { habit in
                AddHabitView(editing: habit)
            }
            .confirmationDialog(
                "حذف العادة؟",
                isPresented: Binding(get: { deletingHabit != nil }, set: { if !$0 { deletingHabit = nil } }),
                titleVisibility: .visible,
                presenting: deletingHabit
            ) { habit in
                Button("حذف \(habit.name)", role: .destructive) {
                    store.delete(habit)
                    deletingHabit = nil
                }
                Button("إلغاء", role: .cancel) { deletingHabit = nil }
            } message: { _ in
                Text("تنحذف العادة وتذكيراتها، وتبقى نقاطك ونجومك اللي جمعتها.")
            }
            // The tab bar tip waits until the sheet has closed, so it never shows over the form.
            .sheet(isPresented: $isAddingHabit, onDismiss: WahjTips.closedAddHabit) {
                AddHabitView()
            }
        }
        .environment(\.layoutDirection, appLayoutDirection)
        // The swipe tip needs a habit card, and waits until My Habits has been left once after
        // the Add Habit tip (Lamis/WahjTips.swift).
        .onChange(of: store.habits.isEmpty, initial: true) { _, isEmpty in
            SwipeHabitTip.hasHabits = !isEmpty
        }
        .onDisappear { WahjTips.leftMyHabits() }
        // Editing or deleting a habit (swipe, tap, long press or VoiceOver) ends the swipe tip.
        .onChange(of: editingHabit != nil || deletingHabit != nil) { _, started in
            if started { WahjTips.editedOrDeletedHabit() }
        }
        .task {
            for await status in swipeTip.statusUpdates {
                withAnimation(.snappy) { isSwipeTipAvailable = status == .available }
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.bold())
            .foregroundStyle(AppTheme.text.opacity(0.6))
            .padding(.top, 8)
    }

    // One List row that looks like the earlier stack: no separator or row background, the same
    // 14-point gap between cards, the page's own margins.
    private func row(_ content: some View) -> some View {
        content
            .listRowInsets(EdgeInsets(top: 7, leading: 0, bottom: 7, trailing: 0))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }

    private func card(for habit: Habit) -> some View {
        HabitCard(habit: habit,
                  onLog: { store.toggleDone(habit) },
                  // Starred habits slide to the top: animated only for this change.
                  onToggleFavorite: { withAnimation(.snappy(duration: 0.35)) { store.toggleFavorite(habit) } })
            // In a List row, each button on the card (ring, star) takes only its own taps.
            .buttonStyle(.borderless)
            // Swipe the card to edit or delete it (replaces the ⋯ menu). The system mirrors the swipe
            // for Arabic (right to left). Delete still asks first, so no full swipe and no
            // destructive role (that would slide the card away before the answer).
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button { deletingHabit = habit } label: {
                    Label("حذف", systemImage: "trash")
                }
                .tint(AppTheme.error)
                Button { editingHabit = habit } label: {
                    Label("تعديل", systemImage: "pencil")
                }
                .tint(AppTheme.accent)
            }
            // The card and everything inside it (ring, star, ⋯ menu) move as one unit when the
            // list reorders, and a starred card passes in front instead of overlapping.
            .geometryGroup()
            .zIndex(habit.isFavorite ? 1 : 0)
            // Tap a card to edit it; long-press for more options.
            .contentShape(RoundedRectangle(cornerRadius: 24))
            .onTapGesture { editingHabit = habit }
            .accessibilityAction(named: String(localized: "تعديل")) { editingHabit = habit }
            .contextMenu {
                Button("تعديل", systemImage: "pencil") {
                    editingHabit = habit
                }
                Button("حذف", systemImage: "trash", role: .destructive) {
                    deletingHabit = habit
                }
            }
    }

    // Shown when there are no habits yet.
    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            Image("app icon?")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .accessibilityHidden(true)
            Text(byGender(male: String(localized: "ابدأ أول عادة"), female: String(localized: "ابدئي أول عادة")))
                .font(.title2.bold())
                .foregroundStyle(AppTheme.text)
            Text("كل نجمة تبدأ بخطوة صغيرة")
                .foregroundStyle(AppTheme.text.opacity(0.7))
            ActionButton(title: byGender(male: String(localized: "أضف عادة"), female: String(localized: "أضيفي عادة")), icon: "plus", isPrimary: true) {
                isAddingHabit = true
            }
            .padding(.horizontal, 40)
            .padding(.top, 8)
            Spacer()
        }
    }
}

#Preview {
    LamisView(selectedTab: .constant(1))
        .environment(HabitStore.preview)
}
