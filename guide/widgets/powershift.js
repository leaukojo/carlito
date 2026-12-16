// Illustrative two-clutch powershift. Pressure settings and torque shares are schematic.
(function () {
  'use strict';

  const LOW_PATH = 'M42 95H84L105 48H318L339 95H399';
  const HIGH_PATH = 'M42 95H84L105 142H318L339 95H399';
  let nextId = 0;

  function branch(label, y, gearRadius) {
    return `
      <g transform="translate(0 ${y})">
        <g transform="translate(154 0)">
          <rect x="-24" y="-15" width="49" height="30" rx="4" fill="var(--fig-fill)" stroke="var(--fig-muted)" stroke-width="1.4"/>
          <path d="M-19-10V0M-11 0v10M-3-10V0M5 0v10" fill="none" stroke="var(--fig-ink)" stroke-width="2.2" stroke-linecap="round"/>
          <path data-piston d="M12-10v20" stroke="var(--fig-blue)" stroke-width="3.3" stroke-linecap="round"/>
          <path d="M24 0h11" stroke="var(--fig-blue)" stroke-width="1.5" stroke-dasharray="3 2"/>
        </g>
        <g transform="translate(268 0)" fill="var(--fig-fill)" stroke="var(--fig-muted)" stroke-width="1.4">
          <circle cx="-10" r="9"/>
          <circle cx="${gearRadius - 1}" r="${gearRadius}"/>
          <path d="M-16 0h12m-6-6v12M4 0h${2 * gearRadius - 10}m-${gearRadius - 5} ${5 - gearRadius}v${2 * gearRadius - 10}"/>
        </g>
        <text x="265" y="-23" text-anchor="middle" fill="var(--fig-ink)">${label}</text>
      </g>`;
  }

  function pressureBar(x, label) {
    return `<g transform="translate(${x} 0)">
      <text x="0" y="219" fill="var(--fig-muted)">${label}</text>
      <rect y="225" width="138" height="9" rx="4.5" fill="none" stroke="var(--fig-blue)" stroke-width="1"/>
      <rect data-pressure y="225" height="9" rx="4.5" fill="var(--fig-blue)"/>
    </g>`;
  }

  function make(root) {
    const id = 'powershift-progress-' + (++nextId);
    root.innerHTML = `
      <svg viewBox="0 0 420 250" aria-hidden="true" focusable="false">
        <rect width="420" height="250" rx="14" fill="var(--fig-fill)"/>
        <g fill="none" stroke-linejoin="round" stroke-linecap="round">
          <path d="${LOW_PATH}M84 95L105 142H318L339 95" stroke="var(--fig-muted)" stroke-width="2"/>
          <path d="${LOW_PATH}" data-drive stroke="var(--fig-orange)"/>
          <path d="${HIGH_PATH}" data-drive stroke="var(--fig-orange)"/>
          <path d="M392 89l7 6-7 6" stroke="var(--fig-orange)" stroke-width="2.5"/>
        </g>
        <g font-family="system-ui, sans-serif" font-size="15" font-weight="600">
          ${branch('Low gear', 48, 16)}
          ${branch('High gear', 142, 10)}
          <text x="18" y="81" fill="var(--fig-ink)">Engine</text>
          <text x="350" y="81" fill="var(--fig-ink)">Wheels</text>
          <text x="154" y="25" fill="var(--fig-ink)" text-anchor="middle">Wet clutch</text>
          <text x="154" y="119" fill="var(--fig-ink)" text-anchor="middle">Wet clutch</text>
          <path d="M36 188h23" stroke="var(--fig-orange)" stroke-width="3" stroke-linecap="round"/>
          <text x="68" y="193" fill="var(--fig-muted)">Drive path</text>
          <text x="226" y="193" fill="var(--fig-blue)">Oil pressure</text>
          ${pressureBar(36, 'Low clutch')}
          ${pressureBar(226, 'High clutch')}
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}">Shift progress</label>
        <input id="${id}" type="range" min="0" max="100" step="1" value="0">
        <output for="${id}"></output>
      </div>
      <div class="w-readout" aria-live="polite"></div>`;

    const progress = root.querySelector('input');
    const stage = root.querySelector('output');
    const status = root.querySelector('.w-readout');
    const drives = root.querySelectorAll('[data-drive]');
    const pressures = root.querySelectorAll('[data-pressure]');
    const pistons = root.querySelectorAll('[data-piston]');

    function update() {
      const position = progress.valueAsNumber / 100;
      const fill = Math.min(position / 0.25, 1);
      const handover = Math.max(0, Math.min((position - 0.25) / 0.5, 1));
      const clamp = Math.max(0, (position - 0.75) / 0.25);
      const driveShares = [1 - handover, handover];
      const oilPressures = [1 - handover, 0.22 * fill + 0.54 * handover + 0.24 * clamp];
      let label;
      let message;
      if (position === 0) {
        label = 'Low gear';
        message = 'The low clutch holds. Drive goes through the low gear pair.';
      } else if (position <= 0.25) {
        label = 'Filling';
        message = 'Oil fills the chamber behind the high clutch piston. The low gear still carries the drive.';
      } else if (position < 0.75) {
        label = 'Handover';
        message = 'The low clutch eases off as the high clutch starts to grip. Drive passes through both paths while the plates slip.';
      } else {
        label = 'High gear';
        message = 'The high clutch carries the drive. Oil pressure finishes clamping its plates together.';
        if (position === 1) message = 'The high clutch holds. Drive goes through the high gear pair.';
      }
      driveShares.forEach(function (share, index) {
        drives[index].setAttribute('stroke-width', share === 0 ? 0 : 2 + 3 * share);
        drives[index].setAttribute('opacity', share);
        pressures[index].setAttribute('width', 138 * oilPressures[index]);
        pistons[index].setAttribute('transform', 'translate(' + (-5 * oilPressures[index]) + ' 0)');
      });
      if (stage.textContent !== label) stage.textContent = label;
      if (status.textContent !== message) status.textContent = message;
      progress.setAttribute('aria-valuetext', Math.round(100 * position) + '%, ' + label);
    }

    progress.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.powershift = make;
})();
