# Wahj on Netlify: Sign in with Apple revocation

When a Wahj account is deleted, the app first revokes Wahj's Sign in with Apple authorization
(App Store Review Guideline 5.1.1(v)). The app gets a fresh one-time authorization code from Apple
and sends it here; this function holds the private key and asks Apple to revoke.

## Endpoint

`POST /.netlify/functions/revoke-apple`

Request (JSON, at most 2 KB):

```json
{ "authorizationCode": "<one-time code from Apple>", "clientID": "com.Lamis-AlJabli.wahj" }
```

| Status | Body | Meaning |
|---|---|---|
| 200 | `{"revoked":true}` | Revoked. The app treats only this as success. |
| 400 | `{"error":"invalid_request"}` | Missing or malformed input, or too large |
| 403 | `{"error":"client_not_allowed"}` | The app ID isn't in `APPLE_CLIENT_IDS` |
| 405 | `{"error":"method_not_allowed"}` | Not a POST |
| 500 | `{"error":"not_configured"}` | A setting is missing or the key can't be read; Apple isn't called |
| 502 | `{"error":"apple_token_failed","apple":"<code>"}` | Apple refused the code exchange. `<code>` is one of Apple's documented codes (e.g. `invalid_grant`, `invalid_client`), or `other`, `no_token`, `unreachable` |
| 502 | `{"error":"apple_revoke_failed"}` | Apple refused the revocation |

Steps: an ES256 client secret (5 minutes), `POST https://appleid.apple.com/auth/token` with the
code, then `POST https://appleid.apple.com/auth/revoke` with the refresh token (or the access
token if that's all Apple returns). The code, client secret and tokens are never logged or returned.

## Settings (Netlify environment variables)

Names only; the values are entered in Netlify's site settings, never in this repository or a chat.

| Name | Value |
|---|---|
| `APPLE_TEAM_ID` | The Apple Developer Team ID |
| `APPLE_KEY_ID` | The Key ID of the Sign in with Apple key |
| `APPLE_PRIVATE_KEY` | The whole `.p8` file, including the `BEGIN`/`END` lines (real line breaks or `\n`) |
| `APPLE_CLIENT_IDS` | Comma-separated app IDs allowed to call: `com.Lamis-AlJabli.wahj,com.Lamis-AlJabli.wahj.dev` |

## Tests

```sh
cd netlify
npm test
```

Node.js 22, no dependencies. Apple is simulated (no network) and a throwaway key is generated, so
the tests never revoke a real account. Passing tests don't prove the live Apple integration; that
needs the deployed function, the real key and a device.
