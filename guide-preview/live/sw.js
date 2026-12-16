// Same-origin virtual static server for immutable GitHub revisions.
// Only this dedicated live/ scope is controlled; the deployed guide is unaffected.
'use strict';
const scope = new URL(self.registration.scope);
const raw = 'https://raw.githubusercontent.com/leaukojo/carlito/';
const types = {
  html:'text/html; charset=utf-8', css:'text/css; charset=utf-8',
  js:'text/javascript; charset=utf-8', mjs:'text/javascript; charset=utf-8',
  md:'text/plain; charset=utf-8', json:'application/json; charset=utf-8',
  svg:'image/svg+xml', png:'image/png', jpg:'image/jpeg', jpeg:'image/jpeg',
  webp:'image/webp', avif:'image/avif', gif:'image/gif', ico:'image/x-icon',
  woff:'font/woff', woff2:'font/woff2', pdf:'application/pdf', mp4:'video/mp4'
};
self.addEventListener('install', event => event.waitUntil(self.skipWaiting()));
self.addEventListener('activate', event => event.waitUntil(self.clients.claim()));
self.addEventListener('fetch', event => {
  const url = new URL(event.request.url);
  const prefix = scope.pathname + 'view/';
  if (event.request.method !== 'GET' || url.origin !== scope.origin ||
      !url.pathname.startsWith(prefix)) return;
  event.respondWith(serve(url.pathname.slice(prefix.length)));
});
async function serve(path) {
  const match = /^([0-9a-f]{40})\/(.+)$/.exec(path);
  if (!match) return new Response('Invalid live preview path', {status:400});
  let parts;
  try { parts = match[2].split('/').map(decodeURIComponent); }
  catch (_) { return new Response('Invalid path encoding', {status:400}); }
  if (parts.some(part => !part || part === '.' || part === '..' || /[\/\\\x00-\x1f]/.test(part)))
    return new Response('Invalid live preview path', {status:400});
  const source = raw + match[1] + '/docs/guide/' + parts.map(encodeURIComponent).join('/');
  try {
    const upstream = await fetch(source, {credentials:'omit', cache:'force-cache'});
    if (!upstream.ok)
      return new Response('GitHub returned ' + upstream.status, {status:upstream.status, headers:{'Cache-Control':'no-store'}});
    const ext = parts[parts.length-1].split('.').pop().toLowerCase();
    return new Response(upstream.body, {headers:{
      'Content-Type':types[ext] || 'application/octet-stream',
      'Cache-Control':'public, max-age=31536000, immutable',
      'X-Content-Type-Options':'nosniff'
    }});
  } catch (_) {
    return new Response('Cannot retrieve this revision from GitHub. Check your connection and retry.',
      {status:502, headers:{'Cache-Control':'no-store','Content-Type':'text/plain; charset=utf-8'}});
  }
}
