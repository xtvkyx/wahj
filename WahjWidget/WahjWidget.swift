//
//  WahjWidget.swift
//  WahjWidget
//
//  One prototype widget — a single .systemSmall "progress snapshot": today's habits done out of
//  today's due count, and the current streak. Reads only the coarse WahjWidgetSnapshot
//  (Shared/WidgetSnapshot.swift / WidgetSnapshot.swift in this target), written by HabitStore
//  whenever real progress changes — never a specific habit's name, never Friends/journey data.
//  No continuous animation (WidgetKit renders a static snapshot per timeline entry), no
//  invented numbers when nothing is known yet, and no promise of live/instant updates: the
//  timeline uses `.never` and relies entirely on the app calling WidgetCenter.reloadTimelines,
//  itself still subject to iOS's own refresh budget.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: .now, snapshot: Self.placeholderSnapshot)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        completion(SnapshotEntry(date: .now, snapshot: context.isPreview ? Self.placeholderSnapshot : WahjWidgetSnapshot.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let entry = SnapshotEntry(date: .now, snapshot: WahjWidgetSnapshot.load())
        completion(Timeline(entries: [entry], policy: .never))
    }

    static let placeholderSnapshot = WahjWidgetSnapshot(
        hasHabits: true, habitsDueToday: 3, habitsDoneToday: 1, streak: 4,
        constellationName: "الدب الأصغر", constellationPoints: 35, isArabic: true, isMale: nil, generatedAt: .now)
}

struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: WahjWidgetSnapshot?
}

struct WahjWidgetEntryView: View {
    @Environment(\.colorScheme) private var colorScheme
    var entry: Provider.Entry

    private var snapshot: WahjWidgetSnapshot? { entry.snapshot }
    private var isArabic: Bool { snapshot?.isArabic ?? true }

    // The Khuzama palette's documented values (README "Palette" table / Shared/Theme.swift),
    // hardcoded here rather than read from the app's Color Set assets: a widget extension has
    // its own asset catalog/bundle, and duplicating one color is far simpler than duplicating
    // the whole catalog for a first prototype.
    private var bg: Color {
        colorScheme == .dark ? Color(red: 0x33 / 255, green: 0x20 / 255, blue: 0x3F / 255)
                              : Color(red: 0xF7 / 255, green: 0xF1 / 255, blue: 0xFB / 255)
    }
    private var accent: Color {
        colorScheme == .dark ? Color(red: 0xC6 / 255, green: 0xA7 / 255, blue: 0xE6 / 255)
                              : Color(red: 0x74 / 255, green: 0x47 / 255, blue: 0x93 / 255)
    }
    private var gold: Color {
        colorScheme == .dark ? Color(red: 0xFF / 255, green: 0xEB / 255, blue: 0xA6 / 255)
                              : Color(red: 0xB7 / 255, green: 0x79 / 255, blue: 0x1F / 255)
    }
    private var text: Color {
        colorScheme == .dark ? Color(red: 1, green: 0xF4 / 255, blue: 0xFD / 255)
                              : Color(red: 0x38 / 255, green: 0x20 / 255, blue: 0x4A / 255)
    }
    private var textSecondary: Color { text.opacity(0.62) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image("starWink")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                Spacer()
            }

            Spacer(minLength: 2)

            if let snapshot, snapshot.hasHabits, snapshot.habitsDueToday > 0 {
                Text(isArabic ? "\(arabicDigits(snapshot.habitsDoneToday)) / \(arabicDigits(snapshot.habitsDueToday))"
                              : "\(snapshot.habitsDoneToday)/\(snapshot.habitsDueToday)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(text)
                Text(isArabic ? "عادات اليوم" : "habits today")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(textSecondary)

                if snapshot.streak > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(gold)
                        Text(isArabic ? "\(arabicDigits(snapshot.streak)) يوم متتالي" : "\(snapshot.streak)-day streak")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(textSecondary)
                    }
                    .padding(.top, 2)
                }
            } else if let snapshot, snapshot.hasHabits {
                // Real habits exist, just nothing due today — never show a fake "0/0".
                Text(isArabic ? "ولا عادة عليك اليوم" : "Nothing due today")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(text)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                // No snapshot yet (fresh install, App Group not populated) or no habits at all.
                Text(isArabic ? "ابدأ أول عادة" : "Start your first habit")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(16)
        .environment(\.layoutDirection, isArabic ? .rightToLeft : .leftToRight)
        .containerBackground(bg, for: .widget)
    }

    // Western digits still read fine in this exact phrase, but the app's own convention is
    // Arabic-Indic digits in Arabic text (Shared/HabitStore.swift's `arabicNumber`, not callable
    // here across the target boundary) — small, local, same mapping, only for 0...9 since a
    // streak this widget shows is never shown past a couple of digits anyway.
    private func arabicDigits(_ n: Int) -> String {
        let map: [Character: Character] = ["0": "٠", "1": "١", "2": "٢", "3": "٣", "4": "٤",
                                           "5": "٥", "6": "٦", "7": "٧", "8": "٨", "9": "٩"]
        return String(n).map { map[$0] ?? $0 }.map(String.init).joined()
    }
}

struct WahjWidget: Widget {
    let kind: String = "WahjWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WahjWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("وهج")
        .description("نظرة سريعة على عاداتك اليوم.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    WahjWidget()
} timeline: {
    SnapshotEntry(date: .now, snapshot: WahjWidgetSnapshot(
        hasHabits: true, habitsDueToday: 3, habitsDoneToday: 1, streak: 4,
        constellationName: "الدب الأصغر", constellationPoints: 35, isArabic: true, isMale: nil, generatedAt: .now))
    SnapshotEntry(date: .now, snapshot: nil)
}
