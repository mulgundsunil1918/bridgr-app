// News for people who use Bridgr in a browser. The browser runs this file when
// a push arrives, even with every Bridgr page closed. It shows the words the
// server chose (server/functions/news.js) and opens the page they are about.
const home = new URL('../', self.location.href).href;
const isPage = (r) => typeof r === 'string' && /^\/[fpo]\/[A-Za-z0-9_\-/]{1,100}$/.test(r);

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('push', (event) => {
  let m = {};
  try { m = event.data.json() || {}; } catch (_) { /* Say something all the same. */ }
  const n = m.notification || {}, route = (m.data || {}).route;
  // Browsers stop the pushes of a site that receives one and shows nothing.
  event.waitUntil(self.registration.showNotification(n.title || 'Bridgr', {
    body: n.body || 'There is something new for you.',
    // One line for each kind, so ten messages do not fill the screen.
    tag: n.tag || 'news',
    renotify: true,
    icon: home + 'icons/Icon-192.png',
    data: { route: isPage(route) ? route : '' },
  }));
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const kept = (event.notification.data || {}).route;
  const route = isPage(kept) ? kept : '';
  event.waitUntil((async () => {
    const all = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    // The app itself, not the policy pages beside it.
    const open = all.find((c) => c.url.split(/[?#]/)[0] === home);
    if (open) {
      open.postMessage({ bridgrNews: route });
      return open.focus();
    }
    // After the #, so the address of the page never reaches a server.
    return self.clients.openWindow(home + (route ? `#/?news=${route}` : ''));
  })());
});
