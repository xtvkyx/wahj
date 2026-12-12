import SwiftUI

// صف الأيام: يتسحب لورا عشان الأيام اللي راحت، ويفتح على اليوم المختار.
// شكل كل يوم نفسه؛ أسبوع كامل (٧ أيام) يبان في الشاشة.
struct WeekDaysView: View {
    let days: [DailyDashboard]
    @Binding var selectedDayID: String

    private let spacing: CGFloat = 6

    var body: some View {
        GeometryReader { geometry in
            // عرض اليوم محسوب عشان ٧ أيام تعبّي العرض مثل قبل
            let tileWidth = (geometry.size.width - spacing * 6) / 7

            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: spacing) {
                        ForEach(days) { day in
                            dayButton(day)
                                .frame(width: tileWidth)
                                .id(day.id)
                        }
                    }
                }
                .onAppear {
                    proxy.scrollTo(selectedDayID, anchor: .center)
                }
            }
        }
        .frame(height: 86)
    }

    private func dayButton(_ day: DailyDashboard) -> some View {
        Button {
            selectedDayID = day.id
        } label: {
            VStack(spacing: 5) {
                Text(day.weekdaySymbol)
                    .font(.system(size: 14, weight: .medium))

                Text(day.dayNumber)
                    .font(.system(size: 16, weight: .bold))

                // The day's star (Phase 4): full, half or empty; nothing for days without habits
                // or still to come. Gold stays for earned stars (Lamis/DayCountText.swift).
                dayStar(day)
                    .frame(height: 14)
            }
            // The selected day (today by default) in the Khuzama accent, like the other selected
            // elements; it was the bright cream (Phase 4, Lamis's feedback).
            .foregroundStyle(
                selectedDayID == day.id
                ? AppTheme.onAccent
                : Theme.pink
            )
            .frame(maxWidth: .infinity)
            .frame(height: 82)
            .background(selectedDayID == day.id ? AppTheme.accent : Theme.card.opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(selectedDayID == day.id ? Color.clear : Theme.border, lineWidth: 1)
            }
            // مساحة للإطار عشان ما ينقص من فوق وتحت
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(day.dateText)")
    }

    private func starState(_ day: DailyDashboard) -> DayStarState {
        DayStarState(done: day.habits.filter(\.isDone).count, total: day.habits.count,
                     isFuture: day.habits.first?.isFuture == true)
    }

    @ViewBuilder
    private func dayStar(_ day: DailyDashboard) -> some View {
        let state = starState(day)
        if let symbol = state.symbol {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                // Earned light in gold; a missed day stays a quiet outline in the tile's colour.
                // (On the selected tile it takes the label colour, readable on the Khuzama fill.)
                .foregroundStyle(selectedDayID == day.id ? AnyShapeStyle(AppTheme.onAccent)
                                 : state == .empty ? AnyShapeStyle(.secondary) : AnyShapeStyle(Theme.starLit))
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    WeekDaysView(
        days: SampleDashboardData.days,
        selectedDayID: .constant(SampleDashboardData.days[0].id)
    )
    .padding()
}
