// Retire the previous worker only when deployed at its original URL.
self.addEventListener('install',event=>event.waitUntil(self.skipWaiting()))
self.addEventListener('activate',event=>event.waitUntil((async()=>{
  await caches.delete('pinknpunk-v1')
  await self.registration.unregister()
})()))
