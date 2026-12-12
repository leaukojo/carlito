// Energy destinations per 100 kJ, with illustrative shares for drag, rolling losses and any
// auxiliary brake. No simulator values. Neglecting wheel inertia, slip splits the wheel's
// braking work between scrub and the turning wheel. Rolling loss scales with rotation speed.
(function () {
  'use strict';

  const CASES = [
    { name: 'Firm stop', slip: 5, air: 3, rolling: 2 },
    { name: 'Ideal wheel, no drag', slip: 0, air: 0, rolling: 0 },
    { name: 'Descent on wheel brakes', downhill: true, slip: 1, air: 10, rolling: 12 },
    { name: 'Descent with retarder', downhill: true, slip: 1, air: 10, rolling: 12,
      auxiliary: 'Retarder heat', auxiliaryShare: 0.75 },
    { name: 'Regenerative slowdown', slip: 1, air: 10, rolling: 5,
      auxiliary: 'Battery and electrical losses', auxiliaryShare: 0.85 }
  ];
  const DESTINATIONS = [
    { name: 'Wheel brakes', colour: 'orange' },
    { name: 'Tyre and road scrub', colour: 'red' },
    { name: 'Rolling resistance', colour: 'muted' },
    { name: 'Air drag', colour: 'blue' },
    { name: '', colour: 'green' }
  ];

  function make(root) {
    const id = 'bes-' + Math.random().toString(36).slice(2, 8);
    root.innerHTML = `
      <div class="w-controls">
        <label for="${id}-case">Case</label>
        <select id="${id}-case" style="grid-column: 2 / -1; min-width: 0">
          ${CASES.map(({ name }, index) => `<option value="${index}">${name}</option>`).join('')}
        </select>
        <label for="${id}-slip">Braking slip</label>
        <input id="${id}-slip" type="range" min="0" max="100" step="1" style="min-width: 0; margin-inline: 0">
        <output for="${id}-slip"></output>
      </div>
      <div class="w-readout" aria-live="polite">
        <strong></strong>
        ${DESTINATIONS.map(({ name, colour }) => `
          <div data-destination>
            <div style="display: flex; justify-content: space-between; gap: 0.5rem; margin-top: 0.4rem">
              <span>${name}</span><span style="white-space: nowrap"></span>
            </div>
            <div aria-hidden="true" style="background: var(--fig-grid); height: 0.4rem; border-radius: 3px">
              <div style="background: var(--fig-${colour}); height: 100%; border-radius: inherit"></div>
            </div>
          </div>`).join('')}
      </div>`;
    const select = root.querySelector('select');
    const slider = root.querySelector('input');
    const output = root.querySelector('output');
    const source = root.querySelector('strong');
    const rows = Array.from(root.querySelectorAll('[data-destination]'), (element) => {
      const [label, value] = element.querySelectorAll('span');
      return { element, label, value, bar: element.lastElementChild.firstElementChild };
    });
    const auxiliaryRow = rows[rows.length - 1];
    const format = new Intl.NumberFormat('en-GB', { maximumFractionDigits: 1 });

    function update() {
      const example = CASES[Number(select.value)];
      const slip = Number(slider.value) / 100;
      const afterDrag = 100 - example.air;
      const scrub = afterDrag * slip;
      const rolling = example.rolling * (1 - slip);
      const wheelBraking = (afterDrag - example.rolling) * (1 - slip);
      const auxiliary = wheelBraking * (example.auxiliaryShare || 0);
      const shares = [wheelBraking - auxiliary, scrub, rolling, example.air, auxiliary];

      output.textContent = slip === 1 ? '100% (locked)' : slider.value + '%';
      slider.setAttribute('aria-valuetext', output.textContent);
      source.textContent = example.downhill ? '100 kJ released by descending' : '100 kJ lost from motion';
      auxiliaryRow.element.hidden = !example.auxiliary;
      auxiliaryRow.label.textContent = example.auxiliary || '';
      // Round the running total so the displayed shares still add up to 100 kJ.
      let total = 0;
      let roundedTotal = 0;
      rows.forEach(({ value, bar }, index) => {
        total += shares[index];
        const nextRoundedTotal = Math.round(total * 10);
        value.textContent = format.format((nextRoundedTotal - roundedTotal) / 10) + ' kJ';
        roundedTotal = nextRoundedTotal;
        bar.style.width = shares[index] + '%';
      });
    }

    function setCase() {
      slider.value = String(CASES[Number(select.value)].slip);
      update();
    }

    select.addEventListener('change', setCase);
    slider.addEventListener('input', update);
    setCase();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['brake-energy-split'] = make;
})();
