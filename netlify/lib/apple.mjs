// Sign in with Apple: the client secret and the two Apple calls used to revoke Wahj's
// authorization when an account is deleted. Nothing here logs or returns a secret.

import { createPrivateKey, sign } from "node:crypto";

export const APPLE_AUDIENCE = "https://appleid.apple.com";
export const TOKEN_URL = "https://appleid.apple.com/auth/token";
export const REVOKE_URL = "https://appleid.apple.com/auth/revoke";

const base64url = (data) => Buffer.from(data).toString("base64url");

// The .p8 key as pasted into Netlify: real line breaks or literal "\n" both work.
export function normalizePrivateKey(value) {
  return String(value).replace(/\\n/g, "\n").trim();
}

// ES256 JWT that Apple accepts as the client secret, valid for 5 minutes.
export function makeClientSecret({ teamID, keyID, clientID, privateKey, now = Date.now() }) {
  const iat = Math.floor(now / 1000);
  const header = { alg: "ES256", kid: keyID };
  const claims = { iss: teamID, iat, exp: iat + 300, aud: APPLE_AUDIENCE, sub: clientID };
  const signingInput = `${base64url(JSON.stringify(header))}.${base64url(JSON.stringify(claims))}`;
  const key = createPrivateKey(normalizePrivateKey(privateKey));
  const signature = sign("sha256", Buffer.from(signingInput), { key, dsaEncoding: "ieee-p1363" });
  return `${signingInput}.${base64url(signature)}`;
}

// Apple's documented error codes for these endpoints. Only these are logged or returned;
// anything else Apple sends is reported as "other", so no text from the response is echoed.
const APPLE_ERRORS = new Set(["invalid_request", "invalid_client", "invalid_grant",
                              "unauthorized_client", "unsupported_grant_type", "invalid_scope"]);

export function safeAppleCode(value) {
  return APPLE_ERRORS.has(value) ? value : "other";
}

async function postForm(fetchImpl, url, fields) {
  return fetchImpl(url, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams(fields).toString(),
  });
}

// Exchanges the one-time authorization code for Apple's tokens.
// Returns { token, hint } or throws { stage: "token", apple: <code> }.
export async function exchangeCode({ fetchImpl, clientID, clientSecret, code }) {
  let response;
  try {
    response = await postForm(fetchImpl, TOKEN_URL, {
      client_id: clientID,
      client_secret: clientSecret,
      code,
      grant_type: "authorization_code",
    });
  } catch {
    throw { stage: "token", apple: "unreachable" };
  }
  const body = await response.json().catch(() => ({}));
  if (!response.ok) throw { stage: "token", apple: safeAppleCode(body.error) };
  if (typeof body.refresh_token === "string" && body.refresh_token) {
    return { token: body.refresh_token, hint: "refresh_token" };
  }
  if (typeof body.access_token === "string" && body.access_token) {
    return { token: body.access_token, hint: "access_token" };
  }
  throw { stage: "token", apple: "no_token" };
}

// Revokes the token. Throws { stage: "revoke", apple: <code> } on failure.
export async function revokeToken({ fetchImpl, clientID, clientSecret, token, hint }) {
  let response;
  try {
    response = await postForm(fetchImpl, REVOKE_URL, {
      client_id: clientID,
      client_secret: clientSecret,
      token,
      token_type_hint: hint,
    });
  } catch {
    throw { stage: "revoke", apple: "unreachable" };
  }
  if (!response.ok) {
    const body = await response.json().catch(() => ({}));
    throw { stage: "revoke", apple: safeAppleCode(body.error) };
  }
}
