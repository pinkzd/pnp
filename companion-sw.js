const cacheName='pink-shell-v2'
self.addEventListener('install',e=>e.waitUntil(caches.open(cacheName).then(c=>c.addAll(['./offline.html','./pwa-192.png','./pwa-512.png']))))
self.addEventListener('fetch',e=>{
 const u=new URL(e.request.url)
 if(e.request.method!=='GET'||u.origin!==location.origin||!u.href.startsWith(self.registration.scope))return
 if(e.request.mode==='navigate')e.respondWith(fetch(e.request).catch(()=>caches.match('./offline.html')))
})
self.addEventListener('push',e=>{
 const kind=e.data?.json()?.category
 const data=kind==='task'?'tasks':kind==='gesture'||kind==='hug'?'companion':'inbox_reminders'
 e.waitUntil(self.registration.showNotification('Pink & Punk',{body:'Há novidades para você.',tag:data,data}))
})
self.addEventListener('notificationclick',e=>{
 e.notification.close()
 e.waitUntil(clients.openWindow(new URL('./#'+e.notification.data,self.registration.scope).href))
})
