// Wahj visit counter: stores one number (the total) in Netlify Blobs.
// POST adds 1 and returns the total. GET only returns the total.
// Nothing else is stored: no IP, no user agent, no identifiers.
import { getStore } from "@netlify/blobs";

const cors = {
  "Access-Control-Allow-Origin": "https://wahj.link",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Cache-Control": "no-store",
};

export default async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  const store = getStore("visits");
  let total = Number(await store.get("total")) || 0;
  if (req.method === "POST") {
    total += 1;
    await store.set("total", String(total));
  }
  return Response.json({ total }, { headers: cors });
};
