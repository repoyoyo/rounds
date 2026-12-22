// Keeps a copy of the game on the phone. Online it fetches the newest version; offline, or on a very slow
// connection, it uses the copy.
const CACHE = 'rounds-1', FILES = ['./', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png'];
self.addEventListener('install', e => e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith('rounds-') && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
  const key = e.request.mode === 'navigate' ? './' : e.request;
  const fresh = fetch(e.request.url, { cache: 'no-cache' }).then(r => { if (r.ok) { const copy = r.clone(); caches.open(CACHE).then(c => c.put(key, copy)); } return r; });
  fresh.catch(() => { });
  e.respondWith((async () => {
    const saved = await caches.match(key); if (!saved) return fresh;
    return Promise.race([fresh.catch(() => saved), new Promise(r => setTimeout(r, 3000, saved))]);
  })());
});
