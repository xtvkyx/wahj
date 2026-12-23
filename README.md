<div align="center">

<img src="docs/app-icon.png" width="140" alt="Wahj app icon">

# Wahj (وهج)

**Every habit you complete earns a star. Your stars build real constellations.**

![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0A84FF?logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS_17+-000000?logo=apple&logoColor=white)
![Language](https://img.shields.io/badge/Arabic_·_English-9B6BC0)
[![Download on the App Store](https://img.shields.io/badge/App_Store-1.0.1_(21)-744793?logo=apple&logoColor=white)](https://apps.apple.com/us/app/wahj-%D9%88%D9%87%D8%AC/id6841988351)

An Arabic-first habit-tracking app for iPhone and iPad, with an English interface, light and dark modes, and a purple space theme.
Miss a day and your star waits for you instead of going out.

[App Store](https://apps.apple.com/us/app/wahj-%D9%88%D9%87%D8%AC/id6841988351) · [wahj.link](https://wahj.link) · [Privacy Policy](https://wahj.link/privacy) · [Support](mailto:wahj.support@gmail.com)

</div>

---

## Contents

| Part | Sections |
|---|---|
| **1. [The app](#overview)** | [Overview](#overview) · [Screenshots](#screenshots) · [Features](#features) · [Privacy](#privacy) · [Technology and architecture](#technology-and-architecture) |
| **2. [Project status](#project-status)** | [Release](#release) · [Development progress](#development-progress) · [Open verification and known issues](#open-verification-and-known-issues) · [Recent changes](#recent-changes) |
| **3. [Roadmap](#roadmap)** | [Planned](#planned-improvements) · [Ideas](#ideas-under-consideration) · [Deferred](#deferred) · [Future product direction](#future-product-direction) |
| **4. [Release history and records](#release-history-and-records)** | [Build history](#build-history) · [Release checklist](#release-checklist-10) · [Readiness checklist](#app-store-readiness-checklist) · [Known issues](#known-issues-as-recorded) · [Completed work](#completed-work) · [Per-build changes](#what-each-build-added) |
| **5. [Building Wahj](#building-wahj)** | [Getting started](#getting-started) · [Project structure](#project-structure) · [Design](#design) · [Release process](#release-process) |
| **6. [Team](#team)** | [Original team](#original-team) · [Current development](#current-development) |

---

## Overview

Wahj turns daily habits into a small game for young adults and busy people. Every completed habit lights a star, and stars add up to complete constellations. Nujaima (نجيمة), Wahj's little star, keeps you company with greetings and reminders.

**What makes it different**

- **Arabic first.** Arabic (right to left) is the source language, with masculine and feminine forms of address, and natural Arabic notification copy. English is fully supported.
- **A sky with Arabic names.** Ten constellations, including four named from the Arab sky tradition: Suhail, Al-Thurayya, Al-Mirzam and Al-Simak.
- **Kind to missed days.** A missed day shows a gentle card, and once a month you can restore it and keep your streak.
- **Habits with friends.** Start a habit with up to two friends and share only that habit and its progress.
- **Private by design.** No ads, no tracking, no analytics.

**Status:** Wahj 1.0.1 (21) is published on the [App Store](https://apps.apple.com/us/app/wahj-%D9%88%D9%87%D8%AC/id6841988351). It is maintained by Lamis Al-Jabli.

---

## Screenshots

App Store screenshots from real app captures, in Arabic (top) and English (bottom):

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

---

## Features

- **Habits your way:** choose the days, an icon, how many times a day, how long the journey lasts, and reminder times. Habit ideas help you start.
- **Stars and constellations:** every completed habit earns 5 points; 100 points complete a constellation. Ten constellations (Little Dipper, Big Dipper, Cassiopeia, Orion, Scorpius, Draco, Suhail, Al-Thurayya, Al-Mirzam and Al-Simak): everyone starts with Little Dipper, and after it you choose any constellation you haven't completed; only the one you choose gets the points.
- **Home and My Sky:** today's habits, a week row with a star for each day, your streak, and your sky lighting up as you go.
- **Streaks with kindness:** missed a day? A small card says your star is still here. Once a calendar month you can restore the missed day and keep your streak, from the card or, for a few days after, from your streak on Home (it asks first).
- **My Habits:** every habit, with a count under the title («لديك ٣ عادات» / "You have 3 habits"); swipe a habit to edit or delete it (a one-time tip shows how); a starred habit goes to the top of its section.
- **Friends:** start a habit with up to two friends using an invite link (wahj.link) or code. A journey holds three people at most, including its owner. You share only that habit and its progress, follow a shared star together and encourage each friend once a day (a second encouragement the same day isn't sent).
- **Friends Orbit (مدار الأصدقاء):** a dedicated sky showing every shared journey as its own star — tap the constellation preview on the Friends screen. Pinch to zoom, drag to pan and recenter, the same camera as My Sky; select a star to see its owner, habit, participants and progress, with "View Journey" opening the existing journey screen. Never shows personal My Sky data.
- **Nujaima's notifications:** a general good-morning greeting at 9:00 and good-evening greeting at 8 PM, every day, with or without habits (a habit reminder set for that same minute is merged into the greeting, so it's one notification); reminders at your habits' times; at 8:30 PM a nudge for due habits that have no reminder time; at 9:30 PM a nudge to keep your streak. Nujaima explains notifications before iOS asks: once after onboarding, and when a reminder is turned on or a journey is started or joined.
- **Personal:** Arabic or English inside the app, masculine or feminine Arabic forms of address, light, dark or matching the iPhone.
- **Your account:** Sign in with Apple, Sign in with Google, or use Wahj without an account — the two sign-in providers are never linked or merged, even for the same person; delete your account at any time from Settings.

## Privacy

- No ads, no tracking and no analytics. Wahj never sells data.
- Habits, progress and settings are stored on the device and in the user's own private iCloud database; the Wahj team cannot see them.
- Friends see only the shared habit, its progress, streak and encouragement. Invite details are kept in Wahj's public iCloud database while an invite is active.
- Reminders are scheduled on the device. Encouragement from friends arrives through iCloud.
- Account deletion removes the user's data from the device and iCloud and revokes Sign in with Apple.

Full policy: [wahj.link/privacy](https://wahj.link/privacy), also inside the app under Settings → About Wahj.

---

## Technology and Architecture

| Area | Technology |
|---|---|
| App and interface | **Swift** and **SwiftUI**, iOS 17+, right-to-left and left-to-right layouts |
| Personal data | **SwiftData**, synced through the user's private iCloud database (CloudKit) |
| Friends | **CloudKit**: each shared journey has its own zone with CloudKit sharing, invites live in the public database, and change notifications keep members in sync |
| Account | **Sign in with Apple** or **Sign in with Google** (GoogleSignIn-iOS SDK), or no account at all; the two providers are never linked or merged by email — each keeps its own separate data, using the provider's own stable, opaque user ID. Apple deletion also revokes the Apple token through a small server function |
| Notifications | **UserNotifications**: greetings, reminders and encouragement |
| Invite links | **Universal Links** on wahj.link that open Wahj directly |
| Tips | **TipKit**: short tips after onboarding |
| Tests | **Swift Testing** (`WahjTests`) |
| Widgets | **WidgetKit**: one `.systemSmall` prototype (`WahjWidgetExtension` target), reading a small snapshot shared through an **App Group** (`group.com.Lamis-AlJabli.wahj`) |
| Backend | One **Netlify** serverless function (`netlify/`, Node.js) that revokes Sign in with Apple tokens when an account is deleted |

**How it fits together**

- Points, stars and streaks are always computed from the completion log (`Shared/HabitProgress.swift`), so they can never drift out of sync.
- Wahj has no server database. Personal data stays in the user's iCloud; the only server code is the token-revocation function, plus the static invite pages.
- All text lives in one String Catalog (`Wahj/Localizable.xcstrings`), with Arabic as the source language.

---

## Project Status

### Release

| | |
|---|---|
| **Published version** | **1.0.1 (21)** on the [App Store](https://apps.apple.com/us/app/wahj-%D9%88%D9%87%D8%AC/id6841988351). 1.0.1 has the same code as 1.0 (20); only the marketing version changed |
| **In TestFlight, not public** | **1.0.3 (24)**, uploaded 23 December 2026 ("Upload succeeded"): fixes a real-device regression found in 1.0.3 (23) — creating a journey or accepting an invite failed with CKError 12 (invalidArguments) because the new `deleted` field (added in (23) for group-wide journey deletion) was written on every Journey record, including brand-new ones, and CloudKit Production's schema doesn't have that field promoted from Development. The field is now only written when a journey is actually deleted, so creation and acceptance no longer depend on it. The four-active-journey limit, scoring and existing journeys/CloudKit data are unchanged. Not yet submitted for App Review; TestFlight is managed by the maintainer. 1.0.3 (23) (uploaded earlier the same day) is superseded by this build but was not removed from App Store Connect. Build (23) itself added مدار الأصدقاء (Friends Orbit) — a dedicated sky of shared-journey stars, opened from the constellation preview already on the Friends screen, reusing My Sky's own pinch-zoom/pan camera (`Lamis/SkyCamera.swift`), its recenter button and its two-ring orbit, with a one-time TipKit discovery hint; also winking Najima in the constellation-completion message, Al-Nathra's points connected with a curved line, and Al-Shi'ra Al-Yamaniyyah's composition lengthened slightly. Supersedes 1.0.2 (22) (uploaded 22 December 2026, commit `b6dc221`: personal/shared scoring separation, Choose Your Star preview/confirm + switch-lock, Arabic gender fixes, Add Habit/My Sky spacing — see [What each build added](#what-each-build-added)) |
| **Platforms** | iPhone and iPad, iOS 17 or later |
| **Price and category** | Free, Productivity |
| **Languages** | Arabic and English |
| **Website** | [wahj.link](https://wahj.link): landing page, privacy policy and invite pages |

### Development progress

`███████████████████░` **96%**

The score is a weighted checklist of the app's areas: 106 of 110 points (a Google Sign-In row was added this round, so the total grew from 105). An area earns its points when it is implemented and verified, either by automated tests or by the maintainer testing it on a device. The maintainer has device-tested the English interface, light mode, Settings, the missed-day card and Friends Orbit, so they are credited in full. Only checks that are still open (listed below) hold back points, and each one names the evidence it needs.

| Area | Weight | Done | Status and evidence needed |
|---|---:|---:|---|
| Habits: create, edit, complete, points, streaks, monthly restore, reminders | 20 | 18 | Done and used daily. The last 2 points are the open device check of the notification-tap fix (cold launch) |
| Constellations and My Sky | 10 | 10 | Done; all ten constellations covered by automated tests |
| Account and data: Sign in with Apple, iCloud sync, restore, deletion and revocation | 20 | 20 | Done and checked on devices. **Two identity-isolation bugs were found and fixed 2026-12-24** (guest mode could see a signed-in account's Friends journeys; Delete Account was reachable from guest mode) — see Recent changes. Both fixes are covered by automated tests but **not yet device-checked**; this round's device check specifically needs to confirm them, not just assume the existing full marks still cover it |
| Friends: create a journey and invite | 5 | 5 | Done |
| Friends: join, shared progress, encouragement | 10 | 8 | Joining, shared progress and the three-person limit checked with real Apple Accounts. The last 2 points wait on a device check of one encouragement a day and of the shared-habit deletion fix |
| Arabic interface | 5 | 5 | Done |
| English interface | 3 | 3 | Done; tested on a device by the maintainer |
| Missed-day streak card | 2 | 2 | Done; unit-tested and tested on a device by the maintainer |
| Purple theme, light and dark | 5 | 5 | Done; dark and light mode tested on a device by the maintainer |
| Onboarding and first use | 10 | 10 | Done and checked on a device |
| Settings | 5 | 5 | Done; tested on a device by the maintainer |
| Invite links | 5 | 5 | Done; wahj.link invites checked on a device |
| Friends Orbit: shared-journey sky, camera, selection | 5 | 5 | Done; 54 targeted automated tests (camera math, constellation artwork, privacy boundary, journey sync) and device-tested by the maintainer on her iPhone |
| Google Sign-In: parallel account alongside Apple, no identity merging | 5 | 5 | Done; 5 automated identity tests passing, and tested and confirmed working on a device by the maintainer |

### Open verification and known issues

**Open device checks** (the fixes are in the published build and covered by automated tests; they still need a real-device check):

- **Notification-tap crash fix.** A crash report from 1.0 (18) showed the notification delegate running off the main thread during a cold launch. In 1.0 (20) and later it is `@MainActor`. It still needs a cold-launch check on a device (force-quit, then tap a notification).
- **Shared-habit deletion fix and one encouragement a day.** Deleting a shared habit now also leaves its journey in CloudKit, and a refresh heals accounts affected earlier. One encouragement per friend per day is covered by a regression suite. Both still need a real-device check with two Apple Accounts.
- **Two-account Friends sync (1.0.2 (22), not yet public).** Not completed on a device yet: a prior attempt mixed an Xcode-install with an App Store install, which are on separate CloudKit environments (Development vs. Production) by platform design and can never share journeys with each other. Needs two devices on the **same** build (e.g. both on the next TestFlight build).
- **Choose Your Star preview/confirm and switch-lock (1.0.2 (22), not yet public).** Only the chosen star shows unlocked; previewing a different star no longer saves a choice or routes points until confirmed; switching to another star is blocked once the chosen one has any progress. Covered by 22 automated tests (`ConstellationSelectionTests`); not yet seen on a device.
- **Add Habit top spacing and My Sky point size (1.0.2 (22), not yet public).** Adjusted across several rounds of device screenshots; not independently re-confirmed against a fresh screenshot of the exact build being uploaded.

**Known test failures.** Three `ReminderSchedulingTests` fail. They date from the 1.0 (19) change that merges a reminder into the greeting at the same minute. Two have a documented cause: one test expects a count that the merge deliberately changes, and another reserves one reminder slot too many for a habit that reminds eight times a day. The third has not been written up and needs a fresh look. None of them is fixed yet.

**Known limitations** (low priority, none blocks use):

- A shared star earns 5 points per completion by any member, up to 100. The rule that removes 5 points for a missed due day is implemented and unit-tested but switched off (`SharedStarScore.deductionsEnabled = false`), so it has no effect in the published app.
- When Wahj can't run (swiped away, Background App Refresh off, Low Power Mode), a friend's encouragement shows as a general notification first, and the detailed one appears when Wahj is opened.
- In a journey of three, the third person briefly sees the general encouragement notification until Wahj refreshes.
- The three-person limit is enforced by the app, not a server, and builds before 1.0 (17) don't have it.
- When every journey someone has has ended, Friends shows its introduction, so past journeys can't be opened there. Nothing is lost.
- A friend who deletes their account before the other person opens Wahj looks like they never joined.
- A deleted habit reappeared once on one device. It could not be reproduced, and more details are needed before changing code.

### Recent changes

Everything in this section is implemented and builds successfully, but **none of it is committed yet, and none of it has been confirmed on a real device by the maintainer** — a successful build and passing automated tests are not the same as her review. Treat every item below as awaiting that review unless it says otherwise.

- **Guest mode could see a signed-in account's Friends journeys — fixed (2026-12-24), not yet committed.** Real, confirmed privacy issue, found by the maintainer testing on her own iPhone: after signing out and continuing as a guest, Friends still showed journeys belonging to the account she'd just signed out of. Root cause: Friends/CloudKit activation (`JourneyService.activate`, `Shared/SharedJourneys.swift`) has always followed the device's iCloud account, not Wahj's own signed-in identity — `ContentView.openIdentity()` called `friendsAccountCheck.check()` for any signed-in Wahj state, including guest, with no check for whether the identity was an actual Apple/Google account. Fix: `openIdentity()` (`Wahj/ContentView.swift`) now guards on `AppIdentity.isAccountOwner(owner)` before ever activating Friends; for a guest it instead calls `journeyService.activate(account: nil, ...)`, which also clears any journeys already loaded from a previous real account, so switching into guest mode never leaves stale Friends data on screen. Personal habit data (habits, completions, points, constellations, profile) was never affected by this — it's partitioned by the Wahj-level owner string already, confirmed separately. Covered by a new source-scan test (`GuestIdentityIsolationTests.guestNeverActivatesFriends`). **Not device-tested yet by the maintainer** — this needs her own verification (sign out, continue as guest, confirm Friends shows nothing) before it can be considered closed.
- **Delete Account was reachable from guest mode — fixed (2026-12-24), not yet committed.** Found during the same investigation: the Delete Account button was only disabled when `accountID == nil`, but guest mode's owner is the non-nil string `"local"`, so the button was enabled and tappable for a guest. Because of the issue above, `AccountDeletion.deleteAccount`'s Friends-deletion step (`deleteMyFriendsData()`) acts on whatever CloudKit journeys are currently active for the device's iCloud account rather than on the passed-in owner, so a guest confirming this dialog could delete a real account's Friends/CloudKit data (zones and public invite records) while leaving that account's Apple/Google sign-in and personal habit data untouched (Apple token revocation is itself correctly gated on an `apple-` owner prefix, and personal-data deletion is correctly filtered by owner — both confirmed by reading the code directly). **The maintainer reported she triggered this while testing; her Friends journeys were very likely deleted from CloudKit as a result — this has not been independently verified, and nothing further was done to check or recover it, per her explicit instruction not to perform more live CloudKit operations while investigating.** Fix, in two places so a UI mistake alone can't cause this again: the Delete Account button (`Wahj/AccountMenu.swift`) is now only shown at all when signed in with a real account, and `AccountDeletion.deleteAccount` (`Lamis/AccountDeletion.swift`) itself now refuses to run for any owner that isn't `AppIdentity.isAccountOwner` (a new `AccountDeletionError.notAnAccount` case), so the safety doesn't depend on the UI remembering to check. Covered by a new behavioral test (`AccountDeletionTests.guestOrAnyNonAccountOwnerIsRefused`, checked against `"local"`, a legacy `"icloud-"` owner and an empty string) and a source-scan test (`GuestIdentityIsolationTests.deleteAccountIsNotShownForAGuest`).
- **Friends empty-state background now matches Home (2026-12-24), not yet committed.** The zero-journey Friends screen (`FriendsScreen`, `Zaha/HabitScreens.swift`) used a plain flat-color background (`AppBackground`) instead of the decorated starfield every other main screen uses. Swapped to the same `StarryBackground()` Home uses, keeping its existing `.friendsStart` shooting-star lane; `StartHabitTogetherScreen` and every other screen still using `AppBackground` is untouched — only this one empty state changed. Confirmed with before/after preview renders in both light and dark appearance; content, mascot and layout unchanged.
- **One WahjWidget prototype (2026-12-24), not yet committed.** A single `.systemSmall` home-screen widget — a progress snapshot showing today's habits done out of today's due count and the current streak, with Najima and the Khuzama palette, never a specific habit's name or any Friends/journey detail. New `WahjWidgetExtension` target and a new App Group (`group.com.Lamis-AlJabli.wahj`, entitlement added to both the app and the widget target) carry a small `WahjWidgetSnapshot` (`Shared/WidgetSnapshot.swift`, duplicated byte-for-byte in the widget target since it can't see the app target's sources) that `HabitStore.recompute()` writes whenever real progress changes, reusing its own already-computed `appStreak`/`constellationPoints` rather than duplicating any habit-progress logic inside the widget. The widget calls `WidgetCenter.reloadTimelines` after each write but otherwise uses a `.never` timeline policy — it does not promise live updates, and refreshes remain subject to iOS's own widget refresh budget. Handles no-data and no-habits-due-today gracefully (never shows an invented "0/0"). Arabic and English both render correctly, including RTL layout and Arabic-Indic digits (digits are mapped explicitly, not left to ambient locale, after an early preview render showed exactly the same kind of locale-dependent digit mismatch already tracked under `Phase4VisualTests` below). This is a prototype only — one widget, one family, by explicit instruction; no additional widget states have been built, and none should be until this one is reviewed.
- **Friends Sky rendering fix (2026-12-24), not yet committed:** the Friends Sky constellation drawing (`Mays/FriendsOrbitView.swift`) was missing `lightsAlongPath: true` on its `ConstellationDrawing` call, so low-point journeys (5-10 points, the common case for a journey with few completions) rendered as if nothing had been earned yet — the stepped, whole-edge-at-a-time formula it was using by default needs far more real points before anything lights, unlike the continuous along-the-path formula every other screen uses. Added `lightsAlongPath: true` alongside the `revealsProgressively: true` from the change below. Verified visually (not just by formula) using the actual shared `ConstellationDrawing` component at 0, 5, 10, 50 and 100 points via a temporary preview, rendered and inspected, then removed: 0 showed nothing, 5 showed a small lit fragment, 10 showed slightly more, 50 showed roughly half the shape, 100 showed the complete constellation, with no ghost/dotted outline at any point. The selection screen and My Sky's ambient background slots were re-confirmed unchanged (grepped for `revealsProgressively` across every `ConstellationDrawing` call site: exactly four opt in, matching what's documented below). No change to scoring, points, or data. Build succeeded; the full test suite was not re-run for this one-line fix, at the maintainer's instruction.
- **Google Sign-In (2026-12-23 to 2026-12-24), not yet committed:** added as a second, fully parallel sign-in option alongside Sign in with Apple and guest mode, using the official GoogleSignIn-iOS SDK (v10.1.0). Apple and Google identities are deliberately never merged or linked, even for the same person signing in with both at different times — each is keyed by that provider's own stable, opaque user ID (`apple-<id>` / `google-<id>` in `Lamis/Persistence/AppIdentity.swift`), never by email, and Google's own email is never even requested (only the opaque user ID and first name). The button is a fully custom view (`Lamis/GoogleSignInButton.swift`) matching the Apple button's exact 280×56 pill shape, font and padding, using Google's own official logo asset and brand colors rather than the SDK's own button component. Covered by 5 new automated identity tests, all passing; full regression suite passing aside from the pre-existing failures tracked below. Tested on a device by the maintainer and confirmed working.
- **Progressive constellation reveal (2026-12-23), committed to `app-store`, not yet in a TestFlight build:** Home, My Sky's focused constellation, Friends Sky and the Friends journey-card preview now reveal a constellation only as far as it's actually been earned. Previously, the faint dashed "ghost" outline of the whole shape was always drawn, with gold progress simply layered on top of it as points came in; that ghost outline is now hidden in those four places, so an unearned portion of the shape is invisible rather than dim. The star-selection screen (`Wahj/StarSelectionView.swift`'s own cards) and the friend star-choosing screen (`Mays/FriendChooseStarView.swift`) are **unchanged by design** — people still see a constellation's complete outline there before choosing it. Implementation: one new parameter on the shared `ConstellationDrawing` view, `revealsProgressively` (defaults to `false`), enabled only at the four call sites above (`Lujain/HomeConstellationCard.swift`; `Lujain/MySkyView.swift`'s focused/active drawing, not its small background constellation slots; `Mays/FriendsOrbitView.swift`; `Mays/friend.swift`'s journey card) — every other caller keeps the old behavior untouched. No change to scoring, point values, constellation requirements, saved progress, or the personal/shared data boundary: this is a rendering-only change over the same progress values already computed from the completion log. **Caveat recorded for later:** if a *locked* (not-yet-chosen) constellation were ever drawn through a `revealsProgressively: true` path, its outline would also be hidden rather than shown dotted-with-a-padlock as today — not an issue right now (none of the four wired call sites ever displays a locked constellation), but a future change reusing this flag elsewhere should make that choice deliberately, not by accident. Build succeeded. Full suite: **368 of 372 passing** — the three pre-existing failures already tracked below (two `ReminderSchedulingTests`, one `Phase4VisualTests.habitsLeftWording`), plus one further failure (`ReminderPresenterIsolationTests`, an unrelated push-notification actor-isolation test) that passed when re-run on its own immediately after, consistent with a timing-sensitive flake rather than a regression from this change. The suite is **not** fully green; nothing here was re-verified against a from-scratch clean baseline.
- **My Sky overview spacing (2026-12-23), committed to `app-store`, not yet in a TestFlight build:** on the My Sky overview map, the 13 non-selected constellations' small badges (`backgroundSlots(in:)`, `Lujain/MySkyView.swift`) sat at fixed positions that, for several neighbors — the top row especially, and both side pairs — were closer together than the 92pt-wide badges themselves, so they visually touched or overlapped. Positions are nudged apart within the same regions as before (wider top row, offset side pairs); no constellation's own star shape, point data or index changed, only where its overview badge sits. Confirmed with before/after preview renders and the full test suite (364/367 passing; of the 3 failures, 2 are the already-documented `ReminderSchedulingTests` failures above, and the third — `Phase4VisualTests.habitsLeftWording`, an Arabic-numeral formatting mismatch — shares no code path with this change and is judged very likely pre-existing, though not independently re-verified against a clean baseline this round).
- **1.0.3 (24), in TestFlight, not yet public:** fixes a real-device regression in 1.0.3 (23) found the same day it was uploaded: creating a journey or accepting an invite ("Choose Your Star" → send invite, and opening an invite link) failed with **CKError 12 (invalidArguments)**. Root cause: `journeyRecord()` (`Shared/SharedJourneys.swift`) wrote the new `deleted` field (added in (23) for مدار الأصدقاء's group-wide delete) unconditionally on every Journey record it builds — including brand-new ones from `createJourney` and `accept()`, not only from the actual delete path — and CloudKit Production's schema doesn't have that field promoted from Development yet (a manual step in the CloudKit Dashboard, not something achievable from code). Existing journeys and their invite links kept working because accepting/reading them doesn't rewrite the Journey record. Fix: the field is now only written when a journey is actually marked deleted (`if journey.deleted { record["deleted"] = true }`); a missing key already reads back as `false`, so creation and acceptance no longer depend on the field at all, and group-wide delete still works once the schema is promoted. A source-scan regression test (`WahjTests/JourneyActiveLimitTests.swift`) guards against writing the field unconditionally again. The four-active-journey limit, scoring and existing CloudKit data are unchanged; no production data was reset or migrated. Build (23) was not removed from App Store Connect; neither build has been submitted for App Review.
- **1.0.3 (23), in TestFlight, not yet public:** مدار الأصدقاء (Friends Orbit) — tap the constellation preview already on the Friends screen (a one-time hint introduces it) to open a dedicated sky showing every shared journey as its own star, never personal My Sky data. Reuses My Sky's real components rather than approximating them: the same pinch-zoom/pan camera and recenter button (extracted into `Lamis/SkyCamera.swift` so both skies navigate identically without sharing state), the same `DistantStars`/shooting-star layer, and the same two-ring `OrbitRings` orbit around the selected star. Selecting a star brings it toward the top of the screen (clear of the information panel) and shows its owner, habit, participants and progress, with the existing "View Journey", leave and owner-only delete actions unchanged. Also in this build: the constellation-completion message now uses winking Najima instead of a generic star icon; Al-Nathra's seven points are joined with one continuous curved line (its point positions and the other thirteen constellations are unchanged); Al-Shi'ra Al-Yamaniyyah's pair is spaced slightly further apart for a more graceful curve, keeping its small two-star identity. Scoring, the 100-point completion target, the four-active-journey limit and CloudKit progress data are unchanged. Build archived and uploaded to App Store Connect from this Mac after the maintainer tested it on her iPhone; not yet submitted for App Review.
- **1.0.2 (22), in TestFlight testing, not yet public:** personal "My Sky" points and the shared journey star are now independent in the scoring data itself, not only on screen — completing a shared habit no longer adds points to the completing member's personal star (`isShared` flag on the completion record, `SharedStarScore` was already correctly isolated). Friends page gets a completion checkmark reusing Home's exact completion path. Choose Your Star: only the chosen constellation shows unlocked, switching to a different star is blocked once it has any progress, and looking at other stars now only previews them until confirmed. Several Arabic gender fixes (a regression in the onboarding flow, hardcoded-masculine gaps, places that assumed a friend's gender). Add Habit top spacing and My Sky's small constellation points adjusted. Needed its own version: 1.0.1 is already the approved/published version and Apple's export rejected a new build under it ("the train version '1.0.1' is closed for new build submissions"). See [What each build added](#what-each-build-added) for the full technical changelog and exact test results. Historical completions, point totals and the shared-scoring rules (including deductions staying off) are unchanged by any of this.
- **1.0.1 (21):** version bump only; same code as 1.0 (20).
- **1.0 (20):** fixes for shared-habit deletion and the notification delegate, plus a regression suite proving duplicate encouragement stays prevented.
- **1.0 (19):** general 9 AM and 8 PM greetings, one encouragement per friend per day, choice of the next constellation, My Habits polish and accessibility fixes.
- **1.0 (15) to (18):** lighter Friends journey page, journeys that end when no friend is left, a three-person limit per journey, a small streak card instead of a full-screen page, and native swipe actions in My Habits.

---

## Roadmap

Only the first list is planned work. The rest is ideas or deferred, with no commitment and no release date.

### Planned improvements

- Complete the two open device checks above, plus the three new ones for this session's work (see [Open verification and known issues](#open-verification-and-known-issues)).
- Check the new Friends checkmark and shared progress across two devices once it is released — same build on both phones, since Development and Production CloudKit environments can't see each other.
- Fix the three failing `ReminderSchedulingTests` (priority still to be decided).
- Look into the smaller known limitations when there is enough detail to act on them, starting with the deleted-habit report.
- Decide whether to pursue real astronomical star positions for المرزم (Al-Mirzam, in Canis Major) and السماك (Al-Simak — likely Arcturus/Boötes, based on the existing custom shape's own "lancer" motif); researched, no coordinates implemented yet. الثريا already uses real Hipparcos positions.
- A full Saudi-colloquial copywriting pass on the remaining formal-sounding Arabic strings (proposed, not yet implemented; separate from this round's gender corrections).

### Ideas under consideration

Not approved and not scheduled.

<table>
  <tr>
    <td width="44" align="center"><img src="docs/icons/companion.svg" width="28" alt=""></td>
    <td><b>Nujaima AI Companion</b><br><sub>A conversational companion that helps reflect on habits, offers encouragement, plans routines and explains progress.</sub></td>
  </tr>
  <tr>
    <td width="44" align="center"><img src="docs/icons/sky.svg" width="28" alt=""></td>
    <td><b>My Sky, Further Exploration</b><br><sub>A more immersive sky with richer star and constellation interactions and smoother exploration and navigation.</sub></td>
  </tr>
  <tr>
    <td width="44" align="center"><img src="docs/icons/sky.svg" width="28" alt=""></td>
    <td><b>My Sky visual refinement (not implemented)</b><br><sub>Explore keeping the active habit's constellation visually enlarged with a smooth transition when switching habits. Would need to preserve My Sky's existing visual identity and not interfere with navigation or visibility. (The overview badges sitting too close or touching, previously listed here, was fixed on 2026-12-23 — see <a href="#recent-changes">Recent changes</a>.)</sub></td>
  </tr>
</table>


### Deferred

- **Animated introduction before the login screen.** Postponed until after launch.

### Future product direction

A broader set of product ideas and decisions from an extended discussion on 2026-12-23, recorded here so none of it is lost. **Nothing in this subsection is implemented, scheduled, or approved for work** — only what has its own dated entry in [Recent changes](#recent-changes) has actually shipped. Do not treat anything below as a commitment or a release date.

#### Next planned work

**Adaptive widgets and Najima artwork.** The next major area after the current constellation-reveal work (above). The goal is for Wahj's widgets to respond to the person's actual situation instead of always showing the same static content. Six states are under discussion: (1) daily progress snapshot; (2) a gentle reminder when a habit is still waiting; (3) consistency/streak progress; (4) a more urgent, non-guilt-inducing reminder when a streak is at risk; (5) encouragement or a warm welcome back after an absence; (6) meaningful celebration. Duolingo widget screenshots were shared as **visual references only** — for the idea of changing states, mascot expressions, progress context and reminder urgency — not to be copied: Wahj's widgets must not reuse Duolingo's owl, identity, wording, or pressure-heavy approach. The design must stay recognizably Wahj: the existing purple/Khuzama/starlight-gold palette, existing Najima illustrations, existing typography.

Division of work: a friend handles illustration (Najima poses and expressions, the celebration Najima, any further character assets); development handles widget backgrounds, gradients/shapes/decorative elements, text, progress indicators, streaks, reminders, layout/sizing/positioning, reuse of existing Najima assets, and whatever subtle visual effects iOS widgets actually support. **Existing static illustrations can be used now — none of the six states need to wait for new artwork.**

**Najima's existing assets (inventoried 2026-12-24, read-only check against `Wahj/Assets.xcassets`):** exactly 5 image assets exist, all raster PNG, none vector: `starWink` (424×424, winking — by far the most-used expression, 10+ call sites including onboarding, the completion-celebration overlay, Friends Orbit's empty state), `starSleeping` (350×350, sleepy, used on the onboarding name step), `sad_star` (507×507, sad, used on the missed-habit view and the streak-restore sheet), `starCharacter` (366×366, the closest to a neutral/default pose, used as the default welcome image and for evening/nudge/streak notifications), and `starHalo` (780×1688, exists on disk but is **not referenced anywhere in the app today**). No celebration/party art (hat, horn, confetti, hearts) exists yet — the one celebration moment in the app today (`CelebrationOverlay`, `Lujain/MySkyView.swift`) draws its own procedural gold confetti dots in SwiftUI and places `starWink` at the center, it isn't illustrated. The shared `AnimatedStar` view (`Wahj/AnimatedStar.swift`) that displays all of these is already animated, continuously: a small drifting float, a ±4° tilt, and a breathing glow/scale pulse, all respecting Reduce Motion — so gentle floating, slight tilting and subtle scaling are already implemented and working today, not new work. Bouncing and cross-fading between expressions are not implemented yet but are straightforward SwiftUI additions using the same 5 existing static images — no new artwork required to try them. Complex body movement (e.g. waving, dancing) is not possible from a static illustration without new frames or rigged artwork, and should not be assumed.

**Najima has no hands; none will be added just to imitate another mascot.** Whether more expressions or poses are needed is a decision for *after* the sketches are reviewed, not before. The celebration illustration a friend is working on (party hat, party horn, hearts, confetti) must still look recognizably like Najima.

**Widget technical feasibility (investigated 2026-12-24, read-only — nothing built):**
- **No WidgetKit extension target exists today** — confirmed by inspecting the project file directly; adding one means a brand-new app-extension target from scratch, not extending something partial.
- **No App Group / shared container exists today** — no `com.apple.security.application-groups` entitlement anywhere, and no `UserDefaults` suite uses the `group.` prefix a widget would need. Personal habit data (SwiftData, synced through the private CloudKit database) lives only in the main app's own private sandbox container today, unreachable from a separate widget process as currently configured. A widget needs a new App Group ID, the entitlement added to both the main app and a new widget target, and a small, explicitly shared snapshot of just the data a widget needs (today's due/completed counts, current streak, constellation progress) — not the live SwiftData store itself, which would be a far larger, riskier change to the app's primary data path.
- The existing streak/"missed day"/points rules (`Shared/HabitProgress.swift`) are plain Foundation code with no UI dependency, so they're technically reusable by a widget's own timeline computation against that shared snapshot — the business rules don't need to be reinvented, only re-read from a smaller, shared copy of the data.
- **Continuous animation (the AnimatedStar float/glow/tilt effect) does not run inside a widget as-is** — WidgetKit renders each timeline entry as a static snapshot; only transition animation between consecutive entries is supported, not perpetual looping motion. Each widget state would show Najima statically, not animated the way she is inside the app.
- **Refresh timing is budget-limited by iOS**, not instant — realistic lag is minutes to hours depending on usage, battery and system throttling, not live/real-time. The "at risk" and "return after inactivity" states should be designed around that uncertainty, not a precise countdown.
- **No existing privacy precedent for hiding specific content outside the unlocked app** — today's notifications already show the exact habit name and streak count in plain text with no redaction, so a widget showing similarly specific detail would be consistent with current practice, not a new exposure; if different (more private) treatment is wanted specifically for widgets, that is a fresh decision to make, not something already settled.
- All six widget states are technically feasible to build as static/snapshot experiences using only what exists today (existing palette, existing static Najima images, existing scoring rules) — illustration is not a blocker for starting. **One of the six — the progress snapshot — was built as a single `.systemSmall` prototype (2026-12-24, see Recent changes) to see an actual widget before deciding whether to pursue the rest: the new WidgetKit target, the new App Group, and the small shared data snapshot it needed are real and in place now, not just planned.** The other five states, any additional widget family (medium/large/lock screen), and any widget gallery/configuration are explicitly **not** built and not approved — only this one prototype exists, by direct instruction, pending review.

#### Ideas requiring sketches or product decisions

- **Friends encouragement reaction.** Today, encouraging a friend mainly produces a checkmark. Explore replacing that plain confirmation with a meaningful Najima-based reaction or animation, so encouraging someone feels personal and alive. Separate from, and does not replace, the existing journey invitation card.
- **Friends discovery and identity (reconsidered 2026-12-24 — deferred, not decided).** An earlier entry here said replacing the invite code with a username was decided; that is no longer accurate. On reflection, a username only makes sense as part of a larger social-discovery experience — finding someone and seeing an overview of their activity, Friends streaks, monthly badges and achievements — and that larger experience needs its own UX exploration, sketches and privacy decisions first, not a quiet swap of "code" for "username" under the same mechanism. **For now: invitation codes and invitation links are unchanged, and nothing about them should be touched.** An architecture investigation was carried out (read-only, no code written): usernames could technically reuse the exact atomic-create-if-absent pattern invite codes already use in CloudKit's public database (a new record type keyed by the lowercased username, same `.ifServerRecordUnchanged` save policy already proven for invites), with search requiring a new queryable index — a genuine CloudKit Dashboard schema change and Development-to-Production promotion, not a code-only change. **None of this is being built.** Do not create a public username directory, do not expose iCloud record names publicly, and do not make any CloudKit schema change or migration for usernames until the broader social-discovery experience is actually designed and approved. Duolingo's random-avatar system is explicitly not being copied; no decision has been made about profile pictures, friend lists, followers, or anything resembling a social network.
- **Friends second card wording (Friends tab, zero-journey screen).** Three gendered Arabic/English wording options were proposed on 2026-12-23 for the "لكل عادة رحلتها" card's body text, deliberately without forcing the word "star" into it. **Not yet approved — the existing wording is unchanged in the app** until one option (or a further revision) is chosen.

#### Longer-term possibilities

- **Notification preferences.** Per-category control instead of one global on/off switch, covering habit reminders, shared-journey updates, friend encouragement, and app announcements. Needs a carefully designed default experience and set of controls so it's meaningful without making it easy to accidentally disable everything useful. Habit reminders already have their own per-habit editing screen; this would not duplicate that. Any shared-journey notification wording must not imply that dismissing the notification cancels or ends the journey — dismissing a notification is just dismissing it.
- **Help, feedback and onboarding entry point.** Contact Us/feedback already exists on the Wahj landing page; the website FAQ exists but needs updating (a content task, not code). Explore a friendly in-app help entry ("كيف نقدر نساعدك؟", gendered as "سمي، كيف نقدر نساعدك؟" / "What can we help you with?"), and how Najima could guide or support someone despite having no hands. The "swipe up to unlock your first streak" interaction is liked as inspiration, not something to copy outright — it needs original sketching adapted to Wahj.
- **Onboarding changes for existing users.** Wahj is already published with existing users, so any future onboarding change must work for both: new users can receive updated onboarding; existing users must never be forced through onboarding again, and their existing accounts, habits, journeys and progress must never be disrupted. A safe, optional way to introduce new features to existing users needs its own design, and any rollout must be backwards-compatible and carefully tested before it ships.

#### Decided, not open for reconsideration here

- Authentication stays Sign in with Apple and Sign in with Google only — no separate password, no phone-number requirement. Neither provider's email is ever requested or stored (Apple's sign-in request only asks for the name; Google's only for its opaque user ID and first name) — the account menu shows which provider is signed in and the display name, not an email, so a returning user can still tell which account they used.
- **No leaderboard** — decided against as not fitting Wahj's purpose.
- No blind copying of Duolingo's social or gamification mechanics generally, beyond the specific, narrow visual/state inspiration noted above for widgets.

---

## Release history and records

These records are kept from the earlier version of this README, written during the 1.0 development. Their statuses are **as recorded on 19 December 2026 (build 1.0 (20))**. Wahj 1.0.1 (21) has since been published on the App Store (see [Project Status](#project-status) for the current state), so statuses such as "pending" or "TestFlight" below describe that moment, not today.

### Build history
<details>
<summary><b>Builds, commits and App Store Connect setup</b></summary>

| | |
|---|---|
| **Version** | 1.0 |
| **Latest build confirmed in TestFlight** | **1.0 (18)**, from commit `f1f55fc` (installed and tested from TestFlight on team iPhones on 18 December 2026) |
| **Latest upload** | **1.0 (19)**, uploaded on 18 December 2026 from commit `735ea47` and accepted by Apple ("Upload succeeded"; Production iCloud and push, Apple Distribution, verified before upload). Processing not confirmed from the Mac. Not submitted for App Review |
| **Archive prepared, not uploaded** | **1.0 (20)**, archived from this commit on 19 December 2026 (see [In Progress](#what-each-build-added) for contents). Archive and signing validated locally; upload to App Store Connect and TestFlight distribution need Lamis's separate approval |
| **App Store Connect** | Version 1.0 is fully set up: listing in Arabic and English, iPhone and 13-inch iPad screenshots, age rating 4+, App Privacy, content rights, Apple's standard licence agreement, review notes, encryption (exempt) |
| **1.0 (16)** | Uploaded on 17 December 2026 from commit `0b3b35b` and accepted by Apple; processing not confirmed from the Mac |
| **1.0 (17)** | Uploaded on 17 December 2026 from commit `307d226` and accepted by Apple ("Upload succeeded", Production iCloud and push, Apple Distribution); processing not confirmed from the Mac. Contents under [In Progress](#what-each-build-added) |
| **1.0 (18)** | Uploaded on 17 December 2026 from commit `f1f55fc` and accepted by Apple ("Upload succeeded", Production iCloud and push, Apple Distribution); processing not confirmed from the Mac. 1.0 (17) plus one streak-card fix (see [In Progress](#what-each-build-added)) |
| **Website** | [wahj.link](https://wahj.link): landing page, privacy policy and invite pages |

</details>

### Release checklist (1.0)
<details>
<summary><b>Checklist as recorded on 19 December 2026</b></summary>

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
| DONE | Personal/shared scoring separation fixed (`isShared` flag), Choose Your Star unlock + switch-lock + preview/confirm corrected, Arabic gender corrections, Add Habit/My Sky spacing — committed, pushed to `app-store`; see [In Progress](#in-progress) | Lamis (approval), assistant |
| PENDING | Tomorrow's two-account Friends test (same TestFlight build on both phones) — see the short checklist in the report | Lamis, teammate |
| POSTPONED | App Store screen-recording video (three Arabic takes kept, not edited further) | — |
| POSTPONED | Animated introduction before the login screen (post-launch) | — |
| POSTPONED | The deleted-habit report (needs details), past journeys when all have ended | — |

---

</details>

### App Store readiness checklist
<details>
<summary><b>Readiness checklist (86 of 100 before submission)</b></summary>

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

### Known issues as recorded
<details>
<summary><b>Full descriptions, including the notification-tap crash analysis</b></summary>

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

</details>

### Completed work
<details>
<summary><b>Roadmap items finished before 1.0</b></summary>

- **Migration to Apple:** SwiftData with private iCloud sync, Sign in with Apple, Friends on CloudKit; Firebase removed.
- **Backend and account:** account deletion with Sign in with Apple revocation (a small server function), restoring an account on a new device.
- **Invites and website:** invite links that open Wahj directly (Universal Links), now on wahj.link; the privacy policy is published.
- **First-use experience:** onboarding with ذكر / أنثى and the name, welcome pages with a constellation step indicator, optional first star and first habit, tips and habit ideas.
- **Design:** one purple theme with a Saudi Khuzama (الخزامى) accent and starlight gold, the new app icon, Nujaima moving along her orbit.
- **Habits and stars:** the times-a-day and duration wheels, points always going to the chosen constellation, drawings for all ten constellations.
- **Notifications:** morning and evening greetings in natural Arabic with masculine and feminine forms; reminders always keep priority within iOS's limit.
- **Legal and support:** in-app Privacy Policy and Terms of Use (Arabic and English), Contact Us.
- **Release:** App Store Connect set up for version 1.0, App Store screenshots, TestFlight builds up to 1.0 (15); 1.0 (16), 1.0 (17) and 1.0 (18) uploaded.

</details>

### What each build added
<details>
<summary><b>Per-build changes from 1.0 (15) to 1.0 (20)</b></summary>

Implemented and covered by automated tests, waiting for the team's device checks. For 1.0 (17) all 281 tests passed on a simulator; 1.0 (18) adds one streak-card test, and the streak-card, missed-day and restore suites (16 tests) pass.

**New in 1.0 (20)** (three new test files, all passing on a simulator; see [Known Issues](#known-issues-as-recorded) for full detail on each):

- **Shared-habit deletion no longer orphans a journey membership.** Deleting a shared habit directly now leaves its journey in CloudKit too; a refresh also leaves any membership that's gone 10+ minutes without a linked local habit, healing an account already affected. `Lamis/HabitStore.swift`, `Shared/SharedJourneys.swift`, `WahjTests/SharedHabitDeletionTests.swift` (5 tests).
- **`ReminderPresenter`'s notification delegate is now `@MainActor`**, closing the race with UIKit's state-restoration work identified from a symbolicated crash report; its decision logic is unit-tested. `Lamis/HabitStore.swift`, `WahjTests/ReminderPresenterIsolationTests.swift` (6 tests). Still needs a real-device cold-launch check before this is considered closed.
- **Duplicate-cheer prevention re-verified** with a dedicated regression suite covering near-simultaneous taps, a retry and a second-device-equivalent attempt; no production change was needed. `WahjTests/EncourageDeduplicationTests.swift` (6 tests).
- **Three pre-existing `ReminderSchedulingTests` failures found and root-caused** while regression-testing the above; not fixed (out of this round's scope — see [Known Issues](#known-issues-as-recorded)).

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

</details>

---

## Building Wahj

### Getting started

**Requirements:** a current version of Xcode and an iPhone, iPad or simulator running iOS 17.0 or later. iCloud sync and Friends need a device (or simulator) signed in to iCloud. Signing needs an Apple Developer team with the iCloud, Sign in with Apple and Associated Domains capabilities.

```bash
git clone https://github.com/xtvkyx/wahj.git
cd wahj
git checkout app-store
```

Open `Wahj.xcodeproj` in Xcode, select a simulator or connected device, and press **Cmd + R**. Run the tests with **Cmd + U**, with a simulator as the run destination.

> **Branches.** `app-store` is the published App Store version. `main` and the `integration/*` branches hold the original Apple Developer Academy project and are kept separate.

### Project structure

```text
wahj/
├── Lamis/            My Habits, Missed Habit, Settings, habit store, legal pages, reminders, sharing
│   └── Persistence/  SwiftData store and iCloud identity
├── Lujain/           Home, My Sky, first star, completed constellation
├── Mays/             Friends: journey page, choose a star, accept an invite, Friends Orbit sky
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

### Design

- [Figma design](https://www.figma.com/design/mYQ0TEcEO8A8MxJhZ3nzjY/Wahj?node-id=1-1322&t=43R1Los8qkt5NdsL-1)
- [Miro board](https://miro.com/app/board/uXjVELAB1IY=/?share_link_id=136314216548): research, concept and task planning

**Palette: purple, Saudi Khuzama (الخزامى) and starlight gold.** Purples are the foundation, Khuzama is the accent, and gold is kept for stars, points and rewards. Colors are Color Sets in `Wahj/Assets.xcassets` with a light and a dark value, named in code through `Shared/Theme.swift` and `Shared/AppTheme.swift` (use the name, never a hex value).

| Role | Name in code | Light | Dark |
|---|---|:---:|:---:|
| Screen background | `Theme.bg` | `#F7F1FB` | `#33203F` |
| Cards and tab bar | `Theme.card` | `#EFE6F7` | `#4B2F5C` |
| Primary purple (constellation cards, sky) | `AppTheme.elevated` | `#5E3A86` | `#6E3F8A` |
| Khuzama accent (buttons, chips, toggles) | `AppTheme.accent` | `#744793` | `#C6A7E6` |
| Text | `Theme.text` | `#38204A` | `#FFF4FD` |
| Gold (rewards) | `AppTheme.gold` | `#B7791F` | `#FFEBA6` |
| Lit stars | `Theme.starLit` | `#F2B544` | `#FFD60A` |

Khuzama `#744793` is sampled from the Ministry of Culture's reception carpet; no official value is published. In dark mode the accent uses a lighter tint (`#C6A7E6`) for contrast against the night purples.

### Release process

1. Archive the **Release** configuration from a clean checkout of the commit on `app-store`, with `-allowProvisioningUpdates`.
2. Check the archive: bundle ID `com.Lamis-AlJabli.wahj`, display name «وهج», minimum iOS 17.0, `ITSAppUsesNonExemptEncryption` = NO, privacy manifest present, valid signature.
3. Export with the App Store Connect distribution method (Production iCloud). Xcode assigns the next build number.
4. Add the build to TestFlight or to the App Store version in App Store Connect.

---

## Team

Wahj began as a collaborative project during the Apple Developer Academy, and the App Store version builds on that work.

### Original team

| Member | Screens | Socials |
|---|---|---|
| Ghala | Sign in, appearance, name, welcome, first-time experience | [GitHub](https://github.com/lolo67fa) · [LinkedIn](https://www.linkedin.com/in/ghala-a-670a62380/) |
| Ghaida | Daily habits flow: create a habit, set a duration, mark as done | [GitHub](https://github.com/Ghhaidaa) · [LinkedIn](https://www.linkedin.com/in/ghaida-bin-maadi-92674231a/) |
| Lujain | Home, first star, completed constellation, Stars design artist | [GitHub](https://github.com/lujainayman1602-ux) · [LinkedIn](https://www.linkedin.com/in/lujain-ayman-9269b223a/) |
| Lamis | My Habits, Missed Habit, Add Habit, Settings | [GitHub](https://github.com/xtvkyx) · [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/) |
| Mays | Friends: home, choose a habit, choose a constellation, invitation, progress | [GitHub](https://github.com/maysAlh) · [LinkedIn](https://www.linkedin.com/in/mays-alhammad-300954326/) |
| Zaha | Friends: home, choose a habit, choose a constellation, invitation, progress | [GitHub](https://github.com/zaha7) · [LinkedIn](https://www.linkedin.com/in/zaha-a-257635215/) |

Earlier screens from each member are kept in [`docs/screenshots`](docs/screenshots).

### Current development

**Lamis Al-Jabli: Developer & Maintainer.** Continues the development and maintenance of Wahj after the original project: moving its data to Apple's platform (SwiftData and CloudKit), account deletion with Sign in with Apple revocation, testing, and the App Store release.

- [GitHub](https://github.com/xtvkyx) · [LinkedIn](https://www.linkedin.com/in/lamis-aljabli/)

The invite website at [wahj.link](https://wahj.link) is maintained by Ghaida.
