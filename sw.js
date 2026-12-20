// Ticker Times offline cache. The page and its icons come from this site; fonts are built into the page.
const CACHE='tickertest-4c22492bfe';
const CORE=['/','/manifest.webmanifest','/favicon.svg','/apple-touch-icon.png','/icon-192.png','/icon-512.png','/icon-maskable-512.png','/og.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(CORE)).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k.startsWith('tickertest-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
const put=(req,res)=>{if(res&&res.ok){const cp=res.clone();caches.open(CACHE).then(c=>c.put(req,cp))}return res};
self.addEventListener('fetch',e=>{
 const r=e.request;if(r.method!=='GET')return;const u=new URL(r.url);
 if(u.origin===location.origin){
  // the game page: newest from the network, the cached copy when offline
  if(r.mode==='navigate'){e.respondWith(fetch(r).then(res=>put('/',res)).catch(()=>caches.match('/')));return}
  e.respondWith(caches.match(r,{ignoreSearch:true}).then(m=>m||fetch(r).then(res=>put(r,res))));return}
 // Google Fonts, if a later version uses them: cache on first use
 if(u.hostname==='fonts.googleapis.com'||u.hostname==='fonts.gstatic.com')
  e.respondWith(caches.match(r).then(m=>m||fetch(r).then(res=>put(r,res))));
 // anything else (like the player counter) goes straight to the network
});
