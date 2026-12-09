// Tests for the invite site (netlify/site) and its Netlify settings (netlify.toml).
// Files are read from disk; nothing is deployed or fetched.

import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../..", import.meta.url));
const site = join(root, "netlify/site");
const read = (path) => readFileSync(join(site, path), "utf8");
const toml = readFileSync(join(root, "netlify.toml"), "utf8");

// The page's own functions, run without a browser (no `document`, so the page code doesn't run).
const page = {};
vm.runInNewContext(read("invite.js") + "\nexports.inviteCode = inviteCode; exports.formattedCode = formattedCode;",
                   { exports: page });

const CODE = "WAHJ2TESTXYZ23456789";

test("AASA: both apps, invite paths only", () => {
  const aasa = JSON.parse(read(".well-known/apple-app-site-association"));
  const [details] = aasa.applinks.details;
  assert.deepEqual(details.appIDs, ["34W2334MUR.com.Lamis-AlJabli.wahj", "34W2334MUR.com.Lamis-AlJabli.wahj.dev"]);
  assert.deepEqual(details.components.map((c) => c["/"]), ["/i/*"]);
});

test("invite page reads valid codes and nothing else", () => {
  assert.equal(page.inviteCode(`/i/${CODE}`), CODE);
  assert.equal(page.inviteCode(`/i/${CODE}/`), CODE);
  assert.equal(page.inviteCode(`/i/${CODE.toLowerCase()}`), CODE);
  for (const path of ["/i/", "/i/SHORT", `/i/${CODE}X`, `/x/${CODE}`, "/i/ABCDEFGHIJKLMNOPQRST", `/i/${CODE}/extra`]) {
    assert.equal(page.inviteCode(path), null, path);
  }
  assert.equal(page.formattedCode(CODE), "WAHJ2-TESTX-YZ234-56789");
});

test("netlify.toml: site folder, /i/* rewrite, JSON AASA, privacy headers", () => {
  assert.match(toml, /publish = "netlify\/site"/);
  assert.match(toml, /from = "\/i\/\*"\s+to = "\/i\/index.html"\s+status = 200/);
  assert.match(toml, /for = "\/.well-known\/apple-app-site-association"\s+\[headers.values\]\s+Content-Type = "application\/json"/);
  assert.match(toml, /Referrer-Policy = "no-referrer"/);
  assert.match(toml, /script-src 'self'/);
  assert.match(toml, /directory = "netlify\/functions"/);   // the revocation function stays
});

test("pages load nothing from other sites and have no inline scripts", () => {
  const pages = [];
  const walk = (dir) => readdirSync(dir).forEach((name) => {
    const path = join(dir, name);
    if (statSync(path).isDirectory()) walk(path); else if (name.endsWith(".html")) pages.push(path);
  });
  walk(site);
  assert.ok(pages.length >= 2);
  for (const path of pages) {
    const html = readFileSync(path, "utf8");
    assert.doesNotMatch(html, /(src|href)="(https?:)?\/\//, path);
    assert.doesNotMatch(html, /<script>(?!<\/script>)/, path);
    assert.doesNotMatch(html, /xtvkyx\.github\.io/, path);
  }
  assert.match(read("i/index.html"), /<script src="\/invite.js"><\/script>/);
});
