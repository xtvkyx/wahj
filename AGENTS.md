You are working on the Wahj iOS app repository as an authorized backend contributor.

Your assignment is to independently implement the Phase 1 Apple Sign in token-revocation backend.

## Repository and branch rules

- Repository: `xtvkyx/wahj`
- Your ONLY working branch: `phase1/apple-token-revocation`
- The base branch is `app-store`.
- Do not work directly on `app-store`, `main`, or any Academy branch.
- Do not merge your branch into another branch.
- Do not overwrite or delete existing work.
- Read `AGENTS.md` and `CLAUDE.md` before doing anything.
- Verify the current branch and Git status before editing.
- Verify the branch's actual starting commit. Do not assume it is a particular commit without checking.
- Use your own Git identity for commits. Never impersonate Lamis or another contributor.
- Do not push anything until Lamis has reviewed the changes and explicitly approved the push.

## Your assignment

Build the server-side Apple token-revocation workflow required when a Wahj user deletes their account.

The backend should be implemented as a Netlify serverless function using Node.js.

The expected environment variables are:

- `APPLE_TEAM_ID`
- `APPLE_KEY_ID`
- `APPLE_PRIVATE_KEY`
- `APPLE_CLIENT_IDS`

The function must:

1. Accept a fresh Apple authorization code and the app's client ID.
2. Validate the request and reject unsupported or unapproved client IDs.
3. Generate the required Apple client-secret JWT using ES256.
4. Exchange the authorization code with Apple's token endpoint.
5. Revoke the appropriate token using Apple's documented revocation endpoint.
6. Return safe, useful success and error responses.
7. Never expose authorization codes, tokens, private keys, or client secrets in logs or API responses.

Before implementation, verify the current Apple requirements against Apple's official documentation. Do not rely on assumptions about JWT claims, token exchange, revocation parameters, or fallback behavior.

## Testing requirements

You are working on Windows. Use Node.js 22 LTS and VS Code.

You do not need:
- Xcode
- A Mac
- An iPhone
- CloudKit
- An Apple Developer account
- Lamis's Apple credentials
- Access to the Netlify account

Write automated tests using mocked network responses. Do not make real Apple API calls or revoke a real account.

Cover at least:

- Valid and invalid requests.
- Client ID allowlisting.
- Missing environment variables.
- JWT claims, expiry and ES256 signature verification.
- Authorization-code exchange.
- Revocation request parameters and request order.
- Refresh-token handling and any documented fallback behavior.
- Apple API errors and unexpected responses.
- Secret redaction in logs and responses.

Run the complete test suite locally and report the exact command and test results.

## File restrictions

You may create or edit only files needed for:

- Netlify backend functions.
- Backend helper modules.
- Backend automated tests.
- Backend Node.js package configuration.
- Netlify function configuration.
- Backend documentation.

Inspect the existing repository structure first. Reuse existing configuration where appropriate. Do not create duplicate package files or configuration files unnecessarily.

Do not edit:

- Swift or SwiftUI files.
- Xcode project files.
- iOS tests.
- CloudKit configuration or schemas.
- Entitlements or bundle identifiers.
- App UI or features.
- Existing teammate-owned files unless a necessary backend integration requires it. If that happens, stop and explain the dependency before editing.

## Credentials and deployment restrictions

Lamis owns and controls:

- Apple Developer account and private keys.
- Apple App ID configuration.
- Netlify account and site.
- Netlify environment-variable values.
- Deployment.
- Real Apple revocation testing.

Do not request or create real credentials. Do not access Netlify, deploy the function, or perform a live revocation.

## Working approach

Do not stop after writing a plan. Implement the backend and tests within your authorized scope.

Work in small, understandable steps:

1. Inspect the branch, Git status, repository structure and existing backend code.
2. Verify Apple's current official requirements.
3. Report any conflicts or missing prerequisites before proceeding.
4. Implement the backend.
5. Write and run automated tests.
6. Review the final diff for unrelated changes, security issues and accidental secrets.
7. Prepare a clear completion report.

Do not push or merge without Lamis's explicit approval.

## Final report

When finished, provide:

- What you implemented.
- Every file created or modified.
- The backend architecture and request flow.
- The exact test command and test results.
- Any known limitations or untested behavior.
- Whether the code is ready for review.
- Any work that still requires Lamis.

Be precise. Do not claim live Apple integration, deployment, or production verification based only on mocked tests.
