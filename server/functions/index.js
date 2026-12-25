// Pushes for Bridgr. The app already writes an alert when something happens
// to a booking, an order or a question, and a message when someone writes.
// These two functions tell the right phones that there is something to read.
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue, Timestamp } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { setGlobalOptions, logger } = require('firebase-functions/v2');
const { newsFor, concerns } = require('./news');

initializeApp();
const db = getFirestore();
// In the same city as the database. The limit keeps a fault from costing much.
setGlobalOptions({ region: 'asia-south1', maxInstances: 10, memory: '256MiB' });

const perHour = 30;
const gone = 'messaging/installation-id-not-registered';

/** Accounts behind `f:family`, `p:p_account`, `s:account` or `ops`. */
async function accounts(to, route) {
  if (to === 'ops') {
    const all = await db.collection('admins').get();
    return all.docs.filter((d) => concerns(d.data(), route)).map((d) => d.id);
  }
  const id = to.slice(2);
  if (!id || id.includes('/')) return [];
  if (to.startsWith('f:')) return (await db.doc(`families/${id}`).get()).get('uids') || [];
  if (to.startsWith('p:p_')) return [to.slice(4)];
  if (to.startsWith('s:')) return [id];
  return [];
}

/** False once someone has had too many in this hour. */
async function room(uid) {
  const ref = db.doc(`pushes/${uid}`), hour = Math.floor(Date.now() / 3600000);
  return db.runTransaction(async (t) => {
    const d = (await t.get(ref)).data();
    const n = d && d.hour === hour ? d.n : 0;
    if (n >= perHour) return false;
    // `until` lets Firestore clear old counts by itself, if that is set up.
    t.set(ref, { hour, n: n + 1, until: Timestamp.fromMillis(Date.now() + 86400000) });
    return true;
  });
}

async function send(fid, news) {
  if (process.env.FUNCTIONS_EMULATOR === 'true') {
    // Tests read what would have been sent.
    if (fid.startsWith('gone')) throw { code: gone };
    await db.collection('sent').add({ fid, ...news, at: FieldValue.serverTimestamp() });
    return;
  }
  await getMessaging().send({
    fid,
    notification: { title: 'Bridgr', body: news.body },
    data: { route: news.route },
    android: {
      priority: 'high',
      ttl: 24 * 3600 * 1000,
      // One line for each kind, so ten messages do not fill the screen.
      notification: { channelId: 'news', tag: news.kind, icon: 'ic_stat_bridgr', visibility: 'private' },
    },
    apns: {
      headers: { 'apns-collapse-id': news.kind },
      payload: { aps: { sound: 'default', 'thread-id': news.kind } },
    },
  });
}

async function tell(to, route) {
  const news = newsFor(route);
  for (const uid of new Set(await accounts(to, route))) {
    const phones = await db.collection(`users/${uid}/phones`).orderBy('at', 'desc').limit(10).get();
    if (phones.empty || !(await room(uid))) continue;
    await Promise.all(phones.docs.map(async (p) => {
      try {
        await send(p.get('t'), news);
      } catch (e) {
        if (e.code === gone) {
          await p.ref.delete(); // The app was removed from that phone.
        } else {
          logger.error('A push was not sent', { code: e.code });
        }
      }
    }));
  }
}

const late = (event) => Date.now() - Date.parse(event.time) > 3600000;

exports.onalert = onDocumentCreated('alerts/{id}', async (event) => {
  const a = event.data && event.data.data();
  if (a && !late(event)) await tell(String(a.to || ''), String(a.r || ''));
});

exports.onmessage = onDocumentCreated('messages/{id}', async (event) => {
  const m = event.data && event.data.data();
  if (!m || late(event)) return;
  if (m.ff) await tell(`p:${m.p}`, `/p/chat/${m.f}`);
  else await tell(`f:${m.f}`, `/f/chat/${m.p}`);
});
