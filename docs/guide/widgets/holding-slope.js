// Same passenger tyres and grounds as img/surface-grip.svg. The sedan starts on all-season
// tyres (dry = 1). TyreClass.grip_response multiplies Surface.REF_GRIP by dry and the
// per-ground factor from src/vehicles/tyres/*.tres. Missing factors are 1.
(function () {
  'use strict';
  var grounds = { 'Dry asphalt': 1, 'Wet asphalt': 0.75, Mud: 0.45, Snow: 0.34, Ice: 0.12 };
  var tyres = {
    'All-season': { dry: 1 },
    'Summer': { dry: 1.1, Mud: 0.9, Snow: 0.5, Ice: 0.67 },
    'Winter': { dry: 0.97, Mud: 1.05, Snow: 1.2, Ice: 1.53 },
    'Studded winter': { dry: 0.94, Mud: 1.05, Snow: 1.52, Ice: 2.5 }
  };
  var REF_WEIGHT = 1150 * 9.81; // sedan_spec.tres

  function force(n) { return Math.round(n).toLocaleString('en-GB') + ' N'; }

  // Local +x points along the force. Keep the tip at the true length even on gentle slopes.
  function arrow(n) {
    var length = 62 * n / REF_WEIGHT;
    if (length < 10) return 'M0 ' + (-0.6 * length) + ' L' + length + ' 0 L0 ' + (0.6 * length) + ' Z';
    return 'M0 -2 H' + (length - 10) + ' v-4 L' + length + ' 0 l-10 6 v-4 H0 Z';
  }

  function make(root) {
    var id = 'slope' + Math.random().toString(36).slice(2, 8);
    root.innerHTML = `
      <svg viewBox="0 0 410 228" role="img" fill="var(--fig-ink)" font-size="17">
        <g transform="translate(125 96)">
          <path class="weight" stroke="var(--fig-muted)" stroke-dasharray="5 4" stroke-width="2"/>
          <g class="hill">
            <path d="M-114 0 H114" stroke="var(--fig-muted)" stroke-width="3"/>
            <g stroke="var(--fig-ink)" stroke-width="2" fill="var(--fig-fill)">
              <path d="M-61 -10 V-27 L-40 -31 -26 -46 H12 L33 -31 54 -26 Q61 -24 61 -10 Z"/>
              <path d="M-35 -30 L-24 -42 H9 L26 -30 Z M-6 -42 V-30" fill="var(--fig-grid)"/>
              <circle cx="-39" cy="-11" r="9" stroke-width="4"/>
              <circle cx="39" cy="-11" r="9" stroke-width="4"/>
            </g>
            <path class="projection" stroke="var(--fig-grid)" fill="none" stroke-dasharray="4 3"/>
            <path class="press" transform="rotate(90)" fill="var(--fig-blue)"/>
            <path class="pull" transform="rotate(180)" fill="var(--fig-orange)"/>
          </g>
        </g>
        <text x="250" y="38">Slope angle</text>
        <text x="250" y="63" class="angle" font-weight="600"/>
        <g fill="var(--fig-orange)">
          <text x="250" y="104">Downhill pull</text>
          <text x="250" y="129" class="downhill" font-weight="600"/>
        </g>
        <g fill="var(--fig-blue)">
          <text x="250" y="170">Into the road</text>
          <text x="250" y="195" class="normal" font-weight="600"/>
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}-grade">Grade</label>
        <input id="${id}-grade" type="range" min="0" max="120" step="0.1" value="20">
        <output for="${id}-grade"></output>
        <label for="${id}-mass">Mass</label>
        <input id="${id}-mass" type="range" min="800" max="2300" step="50" value="1150">
        <output for="${id}-mass"></output>
        <label for="${id}-tyre">Tyre</label>
        <select id="${id}-tyre" style="grid-column: 2 / -1"></select>
        <label for="${id}-ground">Ground</label>
        <select id="${id}-ground" style="grid-column: 2 / -1"></select>
        <label style="grid-column: 1 / -1"><input type="checkbox" checked> Let μ vary with tyre load</label>
      </div>
      <div class="w-readout" aria-live="polite"></div>`;
    function find(selector) { return root.querySelector(selector); }
    var grade = find('#' + id + '-grade'), mass = find('#' + id + '-mass');
    var tyre = find('#' + id + '-tyre'), ground = find('#' + id + '-ground');
    var sensitivity = find('input[type="checkbox"]');
    Object.keys(tyres).forEach(function (name) { tyre.add(new Option(name, name)); });
    Object.keys(grounds).forEach(function (name) { ground.add(new Option(name, name)); });
    ground.value = 'Ice';

    function update() {
      var ratio = Number(grade.value) / 100;
      var angle = Math.atan(ratio) * 180 / Math.PI;
      var weight = Number(mass.value) * 9.81;
      var normal = weight / Math.hypot(1, ratio);
      var pull = normal * ratio;
      var fitted = tyres[tyre.value];
      var mu = 1.05 * grounds[ground.value] * fitted.dry * (fitted[ground.value] || 1);
      // RayWheel.load_scaled_mu, sedan sensitivity. Four equal shares cancel in the
      // load ratio. Neither clamp binds in the range of this example.
      if (sensitivity.checked) mu *= 1 - 0.1 * Math.log2(normal / REF_WEIGHT);
      var capacity = normal * mu;
      var limit = Math.abs(mu - ratio) < 1e-10;
      var verdict = limit ? 'At the grip limit.' : mu > ratio ? 'The tyres can hold.' : 'The car slides.';

      find('output[for="' + grade.id + '"]').textContent = grade.value + ' %';
      find('output[for="' + mass.id + '"]').textContent = mass.value + ' kg';
      find('.hill').setAttribute('transform', 'rotate(' + -angle + ')');
      find('.weight').setAttribute('d', 'M0 0 V' + 62 * weight / REF_WEIGHT);
      var x = -62 * pull / REF_WEIGHT, y = 62 * normal / REF_WEIGHT;
      find('.projection').setAttribute('d', 'M' + x + ' 0 V' + y + ' H0');
      find('.press').setAttribute('d', arrow(normal));
      find('.pull').setAttribute('d', arrow(pull));
      find('.angle').textContent = angle.toFixed(1) + '°';
      find('.downhill').textContent = force(pull);
      find('.normal').textContent = force(normal);
      find('svg').setAttribute('aria-label', 'A car on a slope of ' + angle.toFixed(1) + '°. Gravity presses it ' +
        'into the road with ' + force(normal) + ' and pulls it downhill with ' + force(pull) + '.');
      find('.w-readout').innerHTML = '<strong>' + verdict + '</strong> The four tyres can supply up to ' +
        force(capacity) + ' uphill (μ ≈ ' + mu.toFixed(3) + '). They need ' + force(pull) + ' to hold.';
    }
    find('.w-controls').addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['holding-slope'] = make;
})();
