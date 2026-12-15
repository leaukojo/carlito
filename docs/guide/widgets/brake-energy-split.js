// Illustrative energy split for 100 kJ of braking work; wheel inertia and other losses omitted.
(function () {
  'use strict';
  function make(root) {
    const id = 'bes-' + Math.random().toString(36).slice(2, 8);
    root.innerHTML = `
      <div class="w-controls">
        <label for="${id}-slip">Braking slip</label>
        <input id="${id}-slip" type="range" min="0" max="100" step="1" value="5" style="min-width:0;margin-inline:0">
        <output for="${id}-slip"></output>
      </div>
      <div class="w-readout" aria-live="polite">
        <strong>Firm stop — 100 kJ of braking energy</strong>
        <div style="display:flex;justify-content:space-between;gap:0.5rem;margin-top:0.5rem"><span>Brake heat</span><span data-brake></span></div>
        <div style="display:flex;justify-content:space-between;gap:0.5rem;margin-top:0.25rem"><span>Tyre and road heat</span><span data-tyre></span></div>
        <div aria-hidden="true" style="display:flex;height:1rem;border-radius:4px;overflow:hidden;background:var(--fig-grid);margin-top:0.5rem">
          <div data-brake-bar style="background:var(--fig-orange)"></div>
          <div data-tyre-bar style="background:var(--fig-red)"></div>
        </div>
        <div aria-hidden="true" style="display:flex;justify-content:space-between;margin-top:0.25rem;font-size:0.85em"><span>0% slip: rolling</span><span>100% slip: locked</span></div>
      </div>`;
    const slider = root.querySelector('input');
    const output = root.querySelector('output');
    function update() {
      const slip = Number(slider.value);
      const brake = 100 - slip;
      output.textContent = slip + '%' + (slip === 0 ? ' (rolling)' : slip === 100 ? ' (locked)' : '');
      slider.setAttribute('aria-valuetext', output.textContent);
      root.querySelector('[data-brake]').textContent = brake + ' kJ';
      root.querySelector('[data-tyre]').textContent = slip + ' kJ';
      root.querySelector('[data-brake-bar]').style.width = brake + '%';
      root.querySelector('[data-tyre-bar]').style.width = slip + '%';
    }
    slider.addEventListener('input', update);
    update();
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['brake-energy-split'] = make;
})();
