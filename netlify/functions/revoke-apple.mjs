// POST /.netlify/functions/revoke-apple
// Called by Wahj (Lamis/AppleTokenRevocation.swift) when an account is deleted:
// body {"authorizationCode": "...", "clientID": "..."}; only a 200 means revoked.
// Settings (Netlify environment variables, never in the repository):
// APPLE_TEAM_ID, APPLE_KEY_ID, APPLE_PRIVATE_KEY, APPLE_CLIENT_IDS.

import { exchangeCode, makeClientSecret, revokeToken } from "../lib/apple.mjs";

const MAX_BODY = 2048;
const MAX_CODE = 1024;

const json = (status, body, extraHeaders = {}) =>
  new Response(body === undefined ? null : JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", "Cache-Control": "no-store", ...extraHeaders },
  });

// The handler, with its dependencies passed in so tests can replace Apple and the clock.
export function createHandler({ env = process.env, fetchImpl = (...args) => fetch(...args),
                                now = () => Date.now(), log = console } = {}) {
  const note = (outcome) => log.info(`revoke-apple: ${outcome}`);

  return async function handler(request) {
    if (request.method !== "POST") {
      note("method_not_allowed");
      return json(405, { error: "method_not_allowed" }, { Allow: "POST" });
    }

    const text = await request.text().catch(() => "");
    if (text.length > MAX_BODY) {
      note("invalid_request");
      return json(400, { error: "invalid_request" });
    }
    let input;
    try {
      input = JSON.parse(text);
    } catch {
      input = null;
    }
    const code = input?.authorizationCode;
    const clientID = input?.clientID;
    if (typeof code !== "string" || !code || code.length > MAX_CODE ||
        typeof clientID !== "string" || !clientID) {
      note("invalid_request");
      return json(400, { error: "invalid_request" });
    }

    const teamID = env.APPLE_TEAM_ID;
    const keyID = env.APPLE_KEY_ID;
    const privateKey = env.APPLE_PRIVATE_KEY;
    const allowed = (env.APPLE_CLIENT_IDS || "").split(",").map((id) => id.trim()).filter(Boolean);
    if (!teamID || !keyID || !privateKey || allowed.length === 0) {
      note("not_configured");
      return json(500, { error: "not_configured" });
    }
    if (!allowed.includes(clientID)) {
      note("client_not_allowed");
      return json(403, { error: "client_not_allowed" });
    }

    let clientSecret;
    try {
      clientSecret = makeClientSecret({ teamID, keyID, clientID, privateKey, now: now() });
    } catch {
      note("not_configured (private key unreadable)");
      return json(500, { error: "not_configured" });
    }

    try {
      const { token, hint } = await exchangeCode({ fetchImpl, clientID, clientSecret, code });
      await revokeToken({ fetchImpl, clientID, clientSecret, token, hint });
    } catch (failure) {
      const apple = failure?.apple ?? "unknown";
      if (failure?.stage === "revoke") {
        note(`apple_revoke_failed (${apple})`);
        return json(502, { error: "apple_revoke_failed" });
      }
      note(`apple_token_failed (${apple})`);
      return json(502, { error: "apple_token_failed", apple });
    }

    note("revoked");
    return json(200, { revoked: true });
  };
}

export default createHandler();
