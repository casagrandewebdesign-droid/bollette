// Service worker: tiene in cache l'interfaccia così l'app si apre anche offline.
// I dati passano sempre da Supabase (altro dominio), non vengono messi in cache qui.
// Ogni file si chiede sempre al sito saltando la cache HTTP di GitHub Pages (10 minuti),
// così una versione nuova arriva subito; la copia salvata serve solo senza rete.
// Quando cambiano i file alza il numero qui sotto: il nuovo service worker prende il
// controllo e la pagina si ricarica da sola una volta (vedi index.html).
const C = 'bollette-v11';
const FILES = ['./', 'index.html', 'config.js', 'manifest.json', 'icon-180.png', 'icon-512.png'];
self.addEventListener('install', e => {
  e.waitUntil(caches.open(C).then(c => c.addAll(FILES.map(f => new Request(f, { cache: 'reload' })))));
  self.skipWaiting();
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(k => Promise.all(k.filter(x => x !== C).map(x => caches.delete(x)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (u.origin !== location.origin || e.request.method !== 'GET') return;   // Supabase: sempre rete
  e.respondWith(fetch(e.request, { cache: 'no-cache' })
    .then(r => { if (r.ok) { const cp = r.clone(); caches.open(C).then(c => c.put(e.request, cp)); } return r; })
    .catch(() => caches.match(e.request, { ignoreSearch: true })));
});
