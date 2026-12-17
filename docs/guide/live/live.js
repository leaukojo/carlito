/* Live preview controller: the original guide runs unchanged in a same-origin frame. */
(function () {
  'use strict';
  const api = 'https://api.github.com/repos/leaukojo/carlito/git/ref/heads/docs/guide-rework';
  const commitUrl = 'https://github.com/leaukojo/carlito/commit/';
  const frame = document.getElementById('guide');
  const status = document.getElementById('status');
  const revision = document.getElementById('revision');
  const checkButton = document.getElementById('check');
  const snapshot = document.getElementById('snapshot');
  let current = '', busy = false, blockedUntil = 0;
  let restore = null;

  function updateLinks() {
    snapshot.href = '../' + location.hash;
  }
  function syncHash() {
    try {
      const hash = frame.contentWindow.location.hash;
      if (hash !== location.hash) history.replaceState(null, '', location.pathname + location.search + hash);
      updateLinks();
    } catch (_) { /* frame is navigating */ }
  }
  window.addEventListener('hashchange', () => {
    updateLinks();
    if (current && frame.contentWindow.location.hash !== location.hash)
      frame.contentWindow.location.hash = location.hash;
    restore = null;
  });
  frame.addEventListener('load', () => {
    const w = frame.contentWindow;
    const d = frame.contentDocument;
    if (!d || !w.location.pathname.includes('/view/' + current + '/')) return;
    w.addEventListener('hashchange', syncHash);
    syncHash();
    // The reader signals after rendering the Markdown and its inline SVGs.
    const pending = restore;
    function restoreScroll() {
      if (!pending || restore !== pending || w.location.hash !== pending.hash) return;
      restore = null;
      w.requestAnimationFrame(() => {
        w.scrollTo(0, pending.y);
      });
    }
    w.addEventListener('carlito:page-ready', restoreScroll, {once:true});
    if (d.documentElement.dataset.guideReady === 'true') restoreScroll();
  });
  async function show(sha) {
    const path = 'view/' + sha + '/index.html';
    // Confirm the new revision is available before replacing the existing reader.
    const response = await fetch(path, {cache:'no-store'});
    if (!response.ok) throw new Error('Revision is not available yet (HTTP ' + response.status + ')');
    const index = await response.text();
    if (!/<html[\s>]/i.test(index)) throw new Error('Unexpected guide entry page');
    const hash = location.hash;
    restore = current ? {hash, y:frame.contentWindow.scrollY} : null;
    const url = new URL(path + hash, location.href).href;
    const alreadyOpen = Boolean(current);
    current = sha;
    revision.href = commitUrl + sha;
    revision.textContent = sha.slice(0, 8);
    revision.title = sha;
    revision.hidden = false;
    frame.hidden = false;
    if (alreadyOpen) frame.contentWindow.location.replace(url);
    else frame.src = url;
  }
  async function check() {
    if (busy) return;
    if (Date.now() < blockedUntil) {
      status.textContent = 'GitHub rate limit reached; retry after ' + new Date(blockedUntil).toLocaleTimeString();
      return;
    }
    busy = true;
    checkButton.disabled = true;
    status.textContent = 'Checking docs/guide-rework…';
    try {
      const response = await fetch(api, {cache:'no-store', credentials:'omit'});
      const remaining = response.headers.get('x-ratelimit-remaining');
      const reset = Number(response.headers.get('x-ratelimit-reset')) * 1000;
      if (remaining === '0') blockedUntil = reset || Date.now() + 65000;
      if (response.status === 403 || response.status === 429) {
        const retryAfter = Number(response.headers.get('retry-after'));
        blockedUntil = Math.max(blockedUntil, Date.now() + (retryAfter > 0 ? retryAfter*1000 : 65000));
      }
      if (!response.ok) throw new Error('GitHub HTTP ' + response.status);
      const data = await response.json();
      const sha = data.object && data.object.sha;
      if (!/^[0-9a-f]{40}$/.test(sha || '')) throw new Error('Invalid branch revision');
      if (sha !== current) await show(sha);
      status.textContent = 'Last checked at ' + new Date().toLocaleTimeString();
    } catch (error) {
      status.textContent = (current ? 'Showing last loaded revision · ' : '') + error.message;
    } finally {
      busy = false;
      checkButton.disabled = false;
    }
  }
  checkButton.addEventListener('click', check);
  async function boot() {
    updateLinks();
    if (!('serviceWorker' in navigator)) throw new Error('Live mode requires service worker support');
    await navigator.serviceWorker.register('sw.js', {scope:'./', updateViaCache:'none'});
    await navigator.serviceWorker.ready;
    if (!navigator.serviceWorker.controller) {
      await new Promise((resolve, reject) => {
        const done = () => {
          clearTimeout(timeout);
          navigator.serviceWorker.removeEventListener('controllerchange', done);
          resolve();
        };
        const timeout = setTimeout(() => {
          navigator.serviceWorker.removeEventListener('controllerchange', done);
          reject(new Error('Live preview could not take control; reload this page'));
        }, 10000);
        navigator.serviceWorker.addEventListener('controllerchange', done);
        if (navigator.serviceWorker.controller) done();
      });
    }
    status.textContent = 'Click Load latest to preview docs/guide-rework.';
    checkButton.disabled = false;
  }
  boot().catch(error => { status.textContent = error.message + ' · use the deployed version'; });
})();
