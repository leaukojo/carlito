// Two views of the same rigid tool. All lengths and angles are illustrative.
// No simulator values. Hold the tractor's link ends fixed and test one rotation at a time.
(function () {
  'use strict';

  function make(root) {
    const id = 'hitch-' + Math.random().toString(36).slice(2);
    root.innerHTML = `
      <div class="w-controls">
        <label for="${id}-pins">Attachment</label>
        <select id="${id}-pins">
          <option value="1">1 point</option>
          <option value="2">2 points</option>
          <option value="3">3 points</option>
        </select><span></span>
      </div>
      <svg viewBox="0 0 420 222" role="img" stroke-linejoin="round" stroke-linecap="round">
        <g fill="var(--fig-ink)" text-anchor="middle" font-size="15">
          <text x="105" y="23">From above</text>
          <text x="315" y="23">From the side</text>
        </g>
        <path d="M210 38V210" stroke="var(--fig-grid)"/>
        <g fill="var(--fig-fill)" stroke="var(--fig-ink)" stroke-width="2">
          <rect x="56" y="44" width="98" height="33" rx="5"/>
          <rect x="32" y="36" width="30" height="54" rx="6"/>
          <rect x="148" y="36" width="30" height="54" rx="6"/>
          <rect x="70" y="72" width="70" height="11" rx="3" fill="var(--fig-grid)"/>
          <path d="M223 123V67H263L270 98H281V123Z"/>
          <path d="M219 67H268" stroke-width="4"/>
          <rect x="276" y="94" width="11" height="47" rx="3" fill="var(--fig-grid)"/>
          <circle cx="244" cy="134" r="27"/>
          <circle cx="244" cy="134" r="11"/>
        </g>
        <g fill="none" stroke="var(--fig-muted)" stroke-width="6">
          <path data-single d="M105 77V114"/>
          <path data-pair d="M78 77L70 114 M132 77L140 114"/>
          <path d="M282 134L316 149"/>
          <path data-top d="M105 77V114 M282 101L316 97"/>
        </g>
        <g fill="var(--fig-fill)" stroke="var(--fig-ink)" stroke-width="2">
          <circle data-single cx="105" cy="77" r="3.5"/>
          <g data-pair><circle cx="78" cy="77" r="3.5"/><circle cx="132" cy="77" r="3.5"/></g>
          <circle data-top cx="105" cy="77" r="3.5"/>
          <circle cx="282" cy="134" r="3.5"/>
          <circle data-top cx="282" cy="101" r="3.5"/>
        </g>
        <g fill="none" stroke="var(--fig-muted)" stroke-width="2" stroke-dasharray="4 4">
          <path d="M56 180H154 M316 97V149H382"/>
        </g>
        <g fill="none" stroke="var(--fig-blue)" stroke-width="6">
          <g data-plan>
            <path d="M70 114H140 M105 114V180 M56 180H154"/>
            <path d="M70 114L105 165L140 114" stroke-width="3"/>
          </g>
          <g data-side>
            <path d="M316 97V149H382 M382 139V159"/>
            <path d="M316 97L367 149" stroke-width="3"/>
          </g>
        </g>
        <g fill="var(--fig-orange)" stroke="var(--surface)" stroke-width="2">
          <circle data-single cx="105" cy="114" r="7"/>
          <g data-pair><circle cx="70" cy="114" r="7"/><circle cx="140" cy="114" r="7"/></g>
          <circle data-top cx="105" cy="114" r="7"/>
          <circle cx="316" cy="149" r="7"/>
          <circle data-top cx="316" cy="97" r="7"/>
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}-move">Requested angle</label>
        <input id="${id}-move" type="range" min="-24" max="24" value="16">
        <output for="${id}-move"></output>
      </div>
      <div class="w-readout" aria-live="polite"></div>`;

    const pins = root.querySelector('select');
    const move = root.querySelector('input');
    function update() {
      const count = Number(pins.value);
      const angle = move.valueAsNumber;
      for (const [name, visible] of [['single', count === 1], ['pair', count >= 2], ['top', count === 3]]) {
        root.querySelectorAll('[data-' + name + ']').forEach(el => { el.style.display = visible ? '' : 'none'; });
      }
      // Each projection shows a separate test, with a constant angle in the other plane.
      const swing = count === 1 ? angle : 0;
      const tip = count < 3 ? angle : 0;
      root.querySelector('[data-plan]').setAttribute('transform', `rotate(${-swing} 105 114)`);
      root.querySelector('[data-side]').setAttribute('transform', `rotate(${-tip} 316 149)`);
      root.querySelector('output').textContent = angle + '°';
      move.setAttribute('aria-valuetext', angle + ' degrees requested');
      const message = [
        'One joint lets the tool swing sideways and tip up or down.',
        'Two lower joints stop the swing. The tool can still tip around the line between them.',
        'The top link stops the tool tipping. The tool now moves with the hitch.'
      ][count - 1];
      root.querySelector('.w-readout').innerHTML =
        `<strong>Swing ${swing}° · Tilt ${tip}°</strong><br>${message}`;
      root.querySelector('svg').setAttribute('aria-label',
        `Orange joints hold the blue tool. Sideways swing ${swing}°, tilt ${tip}°.`);
    }
    pins.addEventListener('change', update);
    move.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['hitch-points'] = make;
})();
