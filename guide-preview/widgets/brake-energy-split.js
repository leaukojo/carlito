// Illustrative firm stop: 100 kJ, with example shares for air drag and rolling losses.
// Slip divides the remaining braking work; wheel inertia is omitted.
(function () {
  'use strict';
  const DESTINATIONS = [
    { label: 'Brake heat', colour: 'orange' },
    { label: 'Tyre and road heat', colour: 'blue' },
    { label: 'Air drag', colour: 'muted' },
    { label: 'Rolling resistance', colour: 'green' }
  ];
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
        <div aria-hidden="true" style="display:flex;height:1.25rem;border-radius:4px;overflow:hidden;background:var(--fig-grid);margin:0.6rem 0">
          ${DESTINATIONS.map(({ colour }) => `<div data-energy-bar style="background:var(--fig-${colour});min-width:0"></div>`).join('')}
        </div>
        ${DESTINATIONS.map(({ label, colour }) => `
          <div style="display:flex;justify-content:space-between;align-items:center;gap:0.5rem;margin-top:0.3rem">
            <span style="display:flex;align-items:center;gap:0.45rem"><span aria-hidden="true" style="display:inline-block;width:0.8rem;height:0.8rem;flex:none;border-radius:2px;background:var(--fig-${colour})"></span>${label}</span>
            <span data-energy-value style="white-space:nowrap;font-variant-numeric:tabular-nums"></span>
          </div>`).join('')}
      </div>`;
    const slider = root.querySelector('input');
    const output = root.querySelector('output');
    const bars = root.querySelectorAll('[data-energy-bar]');
    const values = root.querySelectorAll('[data-energy-value]');
    const format = new Intl.NumberFormat('en-GB', { maximumFractionDigits: 1 });
    function update() {
      const slip = Number(slider.value) / 100;
      const air = 3;
      const rolling = 2 * (1 - slip);
      const tyre = (100 - air) * slip;
      const brake = (100 - air - 2) * (1 - slip);
      const shares = [brake, tyre, air, rolling];
      output.textContent = slider.value + '%' + (slip === 0 ? ' (rolling)' : slip === 1 ? ' (locked)' : '');
      slider.setAttribute('aria-valuetext', output.textContent);
      // Round cumulative shares so displayed values always sum to 100 kJ.
      let sum = 0;
      let previous = 0;
      shares.forEach((share, i) => {
        sum += share;
        const rounded = Math.round(sum * 10);
        values[i].textContent = format.format((rounded - previous) / 10) + ' kJ';
        previous = rounded;
        bars[i].style.width = share + '%';
      });
    }
    slider.addEventListener('input', update);
    update();
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['brake-energy-split'] = make;
})();
