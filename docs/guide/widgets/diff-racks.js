// Unroll the two side gears into racks. The pin translates at their mean speed.
(function () {
  'use strict';
  const teeth = 16, pitch = 24, tau = 2 * Math.PI;
  const radius = teeth * pitch / tau;
  const start = 184, travel = 8 * pitch;

  function gearPath() {
    let path = '';
    for (let i = 0; i < teeth; i++) {
      for (const [fraction, height] of [[-.32,-8],[-.15,6],[.15,6],[.32,-8]]) {
        const a = (i + fraction) * tau / teeth;
        path += (path ? 'L' : 'M') + (radius + height) * Math.sin(a) + ' ' +
          (radius + height) * Math.cos(a);
      }
    }
    return path + 'Z';
  }

  function rack() {
    // The gap at x = 0 receives a tooth at the beginning of each run.
    const profile = 'M-600 -30V-8' + 'h4l4 14h8l4 -14h4'.repeat(46) + 'V-30Z';
    return `
      <g data-rack>
        <path d="${profile}" fill="#328cd8" stroke="#154f88" stroke-width="2"/>
        <path d="M-6 -30H6V-9H-6Z" fill="#fff4cc"/>
        <path d="M-6 -37H6L0 -30Z" fill="currentColor"/>
      </g>`;
  }

  // Tangential reactions on the spider at the two pitch contacts.
  function reaction(y) {
    return `
      <g transform="translate(0 ${y})">
        <path d="M0 -5H-42V-12L-60 0-42 12V5H0Z" fill="#ff91ae"/>
        <circle r="5" fill="#fff"/>
        <rect x="-138" y="-16" width="70" height="32" rx="6" fill="#fff0f4"/>
        <text x="-103" y="8" stroke="none">50 N</text>
      </g>`;
  }

  function make(root) {
    root.innerHTML = `
      <div class="hst-controls">
        <div role="group" aria-label="Driving condition">
          <button type="button" data-slip="0" aria-pressed="true">Straight ahead</button>
          <button type="button" data-slip="0.25" aria-pressed="false">Left turn</button>
          <button type="button" data-slip="1" aria-pressed="false">Left wheel held</button>
        </div>
      </div>
      <svg viewBox="0 0 640 292" role="img" overflow="hidden">
        <g fill="currentColor" font-size="30" font-weight="600">
          <text x="4" y="32">Left side gear</text>
          <text x="4" y="283">Right side gear</text>
          <text x="4" y="127" font-size="24">Carrier</text>
          <text x="4" y="177" font-size="25">pin</text>

          <text data-spider x="636" y="154" text-anchor="end">Spider gear</text>
        </g>
        <path d="M${start} 37V255" stroke="var(--fig-muted)" stroke-dasharray="5 5" stroke-width="2"/>
        <g transform="translate(0 ${146 - radius})">${rack()}</g>
        <g transform="translate(0 ${146 + radius}) scale(1 -1)">${rack()}</g>
        <path data-leader stroke="var(--fig-muted)" stroke-width="2"/>
        <g data-centre>
          <g data-gear stroke="#126353" stroke-width="2" stroke-linejoin="round">
            <path d="${gearPath()}" fill="#21b78c"/>
            <circle r="44" fill="#139576"/>
            <path d="M-6 -13V-50H6V-13Z" fill="#fff4cc" stroke="none"/>
          </g>
          <circle r="13" fill="#ffb335" stroke="#854800" stroke-width="2"/>
          <g data-forces visibility="hidden" stroke="#172338" stroke-width="2.5"
             stroke-linejoin="round" fill="#172338" font-size="23" font-weight="650" text-anchor="middle">
            <path d="M0 ${-radius}V${radius}" stroke-dasharray="5 4"/>
            <path d="M-7 -30H7 M-7 30H7"/>
            ${reaction(-radius)}
            ${reaction(radius)}
            <path d="M0 -5H102V-12L120 0 102 12V5H0Z" fill="#ffb335"/>
            <circle r="5" fill="#fff"/>
            <rect x="55" y="15" width="84" height="32" rx="6" fill="#fff1d1"/>
            <text x="97" y="39" stroke="none">100 N</text>
          </g>
        </g>
        <path data-pin stroke="#854800" stroke-width="2" fill="#ffb335"/>
      </svg>
      <div class="axle-speeds" aria-live="polite"></div>
      <div class="coupling-controls rack-motion">
        <button type="button">Play</button>
        <input type="range" aria-label="Carrier travel" min="0" max="1000" value="0">
        <label><input type="checkbox"> Forces on spider gear</label>
      </div>
      <div class="rack-load" hidden>Pin → 100 N<br>Each rack ← 50 N
      </div>`;
    const speeds = GuideKit.axleSpeeds(root);
    const svg = root.querySelector('svg');
    const [left, right] = svg.querySelectorAll('[data-rack]');
    const centre = svg.querySelector('[data-centre]');
    const gear = svg.querySelector('[data-gear]');
    const pin = svg.querySelector('[data-pin]');
    const leader = svg.querySelector('[data-leader]');
    const slider = root.querySelector('input[type="range"]');
    const forces = root.querySelector('input[type="checkbox"]');
    const arrows = svg.querySelector('[data-forces]');
    const play = root.querySelector('.rack-motion button');
    const modes = root.querySelectorAll('[data-slip]');
    let slip = 0, frame = null, started;

    function draw() {
      const distance = travel * slider.valueAsNumber / 1000;
      const x = start + distance;
      const spin = distance * slip;
      left.setAttribute('transform', `translate(${x - spin} 0)`);
      right.setAttribute('transform', `translate(${x + spin} 0)`);
      centre.setAttribute('transform', `translate(${x} 146)`);
      // In SVG a negative angle slows the upper contact and speeds up the lower one.
      gear.setAttribute('transform', `rotate(${-spin / radius * 360 / tau})`);
      pin.setAttribute('d', forces.checked ? `M96 146H${x - 14}` : `M96 142H${x - 33}v-6l16 10-16 10v-6H96Z`);
      leader.setAttribute('d', forces.checked ? '' : `M455 146H${x + 56}`);
      slider.setAttribute('aria-valuetext', Math.round(slider.valueAsNumber / 10) + '%');
    }

    function pause() {
      cancelAnimationFrame(frame);
      frame = null;
      play.textContent = slider.valueAsNumber === 1000 ? 'Replay' : 'Play';
    }
    function tick(now) {
      if (!root.isConnected) return;
      slider.valueAsNumber = Math.min(1000, (now - started) / 5);
      draw();
      if (slider.valueAsNumber === 1000) pause();
      else frame = requestAnimationFrame(tick);
    }
    function run() {
      if (slider.valueAsNumber === 1000) slider.value = '0';
      started = performance.now() - slider.valueAsNumber * 5;
      play.textContent = 'Pause';
      frame = requestAnimationFrame(tick);
    }
    function select(button) {
      slip = Number(button.dataset.slip);
      modes.forEach(item => item.setAttribute('aria-pressed', item === button));
      const l = 120 * (1 - slip), r = 120 * (1 + slip);
      speeds(120 * slip);
      root.querySelector('.rack-load').hidden = !forces.checked;
      svg.querySelector('[data-spider]').setAttribute('visibility', forces.checked ? 'hidden' : 'visible');
      arrows.setAttribute('visibility', forces.checked ? 'visible' : 'hidden');
      const load = forces.checked ? ' The pin pushes right with 100 N. Each rack pushes left with 50 N.' : '';
      svg.setAttribute('aria-label', `Side gears shown as straight racks. Left wheel ${l} rpm,
        carrier 120 rpm, right wheel ${r} rpm. The spider gear ${slip ? 'spins' : 'does not spin'} on the pin.${load}`);
      draw();
    }
    modes.forEach(button => button.addEventListener('click', () => {
      pause();
      slider.value = '0';
      select(button);
      run();
    }));
    play.addEventListener('click', () => frame === null ? run() : pause());
    slider.addEventListener('input', () => { pause(); draw(); });
    forces.addEventListener('change', () => select(root.querySelector('[aria-pressed="true"]')));
    select(modes[0]);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-racks'] = make;
})();
