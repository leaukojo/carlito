// Single-track turn geometry. The two axle centres stand in for their wheel pairs.
// Equal 3.5:1 final drives and 0.36 m rolling radii convert path speeds to shaft rpm.
(function () {
  'use strict';

  const wheelbase = 2.8;
  const track = 1.6;
  const rearSpeed = 15 / 3.6;
  const shaftRpmPerMetrePerSecond = 3.5 * 60 / (2 * Math.PI * 0.36);
  const scale = 25;
  const axleX = 260;
  const rearY = 133;
  const frontY = rearY - wheelbase * scale;
  const halfTrack = track * scale / 2;
  let nextId = 0;

  function axle(y, color, name) {
    return `
      <path d="M${axleX - halfTrack} ${y}h${2 * halfTrack}" stroke="${color}" stroke-width="4"/>
      ${[-halfTrack, halfTrack].map(x => `
        <g transform="translate(${axleX + x} ${y})">
          <rect data-${name}-wheel x="-5" y="-13" width="10" height="26" rx="3" fill="var(--fig-ink)"/>
        </g>`).join('')}
      <circle cx="${axleX}" cy="${y}" r="6" fill="var(--surface)" stroke="${color}" stroke-width="2"/>
      <text x="301" y="${y + 5}" fill="${color}">${name === 'front' ? 'Front axle' : 'Rear axle'}</text>`;
  }

  function pathArc(centreX, axleY) {
    if (!Number.isFinite(centreX)) {
      return `M${axleX} ${axleY + 48}V${axleY - 48}`;
    }
    const dx = axleX - centreX;
    const dy = axleY - rearY;
    const radius = Math.hypot(dx, dy);
    const angle = Math.atan2(dy, dx);
    const span = 48 / radius;
    const point = a => `${centreX + radius * Math.cos(a)} ${rearY + radius * Math.sin(a)}`;
    return `M${point(angle + span)} A${radius} ${radius} 0 0 0 ${point(angle - span)}`;
  }

  function make(root) {
    const id = 'diff-centre-' + ++nextId;
    root.innerHTML = `
      <svg viewBox="0 0 420 194" aria-hidden="true" focusable="false">
        <rect width="420" height="194" rx="12" fill="var(--fig-fill)"/>
        <g fill="none" stroke-width="2.5" stroke-dasharray="5 4">
          <path data-front-path stroke="var(--fig-blue)"/>
          <path data-rear-path stroke="var(--fig-orange)"/>
        </g>
        <path data-radii fill="none" stroke="var(--fig-muted)" stroke-dasharray="2 4"/>
        <g data-turn-centre fill="var(--fig-muted)">
          <circle r="3"/>
          <text y="30" text-anchor="middle" font-size="19">Turning centre</text>
        </g>
        <rect x="230" y="37" width="60" height="122" rx="12" fill="var(--surface)" fill-opacity="0.85" stroke="var(--fig-muted)"/>
        <path fill="none" d="M247 98H211L145 55H133" stroke="var(--fig-muted)" stroke-width="1.5"/>
        <text x="129" y="61" text-anchor="end" fill="var(--fig-ink)" font-size="19">Centre diff</text>
        <path d="M260 ${frontY}V98" stroke="var(--fig-blue)" stroke-width="4"/>
        <path d="M260 98V${rearY}" stroke="var(--fig-orange)" stroke-width="4"/>
        <g font-size="19">
          ${axle(frontY, 'var(--fig-blue)', 'front')}
          ${axle(rearY, 'var(--fig-orange)', 'rear')}
        </g>
        <circle cx="260" cy="98" r="13" fill="var(--surface)" stroke="var(--fig-ink)" stroke-width="2"/>
        <g data-open fill="none" stroke-width="2">
          <path d="M255 92h10m-3-3 3 3-3 3" stroke="var(--fig-blue)"/>
          <path d="M265 104h-10m3-3-3 3 3 3" stroke="var(--fig-orange)"/>
        </g>
        <g data-locked fill="none" stroke="var(--fig-ink)" stroke-width="2" visibility="hidden">
          <rect x="254" y="96" width="12" height="9" rx="1.5"/>
          <path d="M257 96v-3a3 3 0 0 1 6 0v3"/>
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}-turn">Turn tightness</label>
        <input id="${id}-turn" type="range" min="0" max="100" step="1" value="60">
        <output for="${id}-turn"></output>
        <div class="hst-controls axle-modes"><div role="group" aria-label="Centre differential">
          <button type="button" value="open">Open</button>
          <button type="button" value="locked">Locked</button>
        </div></div>
      </div>
      <div class="w-readout" role="status" aria-atomic="true">
        <div>Free rolling at 15 km/h</div>
        <div class="axle-rpm"><span>Front shaft<strong></strong></span><span>Rear shaft<strong></strong></span></div>
        <div data-reserve=""><span></span></div>
      </div>`;

    const turn = root.querySelector('input');
    const modes = root.querySelectorAll('button');
    let locked = false;
    const output = root.querySelector('output');
    const frontPath = root.querySelector('[data-front-path]');
    const rearPath = root.querySelector('[data-rear-path]');
    const turnCentre = root.querySelector('[data-turn-centre]');
    const radii = root.querySelector('[data-radii]');
    const frontWheels = root.querySelectorAll('[data-front-wheel]');
    const openSymbol = root.querySelector('[data-open]');
    const lockSymbol = root.querySelector('[data-locked]');
    const status = root.querySelector('.w-readout');

    const warning = 'The lock forces one speed. The difference can wind up the driveline until the tyres scrub.';
    status.querySelector('[data-reserve]').dataset.reserve = warning;
    function update() {
      const tightness = turn.valueAsNumber;
      const radius = tightness ? 400 / tightness : Infinity;
      const centreX = axleX - radius * scale;
      modes.forEach(button => button.setAttribute('aria-pressed', (button.value === 'locked') === locked));
      const rearRpm = rearSpeed * shaftRpmPerMetrePerSecond;
      const frontRpm = rearRpm * Math.hypot(1, wheelbase / radius);

      frontPath.setAttribute('d', pathArc(centreX, frontY));
      rearPath.setAttribute('d', pathArc(centreX, rearY));
      turnCentre.setAttribute('visibility', centreX >= 72 ? 'visible' : 'hidden');
      if (tightness) {
        turnCentre.setAttribute('transform', `translate(${centreX} ${rearY})`);
        radii.setAttribute('d', `M${centreX} ${rearY}L${axleX} ${frontY}M${centreX} ${rearY}H${axleX}`);
      } else {
        radii.removeAttribute('d');
      }
      frontWheels.forEach((wheel, index) => {
        const offset = index === 0 ? -track / 2 : track / 2;
        const steer = Math.atan(wheelbase / (radius + offset)) * 180 / Math.PI;
        wheel.setAttribute('transform', `rotate(${-steer})`);
      });
      openSymbol.setAttribute('visibility', locked ? 'hidden' : 'visible');
      lockSymbol.setAttribute('visibility', locked ? 'visible' : 'hidden');

      output.textContent = tightness ? radius.toFixed(1) + ' m' : 'Straight';
      turn.setAttribute('aria-valuetext', tightness ? output.textContent + ' turn radius' : 'Straight');
      let consequence = 'Both shafts can turn at the same speed.';
      if (tightness) {
        consequence = locked
          ? warning
          : 'The differential lets the front shaft turn faster.';
      }
      const [front, rear] = status.querySelectorAll('strong');
      front.textContent = Math.round(frontRpm) + ' rpm';
      rear.textContent = Math.round(rearRpm) + ' rpm';
      status.querySelector('[data-reserve] span').textContent = consequence;
    }

    turn.addEventListener('input', update);
    modes.forEach(button => button.addEventListener('click', () => {
      locked = button.value === 'locked';
      update();
    }));
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-centre'] = make;
})();
