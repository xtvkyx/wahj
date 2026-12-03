import SwiftUI

// One habit: a ring button on the right (one tap completes today; the ring fills and the
// icon turns pink), and a favorite star on the left. The habit's times per day only set how
// many reminders it sends; it never changes how the habit is completed.
struct HabitCard: View {
    var habit: Habit
    var onLog: () -> Void
    var onToggleFavorite: () -> Void
    // The ⋯ menu (shown when both are given): Edit, and Delete (which asks first).
    var onEdit: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil

    private var isDone: Bool { habit.isDoneToday || habit.isFinished }
    private var ringProgress: Double { isDone ? 1 : 0 }

    var body: some View {
        HStack(spacing: 14) {
            ringButton

            VStack(alignment: .leading, spacing: 8) {
                Text(habit.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.text)
                    .strikethrough(habit.isDoneToday, color: Theme.pink)

                // Today: the streak.
                if !habit.isFinished && habit.streak > 0 {
                    Label("\(arabicNumber(habit.streak)) أيام", systemImage: "flame.fill")
                        .labelStyle(StreakLabelStyle())
                        .font(.caption)
                        .foregroundStyle(AppTheme.text.opacity(0.7))
                }

                journeyRow
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Favorite star, on the left like the original design.
            Button(action: onToggleFavorite) {
                Image(systemName: habit.isFavorite ? "star.fill" : "star")
                    .font(.title)
                    .foregroundStyle(habit.isFavorite ? Theme.starLit : Theme.pink)
                    // Soft glow, only on the filled star.
                    .shadow(color: habit.isFavorite ? Theme.starLit.opacity(0.55) : .clear, radius: 6)
            }
            .accessibilityLabel(habit.isFavorite ? String(localized: "إزالة من المفضلة") : String(localized: "إضافة إلى المفضلة"))

            if let onEdit, let onDelete {
                Menu {
                    Button("تعديل", systemImage: "pencil", action: onEdit)
                    Button("حذف", systemImage: "trash", role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(width: 32, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("خيارات العادة")
            }
        }
        .padding(14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(isDone ? Theme.pink.opacity(0.7) : Theme.border, lineWidth: 1)
        )
    }

    // The whole journey: a thin bar plus "5 of 14 days" (or "journey complete").
    private var journeyRow: some View {
        let progress = Double(habit.completedDays) / Double(max(habit.durationDays, 1))

        return HStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppTheme.text.opacity(0.12))
                    Capsule()
                        .fill(Theme.pink)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 6)
            .animation(.snappy, value: habit.completedDays)

            Text(habit.isFinished
                 ? String(localized: "اكتملت الرحلة")
                 : String(localized: "\(arabicNumber(habit.completedDays)) من \(arabicNumber(habit.durationDays)) يوم"))
                .font(.caption2)
                .foregroundStyle(AppTheme.text.opacity(0.6))
                .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("الرحلة")
        .accessibilityValue(habit.isFinished
            ? String(localized: "اكتملت")
            : String(localized: "\(arabicNumber(habit.completedDays)) من \(arabicNumber(habit.durationDays)) يوم"))
    }

    // One tap completes today, like on the home page; tapping a completed habit undoes
    // today. Taps are ignored (not passed to the card) when today can't change.
    private var ringButton: some View {
        Button {
            if habit.isDoneToday || habit.canLogToday { onLog() }
        } label: {
            ZStack {
                Circle()
                    .stroke(AppTheme.text.opacity(0.12), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(Theme.pink, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: habit.icon)
                    .font(.title3)
                    .foregroundStyle(isDone ? Theme.pink : AppTheme.text)
            }
            .frame(width: 58, height: 58)
            .animation(.snappy, value: isDone)
        }
        .sensoryFeedback(.increase, trigger: habit.isDoneToday) { _, done in done }
        .accessibilityLabel(habit.name)
        .accessibilityValue(isDone ? String(localized: "تم") : String(localized: "لم يتم"))
    }
}

// Pink flame icon next to the streak number.
struct StreakLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 3) {
            configuration.icon.foregroundStyle(Theme.pink)
            configuration.title
        }
    }
}
