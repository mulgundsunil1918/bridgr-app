// The browser's side of a push: web/push/worker.js, run here without a browser.
const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { newsFor, message } = require('./news');

const code = fs.readFileSync(path.join(__dirname, '../../web/push/worker.js'), 'utf8');
const site = 'https://example.test/bridgr-app/';

function browser(pages = []) {
  const on = {}, shown = [], opened = [];
  const self = {
    location: { href: `${site}push/worker.js` },
    addEventListener: (name, f) => { on[name] = f; },
    skipWaiting() {},
    registration: { showNotification: async (title, o) => { shown.push({ title, ...o }); } },
    clients: { matchAll: async () => pages, openWindow: async (url) => { opened.push(url); } },
  };
  vm.runInNewContext(code, { self, URL });
  const fire = async (name, event) => {
    let done;
    on[name]({ ...event, waitUntil: (p) => { done = p; } });
    await done;
  };
  return {
    shown,
    opened,
    push: (body) => fire('push', { data: { json: () => JSON.parse(body) } }),
    click: (n) => fire('notificationclick', { notification: { ...n, close() {} } }),
  };
}

const page = (url) => {
  const p = { url, told: [], focused: 0, postMessage: (m) => p.told.push(m), focus: async () => { p.focused++; } };
  return p;
};

/** What the browser gets for a message the server sends. */
const wire = (route) => {
  const m = message('x', newsFor(route));
  return JSON.stringify({ notification: { ...m.notification, ...m.webpush.notification }, data: m.data });
};

test('it shows the fixed words and opens the page they are about', async () => {
  const b = browser();
  await b.push(wire('/o/ticket/t1'));
  const [n] = b.shown;
  assert.equal(n.body, 'Someone has a question.');
  assert.equal(n.tag, 'question');
  assert.equal(n.icon, `${site}icons/Icon-192.png`);
  await b.click(n);
  assert.deepEqual(b.opened, [`${site}#/?news=/o/ticket/t1`]);
});

test('an open Bridgr page is used again, not a policy page', async () => {
  const policy = page(`${site}privacy.html`), app = page(`${site}?x=1#/f/home`);
  const b = browser([policy, app]);
  await b.push(wire('/f/chat/p1'));
  await b.click(b.shown[0]);
  assert.deepEqual([app.told[0].bridgrNews, app.focused, policy.focused], ['/f/chat/p1', 1, 0]);
  assert.deepEqual(b.opened, []);
});

test('something unreadable is still shown, and never opens another place', async () => {
  const b = browser();
  await b.push('not json');
  await b.push(JSON.stringify({ data: { route: 'https://bad.example' } }));
  await b.push('null');
  assert.equal(b.shown.length, 3);
  for (const n of b.shown) await b.click(n);
  assert.deepEqual(b.opened, [site, site, site]);
});
