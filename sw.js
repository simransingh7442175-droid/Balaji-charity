const CACHE = 'bc-v3';
const FILES = ['index.html','style.css','script.js','music.js','common.js','config.js','offline.html','privacy.html','terms.html','donation-policy.html','refund-policy.html','assets/logo.png'];
self.addEventListener('install', e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES))); self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(k => Promise.all(k.filter(x => x !== CACHE).map(x => caches.delete(x))))); self.clients.claim(); });
// Network first. Only this site's public files are cached: never admin, never Supabase data or proofs.
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET' || u.origin !== location.origin || /admin/.test(u.pathname)) return;
  e.respondWith(fetch(e.request).then(r => {
    if (r.ok && FILES.some(f => u.pathname.endsWith('/' + f))) { const copy = r.clone(); caches.open(CACHE).then(c => c.put(e.request, copy)); }
    return r;
  }).catch(async () => (await caches.match(e.request, {ignoreSearch: true})) || (e.request.mode === 'navigate' ? caches.match('offline.html') : Response.error())));
});
