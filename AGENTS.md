# Wahj — project instructions

Permanent rules for anyone (people or coding assistants) working on this repository.

## Git branches and App Store version

Wahj has two independent versions in this one GitHub repository:

| Version | Branches |
|---|---|
| Apple Developer Academy project | `main` (and the team's `integration/*` branches) |
| App Store version | `app-store` (its own history, started 2026-11-30; shares no commits with `main`) |
| Phase 1 backend (Lamis) | `phase1/apple-token-revocation` (created from the approved `app-store` checkpoint; isolated from all other branches). Its work was fast-forwarded into `app-store` with Lamis's approval; Phase 1 closed on 2026-12-10 |

1. All App Store development happens on `app-store`, except for approved, isolated feature branches created from it for review.
2. Push the App Store version only to `app-store`, never to `main` or any Academy branch.
3. Never overwrite, modify, rebase or merge into the Academy branches.
4. Never merge the two versions (in either direction) without Lamis's explicit approval.
5. `app-store` starts from one commit of the App Store code as of 2026-11-30, so it shares no history with the Academy branches. `app-store-release` and `apple-migration` hold the earlier history (migration phases, teammates' commits) and are kept for reference and rollback until Lamis decides to delete them.
6. Before any branch operation, inspect the Git state first and make sure no work is lost.
7. If a branch already exists, inspect it instead of overwriting it.
8. The Phase 1 backend branch phase1/apple-token-revocation has already been created from app-store. Before implementation, inspect its actual starting commit and confirm it contains the expected App Store code. Do not assume its starting commit without checking.
9. Lamis develops the Phase 1 backend herself (with her coding assistant), on `phase1/apple-token-revocation` only. No other contributor is involved. Do not commit backend work directly to `app-store` or `main`.
10. Do not merge the Phase 1 branch into `app-store` without Lamis's explicit approval.
11. Don't push anything to GitHub without Lamis's approval. Show the changes and intended destination branch first. Lamis may explicitly authorize pushes to `phase1/apple-token-revocation`; that authorization does not permit pushes to any other branch.

## How to work

- Always end every response with a short summary of the work session: what was completed, files changed, tests and build results, commits, what's pending or needs approval, and what's next. Separate completed work from work that is only prepared or not yet tested.
- Continue implementing rather than repeatedly presenting plans.
- Before running tests, make sure Xcode's run destination is a simulator (for example "iPhone 17"). Xcode switches to Lamis's iPhone when it's connected; tests then run inside the dev app on the phone, and tests that read source files fail.
- For a new phase or UX work: analyze first, present recommendations, wait for Lamis's approval, then implement in approved stages.
- The current project state, phase status, readiness percentages, decisions and pending items are in README.md ("Wahj App Store Readiness", "Development Roadmap", "Project Status and Decisions"). Read them before asking Lamis about something already settled, and update them when a milestone is genuinely completed.
- Ask only when authorization or Lamis's involvement is genuinely required (Apple account, device, deployment, destructive or irreversible actions); keep working on everything else.
- Clearly report completed work, tests, commits and pending items. Never call something verified if it was only implemented or tested on one simulator.
- Do only what was asked; don't change teammates' work unless it is required, and say so.
- Commit authorship must accurately reflect who independently wrote the changes. Lamis's own work is authored as `xtvkyx <ljabli@icloud.com>`. An explicitly authorized contributor must use their own Git identity for their own commits. Never impersonate another contributor or add an AI as author, co-author or contributor.

## Files and ownership

Principle: Lamis's new work belongs to her and stays in her folder; existing teammates' work stays theirs, even when it needs updating.

1. New files: any new file containing Lamis's work or features goes in `Lamis/` (subfolders allowed, e.g. `Lamis/Persistence/`) and is her original contribution.
2. New code and features: new, independently written functionality for Lamis is attributed to her. Never put it in another teammate's folder or present it as their work.
3. Existing teammate files: when a change is needed in a teammate's file, update it where it is, keep its original ownership and authorship, and make only the necessary change. Never claim the original work. Original owners (Academy history): Ghala — `Wahj/` (app shell, onboarding), `Shared/SharedJourneys.swift`, `Shared/AppTheme.swift`, `Shared/HabitProgress.swift`, `Shared/NujaimaNotifications.swift`; Lujain — `Lujain/`; Mays — `Mays/`; Zaha — `Zaha/`; Lamis — `Lamis/`, `Shared/Theme.swift`.
4. Commits: describe accurately what changed and who wrote it. Never overwrite, reassign or misrepresent anyone's existing work.
5. Don't reorganize existing files unnecessarily; keep the project structure and Xcode references intact. Project-wide files stay where the tools need them (`AGENTS.md`, `CLAUDE.md`, `Wahj/Wahj.entitlements`, the scheme, the String Catalogs, `Config/Info.plist`).
6. The Phase 1 backend (Lamis's work) lives outside `Lamis/`, because Xcode bundles every file in the app's folders: `netlify/` (functions, helpers, tests, `package.json`, documentation) and `netlify.toml` at the repository root. This is a specific exception to the `Lamis/` folder rule; it does not change the ownership of any existing app or teammate files.
7. Before creating or editing a file, inspect the repository to confirm the current structure and avoid overwriting existing work. Use the existing repository structure where it differs; do not create duplicate configurations.

## Phase 1 backend (Apple token revocation)

The purpose of `phase1/apple-token-revocation` is to implement and locally test the server-side Apple Sign in token-revocation workflow needed by account deletion. Lamis develops it herself; no other contributor is involved.

The backend:

- Is a Netlify serverless function that receives the fresh Apple authorization code and the app's client ID: `POST /.netlify/functions/revoke-apple` with `{"authorizationCode": "...", "clientID": "..."}` (the contract the app already uses in `Lamis/AppleTokenRevocation.swift`; only a 200 means revoked).
- Generates the Apple client-secret JWT (ES256) and makes Apple's token exchange and revocation requests.
- Validates input and allowed client IDs.
- Handles Apple/API errors safely without exposing tokens, private keys, authorization codes, or other secrets in logs or responses.
- Has automated tests using mocked network responses.
- Documents the required environment variable names and setup steps without real secret values (`netlify/README.md`).

The backend implementation is expected to use these environment variable names:

- `APPLE_TEAM_ID`
- `APPLE_KEY_ID`
- `APPLE_PRIVATE_KEY`
- `APPLE_CLIENT_IDS`

The allowed client IDs must be checked against an explicit `APPLE_CLIENT_IDS` allowlist. Do not hardcode private credentials or commit secret values.

### Invite site (Phase 2, closed 2026-12-10)

- `netlify/site/` is the invite site on `wahj-app.netlify.app`: `/i/CODE` invite page with a fallback for people without Wahj, and `/.well-known/apple-app-site-association` for Universal Links (main and `.dev` app). `netlify.toml` configures it alongside the revocation function.
- The app shares `https://wahj-app.netlify.app/i/CODE` (`InviteCode.webHost`) and still accepts the old GitHub Pages links. Keep `invite-site/` (GitHub Pages, `xtvkyx.github.io`) unchanged so links shared from earlier builds keep working.
- The privacy policy draft is `netlify/drafts/privacy.html`. It isn't published until Lamis approves its text.
- Same rules as the function: deploy only with the Netlify CLI and Lamis's approval; record the previous deploy ID for rollback.

### Backend safety rules

- Keep backend changes on `phase1/apple-token-revocation`; it is merged into `app-store` only with Lamis's explicit approval.
- Never put the Apple private key, other credentials or secret values in the repository or a chat. Lamis creates the key in her Apple Developer account and enters the values in Netlify's settings herself.
- Deploy the function, change Netlify site settings, or perform a real Apple account revocation only with Lamis's explicit approval.
- Don't change CloudKit schemas, containers, entitlements or bundle identifiers as part of backend work, and don't delete Firebase resources or user data.

### Backend testing requirements

- Use Node.js 22 LTS and Node's built-in test runner where practical.
- Tests must mock network requests; they must not revoke a real Apple account.
- Test valid and invalid input, client ID allowlisting, missing environment variables, JWT claims/signature behavior, token exchange and revocation request order, refresh-token and access-token handling, Apple error responses, and secret redaction.
- Run the complete backend test suite locally and report the exact command and result.
- State clearly that mocked tests do not prove a successful live Apple integration.
- Do not claim the function is deployed or production-verified.

## Instruction files

- `AGENTS.md` (this file) holds all the project's rules. `CLAUDE.md` only points here, because Claude Code reads `CLAUDE.md` automatically; there are no separate rules in it.

## Product rules

- No emojis anywhere in Wahj (buttons, labels, notifications, onboarding, empty states, errors, profile, invite text, web pages). Use SF Symbols, the star and constellation illustrations, and typography. The star illustrations are designed artwork, not emojis.
- Preserve all existing features, UI, themes, calculations and teammate contributions. The Purple theme stays exactly as it is; new themes are additional choices.
- Points, stars and streaks are always computed from the completion log (`Shared/HabitProgress.swift`). Don't change those rules without approval.

## Backend (Firebase → Apple)

- Replace Firebase with Apple's native technologies: SwiftData, CloudKit (private database, sharing, subscriptions), iCloud identity and Apple notifications.
- Keep backups and rollback (the old storage is still written) until the migration is verified.
- Don't delete Firebase resources or user data, don't promote the CloudKit schema to Production, and don't perform destructive actions without Lamis's explicit approval.
- CloudKit container: `iCloud.com.Lamis-AlJabli.wahj`. Bundle ID: `com.Lamis-AlJabli.wahj`.
