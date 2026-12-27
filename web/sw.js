const PREFIX = 'pizza2-web:' + self.registration.scope + ':';
const CACHE = PREFIX + '__BUILD_ID__';
const SHELL = ['./','./index.html','./style.css','./app.mjs','./core.mjs','./ingredient-art.mjs','./layout.mjs','./data/catalog.json','./manifest.webmanifest','./sources.html','./theme.mjs','./assets/PizzaLogo.png','./assets/icon-192.png','./assets/icon-512.png',...['Margherita','Salami','Prosciutto','Funghi','Tonno','Hawaii','Vegetariana','QuattroFormaggi','QuattroStagioni','Diavola','Sucuk','Spinaci','Napoli','FruttiDiMare','Chicken','Cipolla','TonnoECipolla'].map(v=>'./assets/Pizza'+v+'.png')];
self.addEventListener('install', event => event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(SHELL))));
self.addEventListener('activate', event => event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(key=>key.startsWith(PREFIX)&&key!==CACHE).map(key=>caches.delete(key))))));
self.addEventListener('fetch', event => {
  const url = new URL(event.request.url);
  if(event.request.method!=='GET'||url.origin!==self.location.origin||!url.href.startsWith(self.registration.scope))return;
  event.respondWith(caches.open(CACHE).then(async cache=>{
    if(event.request.mode==='navigate') {
      try{return await fetch(event.request);}catch{return (await cache.match(event.request))??cache.match('./index.html');}
    }
    return (await cache.match(event.request))??fetch(event.request);
  }));
});
