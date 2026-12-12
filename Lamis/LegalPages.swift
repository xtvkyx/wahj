//
//  LegalPages.swift
//  Wahj
//
//  Privacy Policy and Terms of Use as pages inside Wahj (Lamis, 2026-12-12), opened from
//  Settings → عن وهج. Each is written in Arabic and in English, and only the app's language is
//  shown. The privacy text follows what the app actually does (the same facts as the unpublished
//  draft in netlify/drafts/privacy.html); the terms are a plain first version awaiting Lamis's
//  review. The Arabic avoids addressing the reader directly, so it doesn't depend on ذكر / أنثى.
//

import SwiftUI

enum LegalDocument {
    case privacy, terms

    var title: String {
        switch self {
        case .privacy: String(localized: "سياسة الخصوصية")
        case .terms: String(localized: "شروط الاستخدام")
        }
    }

    // (heading, paragraphs). Kept here instead of the string catalog: long legal text is
    // reviewed as a whole, in each language.
    var sections: [(heading: String, paragraphs: [String])] {
        switch (self, appUsesArabic) {
        case (.privacy, true): Self.privacyArabic
        case (.privacy, false): Self.privacyEnglish
        case (.terms, true): Self.termsArabic
        case (.terms, false): Self.termsEnglish
        }
    }

    private static let privacyArabic: [(heading: String, paragraphs: [String])] = [
        ("باختصار", [
            "وهج ما فيه إعلانات ولا تتبع ولا أدوات تحليل، وما نبيع أي بيانات لأي أحد. العادات والتقدم تنحفظ على الجوال وفي حساب iCloud الخاص بصاحب الجوال."
        ]),
        ("الحساب", [
            "عند تسجيل الدخول بحساب Apple، يعطي Apple وهج رقم تعريف خاص فيه يربط البيانات بالحساب. ما نطلب البريد الإلكتروني.",
            "نطلب من Apple الاسم الأول بس. إذا انشارك، يصير هو الاسم داخل التطبيق، وتغييره متاح من الإعدادات.",
            "استخدام وهج بدون حساب متاح أيضًا."
        ]),
        ("العادات والتقدم والإعدادات", [
            "العادات والإنجازات والنقاط والنجوم والإعدادات والاسم المختار تنحفظ على الجوال وفي قاعدة البيانات الخاصة في iCloud. هذي البيانات لصاحبها بس، وإحنا ما نقدر نشوفها.",
            "المظهر واللغة وطريقة المخاطبة (ذكر أو أنثى) تنحفظ على الجوال نفسه بس، وما تنرسل لأي مكان."
        ]),
        ("الأصدقاء والرحلات المشتركة", [
            "عند بدء رحلة مع الأصدقاء أو الانضمام لها، يشوف أعضاء الرحلة: الاسم المختار، والعادة المشتركة (اسمها وأيقونتها وأيامها) والنجمة اللي يكملونها، والستريك في هذي الرحلة والأيام اللي انسوت فيها العادة ووقتها، والتشجيع المرسل لهم.",
            "باقي العادات ما تنشارك أبد. بيانات الرحلة تنحفظ في iCloud الخاص بكل عضو، ويشوفها أعضاء الرحلة بدون ما يقدرون يعدلونها."
        ]),
        ("الدعوات", [
            "لكل دعوة، ينحفظ في قاعدة بيانات iCloud العامة الخاصة بوهج: اسم صاحب الدعوة، والعادة المشتركة (اسمها وأيقونتها وأيامها)، والنجمة، وتاريخ انتهاء الدعوة، وإذا انلغت. وينحفظ لكل عضو رابط لبيانات رحلته.",
            "أي أحد عنده رمز دعوة فعال يقدر يشوف تفاصيلها، ومن خلال روابط الرحلة يقدر يشوف أسماء الأعضاء والستريك والأيام اللي انسوت فيها العادة. عشان كذا الأفضل مشاركة الرمز بس مع الأشخاص المطلوبين في الرحلة.",
            "الدعوة الملغية أو المنتهية ما تنفع للانضمام، وتنحذف من قاعدة البيانات العامة أول ما يفتح صاحبها وهج."
        ]),
        ("وش نقدر نشوف", [
            "البيانات الخاصة في iCloud (العادات والتقدم والإعدادات): ما نقدر نشوفها.",
            "قاعدة البيانات العامة (تفاصيل الدعوات وروابط الرحلات): نقدر نشوفها من أدوات Apple للمطورين، وما نستخدمها إلا عشان يشتغل التطبيق.",
            "خادمنا (Netlify) يستقبل شي واحد بس: رمز لمرة واحدة من Apple وقت حذف الحساب."
        ]),
        ("التذكيرات والتنبيهات", [
            "التذكيرات تنجدول على الجوال نفسه، وتنبيهات التشجيع من الأصدقاء توصل عن طريق iCloud."
        ]),
        ("حذف الحساب", [
            "من الإعدادات ← حذف الحساب، تنحذف العادات والإنجازات والنقاط والنجوم والاسم والإعدادات من الجوال ومن iCloud، وبيانات الرحلات (التقدم والدعوات والتشجيع المرسل وسجلات الدعوات والروابط في قاعدة البيانات العامة)، ويطلع الحساب من الرحلات اللي انضم لها، وتنحذف التذكيرات والنسخ الاحتياطية المحلية.",
            "قبل الحذف، يرسل وهج رمز لمرة واحدة من Apple لخادمنا عشان نوقف تسجيل الدخول بحساب Apple في وهج. خادمنا ما يحفظ هذا الرمز ولا يسجله.",
            "اللي ما ينحذف: بيانات الأصدقاء في رحلاتهم (تقدمهم والتشجيع اللي أرسلوه ونسختهم من تفاصيل العادة المشتركة)، لأنها في حساباتهم هم."
        ]),
        ("صفحة الدعوة على الويب", [
            "ما فيها تتبع ولا ملفات تعريف ارتباط (كوكيز). ومزود الاستضافة (Netlify) ممكن يحفظ بيانات تقنية عادية مثل عنوان IP."
        ]),
        ("التواصل", [
            "لأي سؤال عن الخصوصية، التواصل متاح من الإعدادات ← تواصل معنا."
        ])
    ]

    private static let privacyEnglish: [(heading: String, paragraphs: [String])] = [
        ("In short", [
            "Wahj has no ads, no tracking and no analytics, and we never sell your data. Your habits and progress are stored on your iPhone and in your own iCloud account."
        ]),
        ("Your account", [
            "When you sign in with Apple, Apple gives Wahj an identifier that's unique to Wahj, which links your data to your account. We don't ask for your email.",
            "We ask Apple for your first name only. If you share it, it becomes your name in the app, and you can change it in Settings.",
            "You can also use Wahj without an account."
        ]),
        ("Your habits, progress and settings", [
            "Your habits, completions, points, stars, settings and the name you choose are stored on your iPhone and in your private iCloud database. This data is yours alone; we can't see it.",
            "Your appearance, language and form of address (male or female, used for Arabic wording) are stored only on your iPhone and aren't sent anywhere."
        ]),
        ("Friends and shared journeys", [
            "When you start or join a journey with friends, its members can see the name you chose, the shared habit (its name, icon and days) and the star you're completing together, your streak in that journey and the days you did the habit and when, and the encouragement you send them.",
            "Your other habits are never shared. Journey data is stored in each member's own iCloud, and journey members can view it but can't change it."
        ]),
        ("Invites", [
            "For each invite, Wahj's public iCloud database stores your name, the shared habit (its name, icon and days), the star, the invite's expiry date, and whether you cancelled it. It also stores, for each member, a link to their journey data.",
            "Anyone who has an active invite code can see the invite's details and, through the journey's links, the members' names, streaks and the days they did the habit. So only share the code with people you want in your journey.",
            "Cancelled and expired invite codes can't be used to join, and they're removed from the public database the next time the person who sent them opens Wahj."
        ]),
        ("What we can see", [
            "Your private iCloud data (your habits, progress and settings): we can't see it.",
            "The public database (invite details and journey links): we can see it through Apple's developer tools, and we only use it to make the app work.",
            "Our server (Netlify) receives one thing only: a one-time code from Apple when you delete your account."
        ]),
        ("Reminders and notifications", [
            "Reminders are scheduled on your iPhone, and encouragement notifications from friends reach you through iCloud."
        ]),
        ("Deleting your account", [
            "Settings → Delete Account deletes your habits, completions, points, stars, name and settings from your iPhone and your iCloud, and your journey data (your progress, invites, the encouragement you sent, and the invite and link records you created in the public database). It also removes you from journeys you joined and deletes your reminders and local backups.",
            "Before deleting, Wahj sends a one-time code from Apple to our server to stop Sign in with Apple for Wahj. Our server doesn't store or log this code.",
            "What isn't deleted: your friends' own data in their journeys (their progress, the encouragement they sent you, and their copy of the shared habit's details), because it's in their accounts."
        ]),
        ("The invite web page", [
            "It has no tracking and no cookies. The hosting provider (Netlify) may keep standard technical logs such as IP addresses."
        ]),
        ("Contact", [
            "For any privacy question, use Settings → Contact Us."
        ])
    ]

    private static let termsArabic: [(heading: String, paragraphs: [String])] = [
        ("عن وهج", [
            "وهج تطبيق يساعد على بناء العادات اليومية وتتبع التقدم فيها، لحاله أو مع الأصدقاء. استخدام التطبيق يعني الموافقة على هذي الشروط."
        ]),
        ("الحساب", [
            "استخدام وهج متاح بحساب Apple أو بدون حساب. الحفاظ على الجوال وحساب Apple مسؤولية صاحبها.",
            "حذف الحساب متاح في أي وقت من الإعدادات ← حذف الحساب."
        ]),
        ("الاستخدام المقبول", [
            "الاسم وأسماء العادات المشتركة يشوفها أعضاء الرحلة، فلازم ما يكون فيها شي مسيء أو مخالف للأنظمة.",
            "ما يُسمح بمحاولة تعطيل وهج أو خدماته، أو الوصول لبيانات مستخدمين ثانيين بدون إذنهم، أو استخدام الدعوات لإزعاج أحد.",
            "رموز الدعوة تنشارك بس مع الأشخاص المطلوبين في الرحلة."
        ]),
        ("حدود الخدمة", [
            "وهج أداة لتنظيم العادات وتشجيعها، وما يقدم أي نصيحة طبية أو نفسية أو مهنية.",
            "يعتمد وهج على iCloud والإنترنت للمزامنة والأصدقاء، فممكن تتأخر المزامنة أو تتوقف مؤقتًا. ونقدر نطور وهج ونغير مزاياه مع الوقت."
        ]),
        ("الخصوصية", [
            "طريقة حفظ البيانات واستخدامها موضحة في سياسة الخصوصية داخل التطبيق."
        ]),
        ("التحميل من App Store", [
            "تحميل وهج واستخدامه يخضع أيضًا لاتفاقية ترخيص المستخدم النهائي القياسية من Apple."
        ]),
        ("تحديث الشروط", [
            "ممكن نحدّث هذي الشروط مع تطوير وهج، والنسخة الحالية دايم موجودة هنا. الاستمرار في استخدام وهج بعد التحديث يعني الموافقة عليه."
        ]),
        ("التواصل", [
            "لأي سؤال عن الشروط، التواصل متاح من الإعدادات ← تواصل معنا."
        ])
    ]

    private static let termsEnglish: [(heading: String, paragraphs: [String])] = [
        ("About Wahj", [
            "Wahj helps you build daily habits and track your progress, on your own or with friends. By using the app, you agree to these terms."
        ]),
        ("Your account", [
            "You can use Wahj with your Apple Account or without an account. You're responsible for keeping your iPhone and Apple Account secure.",
            "You can delete your account at any time from Settings → Delete Account."
        ]),
        ("Acceptable use", [
            "Your name and the names of shared habits are visible to journey members, so they mustn't be offensive or unlawful.",
            "Don't try to disrupt Wahj or its services, access other people's data without their permission, or use invites to bother anyone.",
            "Only share invite codes with people you want in your journey."
        ]),
        ("What Wahj is not", [
            "Wahj is a tool for organising and encouraging habits. It doesn't provide medical, psychological or professional advice.",
            "Wahj relies on iCloud and the internet for syncing and Friends, so syncing may sometimes be delayed or briefly unavailable. We may improve Wahj and change its features over time."
        ]),
        ("Privacy", [
            "How your data is stored and used is explained in the Privacy Policy inside the app."
        ]),
        ("Downloading from the App Store", [
            "Downloading and using Wahj is also subject to Apple's standard Licensed Application End User License Agreement."
        ]),
        ("Changes to these terms", [
            "We may update these terms as Wahj develops, and the current version is always available here. Continuing to use Wahj after an update means you accept it."
        ]),
        ("Contact", [
            "For any question about these terms, use Settings → Contact Us."
        ])
    ]
}

// One legal document as a page: the same back button, background and cards as Settings.
struct LegalPageView: View {
    let document: LegalDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 44, height: 44)
                            .background(WahjGlass(shape: Circle()))
                    }
                    .accessibilityLabel(String(localized: "رجوع"))
                    Text(document.title)
                        .font(.title).bold()
                        .foregroundStyle(Theme.text)
                    Spacer()
                }

                ForEach(Array(document.sections.enumerated()), id: \.offset) { _, section in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(section.heading)
                            .font(.headline)
                            .foregroundStyle(Theme.text)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.body)
                                .foregroundStyle(Theme.text.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 24))
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.border, lineWidth: 1))
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .background { StarryBackground() }
        .toolbar(.hidden, for: .navigationBar)
        .environment(\.layoutDirection, appLayoutDirection)
    }
}
