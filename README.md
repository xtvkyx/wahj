<div align="center">

<img src="docs/app-icon.png" width="140" alt="Wahj app icon">

# Wahj (وهج)

**Every habit you complete earns a star. Your stars build real constellations.**

![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0A84FF?logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS_17+-000000?logo=apple&logoColor=white)
![Language](https://img.shields.io/badge/Arabic_·_English-9B6BC0)

A habit-tracking app for iPhone and iPad with a purple space theme, in Arabic and English, light and dark.
Miss a day and your star waits for you instead of going out.

<p align="center">
  <img src="https://img.shields.io/badge/✦_TESTFLIGHT_1.0_(19)-39FF14?style=for-the-badge&labelColor=101014" />
</p>

[wahj.link](https://wahj.link) · [Privacy Policy](https://wahj.link/privacy) · [Support](mailto:wahj.support@gmail.com)

</div>

---

## Progress

| Measure | Progress | |
|---|---|---|
| **Development** | `█████████████████░░░` | **87%** |
| **App Store readiness** | `█████████████████░░░` | **86%** |

An item counts only when it is implemented **and** verified (tested, and checked on a device where that matters). Changes that are implemented but not yet in a TestFlight build, or not yet checked, count as 0.

<details>
<summary><b>Development checklist</b> (87 of 100)</summary>

| Area | Weight | Done | Status |
|---|---:|---:|---|
| Habits: create, edit, complete, points, streaks, monthly restore, reminders | 20 | 18 | Done and used daily; the rule for spreading several reminders a day is still provisional |
| Constellations and My Sky | 10 | 10 | Done, all ten constellations covered by automated tests |
| Account and data: Sign in with Apple, iCloud sync, restore, deletion and revocation | 20 | 20 | Done and checked on a device |
| Friends: create a journey and invite | 5 | 5 | Done |
| Friends: join, shared progress, encouragement (two Apple Accounts) | 10 | 8 | Joining, shared progress and the three-person limit checked with real accounts on 1.0 (18). A duplicate encouragement found on 1.0 (18) is fixed in 1.0 (19), not yet checked on a device |
| Arabic (right to left) | 5 | 5 | Done |
| English (left to right) | 3 | 0 | Implemented; a full English pass on a device is still to do |
| Missed-day streak card | 2 | 0 | Implemented and unit-tested in 1.0 (17) and 1.0 (18); device check still to do |
| Purple theme, light and dark | 5 | 4 | Dark checked on a device; a light-mode pass is still to do |
| Onboarding and first use | 10 | 10 | Checked on a device |
| Settings | 5 | 2 | Implemented; a full device pass is still to do |
| Invite links | 5 | 5 | wahj.link invites checked on a device |

</details>

<details>
<summary><b>App Store readiness checklist</b> (86 of 100)</summary>

| Item | Weight | Done | Status |
|---|---:|---:|---|
| Release build uploads to App Store Connect | 10 | 10 | Done: 1.0 (18) installed and tested from TestFlight; 1.0 (19) uploaded on 18 December 2026, processing not confirmed from the Mac |
| CloudKit Production schema | 10 | 8 | Checked; re-check before submitting if record types change |
| Account deletion with Sign in with Apple revocation | 10 | 10 | Done |
| Revocation backend | 5 | 5 | Done |
| Privacy policy: URL and in-app pages | 10 | 5 | Live at wahj.link/privacy; in-app pages still to be checked on a release build |
| Privacy manifest (`PrivacyInfo.xcprivacy`) | 5 | 5 | Done |
| App Privacy answers | 5 | 5 | Done in App Store Connect |
| Store listing (Arabic and English) | 10 | 10 | Done |
| Screenshots (iPhone and iPad) | 10 | 10 | Uploaded. Corrected iPhone copies (tab «سمائي» / My Sky, constellation wording, no padlocks) are ready but not uploaded yet |
| Export compliance | 2 | 2 | Done (`ITSAppUsesNonExemptEncryption` = NO) |
| Final device regression on the release build | 10 | 3 | Partly done; a full pass on the build that is submitted is still to do |
| Friends with two Apple Accounts | 5 | 5 | Checked |
| Universal Links on the release domain | 5 | 5 | Checked on wahj.link |
| Notes for App Review | 3 | 3 | Done |

</details>

### Known Issues

- **PARTIALLY ADDRESSED, device verification pending: the notification-tap crash from 1.0 (18).** A family member's device later produced the actual crash report (`Wahj-2026-12-18-185951.ips`, 1.0 (18)); symbolicated against that build's dSYM, the crashing thread sits inside `ReminderPresenter`'s `UNUserNotificationCenterDelegate` async thunk (`Lamis/HabitStore.swift`) while UIKit was doing a main-thread-only scene snapshot/state-restoration update on a cold launch. The delegate methods were `nonisolated async`, so the system could run them on a background cooperative-pool thread instead of the main actor — in 1.0 (20) they're `@MainActor`, removing that race; the decision logic each one makes is now also unit-tested (`WahjTests/ReminderPresenterIsolationTests.swift`). `UNNotification`/`UNNotificationResponse` have no public initializer, so the real delegate call can't be driven in a test; the fix still needs a real-device cold-launch check (ideally with Main Thread Checker) before this is called closed.
- **FIXED, needs device regression: an account with no friends could still receive and be re-cheered by a journey it looked unrelated to.** Deleting a shared habit directly (My Habits swipe-delete) removed it locally but never left its CloudKit journey, so the person stayed an active member — and kept being cheered — for a journey Friends showed nothing of. `HabitStore.delete(_:)` now tells `JourneyService` to leave the journey when a shared habit is deleted; a refresh also leaves any active membership that's gone 10+ minutes without a linked local habit, to heal an account already stuck in this state (`Lamis/HabitStore.swift`, `Shared/SharedJourneys.swift`, `WahjTests/SharedHabitDeletionTests.swift`). This is one confirmed cause, not necessarily the only possible one.
- **Duplicate-cheer prevention re-verified, no code change needed.** `JourneyService.cheer(_:in:)`'s existing per-day deterministic record name and `.ifServerRecordUnchanged` save policy were re-checked against a new dedicated regression suite (`WahjTests/EncourageDeduplicationTests.swift`): two near-simultaneous taps, a retry, and an uncoordinated second device all still collapse onto the same CloudKit record, so no second push is sent.
- **Three pre-existing `ReminderSchedulingTests` failures, unrelated to the above.** Found while regression-testing the fixes above; both stem from the 1.0 (19) "merge a reminder into the greeting at the same minute" change, not from this round's changes: `eightRemindersEveryDayWithDistinctIdentifiers` gets 55 reminders instead of 56, because the plan's room-reservation step counts both morning *and* evening greetings due within 48 hours (not just mornings, despite its `soonMornings` name), reserving one more slot than intended for an 8×/day habit; `editingReplacesTheSchedule` gets 14 reminders instead of 21 because the edited schedule's third reminder lands at exactly 20:00, the fixed evening-greeting time, and is correctly merged into it by design — the test wasn't updated for that interaction. Confirmed pre-existing by running them against the code before this round's fixes (identical failures, same lines). Not fixed here, per scope.

Low priority; none of the issues below blocks the release.

- **Encouragement shows in general first when Wahj can't run.** Since 1.0 (16) iOS shows a general encouragement notification at once; Wahj replaces it with the detailed one (who, which habit) when iOS lets it run. When Wahj was swiped away, Background App Refresh is off or Low Power Mode is on, the detailed one appears only when Wahj is opened. Each friend can be encouraged once a day.
- **In a journey of three, the third person briefly gets the general encouragement notification** when one friend encourages the other. Wahj removes it at its next refresh; only a notification service extension could stop iOS showing it (not planned for 1.0).
- **The three-person limit is enforced by the app, not a server.** Builds before 1.0 (17) don't have it, so a tester on an older build can still join a full journey.
- **A deleted habit reappeared on one device (Ghaida's).** It could not be reproduced on another device. The likely cause is an older copy of the data coming back from iCloud (for example from a second device). More details are needed before changing the code.
- **Past journeys can be out of reach.** When every journey someone has has ended, Friends shows its introduction, which has no ⋯ menu, so the past journeys can't be opened there. Nothing is lost.
- **A friend who deleted their account looks like they never joined.** If that happens before the other person opens Wahj, the journey shows as waiting for its first friend instead of ended.

**For testers of 1.0 (20):** everyone testing Friends should be on 1.0 (20). It carries the two fixes above; please specifically try a cold launch (force-quit, then tap an encouragement notification) and report whether the crash still happens. 1.0 (19) stops a second encouragement to the same friend on the same day. 1.0 (17) is the first build with the three-person limit; journeys end when a friend had joined and no friend is still in it (since 1.0 (15)). A full-screen "you missed N habits" list means an older build (1.0 (16) or earlier); since 1.0 (17) a small card is shown instead.

---

## Project Status

### Current Release

| | |
|---|---|
| **Version** | 1.0 |
| **Latest build confirmed in TestFlight** | **1.0 (18)**, from commit `f1f55fc` (installed and tested from TestFlight on team iPhones on 18 December 2026) |
| **Latest upload** | **1.0 (19)**, uploaded on 18 December 2026 from commit `735ea47` and accepted by Apple ("Upload succeeded"; Production iCloud and push, Apple Distribution, verified before upload). Processing not confirmed from the Mac. Not submitted for App Review |
| **Archive prepared, not uploaded** | **1.0 (20)**, archived from this commit on 19 December 2026 (see [In Progress](#in-progress) for contents). Archive and signing validated locally; upload to App Store Connect and TestFlight distribution need Lamis's separate approval |
| **App Store Connect** | Version 1.0 is fully set up: listing in Arabic and English, iPhone and 13-inch iPad screenshots, age rating 4+, App Privacy, content rights, Apple's standard licence agreement, review notes, encryption (exempt) |
| **1.0 (16)** | Uploaded on 17 December 2026 from commit `0b3b35b` and accepted by Apple; processing not confirmed from the Mac |
| **1.0 (17)** | Uploaded on 17 December 2026 from commit `307d226` and accepted by Apple ("Upload succeeded", Production iCloud and push, Apple Distribution); processing not confirmed from the Mac. Contents under [In Progress](#in-progress) |
| **1.0 (18)** | Uploaded on 17 December 2026 from commit `f1f55fc` and accepted by Apple ("Upload succeeded", Production iCloud and push, Apple Distribution); processing not confirmed from the Mac. 1.0 (17) plus one streak-card fix (see [In Progress](#in-progress)) |
| **Website** | [wahj.link](https://wahj.link): landing page, privacy policy and invite pages |

### Release Checklist (1.0)

| Status | Item | Who |
|---|---|---|
| DONE | 1.0 (19) committed (`735ea47`), pushed to `app-store`, uploaded to TestFlight | Lamis (approval), assistant |
| DONE | Automated tests: 306 of 306 passed on a simulator before the last notification and encouragement edits | — |
| DONE | Sign in with Apple, re-login, account deletion and revocation (tested on devices several times) | Lamis |
| DONE | Friends three-person limit (tested with real accounts on 1.0 (18)) | Lamis, Ghaida |
| DONE | 1.0 (20): shared-habit/orphaned-membership fix, `ReminderPresenter` main-actor isolation, duplicate-cheer regression suite — committed, pushed to `app-store`, archived and validated locally | Lamis (approval), assistant |
| PENDING | Real-device cold-launch check of the notification-tap crash fix (ideally with Main Thread Checker) | Lamis |
| PENDING | Device regression of the shared-habit/orphaned-membership fix (delete a shared habit, confirm the journey is left; an already-affected account self-heals) | Lamis, testers |
| BLOCKED | The three pre-existing `ReminderSchedulingTests` failures (1.0 (19) greeting/reminder merge interactions) — root cause identified, not fixed, out of this round's scope | Lamis (decide priority) |
| PENDING | Device checks on 1.0 (19)/(20): one encouragement a day; 9 AM and 8 PM greetings, also merged with a reminder at the same minute; the 8:30 PM habit nudge; the notification offer after a fresh onboarding; next-constellation choice; swipe tip; priority star; streak card | Lamis, testers |
| PENDING | Upload the corrected iPhone screenshots (`final-1206-tabfix`) after review | Lamis |
| PENDING | Final device regression on the build that is submitted, then submit for App Review | Lamis |
| POSTPONED | App Store screen-recording video (three Arabic takes kept, not edited further) | — |
| POSTPONED | Animated introduction before the login screen (post-launch) | — |
| POSTPONED | The deleted-habit report (needs details), past journeys when all have ended | — |

---

## Contents

| Part | Sections |
|---|---|
| **1. [The App](#the-app)** | [About](#about) · [Screenshots](#screenshots) · [Features](#features) · [Privacy](#privacy) |
| **2. [Project Status](#project-status)** | [Current Release](#current-release) · [Progress](#progress) · [Known Issues](#known-issues) |
| **3. [Roadmap](#roadmap)** | [Completed](#completed) · [In Progress](#in-progress) · [Future Ideas](#future-ideas) |
| **4. [Building Wahj](#building-wahj)** | [Getting Started](#getting-started) · [Tech Stack](#tech-stack) · [Project Structure](#project-structure) · [Design and Colors](#design-and-colors) · [Release Process](#release-process) |
| **5. [Team](#team)** | [Original Team](#original-team) · [Current Development](#current-development) |

---

## The App

### About

**Challenge:** Help people who struggle with daily routines stay motivated and complete their daily tasks consistently.

**Our answer:** Wahj turns daily habits into a game for young adults and busy people. Other habit apps only track habits. Wahj adds stars, constellations, streaks and friends, so doing your habits feels rewarding, not like a chore. Nujaima (نجيمة), Wahj's little star, keeps you company along the way.

### Screenshots

App Store screenshots for version 1.0, from real app captures, in Arabic and English:

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/app-store/01-home-ar.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/02-mysky-ar.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/03-friends-ar.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/04-allstars-ar.jpg" width="170"></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/app-store/01-home-en.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/02-mysky-en.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/03-friends-en.jpg" width="170"></td>
    <td align="center"><img src="docs/screenshots/app-store/04-allstars-en.jpg" width="170"></td>
  </tr>
</table>

<details>
<summary><b>Earlier screens by each team member</b> (November 2026, before the final palette)</summary>
<br>
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/welcome.png" width="160"><br><sub><b>Welcome</b><br>Ghala</sub></td>
    <td align="center"><img src="docs/screenshots/appearance.png" width="160"><br><sub><b>Appearance</b><br>Ghala</sub></td>
    <td align="center"><img src="docs/screenshots/star-selection.png" width="160"><br><sub><b>Choose Your Star</b><br>Ghaida</sub></td>
    <td align="center"><img src="docs/screenshots/habit-intro.png" width="160"><br><sub><b>How Stars Work</b><br>Ghaida</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/lujain-home.png" width="160"><br><sub><b>Home</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-my-sky.png" width="160"><br><sub><b>My Sky</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-star-complete.png" width="160"><br><sub><b>Star Complete</b><br>Lujain</sub></td>
    <td align="center"><img src="docs/screenshots/lujain-constellation.png" width="160"><br><sub><b>Constellation</b><br>Lujain</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/My-Habits.png" width="160"><br><sub><b>My Habits</b><br>Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/Add-habits.png" width="160"><br><sub><b>Add Habit</b><br>Ghaida & Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/Missed-habit.png" width="160"><br><sub><b>Missed Habit</b><br>Lamis</sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" width="160"><br><sub><b>Settings</b><br>Lamis</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/mays-friends.png" width="160"><br><sub><b>Friends</b><br>Mays</sub></td>
    <td align="center"><img src="docs/screenshots/mays-choose-constellation.png" width="160"><br><sub><b>Choose a Star</b><br>Mays</sub></td>
    <td align="center"><img src="docs/screenshots/zaha-friends.png" width="160"><br><sub><b>Friends Home</b><br>Zaha</sub></td>
    <td align="center"><img src="docs/screenshots/zaha-start-together.png" width="160"><br><sub><b>Start a Habit Together</b><br>Zaha</sub></td>
  </tr>
</table>
</details>

### Features

- **Habits your way:** choose the days, an icon, how many times a day, how long the journey lasts, and reminder times. Habit ideas help you start.
- **Stars and constellations:** every completed habit earns 5 points; 100 points complete a constellation. Ten constellations (Little Dipper, Big Dipper, Cassiopeia, Orion, Scorpius, Draco, Suhail, Al-Thurayya, Al-Mirzam and Al-Simak): everyone starts with Little Dipper, and after it you choose any constellation you haven't completed; only the one you choose gets the points.
- **Home and My Sky:** today's habits, a week row with a star for each day, your streak, and your sky lighting up as you go.
- **Streaks with kindness:** missed a day? A small card says your star is still here. Once a calendar month you can restore the missed day and keep your streak, from the card or, for a few days after, from your streak on Home (it asks first).
- **My Habits:** every habit, with a count under the title («لديك ٣ عادات» / "You have 3 habits"); swipe a habit to edit or delete it (a one-time tip shows how); a starred habit goes to the top of its section.
- **Friends:** start a habit with up to two friends using an invite link (wahj.link) or code. A journey holds three people at most, including its owner. You share only that habit and its progress, follow a shared star together and encourage each friend once a day (a second encouragement the same day isn't sent).
- **Nujaima's notifications:** a general good-morning greeting at 9:00 and good-evening greeting at 8 PM, every day, with or without habits (a habit reminder set for that same minute is merged into the greeting, so it's one notification); reminders at your habits' times; at 8:30 PM a nudge for due habits that have no reminder time; at 9:30 PM a nudge to keep your streak. Nujaima explains notifications before iOS asks: once after onboarding, and when a reminder is turned on or a journey is started or joined.
- **Personal:** Arabic or English inside the app, masculine or feminine Arabic forms of address, light, dark or matching the iPhone.
- **Your account:** Sign in with Apple or use Wahj without an account; delete your account at any time from Settings.

### Privacy

- No ads, no tracking and no analytics. Wahj never sells data.
- Habits, progress and settings are stored on the device and in the user's own private iCloud database; the Wahj team cannot see them.
- Friends see only the shared habit, its progress, streak and encouragement. Invite details are kept in Wahj's public iCloud database while an invite is active.
- Reminders are scheduled on the device. Encouragement from friends arrives through iCloud.
- Account deletion removes the user's data from the device and iCloud and revokes Sign in with Apple.

Full policy: [wahj.link/privacy](https://wahj.link/privacy) (also inside the app, in Arabic and English, under Settings → About Wahj).

---

## Roadmap

### Completed

- **Migration to Apple:** SwiftData with private iCloud sync, Sign in with Apple, Friends on CloudKit; Firebase removed.
- **Backend and account:** account deletion with Sign in with Apple revocation (a small server function), restoring an account on a new device.
- **Invites and website:** invite links that open Wahj directly (Universal Links), now on wahj.link; the privacy policy is published.
- **First-use experience:** onboarding with ذكر / أنثى and the name, welcome pages with a constellation step indicator, optional first star and first habit, tips and habit ideas.
- **Design:** one purple theme with a Saudi Khuzama (الخزامى) accent and starlight gold, the new app icon, Nujaima moving along her orbit.
- **Habits and stars:** the times-a-day and duration wheels, points always going to the chosen constellation, drawings for all ten constellations.
- **Notifications:** morning and evening greetings in natural Arabic with masculine and feminine forms; reminders always keep priority within iOS's limit.
- **Legal and support:** in-app Privacy Policy and Terms of Use (Arabic and English), Contact Us.
- **Release:** App Store Connect set up for version 1.0, App Store screenshots, TestFlight builds up to 1.0 (15); 1.0 (16), 1.0 (17) and 1.0 (18) uploaded.

### In Progress

Implemented and covered by automated tests, waiting for the team's device checks. For 1.0 (17) all 281 tests passed on a simulator; 1.0 (18) adds one streak-card test, and the streak-card, missed-day and restore suites (16 tests) pass.

**New in 1.0 (20)** (three new test files, all passing on a simulator; see [Known Issues](#known-issues) for full detail on each):

- **Shared-habit deletion no longer orphans a journey membership.** Deleting a shared habit directly now leaves its journey in CloudKit too; a refresh also leaves any membership that's gone 10+ minutes without a linked local habit, healing an account already affected. `Lamis/HabitStore.swift`, `Shared/SharedJourneys.swift`, `WahjTests/SharedHabitDeletionTests.swift` (5 tests).
- **`ReminderPresenter`'s notification delegate is now `@MainActor`**, closing the race with UIKit's state-restoration work identified from a symbolicated crash report; its decision logic is unit-tested. `Lamis/HabitStore.swift`, `WahjTests/ReminderPresenterIsolationTests.swift` (6 tests). Still needs a real-device cold-launch check before this is considered closed.
- **Duplicate-cheer prevention re-verified** with a dedicated regression suite covering near-simultaneous taps, a retry and a second-device-equivalent attempt; no production change was needed. `WahjTests/EncourageDeduplicationTests.swift` (6 tests).
- **Three pre-existing `ReminderSchedulingTests` failures found and root-caused** while regression-testing the above; not fixed (out of this round's scope — see [Known Issues](#known-issues)).

**In 1.0 (15) and 1.0 (16):**

- **Friends journey page:** a lighter page (the star on its purple sky, a plain member list, one invite line, journeys waiting for their first friend), with the active and the read-only past journeys in the ⋯ menu.
- **Journeys end when no friend is left:** open invites are cancelled; habits, points and history are kept. Ending notifies the person, and an ended journey stays on screen.
- **Launch and loading:** Wahj opens on Home, no longer waits for the iCloud check, and keeps trying to connect Friends when iCloud can't tell the account at launch. Shared habits completed meanwhile are sent once Friends connects.
- **Encouragement:** a visible iCloud push (1.0 (16)); each push subscription's result is checked and retried.
- **Home:** completed habits move below the unfinished ones; undo puts them back.
- **Star selection and My Sky:** cards stay in place while choosing a star; zoom and pan settle smoothly (My Sky checked by Lamis).

**New in 1.0 (17):**

- **Friends, at most three people per journey** (the owner and two friends), checked when an invite is opened, when joining and right after joining; a full journey can't create invites. Existing journeys keep everyone.
- **Encouragement, one banner:** the general push is in Wahj's language (not the iPhone's); the detailed one replaces it quietly when the general one was already seen; a general push with nothing for the person is removed.
- **Streak card:** a small centered card after a missed day replaces the full-screen page (no list or count of missed habits); "Continue" keeps every habit's progress; the monthly restore asks first and stays reachable from the streak on Home for 7 days.
- **My Habits:** native swipe actions (Edit, Delete with its confirmation) replace the ⋯ menu.
- **Home:** each habit card moves as one piece when a completed habit slides down; the section title says today's habits only on today and the day's name on other days.
- **My Sky:** correct Arabic and English counts of today's habits; the button to finish habits is hidden once they're all done.
- **Past journey page:** titled as one past journey, without the button to start a new journey.

**New in 1.0 (19)** (uploaded; device checks pending; the last notification and encouragement edits are compile-checked only):

- **Greetings:** 9 AM and 8 PM greetings are general and independent of habits, never replaced or skipped; a reminder at the same minute is merged into the greeting; due habits without a reminder time get their own nudge at 8:30 PM; the next two days' greetings always fit within iOS's 60-notification limit (with nine or more reminders a day no morning greeting was scheduled before).
- **Notification permission:** offered once after onboarding, so greetings can arrive before any habit has a reminder.
- **Encouragement:** once per friend per day, even with quick repeated taps, a refresh during sending, or another device (no second record, so no second push).
- **Next constellation:** chosen by the person after Little Dipper; earlier completions keep the routing they were counted with, so no one's points move.
- **My Habits:** habit count under the title, swipe tip, priority star at the top of its section, correct day counts.
- **Wording and accessibility:** tab «سمائي» / My Sky; Home streak without «متتالية»; Home rows follow the text size; corrected counts on My Sky, Friends and VoiceOver; streak card «نجمتك باقي هنا» with Nujaima.

**New in 1.0 (18):**

- **Streak card from Home:** after Continue, the streak on Home reopens the same card for 7 days after the missed day, also when this month's restore was already used (the card then says so, without the restore).

### Future Ideas

Not built or approved.

<table>
  <tr>
    <td width="44" align="center"><img src="docs/icons/companion.svg" width="28" alt=""></td>
    <td><b>Nujaima AI Companion</b><br><sub>A conversational companion that helps reflect on habits, offers encouragement, plans routines and explains progress.</sub></td>
    <td align="right" width="120"><img src="docs/icons/future-idea.svg" width="104" alt="Future idea"></td>
  </tr>
  <tr>
    <td width="44" align="center"><img src="docs/icons/sky.svg" width="28" alt=""></td>
    <td><b>My Sky, Further Exploration</b><br><sub>A more immersive sky with richer star and constellation interactions and smoother exploration and navigation.</sub></td>
    <td align="right" width="120"><img src="docs/icons/future-idea.svg" width="104" alt="Future idea"></td>
  </tr>
</table>

---

## Building Wahj

### Getting Started

**Requirements:** Xcode 27 or later and an iPhone, iPad or simulator running iOS 17.0 or later. iCloud sync and Friends need a device (or simulator) signed in to iCloud. Signing needs an Apple Developer team with the iCloud, Sign in with Apple and Associated Domains capabilities.

```bash
git clone https://github.com/xtvkyx/wahj.git
cd wahj
git checkout app-store
```

Open `Wahj.xcodeproj` in Xcode, select a simulator or connected device, and press **Cmd + R**. Run the tests with **Cmd + U**.

### Tech Stack

- **Swift** and **SwiftUI**: the app and its interface.
- **SwiftData**: personal habits, completions and settings, synced through the user's private iCloud database (CloudKit).
- **CloudKit**: Friends (each member's shared journey zone with CloudKit sharing, invites in the public database, change notifications).
- **Sign in with Apple**: the account, with token revocation on deletion (`netlify/`).
- **UserNotifications**: reminders, greetings and encouragement.
- **Universal Links** (Associated Domains): invite links on wahj.link that open Wahj directly.
- **TipKit**: short tips after onboarding.
- **Swift Testing**: automated tests in `WahjTests`.

### Project Structure

```text
wahj/
├── Lamis/            My Habits, Missed Habit, Settings, habit store, legal pages, reminders, sharing
│   └── Persistence/  SwiftData store and iCloud identity
├── Lujain/           Home, My Sky, first star, completed constellation
├── Mays/             Friends: journey page, choose a star, accept an invite
├── Zaha/             Friends: home, start a habit together
├── Shared/           Theme, backgrounds, tab bar, progress rules, Friends (CloudKit), notifications
├── Wahj/             App entry point, onboarding, Add Habit, star selection, assets and translations
├── WahjTests/        Automated tests (Swift Testing)
├── Config/           Info.plist additions
├── netlify/          Sign in with Apple revocation function
├── docs/             Screenshots, icons and project documentation
└── Wahj.xcodeproj    Xcode project
```

> **Xcode:** the project uses folder references. A new file inside `Wahj/`, `Shared/`, `Lamis/`, `Lujain/`, `Mays/` or `Zaha/` is added to the app automatically (inside `WahjTests/`, to the tests). The only `@main` file is `Wahj/WahjApp.swift`.

> **Text:** all strings are in `Wahj/Localizable.xcstrings`, with Arabic as the source language and English translations. Check both directions (right to left and left to right) for every interface change.

### Design and Colors

- [Figma design](https://www.figma.com/design/mYQ0TEcEO8A8MxJhZ3nzjY/Wahj?node-id=1-1322&t=43R1Los8qkt5NdsL-1)
- [Miro board](https://miro.com/app/board/uXjVELAB1IY=/?share_link_id=136314216548) (research, concept and task planning)

**Palette: purple × Saudi Khuzama (الخزامى) × starlight gold.** The purples are the foundation, Khuzama is the accent, and gold is kept for stars, points and rewards. Colors are Color Sets in `Wahj/Assets.xcassets`, each with a light and a dark value; `Shared/Theme.swift` and `Shared/AppTheme.swift` give them short names. Use the name in code (like `AppTheme.accent`), never a hex value, so every screen follows light and dark mode. The accent Color Set keeps its old name `ThemePink`.

| Role | Name in code | Light | Dark |
|---|---|:---:|:---:|
| Screen background | `Theme.bg` | ![F7F1FB](https://img.shields.io/badge/%20%20%20%20%20%20%20-F7F1FB) `#F7F1FB` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` |
| Cards, rows, tab bar | `Theme.card` | ![EFE6F7](https://img.shields.io/badge/%20%20%20%20%20%20%20-EFE6F7) `#EFE6F7` | ![4B2F5C](https://img.shields.io/badge/%20%20%20%20%20%20%20-4B2F5C) `#4B2F5C` |
| Text fields, softer cards | `AppTheme.field` | ![EFE6F7](https://img.shields.io/badge/%20%20%20%20%20%20%20-EFE6F7) `#EFE6F7` | ![432A52](https://img.shields.io/badge/%20%20%20%20%20%20%20-432A52) `#432A52` |
| Primary purple: constellation cards, sky | `AppTheme.elevated` | ![5E3A86](https://img.shields.io/badge/%20%20%20%20%20%20%20-5E3A86) `#5E3A86` | ![6E3F8A](https://img.shields.io/badge/%20%20%20%20%20%20%20-6E3F8A) `#6E3F8A` |
| **Khuzama accent**: buttons, selected days and chips, toggles, accent icons and text | `Theme.pink` / `AppTheme.accent` (Color Set `ThemePink`) | ![744793](https://img.shields.io/badge/%20%20%20%20%20%20%20-744793) `#744793` | ![C6A7E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-C6A7E6) `#C6A7E6` |
| Text on the accent | `Theme.onAccent` | ![FFFFFF](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFFFFF) `#FFFFFF` | ![33203F](https://img.shields.io/badge/%20%20%20%20%20%20%20-33203F) `#33203F` |
| Solid shadow under accent buttons | `AppTheme.accentShadow` | ![4E2E6B](https://img.shields.io/badge/%20%20%20%20%20%20%20-4E2E6B) `#4E2E6B` | ![4A2C63](https://img.shields.io/badge/%20%20%20%20%20%20%20-4A2C63) `#4A2C63` |
| Selected tab, selected backgrounds (lavender tint) | `Theme.tabActive` | ![E2D4F0](https://img.shields.io/badge/%20%20%20%20%20%20%20-E2D4F0) `#E2D4F0` | ![5B3C78](https://img.shields.io/badge/%20%20%20%20%20%20%20-5B3C78) `#5B3C78` |
| Text and icons | `Theme.text` | ![38204A](https://img.shields.io/badge/%20%20%20%20%20%20%20-38204A) `#38204A` | ![FFF4FD](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF4FD) `#FFF4FD` |
| Secondary text, captions | `AppTheme.textSecondary` | ![5F4A70](https://img.shields.io/badge/%20%20%20%20%20%20%20-5F4A70) `#5F4A70` | ![DCCDEB](https://img.shields.io/badge/%20%20%20%20%20%20%20-DCCDEB) `#DCCDEB` |
| Borders, inactive states | `Theme.border` | ![D6C6E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-D6C6E6) `#D6C6E6` | ![6A4A7C](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A4A7C) `#6A4A7C` |
| Orbit lines of the space background | `AppTheme.orbit` | ![D6C6E6](https://img.shields.io/badge/%20%20%20%20%20%20%20-D6C6E6) `#D6C6E6` | ![6A417F](https://img.shields.io/badge/%20%20%20%20%20%20%20-6A417F) `#6A417F` |
| Points and streak | `AppTheme.points` | ![8A5A10](https://img.shields.io/badge/%20%20%20%20%20%20%20-8A5A10) `#8A5A10` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` |
| Gold: rewards and achievements | `AppTheme.gold` | ![B7791F](https://img.shields.io/badge/%20%20%20%20%20%20%20-B7791F) `#B7791F` | ![FFEBA6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFEBA6) `#FFEBA6` |
| Lit stars (starlight) | `Theme.starLit` | ![F2B544](https://img.shields.io/badge/%20%20%20%20%20%20%20-F2B544) `#F2B544` | ![FFD60A](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFD60A) `#FFD60A` |
| Soft cream: selected icon background | `Theme.cream` | ![FFF6D6](https://img.shields.io/badge/%20%20%20%20%20%20%20-FFF6D6) `#FFF6D6` | ![FBEFC8](https://img.shields.io/badge/%20%20%20%20%20%20%20-FBEFC8) `#FBEFC8` |

- Khuzama #744793 is sampled from the Ministry of Culture's reception carpet; no official value is published.
- In dark mode the accent is Khuzama's light tint #C6A7E6 with dark text, because #744793 is too dark on the night purples (1.65:1 against the cards). The tint gives 5.4:1 against the cards.
- The light/dark choice is saved with `@AppStorage("appearance")` and applied in `Wahj/WahjApp.swift`. Wahj has one theme, Purple.

### Release Process

1. Archive the **Release** configuration from a clean checkout of the commit on `app-store` (not a working folder with local Debug settings), with `-allowProvisioningUpdates`.
2. Check the archive: bundle ID `com.Lamis-AlJabli.wahj`, display name «وهج», minimum iOS 17.0, `ITSAppUsesNonExemptEncryption` = NO, privacy manifest present, valid signature.
3. Export with the App Store Connect distribution method (upload destination, Production iCloud). Xcode assigns the next build number.
4. Add the build to TestFlight groups or to the App Store version in App Store Connect.

---

## Team

### Original Team

Wahj was originally developed as a collaborative project during the Apple Developer Academy.

| Member | Screens | Socials |
|---|---|---|
| Ghala | Sign in, appearance, name, welcome, first-time experience | [GitHub](https://github.com/lolo67fa) · [LinkedIn](https://www.linkedin.com/in/ghala-a-670a62380/) |
| Ghaida | Daily habits flow: create a habit, set a duration, mark as done | [GitHub](https://github.com/Ghhaidaa) · [LinkedIn](https://www.linkedin.com/in/ghaida-bin-maadi-92674231a/) |
| Lujain | Home, first star, completed constellation, Stars design artist | [GitHub](https://github.com/lujainayman1602-ux) · [LinkedIn](https://www.linkedin.com/in/lujain-ayman-9269b223a/) |
| Lamis | My Habits, Missed Habit, Add Habit, Settings | [GitHub](https://github.com/xtvkyx) · [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/) |
| Mays | Friends: home, choose a habit, choose a constellation, invitation, progress | [GitHub](https://github.com/maysAlh) · [LinkedIn](https://www.linkedin.com/in/mays-alhammad-300954326/) |
| Zaha | Friends: home, choose a habit, choose a constellation, invitation, progress | [GitHub](https://github.com/zaha7) · [LinkedIn](https://www.linkedin.com/in/zaha-a-257635215/) |

All screens are connected in one app: sign in → onboarding → choose a star → add a habit → tabs (Home, My Habits, My Sky, Friends).

### Current Development

**Lamis Al-Jabli: Developer & Maintainer**

Continuing the development and maintenance of Wahj after the original collaborative project: moving its data to Apple's platform, testing, performance, and preparing the App Store release.

- [GitHub](https://github.com/xtvkyx)
- [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/)

The invite website at [wahj.link](https://wahj.link) is maintained by Ghaida.
