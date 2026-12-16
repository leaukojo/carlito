// Same passenger tyres and grounds as img/surface-grip.svg. Constant friction coefficient;
// Brake capacity is expressed as an equivalent force at the tyres, shared in the same
// proportion as the available grip. This is a static calculation, not a motion simulation.
(function () {
  'use strict';
  var grounds = { 'Dry asphalt': 1, 'Wet asphalt': 0.75, Mud: 0.45, Snow: 0.34, Ice: 0.12 };
  var tyres = {
    'All-season': { dry: 1 },
    'Summer': { dry: 1.1, Mud: 0.9, Snow: 0.5, Ice: 0.67 },
    'Winter': { dry: 0.97, Mud: 1.05, Snow: 1.2, Ice: 1.53 },
    'Studded winter': { dry: 0.94, Mud: 1.05, Snow: 1.52, Ice: 2.5 }
  };
  var REF_WEIGHT = 1150 * 9.81;
  var SCALE = 55 / REF_WEIGHT;

  function force(n) { return Math.round(n).toLocaleString('en-GB') + ' N'; }
  function arrow(n) {
    var length = SCALE * n;
    if (length < 10) return 'M0 ' + (-0.6 * length) + ' L' + length + ' 0 L0 ' + (0.6 * length) + ' Z';
    return 'M0 -2 H' + (length - 10) + ' v-4 L' + length + ' 0 l-10 6 v-4 H0 Z';
  }

  function holdingState(pull, grip, brake) {
    var tolerance = 1e-7;
    var resistance = Math.min(grip, brake);
    if (pull <= tolerance) return 'still';
    if (pull > resistance + tolerance) {
      if (Math.abs(grip - brake) <= tolerance) return 'both';
      return brake < grip ? 'rolling' : 'sliding';
    }
    if (Math.abs(pull - resistance) <= tolerance) {
      if (Math.abs(grip - brake) <= tolerance) return 'both-limit';
      return brake < grip ? 'brake-limit' : 'grip-limit';
    }
    return 'still';
  }

  function make(root) {
    var id = 'slope' + Math.random().toString(36).slice(2, 8);
    root.innerHTML = `
      <style>
        .widget[data-widget="holding-slope"] .slope-options { display: flex; flex-wrap: wrap; gap: .35rem; grid-column: 2 / -1; }
        .widget[data-widget="holding-slope"] .slope-options button { font: inherit; color: var(--muted); background: var(--bg); border: 1px solid var(--rule); border-radius: 5px; padding: .3rem .5rem; cursor: pointer; }
        .widget[data-widget="holding-slope"] .slope-options button:hover, .widget[data-widget="holding-slope"] .slope-options button:focus-visible { border-color: var(--accent); }
        .widget[data-widget="holding-slope"] .slope-options button[aria-pressed="true"] { background: var(--accent-soft); border-color: var(--accent); color: var(--accent); font-weight: 650; }
      </style>
      <svg viewBox="0 0 420 361" role="img" fill="var(--fig-ink)" font-size="15">
        <text x="210" y="24" class="verdict" font-size="21" font-weight="700" text-anchor="middle"/>
        <g transform="translate(128 123)">
          <path class="weight" stroke="var(--fig-muted)" stroke-dasharray="5 4" stroke-width="2"/>
          <g class="hill">
            <path d="M-114 0 H114" stroke="var(--fig-muted)" stroke-width="3"/>
            <g class="car" stroke="var(--fig-ink)" stroke-width="2" fill="var(--fig-fill)">
              <path d="M-61 -10 V-27 L-40 -31 -26 -46 H12 L33 -31 54 -26 Q61 -24 61 -10 Z"/>
              <path d="M-35 -30 L-24 -42 H9 L26 -30 Z M-6 -42 V-30" fill="var(--fig-grid)"/>
              <circle cx="-39" cy="-11" r="9" stroke-width="4"/>
              <circle cx="39" cy="-11" r="9" stroke-width="4"/>
            </g>
            <path class="projection" stroke="var(--fig-grid)" fill="none" stroke-dasharray="4 3"/>
            <path class="press" transform="rotate(90)" fill="var(--fig-blue)"/>
            <path class="pull" transform="rotate(180)" fill="var(--fig-orange)"/>
            <g class="motion" fill="none" stroke="var(--fig-red)" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
              <path d="M-60 17 H-103 M-93 9 L-105 17 -93 25"/>
              <path class="skid" d="M-20 8 H-50 M12 8 H-9" stroke-width="2"/>
            </g>
            <g class="rolling" fill="none" stroke="var(--fig-red)" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
              <path d="M-28 -18 A13 13 0 0 0 -50 -18 M-50 -18 l1 -6 M-50 -18 l6 -1"/>
              <path d="M50 -18 A13 13 0 0 0 28 -18 M28 -18 l1 -6 M28 -18 l6 -1"/>
            </g>
          </g>
        </g>
        <text x="263" y="62">Slope angle</text>
        <text x="263" y="83" class="angle" font-weight="650"/>
        <g fill="var(--fig-orange)">
          <text x="263" y="115">Downhill pull</text>
          <text x="263" y="136" class="downhill" font-weight="650"/>
        </g>
        <g fill="var(--fig-blue)">
          <text x="263" y="168">Into the road</text>
          <text x="263" y="189" class="normal" font-weight="650"/>
        </g>
        <text x="16" y="251">Downhill pull</text>
        <text x="404" y="251" class="required" font-weight="650" text-anchor="end"/>
        <rect x="16" y="258" width="388" height="9" rx="4" fill="var(--fig-grid)"/>
        <rect x="16" y="258" class="pull-bar" height="9" rx="4" fill="var(--fig-orange)"/>
        <text x="16" y="292" class="grip-label"/>
        <text x="404" y="292" class="available" font-weight="650" text-anchor="end"/>
        <rect x="16" y="299" width="388" height="9" rx="4" fill="var(--fig-grid)"/>
        <rect x="16" y="299" class="grip-bar" height="9" rx="4" fill="var(--fig-green)"/>
        <text x="16" y="333">Maximum braking force</text>
        <text x="404" y="333" class="brake-capacity" font-weight="650" text-anchor="end"/>
        <rect x="16" y="340" width="388" height="9" rx="4" fill="var(--fig-grid)"/>
        <rect x="16" y="340" class="brake-bar" height="9" rx="4" fill="var(--fig-blue)"/>
      </svg>
      <div class="w-controls">
        <label for="${id}-grade">Grade</label>
        <input id="${id}-grade" type="range" min="0" max="120" step="0.1" value="20">
        <output for="${id}-grade"></output>
        <label for="${id}-mass">Mass</label>
        <input id="${id}-mass" type="range" min="800" max="2300" step="50" value="1150">
        <output for="${id}-mass"></output>
        <label for="${id}-brake">Brake strength</label>
        <input id="${id}-brake" type="range" min="0" max="25000" step="100" value="2500">
        <output for="${id}-brake"></output>
        <label>Tyre</label><div class="slope-options tyre-options" role="group" aria-label="Tyre"></div>
        <label>Ground</label><div class="slope-options ground-options" role="group" aria-label="Ground"></div>
      </div>`;
    function find(selector) { return root.querySelector(selector); }
    var grade = find('#' + id + '-grade'), mass = find('#' + id + '-mass');
    var brake = find('#' + id + '-brake');
    var tyre = 'All-season', ground = 'Dry asphalt';
    function options(selector, names, selected, choose) {
      var group = find(selector);
      names.forEach(function (name) {
        var button = document.createElement('button');
        button.type = 'button';
        button.textContent = name;
        button.setAttribute('aria-pressed', String(name === selected));
        button.addEventListener('click', function () {
          group.querySelectorAll('button').forEach(function (b) { b.setAttribute('aria-pressed', String(b === button)); });
          choose(name);
          update();
        });
        group.appendChild(button);
      });
    }
    options('.tyre-options', Object.keys(tyres), tyre, function (name) { tyre = name; });
    options('.ground-options', Object.keys(grounds), ground, function (name) { ground = name; });

    function update() {
      var ratio = Number(grade.value) / 100;
      var angle = Math.atan(ratio) * 180 / Math.PI;
      var weight = Number(mass.value) * 9.81;
      var normal = weight / Math.hypot(1, ratio);
      var pull = normal * ratio;
      var fitted = tyres[tyre];
      var mu = 1.05 * grounds[ground] * fitted.dry * (fitted[ground] || 1);
      var capacity = normal * mu;
      var brakeCapacity = Number(brake.value);
      var state = holdingState(pull, capacity, brakeCapacity);
      var rolling = state === 'rolling', sliding = state === 'sliding';
      var moving = rolling || sliding || state === 'both';
      var limit = state.endsWith('-limit');
      var verdict = {
        still: 'Car stays still', rolling: 'Car rolls downhill', sliding: 'Car slides downhill',
        both: 'Both limits exceeded', 'brake-limit': 'At the brake limit',
        'grip-limit': 'At the grip limit', 'both-limit': 'At both limits'
      }[state];
      var statusColor = moving ? 'var(--fig-red)' : limit ? 'var(--fig-orange)' : 'var(--fig-green)';
      var maxForce = Math.max(pull, capacity, brakeCapacity, 1);

      find('output[for="' + grade.id + '"]').textContent = grade.value + ' %';
      find('output[for="' + mass.id + '"]').textContent = mass.value + ' kg';
      find('output[for="' + brake.id + '"]').textContent = (brakeCapacity / 1000).toFixed(1) + ' kN';
      find('.hill').setAttribute('transform', 'rotate(' + -angle + ')');
      find('.weight').setAttribute('d', 'M0 0 V' + SCALE * weight);
      find('.projection').setAttribute('d', 'M' + (-SCALE * pull) + ' 0 V' + SCALE * normal + ' H0');
      find('.press').setAttribute('d', arrow(normal));
      find('.pull').setAttribute('d', arrow(pull));
      find('.motion').setAttribute('visibility', moving ? 'visible' : 'hidden');
      find('.skid').setAttribute('visibility', sliding || state === 'both' ? 'visible' : 'hidden');
      find('.rolling').setAttribute('visibility', rolling ? 'visible' : 'hidden');
      find('.car').setAttribute('stroke', moving ? 'var(--fig-red)' : 'var(--fig-ink)');
      find('.verdict').textContent = verdict;
      find('.verdict').setAttribute('fill', statusColor);
      find('.angle').textContent = angle.toFixed(1) + '°';
      find('.downhill').textContent = force(pull);
      find('.normal').textContent = force(normal);
      find('.required').textContent = force(pull);
      find('.available').textContent = force(capacity);
      find('.grip-label').textContent = 'Available grip (μ = ' + mu.toFixed(3) + ')';
      find('.pull-bar').setAttribute('width', 388 * pull / maxForce);
      find('.pull-bar').setAttribute('fill', moving ? 'var(--fig-red)' : 'var(--fig-orange)');
      find('.grip-bar').setAttribute('width', 388 * capacity / maxForce);
      find('.brake-capacity').textContent = force(brakeCapacity);
      find('.brake-bar').setAttribute('width', 388 * brakeCapacity / maxForce);
      find('svg').setAttribute('aria-label', verdict + '. Downhill pull: ' + force(pull) +
        '. Available grip: ' + force(capacity) + '. Maximum braking force: ' + force(brakeCapacity) +
        '. Force into the road: ' + force(normal) + '.');
    }
    grade.addEventListener('input', update);
    mass.addEventListener('input', update);
    brake.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['holding-slope'] = make;
})();
