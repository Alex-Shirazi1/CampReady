// Mock harness for CampReady Cloud Functions. Loads functions/index.js with
// firebase-admin and firebase-functions replaced by in-memory fakes.
const Module = require("module");
const path = require("path");
const FN = process.argv[2];
const { FirebaseMessagingError } = require(path.join(FN, "node_modules/firebase-admin/lib/messaging/error.js"));

function makeWorld() {
  const docs = {};           // path -> data
  const deleted = [];
  const sends = [];
  const users = {};          // email -> uid
  let sendBehavior = () => ({ success: true });
  const snap = (p) => ({ exists: p in docs, get: (k) => (docs[p] || {})[k], data: () => docs[p] });
  const db = {
    doc: (p) => ({
      get: async () => snap(p),
      set: async (d) => { docs[p] = d; },
      delete: async () => { deleted.push(p); delete docs[p]; },
    }),
    collection: (p) => ({
      get: async () => ({ docs: Object.keys(docs).filter(k => k.startsWith(p + "/") && !k.slice(p.length + 1).includes("/")).map(k => ({ id: k.split("/").pop() })) }),
    }),
  };
  const world = { docs, deleted, sends, users, db, setSend: (f) => { sendBehavior = f; } };
  const fakes = {
    "firebase-functions": { setGlobalOptions: () => {} },
    "firebase-functions/v2/firestore": {
      onDocumentCreated: (pattern, h) => ({ pattern, h, kind: "created" }),
      onDocumentWritten: (pattern, h) => ({ pattern, h, kind: "written" }),
    },
    "firebase-admin/app": { initializeApp: () => {} },
    "firebase-admin/auth": { getAuth: () => ({ getUsers: async (ids) => ({ users: ids.filter(i => users[i.email]).map(i => ({ uid: users[i.email] })) }) }) },
    "firebase-admin/firestore": { getFirestore: () => db, FieldValue: { serverTimestamp: () => "SERVER_TS" } },
    "firebase-admin/messaging": { getMessaging: () => ({ sendEachForMulticast: async (m) => {
      sends.push(m);
      const responses = m.fids.map((fid) => { const r = sendBehavior(fid); return r.success ? { success: true } : { success: false, error: r.error }; });
      return { successCount: responses.filter(r => r.success).length, responses };
    } }) },
    "firebase-functions/logger": { info: () => {}, warn: (...a) => world.warns.push(a) },
  };
  world.warns = [];
  const orig = Module._load;
  Module._load = function (req, parent, isMain) { if (fakes[req]) return fakes[req]; return orig.apply(this, arguments); };
  delete require.cache[require.resolve(path.join(FN, "index.js"))];
  world.fns = require(path.join(FN, "index.js"));
  Module._load = orig;
  return world;
}

let pass = 0, fail = 0;
async function test(name, fn) {
  try { await fn(); console.log("PASS", name); pass++; }
  catch (e) { console.log("FAIL", name, "-", e.message); fail++; }
}
const assert = (c, m) => { if (!c) throw new Error(m); };
const ev = (data, params) => ({ data: { data: () => data }, params });
const evW = (before, after, params) => ({ data: { before: { data: () => before }, after: { data: () => after } }, params });

function seedTrip(w) {
  w.docs["trips/t1"] = { ownerUid: "owner", site: "Redwood Grove", dates: "Dec 11-13, 2026", sharedWithEmails: ["Friend@Test.com", "quiet@test.com"] };
  w.users["owner@test.com"] = "owner"; w.users["friend@test.com"] = "friend"; w.users["quiet@test.com"] = "quiet";
  w.docs["users/owner"] = { alertsEnabled: true }; w.docs["users/friend"] = { alertsEnabled: true }; w.docs["users/quiet"] = { alertsEnabled: false };
  w.docs["users/owner/fcmTokens/fidOwner"] = {}; w.docs["users/friend/fcmTokens/fidFriendA"] = {}; w.docs["users/friend/fcmTokens/fidFriendB"] = {}; w.docs["users/quiet/fcmTokens/fidQuiet"] = {};
}

(async () => {
  await test("both triggers are exported on the right Firestore paths", async () => {
    const w = makeWorld();
    assert(w.fns.pushTripNotification.pattern === "trips/{tripId}/notifications/{notificationId}", "notification path");
    assert(w.fns.pushInviteResponse.pattern === "trips/{tripId}/responses/{uid}", "response path");
  });
  await test("invitation goes only to the invited email, on every device, with trip link", async () => {
    const w = makeWorld(); seedTrip(w);
    await w.fns.pushTripNotification.h(ev({ recipientEmail: "friend@test.com", title: "You're invited", body: "Redwood Grove" }, { tripId: "t1", notificationId: "n1" }));
    assert(w.sends.length === 1, "one send, got " + w.sends.length);
    assert(JSON.stringify(w.sends[0].fids.sort()) === '["fidFriendA","fidFriendB"]', "friend fids " + w.sends[0].fids);
    assert(w.sends[0].data.notificationId === "n1" && w.sends[0].data.tripId === "t1", "data payload");
    assert(w.sends[0].webpush.fcmOptions.link === "https://campready-group2.web.app/trips/t1", "web link");
  });
  await test("date change goes to all invitees (case-insensitive email) and skips alerts-off user", async () => {
    const w = makeWorld(); seedTrip(w);
    await w.fns.pushTripNotification.h(ev({ title: "Dates changed", body: "Dec 12-14" }, { tripId: "t1", notificationId: "n2" }));
    const all = w.sends.flatMap(s => s.fids);
    assert(all.includes("fidFriendA") && !all.includes("fidQuiet"), "fids sent: " + all);
    assert(!all.includes("fidOwner"), "owner should not get own change");
  });
  await test("notice for a deleted trip sends nothing", async () => {
    const w = makeWorld(); seedTrip(w); delete w.docs["trips/t1"];
    await w.fns.pushTripNotification.h(ev({ title: "x" }, { tripId: "t1", notificationId: "n3" }));
    assert(w.sends.length === 0, "no sends");
  });
  await test("accept tells the owner and saves one matching notice", async () => {
    const w = makeWorld(); seedTrip(w);
    await w.fns.pushInviteResponse.h(evW({ status: "pending", email: "friend@test.com" }, { status: "accepted", email: "friend@test.com" }, { tripId: "t1", uid: "friend" }));
    assert(w.sends.length === 1 && w.sends[0].fids[0] === "fidOwner", "owner push");
    const notice = Object.keys(w.docs).find(k => k.startsWith("users/owner/notifications/"));
    assert(notice, "notice saved");
    assert(w.docs[notice].title === "friend@test.com accepted your invitation", "title: " + w.docs[notice].title);
    assert(w.sends[0].data.notificationId === w.docs[notice].id, "push id matches notice id");
  });
  await test("re-writing the same status does not push again", async () => {
    const w = makeWorld(); seedTrip(w);
    await w.fns.pushInviteResponse.h(evW({ status: "accepted", email: "f" }, { status: "accepted", email: "f" }, { tripId: "t1", uid: "friend" }));
    assert(w.sends.length === 0, "no duplicate");
  });
  await test("owner with alerts off gets the saved notice but no push", async () => {
    const w = makeWorld(); seedTrip(w); w.docs["users/owner"].alertsEnabled = false;
    await w.fns.pushInviteResponse.h(evW(undefined, { status: "declined", email: "friend@test.com" }, { tripId: "t1", uid: "friend" }));
    assert(w.sends.length === 0, "no push");
    assert(Object.keys(w.docs).some(k => k.startsWith("users/owner/notifications/")), "notice still saved");
  });
  await test("deleted response (no after) does nothing", async () => {
    const w = makeWorld(); seedTrip(w);
    await w.fns.pushInviteResponse.h({ data: { before: { data: () => ({ status: "accepted" }) }, after: { data: () => undefined } }, params: { tripId: "t1", uid: "friend" } });
    assert(w.sends.length === 0, "no push");
  });
  await test("legacy token errors remove that device", async () => {
    const w = makeWorld(); seedTrip(w);
    w.setSend((fid) => fid === "fidFriendB" ? { success: false, error: new FirebaseMessagingError({ code: "registration-token-not-registered", message: "gone" }) } : { success: true });
    await w.fns.pushTripNotification.h(ev({ recipientEmail: "friend@test.com", title: "t", body: "b" }, { tripId: "t1", notificationId: "n4" }));
    assert(w.deleted.includes("users/friend/fcmTokens/fidFriendB"), "deleted: " + w.deleted);
  });
  await test("FID-not-registered error (what FCM returns for FID sends) removes that device", async () => {
    const w = makeWorld(); seedTrip(w);
    const err = new FirebaseMessagingError({ code: "installation-id-not-registered", message: "gone" });
    w.setSend((fid) => fid === "fidFriendB" ? { success: false, error: err } : { success: true });
    await w.fns.pushTripNotification.h(ev({ recipientEmail: "friend@test.com", title: "t", body: "b" }, { tripId: "t1", notificationId: "n5" }));
    assert(w.deleted.includes("users/friend/fcmTokens/fidFriendB"), "stale FID kept; error code was " + err.code);
  });
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
})();
