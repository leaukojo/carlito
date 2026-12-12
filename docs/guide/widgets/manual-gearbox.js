// Illustrative two-speed constant-mesh gearbox. Tooth counts and speed are teaching values.
(function () {
  'use strict';

  var SHAFT_GAP = 72;
  var INPUT_SPEED = 96; // degrees per second
  var GEAR_PAIRS = [
    { x: 115, input: 16, output: 32 },
    { x: 255, input: 24, output: 24 }
  ];
  var COLLAR_POSITION = [128, 185, 242];
  var GEARS = ['First', 'Neutral', 'Second'];
  var VIEWS = {
    side: { origin: [40, 64], x: [1, 0], y: [0, 1.13], z: [0.36, 0] },
    isometric: { origin: [57, 36], x: [0.943, 0.544], y: [-0.943, 0.544], z: [0, -1.089] }
  };
  var widgetCount = 0;

  function project(view, x, y, z) {
    return view.origin.map(function (axis, i) {
      return Math.round(axis + x * view.x[i] + y * view.y[i] + z * view.z[i]);
    });
  }

  function faceTransform(view, x, y) {
    var center = project(view, x, y, 0);
    return `matrix(${view.y.join(' ')} ${view.z.join(' ')} ${center.join(' ')})`;
  }

  function gearOutline(teeth) {
    var points = [];
    for (var tooth = 0; tooth < teeth; tooth++) {
      [-0.5, -0.23, -0.12, 0.12, 0.23].forEach(function (offset, edge) {
        var angle = (tooth + offset) * 2 * Math.PI / teeth;
        var radius = 1.5 * teeth + (edge === 2 || edge === 3 ? 1.6 : -1.8);
        points.push([Math.cos(angle) * radius, Math.sin(angle) * radius].map(function (component) {
          return component.toFixed(2);
        }).join(','));
      });
    }
    return points.join(' ');
  }

  function drawGear(x, y, teeth, name, free) {
    var outline = gearOutline(teeth);
    var radius = 1.5 * teeth;
    var stroke = 'var(--fig-ink)';
    return `
      <g data-face-x="${x - 7}" data-face-y="${y}">
        <g data-rotation="${name}">
          <polygon points="${outline}" fill="var(--fig-grid)" stroke="${stroke}" stroke-width="1.1"/>
        </g>
      </g>
      <g data-face-x="${x}" data-face-y="${y}">
        <g data-rotation="${name}">
          <polygon data-gear="${name}" points="${outline}" fill="var(--fig-fill)" stroke="${stroke}" stroke-width="1.4"${free ? ' stroke-dasharray="3 2"' : ''}/>
          <path d="M10 0H${radius - 6}" stroke="${stroke}" stroke-width="2.8" stroke-linecap="round"/>
          <circle cx="${-radius + 7}" r="2.5" fill="${stroke}"/>
        </g>
        <circle r="7" fill="var(--fig-grid)" stroke="${stroke}" stroke-width="1.5"/>
        <circle r="${free ? 3.4 : 6}" fill="${stroke}"/>
      </g>`;
  }

  function make(root) {
    var id = 'manual-gearbox-' + ++widgetCount;
    root.innerHTML = `
      <div class="coupling-controls">
        <div class="coupling-controls" role="group" aria-label="Gearbox view">
          <button type="button" data-view="side" aria-pressed="true">Side</button>
          <button type="button" data-view="isometric" aria-pressed="false">Isometric</button>
        </div>
        <button type="button" data-play></button>
      </div>
      <svg data-diagram viewBox="0 0 420 270" aria-hidden="true" focusable="false">
        <defs>
          <marker id="${id}-arrow" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto">
            <path d="M0 0L6 3L0 6Z" fill="var(--fig-orange)"/>
          </marker>
        </defs>
        <g fill="none" stroke="var(--fig-ink)" stroke-width="5" stroke-linecap="round">
          <path data-input-shaft/><path data-output-shaft/>
        </g>
        <g data-face-x="40" data-face-y="0"><circle r="16" fill="var(--fig-grid)" stroke="var(--fig-ink)" stroke-width="2"/></g>
        <g data-face-x="48" data-face-y="0"><circle r="16" fill="var(--fig-fill)" stroke="var(--fig-ink)" stroke-width="2"/></g>
        ${GEAR_PAIRS.map(function (pair, i) {
          return drawGear(pair.x, 0, pair.input, 'fixed' + i, false) +
            drawGear(pair.x, SHAFT_GAP, pair.output, 'loose' + i, true);
        }).join('')}
        <path data-collar-body stroke="var(--fig-blue)" stroke-width="15" stroke-linecap="round"/>
        <g data-collar-face>
          <circle r="13" fill="var(--fig-blue)" stroke="var(--fig-fill)" stroke-width="1.5"/>
          <g data-rotation="collar">
            <path d="M4 0H10" stroke="var(--bg)" stroke-width="2.8" stroke-linecap="round"/>
            <circle cx="-8" r="1.8" fill="var(--bg)"/>
          </g>
        </g>
        <path data-drive fill="none" stroke="var(--fig-orange)" stroke-width="3.5" stroke-linejoin="round"
          marker-end="url(#${id}-arrow)" />
        <g fill="var(--fig-ink)" font-size="15">
          <text data-label="engine">Engine</text>
          <text data-label="first" text-anchor="middle">1st pair</text>
          <text data-label="second" text-anchor="middle">2nd pair</text>
          <text data-label="wheels">To wheels</text>
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}-collar">Slide the collar</label>
        <input id="${id}-collar" type="range" min="0" max="2" step="1" value="2">
        <output for="${id}-collar"></output>
      </div>
      <div class="w-readout" aria-live="polite">
        <strong data-state></strong> <span data-explanation></span>
      </div>`;

    var svg = root.querySelector('[data-diagram]');
    var viewButtons = Array.from(root.querySelectorAll('[data-view]'));
    var play = root.querySelector('[data-play]');
    var slider = root.querySelector('input');
    var collarValue = root.querySelector('output');
    var state = root.querySelector('[data-state]');
    var explanation = root.querySelector('[data-explanation]');
    var inputShaft = svg.querySelector('[data-input-shaft]');
    var outputShaft = svg.querySelector('[data-output-shaft]');
    var collarBody = svg.querySelector('[data-collar-body]');
    var collarFace = svg.querySelector('[data-collar-face]');
    var drive = svg.querySelector('[data-drive]');
    var outputGears = GEAR_PAIRS.map(function (pair, i) {
      return svg.querySelector('[data-gear="loose' + i + '"]');
    });
    var faces = Array.from(svg.querySelectorAll('[data-face-x]'));
    var rotors = Array.from(svg.querySelectorAll('[data-rotation]'));
    var labels = {
      engine: svg.querySelector('[data-label="engine"]'),
      first: svg.querySelector('[data-label="first"]'),
      second: svg.querySelector('[data-label="second"]'),
      wheels: svg.querySelector('[data-label="wheels"]')
    };
    var motionPreference = window.matchMedia('(prefers-reduced-motion: reduce)');
    var view = VIEWS.side;
    var angles = {
      fixed0: 0, fixed1: 0,
      loose0: 180 / GEAR_PAIRS[0].output - 180,
      loose1: 180 / GEAR_PAIRS[1].output - 180,
      collar: 28
    };
    var playing = !motionPreference.matches;
    var visible = !('IntersectionObserver' in window);
    var frame = null;
    var previousTime = null;
    var slot = 2;

    function line(points) {
      return 'M' + points.map(function (point) {
        return project(view, point[0], point[1], point[2] || 0).join(' ');
      }).join('L');
    }

    function locate(label, x, y, z, dx, dy) {
      var position = project(view, x, y, z);
      label.setAttribute('x', position[0] + dx);
      label.setAttribute('y', position[1] + dy);
    }

    function selectedPair() {
      return slot === 1 ? null : GEAR_PAIRS[slot / 2];
    }

    function positionParts() {
      var collar = COLLAR_POSITION[slot];
      var pair = selectedPair();
      var isSide = view === VIEWS.side;
      svg.setAttribute('viewBox', isSide ? '0 0 420 215' : '0 0 420 298');
      inputShaft.setAttribute('d', line([[8, 0], [295, 0]]));
      outputShaft.setAttribute('d', line([[67, SHAFT_GAP], [351, SHAFT_GAP]]));
      faces.forEach(function (face) {
        face.setAttribute('transform', faceTransform(view, Number(face.dataset.faceX), Number(face.dataset.faceY)));
      });
      collarFace.setAttribute('transform', faceTransform(view, collar + 7, SHAFT_GAP));
      collarBody.setAttribute('d', line([[collar - 9, SHAFT_GAP], [collar + 6, SHAFT_GAP]]));
      drive.setAttribute('display', pair ? 'inline' : 'none');
      if (pair) {
        drive.setAttribute('d', line([[8, 0], [pair.x, 0], [pair.x, SHAFT_GAP], [350, SHAFT_GAP]]));
      }
      outputGears.forEach(function (gear, i) {
        var engaged = pair === GEAR_PAIRS[i];
        gear.setAttribute('stroke-dasharray', engaged ? 'none' : '3 2');
        gear.setAttribute('stroke', engaged ? 'var(--fig-orange)' : 'var(--fig-ink)');
      });
      locate(labels.engine, 0, 0, 0, -13, -22);
      locate(labels.first, GEAR_PAIRS[0].x, 0, 0, 4, isSide ? -39 : -43);
      locate(labels.second, GEAR_PAIRS[1].x, 0, 0, 4, isSide ? -52 : -58);
      locate(labels.wheels, 350, SHAFT_GAP, 0, isSide ? -54 : -23, isSide ? 26 : 21);
    }

    function updateCollar() {
      slot = slider.valueAsNumber;
      var label = GEARS[slot];
      collarValue.textContent = label;
      slider.setAttribute('aria-valuetext', label);
      state.textContent = label + (slot === 1 ? '.' : ' gear.');
      explanation.textContent = slot === 1
        ? 'Both dashed gears spin freely. The engine drives as far as the loose gears.'
        : 'The blue collar locks this gear to the wheel shaft. Follow the orange drive path. The dashed gear keeps spinning freely.';
      positionParts();
    }

    function drawMotion() {
      rotors.forEach(function (rotor) {
        rotor.setAttribute('transform', 'rotate(' + angles[rotor.dataset.rotation] + ')');
      });
    }

    function step(now) {
      frame = null;
      if (!root.isConnected || !playing || !visible) return;
      var turn = previousTime === null ? 0 : Math.min((now - previousTime) / 1000, 0.05) * INPUT_SPEED;
      previousTime = now;
      var pair = selectedPair();
      angles.fixed0 = (angles.fixed0 + turn) % 360;
      angles.fixed1 = angles.fixed0;
      GEAR_PAIRS.forEach(function (gears, i) {
        angles['loose' + i] = (angles['loose' + i] - turn * gears.input / gears.output) % 360;
      });
      if (pair) angles.collar = (angles.collar - turn * pair.input / pair.output) % 360;
      drawMotion();
      frame = requestAnimationFrame(step);
    }

    function updatePlay() {
      play.textContent = playing ? 'Pause' : 'Play';
      if (frame !== null) cancelAnimationFrame(frame);
      frame = null;
      previousTime = null;
      if (playing && visible) frame = requestAnimationFrame(step);
    }

    viewButtons.forEach(function (button) {
      button.addEventListener('click', function () {
        view = VIEWS[button.dataset.view];
        viewButtons.forEach(function (other) {
          other.setAttribute('aria-pressed', String(button === other));
        });
        positionParts();
      });
    });
    slider.addEventListener('input', updateCollar);
    play.addEventListener('click', function () {
      playing = !playing;
      updatePlay();
    });
    if ('IntersectionObserver' in window) {
      var observer = new IntersectionObserver(function (entries) {
        if (!root.isConnected) {
          observer.disconnect();
          return;
        }
        visible = entries[entries.length - 1].isIntersecting;
        updatePlay();
      });
      observer.observe(svg);
    }
    drawMotion();
    updateCollar();
    updatePlay();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['manual-gearbox'] = make;
})();
