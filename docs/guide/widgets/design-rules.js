// Quick access reference for guide writers. Reuse the working synchroniser.
(function () {
  'use strict';
  function example(root) {
    root.innerHTML = `
      <div class="widget syn dr-demo"></div>
      <div class="dr-result">
        <button type="button" class="dr-copy" aria-live="polite">Copy rules</button>
        <textarea hidden readonly aria-label="Select and copy these rules"></textarea>
      </div>`;
    const demo = root.querySelector('.dr-demo');
    window.GuideWidgets.synchroniser(demo);

    const copy = root.querySelector('.dr-copy');
    const manual = root.querySelector('textarea');
    let timer;
    copy.onclick = async () => {
      const rules = Array.from(document.querySelectorAll('#dr-rules li'), item => '- ' + item.textContent);
      manual.value = 'Carlito widget rules · Quick access (A)\n\n' + rules.join('\n');
      try {
        await navigator.clipboard.writeText(manual.value);
        manual.hidden = true;
        clearTimeout(timer);
        copy.textContent = 'Copied!';
        timer = setTimeout(() => { copy.textContent = 'Copy rules'; }, 2400);
      } catch (_) {
        manual.hidden = false;
        manual.focus();
        manual.select();
      }
    };
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['design-rules'] = async root => {
    try {
      if (!window.GuideWidgets.synchroniser) await import('./synchroniser.js');
      if (root.isConnected) example(root);
    } catch (error) {
      root.textContent = 'The synchroniser could not load. ' + error.message;
    }
  };
})();
