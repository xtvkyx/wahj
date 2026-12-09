// Tests for the revocation function. Apple is simulated by replacing fetch: no request
// leaves this machine and no real account is revoked. A throwaway P-256 key is generated
// here; Wahj's real key is never used. Passing tests don't prove the live Apple integration.

import { test } from "node:test";
import assert from "node:assert/strict";
import { generateKeyPairSync, verify } from "node:crypto";
import { createHandler } from "../functions/revoke-apple.mjs";
import { makeClientSecret, REVOKE_URL, TOKEN_URL } from "../lib/apple.mjs";

const { privateKey, publicKey } = generateKeyPairSync("ec", { namedCurve: "P-256" });
const PEM = privateKey.export({ type: "pkcs8", format: "pem" });
const NOW = 1_800_000_000_000;
const APP = "com.Lamis-AlJabli.wahj";
const CODE = "c.one-time-code-123";

const env = (overrides = {}) => ({
  APPLE_TEAM_ID: "TEAM123456",
  APPLE_KEY_ID: "KEY1234567",
  APPLE_PRIVATE_KEY: PEM,
  APPLE_CLIENT_IDS: `${APP}, ${APP}.dev`,
  ...overrides,
});

// A simulated Apple: answers come from `replies` in order; every call is recorded.
function fakeApple(replies) {
  const calls = [];
  const fetchImpl = async (url, options) => {
    calls.push({ url, form: Object.fromEntries(new URLSearchParams(options.body)) });
    const reply = replies[calls.length - 1];
    if (reply === "offline") throw new TypeError("fetch failed");
    return new Response(JSON.stringify(reply.body ?? {}), { status: reply.status ?? 200 });
  };
  return { calls, fetchImpl };
}

function logger() {
  const lines = [];
  const add = (...parts) => lines.push(parts.join(" "));
  return { lines, log: { info: add, warn: add, error: add, log: add } };
}

const post = (body) => new Request("https://wahj.example/.netlify/functions/revoke-apple", {
  method: "POST", body: typeof body === "string" ? body : JSON.stringify(body),
});

async function run({ request = post({ authorizationCode: CODE, clientID: APP }), envValues = env(),
                     replies = [] } = {}) {
  const apple = fakeApple(replies);
  const { lines, log } = logger();
  const handler = createHandler({ env: envValues, fetchImpl: apple.fetchImpl, now: () => NOW, log });
  const response = await handler(request);
  const text = await response.text();
  return { response, text, body: text ? JSON.parse(text) : null, calls: apple.calls, lines };
}

const decode = (part) => JSON.parse(Buffer.from(part, "base64url").toString());

test("client secret: ES256 header, Apple claims, 5-minute expiry, valid signature", () => {
  const secret = makeClientSecret({ teamID: "TEAM123456", keyID: "KEY1234567", clientID: APP,
                                    privateKey: PEM, now: NOW });
  const [header, claims, signature] = secret.split(".");
  assert.deepEqual(decode(header), { alg: "ES256", kid: "KEY1234567" });
  const iat = NOW / 1000;
  assert.deepEqual(decode(claims), { iss: "TEAM123456", iat, exp: iat + 300,
                                     aud: "https://appleid.apple.com", sub: APP });
  const valid = verify("sha256", Buffer.from(`${header}.${claims}`),
                       { key: publicKey, dsaEncoding: "ieee-p1363" }, Buffer.from(signature, "base64url"));
  assert.equal(valid, true);
});

test("client secret: a key pasted with literal \\n works", () => {
  const escaped = PEM.trim().replace(/\n/g, "\\n");
  const secret = makeClientSecret({ teamID: "T", keyID: "K", clientID: APP, privateKey: escaped, now: NOW });
  assert.equal(secret.split(".").length, 3);
});

test("only POST is accepted", async () => {
  const { response, calls } = await run({ request: new Request("https://wahj.example/x", { method: "GET" }) });
  assert.equal(response.status, 405);
  assert.equal(response.headers.get("Allow"), "POST");
  assert.equal(calls.length, 0);
});

test("invalid input is rejected before Apple is called", async () => {
  const cases = [
    "not json",
    {},
    { clientID: APP },
    { authorizationCode: "", clientID: APP },
    { authorizationCode: 42, clientID: APP },
    { authorizationCode: CODE },
    { authorizationCode: "x".repeat(1025), clientID: APP },
    JSON.stringify({ authorizationCode: CODE, clientID: APP, padding: "x".repeat(2100) }),
  ];
  for (const body of cases) {
    const { response, body: answer, calls } = await run({ request: post(body) });
    assert.equal(response.status, 400, JSON.stringify(body).slice(0, 60));
    assert.deepEqual(answer, { error: "invalid_request" });
    assert.equal(calls.length, 0);
  }
});

test("an app ID not on the allowlist is refused", async () => {
  const { response, body, calls } = await run({ request: post({ authorizationCode: CODE, clientID: "com.other.app" }) });
  assert.equal(response.status, 403);
  assert.deepEqual(body, { error: "client_not_allowed" });
  assert.equal(calls.length, 0);
});

test("a missing setting answers not_configured without calling Apple", async () => {
  for (const name of ["APPLE_TEAM_ID", "APPLE_KEY_ID", "APPLE_PRIVATE_KEY", "APPLE_CLIENT_IDS"]) {
    const { response, body, calls } = await run({ envValues: env({ [name]: "" }) });
    assert.equal(response.status, 500, name);
    assert.deepEqual(body, { error: "not_configured" });
    assert.equal(calls.length, 0);
  }
  const unreadable = await run({ envValues: env({ APPLE_PRIVATE_KEY: "not a key" }) });
  assert.equal(unreadable.response.status, 500);
  assert.equal(unreadable.calls.length, 0);
});

test("success: code exchanged, then the refresh token revoked, then 200", async () => {
  const { response, body, calls } = await run({
    replies: [{ body: { access_token: "AT-1", refresh_token: "RT-1" } }, { status: 200 }],
  });
  assert.equal(response.status, 200);
  assert.deepEqual(body, { revoked: true });
  assert.equal(calls.length, 2);
  assert.equal(calls[0].url, TOKEN_URL);
  assert.deepEqual(Object.keys(calls[0].form).sort(), ["client_id", "client_secret", "code", "grant_type"]);
  assert.equal(calls[0].form.client_id, APP);
  assert.equal(calls[0].form.code, CODE);
  assert.equal(calls[0].form.grant_type, "authorization_code");
  assert.equal(calls[1].url, REVOKE_URL);
  assert.deepEqual(calls[1].form, { client_id: APP, client_secret: calls[0].form.client_secret,
                                    token: "RT-1", token_type_hint: "refresh_token" });
});

test("the .dev app ID on the allowlist works too", async () => {
  const { response, calls } = await run({
    request: post({ authorizationCode: CODE, clientID: `${APP}.dev` }),
    replies: [{ body: { refresh_token: "RT-1" } }, { status: 200 }],
  });
  assert.equal(response.status, 200);
  assert.equal(calls[0].form.client_id, `${APP}.dev`);
});

test("only an access token: that token is revoked", async () => {
  const { response, calls } = await run({ replies: [{ body: { access_token: "AT-only" } }, { status: 200 }] });
  assert.equal(response.status, 200);
  assert.equal(calls[1].form.token, "AT-only");
  assert.equal(calls[1].form.token_type_hint, "access_token");
});

test("Apple errors are reported, never as success", async () => {
  const grant = await run({ replies: [{ status: 400, body: { error: "invalid_grant" } }] });
  assert.equal(grant.response.status, 502);
  assert.deepEqual(grant.body, { error: "apple_token_failed", apple: "invalid_grant" });
  assert.equal(grant.calls.length, 1);

  const noToken = await run({ replies: [{ body: {} }] });
  assert.deepEqual(noToken.body, { error: "apple_token_failed", apple: "no_token" });

  const revokeFails = await run({ replies: [{ body: { refresh_token: "RT-1" } }, { status: 400, body: { error: "invalid_request" } }] });
  assert.equal(revokeFails.response.status, 502);
  assert.deepEqual(revokeFails.body, { error: "apple_revoke_failed" });

  const offline = await run({ replies: ["offline"] });
  assert.deepEqual(offline.body, { error: "apple_token_failed", apple: "unreachable" });

  // Anything but Apple's documented codes is reported as "other" (nothing from Apple is echoed).
  const odd = await run({ replies: [{ status: 400, body: { error: "<script>RT-1</script>" } }] });
  assert.deepEqual(odd.body, { error: "apple_token_failed", apple: "other" });
  const client = await run({ replies: [{ status: 401, body: { error: "invalid_client" } }] });
  assert.deepEqual(client.body, { error: "apple_token_failed", apple: "invalid_client" });
});

test("no code, secret or token ever appears in logs or responses", async () => {
  const runs = [
    await run({ replies: [{ body: { access_token: "AT-1", refresh_token: "RT-1" } }, { status: 200 }] }),
    await run({ replies: [{ body: { refresh_token: "RT-1" } }, { status: 400 }] }),
    await run({ replies: [{ status: 400, body: { error: "invalid_grant" } }] }),
  ];
  for (const { text, lines, calls } of runs) {
    const secret = calls[0].form.client_secret;
    const visible = text + "\n" + lines.join("\n");
    for (const hidden of [CODE, secret, "AT-1", "RT-1", PEM.split("\n")[1]]) {
      assert.equal(visible.includes(hidden), false, `leaked: ${hidden.slice(0, 12)}`);
    }
    assert.ok(lines.length > 0);
  }
});
