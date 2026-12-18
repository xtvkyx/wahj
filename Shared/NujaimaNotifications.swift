//
//  NujaimaNotifications.swift
//  Shared
//
//  Notifications in Nujaima's voice, built from the user's real progress.
//
//  What is scheduled (for the next 7 days, rebuilt whenever habits or
//  completions change and when the app comes back to the front):
//    • reminder  — at the time the user chose for a habit, once per time a day
//                  (spread through the day, see Lamis/ReminderTimes.swift)
//    • morning   — 9:00 AM every day: a good-morning greeting, with or without habits
//    • evening   — 8:00 PM every day: a general good-evening greeting, with or without habits
//    • nudge     — 8:30 PM: the due habits that have no reminder time (a habit reminder of its own)
//    • streak    — 9:30 PM today, only if today isn't complete and there is a streak to keep
//    • miss you  — 7 days after the last time the app was opened
//  Nothing is sent for a habit that is already done, finished or not due that day.
//  Notifications show only the Wahj app icon (no attached picture since 2026-12-14).
//

import SwiftUI
import UserNotifications

// MARK: - Plan

struct NotificationItem: Equatable {
    enum Kind: String { case reminder, morning, evening, nudge, streak, missYou }

    let id: String
    let kind: Kind
    let date: Date
    let title: String
    let body: String

    // Nujaima's expression for this kind of message.
    var imageName: String {
        switch kind {
        case .reminder, .morning: return "starWink"
        case .evening, .nudge, .streak: return "starCharacter"
        case .missYou: return "starSleeping"
        }
    }
}

enum NotificationPlanner {
    static let idPrefix = "wahj.nujaima."
    static let morningTime = (hour: 9, minute: 0)
    static let eveningTime = (hour: 20, minute: 0)
    // The evening nudge for due habits without a reminder time (2026-12-18: its own notification,
    // after the general evening greeting instead of replacing it).
    static let nudgeTime = (hour: 20, minute: 30)
    static let streakTime = (hour: 21, minute: 30)
    static let missYouAfterDays = 7
    static let maxPending = 60   // iOS keeps at most 64 pending notifications per app
    // The good-morning greetings within this time from now always get a place (today's and tomorrow's).
    static let guaranteedMorningHorizon: TimeInterval = 48 * 60 * 60

    struct Snapshot {
        var habits: [Habit]
        var isDue: (Habit, Date) -> Bool
        var isCompletedToday: (Habit) -> Bool
        var streak: Int
        var constellationName: String
        var constellationPoints: Int
        var name: String
    }

    static func plan(_ s: Snapshot, now: Date = .now, calendar: Calendar = .current) -> [NotificationItem] {
        var items: [NotificationItem] = []
        var greetings: [NotificationItem] = []   // the daily good morning / good evening
        let today = calendar.startOfDay(for: now)
        let soon = now.addingTimeInterval(60)
        let habits = s.habits.filter { !$0.isDemoData }

        func at(_ day: Date, _ hour: Int, _ minute: Int) -> Date? {
            calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day)
        }

        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            let dayKey = DayKey.key(for: day)
            let due = habits.filter { habit in
                s.isDue(habit, day) && !(offset == 0 && s.isCompletedToday(habit))
            }

            // 1. The user's own reminder times: one per time a day, from the chosen time
            //    (see Lamis/ReminderTimes.swift). Each gets its own id, so none replaces another.
            for habit in due where habit.reminderEnabled {
                let time = calendar.dateComponents([.hour, .minute], from: habit.reminderTime)
                let start = (time.hour ?? 20) * 60 + (time.minute ?? 0)
                for (slot, minute) in ReminderTimes.minutes(start: start, count: habit.dailyGoal).enumerated() {
                    guard let fire = at(day, minute / 60, minute % 60), fire > soon else { continue }
                    let key = slot == 0 ? habit.name : "\(habit.name).\(slot)"
                    let text = NotificationCopy.reminder(habit: habit.name, star: s.constellationName,
                                                         points: s.constellationPoints, seed: seed(dayKey, key),
                                                         hour: minute / 60, name: s.name)
                    let id = "\(idPrefix)reminder.\(habit.id.uuidString).\(dayKey)" + (slot == 0 ? "" : ".\(slot)")
                    items.append(NotificationItem(id: id, kind: .reminder, date: fire,
                                                  title: text.title, body: text.body))
                }
            }

            // 2. Daily greetings, general and independent of habits (Lamis, 2026-12-18): good morning at
            //    9:00 and good evening at 8 PM, every day, with or without habits; never replaced or
            //    skipped because of a habit. One id per day each, so rebuilding never duplicates them.
            //    A habit reminder at that same minute is merged into the greeting (one notification:
            //    the greeting's title and line, then each reminder's line); the merged one keeps the
            //    reminder's priority within iOS's limit.
            func addGreeting(_ greeting: NotificationItem) {
                let same = items.filter { $0.kind == .reminder && $0.date == greeting.date }
                guard !same.isEmpty else { greetings.append(greeting); return }
                items.removeAll { $0.kind == .reminder && $0.date == greeting.date }
                items.append(NotificationItem(id: greeting.id, kind: greeting.kind, date: greeting.date, title: greeting.title,
                                              body: ([greeting.body] + same.map(\.body)).joined(separator: "\n")))
            }
            if let fire = at(day, morningTime.hour, morningTime.minute), fire > soon {
                let text = NotificationCopy.morningGreeting(name: s.name, seed: seed(dayKey, "morning"))
                addGreeting(NotificationItem(id: "\(idPrefix)morning.\(dayKey)", kind: .morning,
                                             date: fire, title: text.title, body: text.body))
            }
            if let fire = at(day, eveningTime.hour, eveningTime.minute), fire > soon {
                let text = NotificationCopy.eveningGreeting(name: s.name, seed: seed(dayKey, "evening"))
                addGreeting(NotificationItem(id: "\(idPrefix)evening.\(dayKey)", kind: .evening,
                                             date: fire, title: text.title, body: text.body))
            }
            // 2b. A habit reminder of its own at 8:30 PM: the due habits that have no reminder time.
            let quiet = due.filter { !$0.reminderEnabled }
            if !quiet.isEmpty, let fire = at(day, nudgeTime.hour, nudgeTime.minute), fire > soon {
                let text = NotificationCopy.evening(habits: quiet.map(\.name), star: s.constellationName,
                                                    name: s.name, seed: seed(dayKey, "evening"))
                items.append(NotificationItem(id: "\(idPrefix)nudge.\(dayKey)", kind: .nudge,
                                              date: fire, title: text.title, body: text.body))
            }
            guard !due.isEmpty else { continue }

            // 3. Today only: keep the streak alive.
            if offset == 0, s.streak > 0,
               let fire = at(day, streakTime.hour, streakTime.minute), fire > soon {
                let text = NotificationCopy.streak(days: s.streak, remaining: due.count, seed: seed(dayKey, "streak"))
                items.append(NotificationItem(id: "\(idPrefix)streak.\(dayKey)", kind: .streak,
                                              date: fire, title: text.title, body: text.body))
            }
        }

        // The nearest ones first, within iOS's limit. The good-morning greetings of the next two
        // days always have their place (2026-12-18): with nine or more reminders a day the week's
        // reminders filled every place, so no good morning was sent at all, not even today's.
        // Then the user's reminders, evening nudges and streak alert, nearest first; the other
        // greetings use the room that's left. Only the furthest reminders (about six days ahead)
        // can wait; the plan is rebuilt whenever Wahj opens or a habit changes, so they're
        // scheduled then.
        // Both greetings of the next two days always have their place (2026-12-18: evening too).
        let soonMornings = greetings
            .filter { $0.date < now.addingTimeInterval(Self.guaranteedMorningHorizon) }
            .sorted { $0.date < $1.date }
        let reminderRoom = maxPending - 1 - soonMornings.count
        var plan = Array(items.sorted { $0.date < $1.date }.prefix(reminderRoom))
        let room = max(reminderRoom - plan.count, 0)
        let otherGreetings = greetings.filter { greeting in !soonMornings.contains { $0.id == greeting.id } }
        plan += soonMornings + otherGreetings.sorted { $0.date < $1.date }.prefix(room)
        plan.sort { $0.date < $1.date }

        // 4. If the app isn't opened for a week, Nujaima says she misses you. Always kept
        //    (it's the latest one, so with many reminders the limit would otherwise drop it).
        if !habits.isEmpty,
           let day = calendar.date(byAdding: .day, value: missYouAfterDays, to: today),
           let fire = at(day, 19, 0) {
            let text = NotificationCopy.missYou(star: s.constellationName, name: s.name)
            plan.append(NotificationItem(id: "\(idPrefix)missyou", kind: .missYou,
                                         date: fire, title: text.title, body: text.body))
        }

        return plan
    }

    // Same text for the same day and habit (so rescheduling doesn't reshuffle it),
    // different from one day to the next.
    private static func seed(_ a: String, _ b: String) -> Int {
        (a + b).unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0x7FFF_FFFF }
    }
}

// MARK: - Copy (Nujaima's voice, for everyone)

enum NotificationCopy {
    struct Text { let title: String; let body: String }

    // A reminder at the habit's own time. Morning (before noon) and evening (from 5 PM) ones greet
    // the person by their saved name in a warmer, personal tone (Lamis, 2026-12-12); midday ones
    // keep Nujaima's star messages. Same times and number of notifications as before.
    static func reminder(habit: String, star: String, points: Int, seed: Int,
                         hour: Int = 12, name: String = "") -> Text {
        if hour < 12 { return morning(habit: habit, name: name, seed: seed) }
        if hour >= 17 { return evening(habits: [habit], star: star, name: name, seed: seed) }
        let left = max(HabitProgress.pointsPerConstellation - points, 0)
        let bodies = [
            String(localized: "حان وقت \(habit)، إنجاز واحد ويضوي جزء جديد من \(star)"),
            String(localized: "نجيمة تنتظرك! \(habit) يقربك ٥ نقاط من نجمتك"),
            String(localized: "خطوة صغيرة اليوم تضوي نجمتك بكرة، يلا \(habit)"),
            String(localized: "\(habit) وقتها الحين، نجمتك متحمسة تشوفك"),
            left > 0 ? String(localized: "باقي \(pointsCount(left)) وتكتمل مجموعة \(star)، نبدأ \(habit) الحين؟")
                     : String(localized: "نجوم \(star) تلمع بفضلك، وقت \(habit)")
        ]
        let titles = [String(localized: "نجيمة تناديك"), String(localized: "وقت عادتك"), String(localized: "نجيمة هنا")]
        return Text(title: titles[seed % titles.count], body: bodies[seed % bodies.count])
    }

    // Morning: a warm start to the day, with the person's name in the title when we have it.
    static func morning(habit: String, name: String, seed: Int) -> Text {
        let titles = name.isEmpty
            ? [String(localized: "صباح الخير"), String(localized: "يوم جديد"), String(localized: "صباحك نور")]
            : [String(localized: "صباح الخير يا \(name)"), String(localized: "صباحك نور يا \(name)"),
               String(localized: "يوم جديد يا \(name)")]
        let bodies = [
            String(localized: "وش أهم شيء ودك تنجزه اليوم؟ \(habit) بداية حلوة"),
            byGender(male: String(localized: "متحمس تبدأ إنجازاتك اليوم؟ \(habit) أول خطوة"),
                     female: String(localized: "متحمسة تبدئين إنجازاتك اليوم؟ \(habit) أول خطوة"),
                     unset: String(localized: "يوم جديد وإنجازات جديدة، \(habit) أول خطوة")),
            String(localized: "يوم جديد وفرصة جديدة، \(habit) تنتظرك"),
            byGender(male: String(localized: "صباحك بإنجاز صغير؟ ابدأ بـ\(habit) ونجمتك تضوي"),
                     female: String(localized: "صباحك بإنجاز صغير؟ ابدئي بـ\(habit) ونجمتك تضوي"),
                     unset: String(localized: "إنجاز صغير يكفي يبدأ يومك، و\(habit) وقتها الحين")),
            String(localized: "نجيمة صحت قبلك، و\(habit) على موعدها")
        ]
        return Text(title: titles[seed % titles.count], body: bodies[(seed / 3) % bodies.count])
    }

    // The daily greetings without a habit (2026-12-13): the same titles as the morning and
    // evening reminders, with the name when we have it.
    static func morningGreeting(name: String, seed: Int) -> Text {
        let titles = name.isEmpty
            ? [String(localized: "صباح الخير"), String(localized: "يوم جديد"), String(localized: "صباحك نور")]
            : [String(localized: "صباح الخير يا \(name)"), String(localized: "صباحك نور يا \(name)"),
               String(localized: "يوم جديد يا \(name)")]
        let bodies = [
            String(localized: "وش أهم شيء ودك تنجزه اليوم؟"),
            byGender(male: String(localized: "متحمس تبدأ إنجازاتك اليوم؟"),
                     female: String(localized: "متحمسة تبدئين إنجازاتك اليوم؟"),
                     unset: String(localized: "يوم جديد وإنجازات جديدة تنتظرك")),
            byGender(male: String(localized: "يوم جديد وفرصة جديدة، وش العادة اللي بتبدأ فيها؟"),
                     female: String(localized: "يوم جديد وفرصة جديدة، وش العادة اللي بتبدئين فيها؟"),
                     unset: String(localized: "يوم جديد وفرصة جديدة، ونجيمة تستناك"))
        ]
        return Text(title: titles[seed % titles.count], body: bodies[(seed / 3) % bodies.count])
    }

    static func eveningGreeting(name: String, seed: Int) -> Text {
        let titles = name.isEmpty
            ? [String(localized: "مساء الخير"), String(localized: "كيف كان يومك؟"), String(localized: "ليلتك نور")]
            : [String(localized: "مساء الخير يا \(name)"), String(localized: "كيف كان يومك يا \(name)؟"),
               String(localized: "ليلتك نور يا \(name)")]
        let bodies = [
            String(localized: "وش قدرت تنجز اليوم؟"),
            byGender(male: String(localized: "باقي فرصة تختم يومك بإنجاز صغير"),
                     female: String(localized: "باقي فرصة تختمين يومك بإنجاز صغير"),
                     unset: String(localized: "باقي فرصة يختم يومك بإنجاز صغير")),
            String(localized: "نجيمة تستناك، وكل خطوة صغيرة تضوي سماك")
        ]
        return Text(title: titles[seed % titles.count], body: bodies[(seed / 3) % bodies.count])
    }

    // Evening: the 8 PM nudge for habits without a reminder time, and evening reminders.
    static func evening(habits: [String], star: String, name: String, seed: Int) -> Text {
        let titles = name.isEmpty
            ? [String(localized: "مساء الخير"), String(localized: "كيف كان يومك؟"), String(localized: "ليلتك نور")]
            : [String(localized: "مساء الخير يا \(name)"), String(localized: "كيف كان يومك يا \(name)؟"),
               String(localized: "ليلتك نور يا \(name)")]
        let body: String
        if habits.count == 1 {
            let habit = habits[0]
            let options = [
                String(localized: "وش قدرت تنجز اليوم؟ باقي \(habit) ويكتمل يومك"),
                byGender(male: String(localized: "باقي فرصة تختم يومك بإنجاز صغير: \(habit)"),
                         female: String(localized: "باقي فرصة تختمين يومك بإنجاز صغير: \(habit)"),
                         unset: String(localized: "باقي فرصة يختم يومك بإنجاز صغير: \(habit)")),
                byGender(male: String(localized: "لا تنسى \(habit) قبل تنام، نجيمة تستناك"),
                         female: String(localized: "لا تنسين \(habit) قبل تنامين، نجيمة تستناك"),
                         unset: String(localized: "\(habit) تستناك الليلة، ونجيمة بعد")),
                String(localized: "خطوة وحدة الليلة: \(habit)، وتضوي نجوم \(star)")
            ]
            body = options[(seed / 3) % options.count]
        } else {
            let count = habitsCount(habits.count)
            let options = [
                String(localized: "وش قدرت تنجز اليوم؟ باقي \(count) وتختم يومك بنور"),
                byGender(male: String(localized: "باقي \(count)، كمل اللي تقدر عليه ونجمتك معك"),
                         female: String(localized: "باقي \(count)، كملي اللي تقدرين عليه ونجمتك معك"),
                         unset: String(localized: "باقي \(count) اليوم، وكل وحدة تضوي سماك أكثر")),
                String(localized: "نجيمة جهزت النجوم، باقي \(count) اليوم")
            ]
            body = options[(seed / 3) % options.count]
        }
        return Text(title: titles[seed % titles.count], body: body)
    }

    static func streak(days: Int, remaining: Int, seed: Int) -> Text {
        let bodies = [
            byGender(male: String(localized: "لا تخليه ينطفي! كمل \(habitsCount(remaining)) قبل نهاية اليوم"),
                     female: String(localized: "لا تخلينه ينطفي! كملي \(habitsCount(remaining)) قبل نهاية اليوم"),
                     unset: String(localized: "باقي \(habitsCount(remaining)) قبل نهاية اليوم، والستريك ينتظرك")),
            String(localized: "نجيمة تحرس ستريكك، باقي \(habitsCount(remaining)) بس"),
            byGender(male: String(localized: "صار لك \(dayCountText(days)) تضوي، خلها \(dayCountText(days + 1)) الليلة"),
                     female: String(localized: "صار لك \(dayCountText(days)) تضوين، خليها \(dayCountText(days + 1)) الليلة"),
                     unset: String(localized: "صار لك \(dayCountText(days)) وأنت مستمر بالإنجاز، والليلة يزيد يوم"))
        ]
        return Text(title: String(localized: "ستريكك \(arabicNumber(days))"), body: bodies[seed % bodies.count])
    }

    static func missYou(star: String, name: String) -> Text {
        let who = name.isEmpty ? "" : String(localized: " يا \(name)")
        return Text(title: String(localized: "اشتقنا لك\(who)"),
                    body: byGender(male: String(localized: "نجيمة تنتظرك في السماء، ونجوم \(star) مشتاقة لك، ارجع ضويها"),
                                   female: String(localized: "نجيمة تنتظرك في السماء، ونجوم \(star) مشتاقة لك، ارجعي ضويها"),
                                   unset: String(localized: "نجيمة تنتظرك في السماء، ونجوم \(star) مشتاقة لك")))
    }

    // «نقطة واحدة»، «نقطتين»، «٥ نقاط»، «١٥ نقطة» (English: "1 point", "5 points")
    static func pointsCount(_ n: Int) -> String {
        guard appUsesArabic else {
            return n == 1 ? "1 point" : "\(arabicNumber(n)) points"
        }
        switch n {
        case 1: return "نقطة واحدة"
        case 2: return "نقطتين"
        case 3...10: return "\(arabicNumber(n)) نقاط"
        default: return "\(arabicNumber(n)) نقطة"
        }
    }

    // «عادة واحدة»، «عادتين»، «٣ عادات»، «١١ عادة» (English: "1 habit", "3 habits")
    static func habitsCount(_ n: Int) -> String {
        guard appUsesArabic else {
            return n == 1 ? "1 habit" : "\(arabicNumber(n)) habits"
        }
        switch n {
        case 1: return "عادة واحدة"
        case 2: return "عادتين"
        case 3...10: return "\(arabicNumber(n)) عادات"
        default: return "\(arabicNumber(n)) عادة"
        }
    }
}

// MARK: - Scheduling

enum NujaimaNotifications {
    // Replaces every pending Wahj notification with a fresh plan. The new requests are built
    // first, then swapped in: a request with the same id replaces the old one in place and
    // only ids that are no longer planned are removed, so there's never a moment with nothing
    // scheduled (e.g. if the app is suspended halfway through).
    static func reschedule(_ items: [NotificationItem]) async {
        let center = UNUserNotificationCenter.current()
        guard !items.isEmpty, await isAllowed(center) else {
            await cancelAll()
            return
        }

        let requests = items.map { item -> UNNotificationRequest in
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            content.threadIdentifier = "wahj.nujaima"
            content.interruptionLevel = .active
            // No picture attached (Lamis, 2026-12-14): iOS shows only the Wahj app icon.

            let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: item.date)
            return UNNotificationRequest(
                identifier: item.id, content: content,
                trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
        }

        let planned = Set(items.map(\.id))
        let stale = await center.pendingNotificationRequests().map(\.identifier)
            .filter { $0.hasPrefix(NotificationPlanner.idPrefix) && !planned.contains($0) }
        center.removePendingNotificationRequests(withIdentifiers: stale)
        for request in requests {
            try? await center.add(request)
        }
    }

    static func cancelAll() async {
        let center = UNUserNotificationCenter.current()
        let ids = await center.pendingNotificationRequests().map(\.identifier)
            .filter { $0.hasPrefix(NotificationPlanner.idPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    // Never asks: iOS is asked only after Nujaima's explanation, when the person saves a habit
    // with its reminder on (Lamis/NotificationExplanation.swift). Until then nothing is scheduled.
    private static func isAllowed(_ center: UNUserNotificationCenter) async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return true
        default: return false
        }
    }

    // Nujaima on a small night-sky card, saved as a file the notification can show.
    // Each card is drawn once per picture (3 pictures) and reused: drawing
    // and encoding it again for every one of ~60 reminders blocked the main thread for seconds
    // after each habit change (measured 3.6 s), which made the whole app lag. Every notification
    // still gets its own file, because iOS moves the file into its own store.
    private static var cards: [String: Data] = [:]

    static func attachment(for item: NotificationItem) -> UNNotificationAttachment? {
        let key = item.imageName
        let data: Data
        if let card = cards[key] {
            data = card
        } else {
            guard let card = drawCard(imageName: item.imageName) else { return nil }
            cards[key] = card
            data = card
        }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("nujaima-\(UUID().uuidString).png")
        do {
            try data.write(to: url)
            return try UNNotificationAttachment(identifier: "nujaima", url: url, options: nil)
        } catch {
            return nil
        }
    }

    private static func drawCard(imageName: String) -> Data? {
        guard let star = UIImage(named: imageName) else { return nil }
        let size = CGSize(width: 300, height: 300)
        let image = UIGraphicsImageRenderer(size: size).image { context in
            let cg = context.cgContext
            let colors = [UIColor(red: 0.43, green: 0.25, blue: 0.54, alpha: 1).cgColor,
                          UIColor(red: 0.20, green: 0.13, blue: 0.25, alpha: 1).cgColor] as CFArray
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: nil)!
            cg.drawRadialGradient(gradient, startCenter: CGPoint(x: 150, y: 140), startRadius: 0,
                                  endCenter: CGPoint(x: 150, y: 150), endRadius: 230, options: .drawsAfterEndLocation)
            // a few distant stars
            UIColor.white.withAlphaComponent(0.7).setFill()
            for (x, y, r) in [(40.0, 50.0, 2.5), (250, 40, 2), (265, 230, 2.5), (30, 245, 2), (150, 20, 1.5)] {
                cg.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
            }
            star.draw(in: CGRect(x: 40, y: 40, width: 220, height: 220))
        }
        return image.pngData()
    }
}
