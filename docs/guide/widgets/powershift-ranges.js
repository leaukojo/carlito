// Illustrative reductions. Each range spans less than the factor of two between ranges.
(function () {
  'use strict';

  const ranges = 'ABCD';
  const steps = '1234';

  const stepRatios = [1.75, 1.5, 1.25, 1];
  const rangeRatios = [8, 4, 2, 1];

  function clutch(x, y, engaged) {
    const gap = engaged ? 0 : 6;
    return `
      <g transform="translate(${x} ${y})" fill="${engaged ? 'var(--fig-orange)' : 'var(--fig-muted)'}">
        <rect x="-12" y="-10" width="24" height="20" fill="var(--surface)"/>
        <path d="M-20 -2H-${gap}V2H-20ZM20 -2H${gap}V2H20Z"/>
        <rect x="${-gap - 5}" y="-11" width="5" height="22" rx="1"/>
        <rect x="${gap}" y="-11" width="5" height="22" rx="1"/>
      </g>`;
  }

  function bank(x, title, labels, ratios, selected) {
    const rows = Array.from(labels, (label, i) => {
      const on = i === selected;
      return `
        <g transform="translate(0 ${48 + 42 * i})">
          ${clutch(-45, 0, on)}
          <rect x="-25" y="-16" width="84" height="32" rx="6"
                fill="${on ? 'var(--fig-blue)' : 'var(--bg)'}" stroke="${on ? 'var(--fig-blue)' : 'var(--fig-grid)'}"/>
          <g fill="${on ? 'var(--bg)' : 'var(--fig-muted)'}" font-size="19">
            <text x="-12" y="6">${label}</text>
            <text x="29" y="6" font-weight="${on ? 700 : 450}">${ratios[i]}:1</text>
          </g>
        </g>`;
    }).join('');
    const y = 48 + 42 * selected;
    return `
      <g transform="translate(${x} 0)">
        <text y="20">${title}</text>
        <path d="M-65 48H65V174H-65ZM-65 90H65M-65 132H65" stroke="var(--fig-grid)" stroke-width="2" fill="none"/>
        <path d="M-84 111H-65V${y}H65V111H84" fill="none" stroke="var(--fig-orange)" stroke-width="4"/>
        ${rows}
      </g>`;
  }

  function make(root) {
    const headings = Array.from(steps, n => `<span data-step>Step ${n}</span>`).join('');
    const rows = Array.from(ranges, (range, row) => {
      const buttons = Array.from(steps, step => {
        const gear = 4 * row + Number(step);
        return `<button type="button" aria-label="Gear ${gear}, range ${range}, step ${step}">${gear}</button>`;
      });
      return `<span data-range>Range ${range}</span>${buttons.join('')}`;
    });
    root.innerHTML = `
      <svg viewBox="0 0 420 242" aria-hidden="true" focusable="false" fill="var(--fig-ink)"
           text-anchor="middle" font-size="19" font-weight="650">
        <g data-banks></g>
        <path d="M12 111H44M376 111H408" stroke="var(--fig-orange)" stroke-width="4"/>
        <path d="M45 111l-10 -7v14ZM217 111l-10 -7v14ZM411 111l-10 -7v14Z" fill="var(--fig-orange)"/>
        <g font-size="16"><text x="31" y="103">Engine</text><text x="388" y="103">Wheels</text></g>
        ${clutch(61, 216, false)}
        ${clutch(237, 216, true)}
        <g text-anchor="start">
          <text x="90" y="222">Open clutch</text>
          <text x="260" y="222">Engaged clutch</text>
        </g>
      </svg>
      <div class="ps-product"></div>
      <div class="ps-gears" role="group" aria-label="Select a forward gear">
        <span></span>${headings}${rows.join('')}
      </div>
      <div class="w-readout" aria-live="polite"><span></span></div>`;

    const buttons = root.querySelectorAll('button');
    const columns = root.querySelectorAll('[data-step]');
    const labels = root.querySelectorAll('[data-range]');
    const banks = root.querySelector('[data-banks]');
    const product = root.querySelector('.ps-product');
    const readout = root.querySelector('.w-readout span');

    function select(index) {
      const step = index % 4;
      const range = Math.floor(index / 4);
      banks.innerHTML = bank(127, 'Speed step', steps, stepRatios, step) + bank(293, 'Range', ranges, rangeRatios, range);
      buttons.forEach((button, i) => button.setAttribute('aria-pressed', i === index));
      columns.forEach((label, i) => label.classList.toggle('ps-active', i === step));
      labels.forEach((label, i) => label.classList.toggle('ps-active', i === range));
      const a = stepRatios[step];
      const b = rangeRatios[range];
      product.textContent = `Gear ${index + 1} · ${a}:1 × ${b}:1 = ${a * b}:1`;
      readout.textContent = describe(index, step, range);
    }

    function describe(index, step, range) {
      const next = step < 3
        ? `For gear ${index + 2}, clutch ${ranges[range]} stays engaged and clutch ${step + 2} takes over from ${step + 1}.`
        : range < 3
          ? `For gear ${index + 2}, the step changes from 4 to 1 and the range changes from ${ranges[range]} to ${ranges[range + 1]}.`
          : 'The highest step in the highest range gives the fastest gear.';
      return `Clutches ${step + 1} and ${ranges[range]} are engaged. The other six are open. ${next}`;
    }

    buttons.forEach((button, i) => button.addEventListener('click', () => select(i)));
    // Reserve the two-digit change from one range to the next.
    readout.parentNode.dataset.reserve = describe(11, 3, 2);
    select(3);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['powershift-ranges'] = make;
})();
