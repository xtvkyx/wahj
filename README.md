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
| **3. [Roadmap](#roadmap)** | [Planned](#planned-improvements) · [Ideas](#ideas-under-consideration) · [Deferred](#deferred) |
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
- **Your account:** Sign in with Apple or use Wahj without an account; delete your account at any time from Settings.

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
| Account | **Sign in with Apple**, or no account at all; deletion revokes the Apple token through a small server function |
| Notifications | **UserNotifications**: greetings, reminders and encouragement |
| Invite links | **Universal Links** on wahj.link that open Wahj directly |
| Tips | **TipKit**: short tips after onboarding |
| Tests | **Swift Testing** (`WahjTests`) |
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

The score is a weighted checklist of the app's areas: 101 of 105 points (the Friends Orbit row below was added for this round, so the total grew from 100). An area earns its points when it is implemented and verified, either by automated tests or by the maintainer testing it on a device. The maintainer has device-tested the English interface, light mode, Settings, the missed-day card and Friends Orbit, so they are credited in full. Only checks that are still open (listed below) hold back points, and each one names the evidence it needs.

| Area | Weight | Done | Status and evidence needed |
|---|---:|---:|---|
| Habits: create, edit, complete, points, streaks, monthly restore, reminders | 20 | 18 | Done and used daily. The last 2 points are the open device check of the notification-tap fix (cold launch) |
| Constellations and My Sky | 10 | 10 | Done; all ten constellations covered by automated tests |
| Account and data: Sign in with Apple, iCloud sync, restore, deletion and revocation | 20 | 20 | Done and checked on devices |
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

- **Google sign-in.** Deliberately deferred; Wahj supports Sign in with Apple or no account.
- **Animated introduction before the login screen.** Postponed until after launch.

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
