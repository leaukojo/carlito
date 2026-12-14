// Each view isolates one rotation about the pin. Dimensions are schematic.
// Farm tipper limits in degrees from src/vehicles/tractor/drawbar.gd.
(function () {
  'use strict';

  function make(root) {
    const id = 'drawbar-' + Math.random().toString(36).slice(2);
    const axes = [
      { name: 'Yaw', limit: 57, x: 70, y: 90, sign: -1 },
      { name: 'Pitch', limit: 20, x: 190, y: 121, sign: -1 },
      { name: 'Roll', limit: 25, x: 350, y: 113, sign: 1 }
    ];
    root.innerHTML = `
      <svg viewBox="0 0 420 203" role="img" stroke-linejoin="round" stroke-linecap="round">
        <g fill="var(--fig-ink)" text-anchor="middle" font-size="15">
          <text x="70" y="21">From above</text>
          <text x="210" y="21">From the side</text>
          <text x="350" y="21">From behind</text>
        </g>
        <path d="M140 33V170M280 33V170" stroke="var(--fig-grid)"/>
        <g fill="var(--fig-fill)" stroke="var(--fig-ink)" stroke-width="2">
          <rect x="43" y="40" width="54" height="26" rx="4"/>
          <rect x="34" y="35" width="15" height="39" rx="4"/>
          <rect x="91" y="35" width="15" height="39" rx="4"/>
          <path d="M151 110V66H169L175 87H181V115H151Z"/>
          <path d="M149 66H173" stroke-width="3"/>
          <circle cx="163" cy="112" r="17"/><circle cx="163" cy="112" r="7"/>
          <path d="M317 112V81H325L330 45H370L375 81H383V112Z"/>
          <path d="M327 45H373M327 81H373" stroke-width="3"/>
          <rect x="304" y="82" width="17" height="47" rx="4"/>
          <rect x="379" y="82" width="17" height="47" rx="4"/>
        </g>
        <path d="M70 66V90M181 112L190 121" stroke="var(--fig-muted)" stroke-width="5"/>
        <g fill="none" stroke="var(--fig-muted)" stroke-width="1.5" stroke-dasharray="4 4">
          <path d="M70 90V160M51 116H89V160H51Z"/>
          <path d="M190 121H267V91H215V121M198 129H272"/>
          <path d="M318 129H382M325 113V81H375V113Z"/>
        </g>
        <g stroke="var(--fig-blue)" fill="var(--fig-fill)" stroke-width="3">
          <g data-axis="Yaw">
            <path d="M54 116L70 90L86 116" fill="none"/>
            <rect x="47" y="132" width="46" height="16" rx="2" fill="var(--fig-blue)"/>
            <rect x="51" y="116" width="38" height="44" rx="2"/>
            <path d="M57 122H83V154H57Z" stroke-width="1.5"/>
          </g>
          <g data-axis="Pitch">
            <path d="M190 121H267M215 91H267V117H215Z"/>
            <path d="M228 92V116M254 92V116" stroke-width="1.5"/>
            <circle cx="244" cy="119" r="10"/><circle cx="244" cy="119" r="3"/>
          </g>
          <g data-axis="Roll">
            <path d="M330 113V128H338V113M362 113V128H370V113" fill="var(--fig-blue)"/>
            <rect x="325" y="81" width="50" height="32" rx="2"/>
            <path d="M331 88H369M331 96H369M331 104H369" stroke-width="1.5"/>
          </g>
        </g>
        ${axes.map(a => `<circle cx="${a.x}" cy="${a.y}" r="6" fill="var(--fig-orange)" stroke="var(--surface)" stroke-width="1.5"/>`).join('')}
        <g fill="var(--fig-blue)" text-anchor="middle" font-size="16" font-weight="bold">
          ${axes.map((a, i) => `<text x="${70 + 140 * i}" y="191" data-angle="${a.name}"></text>`).join('')}
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}">Requested angle</label>
        <input id="${id}" type="range" min="-57" max="57" value="16">
        <output for="${id}"></output>
      </div>
      <div class="w-readout" aria-live="polite"></div>`;

    const slider = root.querySelector('input');
    function update() {
      const requested = slider.valueAsNumber;
      slider.setAttribute('aria-valuetext', requested + ' degrees requested');
      root.querySelector('output').textContent = requested + '°';
      const readings = axes.map(a => {
        const angle = Math.max(-a.limit, Math.min(a.limit, requested));
        root.querySelector('[data-axis="' + a.name + '"]').setAttribute('transform',
          `rotate(${a.sign * angle} ${a.x} ${a.y})`);
        const reading = a.name + ' ' + angle + '°';
        root.querySelector('[data-angle="' + a.name + '"]').textContent = reading;
        return reading;
      });
      root.querySelector('svg').setAttribute('aria-label', 'Trailer motion about one pin. ' + readings.join(', '));
      const amount = Math.abs(requested);
      root.querySelector('.w-readout').textContent = amount >= 57
        ? 'The trailer has reached all three limits in this example.'
        : amount >= 25 ? 'Pitch and roll have reached their limits. The trailer can still turn farther.'
        : amount >= 20 ? 'Pitch stops here. The trailer can still lean and turn farther.'
        : 'The trailer can swing and tilt about one pin. Three links hold a mounted tool in line with the tractor.';
    }
    slider.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.drawbar = make;
})();
