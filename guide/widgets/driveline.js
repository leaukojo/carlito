// A steady-speed illustration of a manual, rear-wheel-drive vehicle.
(function () {
  'use strict';

  var FINAL_DRIVE = 4;
  var CLUTCH_CAPACITY = 240; // N·m with full clamp
  var INPUT_LOAD = 0.04;    // N·m per gearbox input rpm, in gear
  var TURN_OFFSET = 0.34;   // A tight turn: half the rear track divided by the axle midpoint's turn radius
  var RPM_PER_ANIMATION_TURN = 2400;
  var VIEW_WIDTH = 680;
  var VIEW_HEIGHT = 420;
  var TAU = 2 * Math.PI;
  var UNIT = 54;
  var SLOPE_X = UNIT * Math.sqrt(3) / 2;
  var AXLE = 6.75, HUB = 0.83, TRACK = 2.47;
  var ENGINE_END = 0.63, CLUTCH_X = 1.64, GEARBOX_X = 2.91;
  var GEARBOX_END = GEARBOX_X + 1.32;
  var PARTS = [
    { name: 'Engine', rpm: 'engine', torque: 'clutchTorque', anchor: [-0.29, 0, 1.94],
      label: [59, 30], hit: [119, 84, 81, 74], shaft: [[ENGINE_END, 0, HUB], [CLUTCH_X, 0, HUB]] },
    { name: 'Clutch/Torque Converter', rpm: 'input', torque: 'clutchTorque',
      anchor: [CLUTCH_X + 0.14, 0, 1.39], label: [233, 44], hit: [202, 158, 29, 42],
      shaft: [[CLUTCH_X + 0.38, 0, HUB], [GEARBOX_X, 0, HUB]] },
    { name: 'Gearbox', rpm: 'prop', torque: 'propTorque',
      anchor: [GEARBOX_X + 0.58, 0, 1.45], label: [357, 111], hit: [288, 196, 50, 53] },
    { name: 'Propeller shaft', rpm: 'prop', torque: 'propTorque',
      anchor: [5.15, 0, 0.95], label: [253, 254], shaft: [[GEARBOX_END, 0, HUB], [6.13, 0, HUB]] },
    { name: 'Final drive + differential', rpm: 'carrier', torque: 'axleTorque',
      anchor: [AXLE, 0, 1.39], label: [553, 287], hit: [433, 277, 55, 50] },
    { name: 'Left half-shaft', rpm: 'left', torque: 'wheelTorque',
      anchor: [AXLE, 1.43, 0.98], label: [477, 361], shaft: [[AXLE, 0.74, HUB], [AXLE, 2.3, HUB]] },
    { name: 'Right half-shaft', rpm: 'right', torque: 'wheelTorque',
      anchor: [AXLE, -1.41, 0.98], label: [493, 165], shaft: [[AXLE, -2.3, HUB], [AXLE, -0.74, HUB]] },
    { name: 'Left rear wheel', rpm: 'left', torque: 'wheelTorque', hit: [320, 350, 51, 61] },
    { name: 'Right rear wheel', rpm: 'right', torque: 'wheelTorque', hit: [550, 215, 51, 57] }
  ];
  var widgetCount = 0;

  function calculate(engine, engagement, ratio, turn) {
    var load = ratio ? engine * INPUT_LOAD : 0;
    var torque = Math.min(load, engagement * CLUTCH_CAPACITY);
    var input = engagement === 0 ? 0 : ratio ? torque / INPUT_LOAD : engine;
    var prop = ratio ? input / ratio : 0;
    var carrier = prop / FINAL_DRIVE;
    var propTorque = torque * ratio;
    var axleTorque = propTorque * FINAL_DRIVE;

    return {
      engine: engine,
      input: input,
      prop: prop,
      carrier: carrier,
      left: carrier * (1 - turn * TURN_OFFSET),
      right: carrier * (1 + turn * TURN_OFFSET),
      turn: turn,
      clutchTorque: torque,
      propTorque: propTorque,
      axleTorque: axleTorque,
      wheelTorque: axleTorque / 2,
      clutchOpen: engagement === 0
    };
  }

  function make(root) {
    var id = 'driveline-' + ++widgetCount;
    root.innerHTML = `
      <div class="driveline-header"><strong>Rear-wheel drive (2WD)</strong><small>Hover or tap a part</small></div>
      <div class="driveline-figure" role="group" aria-label="Driveline parts">
        <canvas class="driveline-scene" width="${VIEW_WIDTH}" height="${VIEW_HEIGHT}" role="img"
          aria-label="Isometric rear-wheel-drive layout. The engine, clutch and gearbox drive a propeller shaft to the rear differential. A half-shaft runs from each side of the differential to its wheel."></canvas>
        <div class="driveline-popover" id="${id}-part" role="tooltip" hidden>
          <strong></strong><span></span>
        </div>
      </div>
      <div class="w-controls driveline-controls">
        <label for="${id}-engine">Engine speed</label>
        <input id="${id}-engine" type="range" min="800" max="6000" step="100" value="2400">
        <output for="${id}-engine" data-engine-value aria-live="off"></output>
        <label for="${id}-clutch">Clutch engagement</label>
        <input id="${id}-clutch" type="range" min="0" max="100" value="100">
        <output for="${id}-clutch" data-clutch-value aria-live="off"></output>
      </div>
      <fieldset class="driveline-picker">
        <legend>Gear ratio</legend>
        <div class="driveline-options driveline-gears">
          <label><input type="radio" name="${id}-gear" value="0">
            <span><b aria-hidden="true">N</b><small>Neutral</small></span></label>
          <label><input type="radio" name="${id}-gear" value="3.5">
            <span><b>1st</b><small>3.5:1</small></span></label>
          <label><input type="radio" name="${id}-gear" value="2" checked>
            <span><b>2nd</b><small>2:1</small></span></label>
          <label><input type="radio" name="${id}-gear" value="1">
            <span><b>3rd</b><small>1:1</small></span></label>
          <label><input type="radio" name="${id}-gear" value="0.8">
            <span><b>4th</b><small>0.8:1</small></span></label>
        </div>
      </fieldset>
      <fieldset class="driveline-picker">
        <legend>Path</legend>
        <div class="driveline-options driveline-path">
          <label><input type="radio" name="${id}-turn" value="1">
            <span><b aria-hidden="true">↰</b> Left turn</span></label>
          <label><input type="radio" name="${id}-turn" value="0" checked>
            <span><b aria-hidden="true">↑</b> Straight</span></label>
          <label><input type="radio" name="${id}-turn" value="-1">
            <span><b aria-hidden="true">↱</b> Right turn</span></label>
        </div>
      </fieldset>`;

    var engine = root.querySelector('#' + id + '-engine');
    var clutch = root.querySelector('#' + id + '-clutch');
    var pickers = root.querySelectorAll('.driveline-picker');
    var engineValue = root.querySelector('[data-engine-value]');
    var clutchValue = root.querySelector('[data-clutch-value]');
    var readout = partReadout(root.querySelector('.driveline-figure'));
    var motion = animateScene(root.querySelector('.driveline-scene'));

    function update() {
      var ratio = Number(root.querySelector('input[name="' + id + '-gear"]:checked').value);
      var corner = Number(root.querySelector('input[name="' + id + '-turn"]:checked').value);
      var result = calculate(engine.valueAsNumber, clutch.valueAsNumber / 100, ratio, corner);
      engineValue.value = whole(result.engine) + ' rpm';
      clutchValue.value = clutch.value + '%';
      engine.setAttribute('aria-valuetext', engineValue.value);
      clutch.setAttribute('aria-valuetext', clutchValue.value);

      readout(result);
      motion(result);
    }

    [engine, clutch].forEach(function (input) { input.addEventListener('input', update); });
    pickers.forEach(function (picker) { picker.addEventListener('change', update); });
    update();
  }

  // +x runs toward the rear of the vehicle, +y toward its left, and +z up.
  function project(point) {
    return [121 + (point[0] - point[1]) * SLOPE_X,
      147 + (point[0] + point[1]) * UNIT / 2 - point[2] * UNIT];
  }

  function partReadout(figure) {
    var canvas = figure.querySelector('canvas');
    var panel = figure.querySelector('.driveline-popover');
    var name = panel.querySelector('strong');
    var values = panel.querySelector('span');
    var hovered, focused, pinned, shown, hideTimer, result;
    var assemblies = PARTS.filter(function (part) { return part.hit; }).reverse();
    var labels = PARTS.map(function (part, index) {
      if (!part.label) return null;
      var label = document.createElement('button');
      label.className = 'driveline-tag';
      label.type = 'button';
      label.dataset.part = index;
      label.style.left = 100 * part.label[0] / VIEW_WIDTH + '%';
      label.style.top = 100 * part.label[1] / VIEW_HEIGHT + '%';
      label.textContent = part.name;
      figure.insertBefore(label, panel);
      return label;
    });

    function show() {
      var part = hovered || focused || pinned;
      if (part !== shown) {
        if (shown) {
          var old = labels[PARTS.indexOf(shown)];
          if (old) {
            old.removeAttribute('data-active');
            old.removeAttribute('aria-describedby');
          }
        }
        shown = part;
        if (part) {
          var label = labels[PARTS.indexOf(part)];
          if (label) {
            label.setAttribute('data-active', '');
            label.setAttribute('aria-describedby', panel.id);
          }
          var y = part.label ? part.label[1] : part.hit[1];
          panel.dataset.edge = y < VIEW_HEIGHT / 2 ? 'bottom' : 'top';
        }
      }
      panel.hidden = !part;
      if (!part || !result) return;
      name.textContent = part.name;
      values.textContent = whole(result[part.rpm]) + ' rpm / ' + whole(result[part.torque]) + ' N·m';
    }

    function partAt(event) {
      var label = event.target.closest('[data-part]');
      if (label) return PARTS[label.dataset.part];
      if (event.target !== canvas) return;
      var rect = canvas.getBoundingClientRect();
      var x = (event.clientX - rect.left) * VIEW_WIDTH / rect.width;
      var y = (event.clientY - rect.top) * VIEW_HEIGHT / rect.height;
      // Check the narrow shafts before the bounding ellipses of neighboring assemblies.
      return PARTS.find(function (part) {
        if (!part.shaft) return false;
        var a = project(part.shaft[0]), b = project(part.shaft[1]);
        var dx = b[0] - a[0], dy = b[1] - a[1];
        var t = ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy);
        return t >= 0 && t <= 1 && Math.hypot(x - a[0] - t * dx, y - a[1] - t * dy) <= 12;
      }) || assemblies.find(function (part) {
        var hit = part.hit;
        return Math.hypot((x - hit[0]) / hit[2], (y - hit[1]) / hit[3]) <= 1;
      });
    }

    function leave() {
      clearTimeout(hideTimer);
      hideTimer = setTimeout(function () {
        hovered = undefined;
        canvas.style.cursor = '';
        show();
      }, 200);
    }

    figure.addEventListener('pointermove', function (event) {
      if (event.pointerType === 'touch') return;
      clearTimeout(hideTimer);
      if (panel.contains(event.target)) return;
      var part = partAt(event);
      canvas.style.cursor = part ? 'pointer' : '';
      if (part) {
        hovered = part;
        show();
      } else {
        leave();
      }
    });
    figure.addEventListener('pointerleave', leave);
    figure.addEventListener('focusin', function (event) {
      if (!event.target.matches(':focus-visible')) return;
      focused = PARTS[event.target.dataset.part];
      hovered = undefined;
      show();
    });
    figure.addEventListener('focusout', function () { focused = undefined; show(); });
    figure.addEventListener('click', function (event) {
      if (panel.contains(event.target)) return;
      var picked = partAt(event);
      pinned = picked === pinned ? undefined : picked;
      if (!pinned) hovered = focused = undefined;
      show();
    });
    figure.parentElement.addEventListener('keydown', function (event) {
      if (event.key !== 'Escape' || panel.hidden) return;
      hovered = focused = pinned = undefined;
      show();
    });

    return function (state) { result = state; show(); };
  }

  function animateScene(canvas) {
    var context = canvas.getContext('2d');
    if (!context) return function () {};
    var paint = scenePainter(context);
    var phase = { engine: 0, input: 0, prop: 0, left: 0, right: 0 };
    var parts = Object.keys(phase);
    var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
    var result, previous, frame;

    function draw(now) {
      if (!canvas.isConnected) return;
      var elapsed = previous === undefined ? 0 : Math.min((now - previous) / 1000, 0.05);
      previous = now;
      var rate = elapsed * (reducedMotion.matches ? 0.25 : 1) * TAU / RPM_PER_ANIMATION_TURN;
      parts.forEach(function (part) { phase[part] = (phase[part] + result[part] * rate) % TAU; });

      var cssWidth = canvas.clientWidth;
      if (cssWidth > 0) {
        var width = Math.round(cssWidth * Math.min(window.devicePixelRatio || 1, 2));
        var height = Math.round(width * VIEW_HEIGHT / VIEW_WIDTH);
        if (canvas.width !== width || canvas.height !== height) {
          canvas.width = width;
          canvas.height = height;
        }
        context.setTransform(width / VIEW_WIDTH, 0, 0, height / VIEW_HEIGHT, 0, 0);
        paint(result, phase, cssWidth);
      }
      frame = requestAnimationFrame(draw);
    }

    return function (values) {
      result = values;
      if (frame === undefined) frame = requestAnimationFrame(draw);
    };
  }

  function scenePainter(ctx) {
    var OUTLINE = '#071521';
    var BLOCK = ['#7398b5', '#304f67', '#496c88'];
    var COVER = ['#a2bdce', '#4c6c84', '#698ca5'];
    var GEARBOX = ['#a8b6c4', '#425a6d', '#6a8193'];
    var STEEL = { light: '#a1b8c7', shade: '#496c81', cap: '#7292a7', stripe: '#d9e7ed' };
    var COPPER = { light: '#d7a366', shade: '#8c563b', cap: '#b97a4a', stripe: '#ffe2ac' };
    var CAST = { light: '#819cae', shade: '#394e61', cap: '#5f788a' };
    var SHAFT = { light: '#51b1b9', shade: '#285e71', cap: '#509da8' };
    var BAND = { light: '#334858', shade: '#192e3d', cap: '#435d6e' };
    var MARKS = ['#fff1aa', '#77f5ec', '#edf7ff'];
    var TYRE = { light: '#303f4f', shade: '#1c2a38', cap: '#263543', tread: '#101b28' };

    function path(points) {
      ctx.beginPath();
      points.forEach(function (point, index) {
        var screen = project(point);
        if (index === 0) ctx.moveTo(screen[0], screen[1]);
        else ctx.lineTo(screen[0], screen[1]);
      });
    }

    function face(points, fill, stroke) {
      path(points);
      ctx.closePath();
      ctx.fillStyle = fill;
      ctx.fill();
      if (stroke) {
        ctx.strokeStyle = stroke;
        ctx.stroke();
      }
    }

    function block(x0, x1, y0, y1, z0, z1, colors) {
      face([[x1, y0, z0], [x1, y1, z0], [x1, y1, z1], [x1, y0, z1]], colors[1], OUTLINE);
      face([[x0, y1, z0], [x1, y1, z0], [x1, y1, z1], [x0, y1, z1]], colors[2], OUTLINE);
      face([[x0, y0, z1], [x1, y0, z1], [x1, y1, z1], [x0, y1, z1]], colors[0], OUTLINE);
    }

    function ringPoint(axis, length, center, radius, angle) {
      var width = center + radius * Math.cos(angle);
      var height = HUB + radius * Math.sin(angle);
      return axis === 'x' ? [length, width, height] : [width, length, height];
    }

    function cylinder(axis, start, end, center, radius, angle, metal, endRadius) {
      var segments = 20;
      var step = TAU / segments;
      endRadius = endRadius || radius;

      var cap = [];
      for (var i = 0; i < segments; i++) {
        var a = angle + i * step;
        var b = a + step;
        var midpoint = a + step / 2;
        var endA = ringPoint(axis, end, center, endRadius, a);
        cap.push(endA);
        // Draw the half of the cylinder that faces the camera.
        if (Math.cos(midpoint) + Math.sin(midpoint) > 0) {
          var color = Math.sin(midpoint) > 0.25 ? metal.light : metal.shade;
          if ((i === 0 || i === segments / 2) && metal.stripe) color = metal.stripe;
          face([ringPoint(axis, start, center, radius, a), endA,
            ringPoint(axis, end, center, endRadius, b), ringPoint(axis, start, center, radius, b)], color, metal.tread);
        }
      }
      face(cap, metal.cap, OUTLINE);
    }

    function shaft(axis, start, end, center, radius, angle, driving) {
      cylinder(axis, start, end, center, radius, 0, driving ? SHAFT : CAST);
      var length = end - start;
      [0.27, 0.72].forEach(function (position) {
        var from = start + length * position - 0.095;
        var to = from + 0.19;
        var outer = radius + 0.028;
        cylinder(axis, from, to, center, outer, 0, BAND);
        MARKS.forEach(function (color, index) {
          var first = angle + index * TAU / MARKS.length - 0.36;
          var last = first + 0.72;
          // Clip the painted marks to the half of the cylinder facing the camera.
          var visibleStart = -Math.PI / 4 + Math.round((first - Math.PI / 4) / TAU) * TAU;
          var a = Math.max(first, visibleStart);
          var b = Math.min(last, visibleStart + Math.PI);
          if (b <= a) return;
          face([ringPoint(axis, from, center, outer, a), ringPoint(axis, to, center, outer, a),
            ringPoint(axis, to, center, outer, b), ringPoint(axis, from, center, outer, b)], color);
        });
      });
    }

    function differentialHousing() {
      cylinder('x', 6.11, 6.58, 0, 0.25, 0, CAST, 0.35);
      cylinder('y', -0.74, -0.36, AXLE, 0.26, 0, CAST, 0.52);
      cylinder('y', -0.36, 0.34, AXLE, 0.52, 0, CAST, 0.56);
      cylinder('y', 0.34, 0.42, AXLE, 0.58, 0, BAND);
      cylinder('y', 0.42, 0.72, AXLE, 0.49, 0, CAST, 0.28);
      cylinder('y', 0.70, 0.80, AXLE, 0.28, 0, BAND);
      for (var i = 0; i < 8; i++) {
        var bolt = project(ringPoint('y', 0.422, AXLE, 0.535, i * TAU / 8));
        ctx.beginPath();
        ctx.arc(bolt[0], bolt[1], 2.15, 0, TAU);
        ctx.fillStyle = '#adc5d4';
        ctx.fill();
        ctx.strokeStyle = OUTLINE;
        ctx.stroke();
      }
    }

    function wheel(y, angle, turnColor) {
      cylinder('y', y - 0.23, y + 0.23, AXLE, 0.82, angle, TYRE);
      cylinder('y', y + 0.23, y + 0.25, AXLE, 0.54, angle, STEEL);
      var hub = [AXLE, y + 0.255, HUB];
      for (var i = 0; i < 5; i++) {
        var a = angle + i * TAU / 5;
        path([hub, [AXLE + 0.46 * Math.cos(a), hub[1], HUB + 0.46 * Math.sin(a)]]);
        ctx.strokeStyle = i === 0 ? turnColor || '#fff1aa' : OUTLINE;
        ctx.lineWidth = i === 0 ? 5 : 3.5;
        ctx.stroke();
      }
      ctx.lineWidth = 1;
      cylinder('y', y + 0.25, y + 0.30, AXLE, 0.18, angle, STEEL);
      if (turnColor) wheelArrow(y + 0.26, angle, turnColor);
    }

    function wheelArrow(y, angle, color) {
      var points = [];
      for (var i = 0; i <= 8; i++) {
        points.push(ringPoint('y', y, AXLE, 0.66, angle - 1.8 + i * 0.2));
      }
      path(points);
      ctx.strokeStyle = color;
      ctx.lineWidth = 4;
      ctx.stroke();
      face([ringPoint('y', y, AXLE, 0.66, angle + 0.10),
        ringPoint('y', y, AXLE, 0.76, angle - 0.32),
        ringPoint('y', y, AXLE, 0.56, angle - 0.32)], color);
      ctx.lineWidth = 1;
    }

    function leader(part) {
      var anchor = project(part.anchor);
      ctx.beginPath();
      ctx.moveTo(anchor[0], anchor[1]);
      ctx.lineTo(part.label[0], part.label[1]);
      ctx.strokeStyle = '#91afc2';
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(anchor[0], anchor[1], 2.6, 0, TAU);
      ctx.fillStyle = '#c3edf4';
      ctx.fill();
    }

    function forwardArrow(width, turn) {
      var points = [];
      for (var i = 0; i <= 8; i++) {
        var t = i / 8;
        points.push([2.3 - 2.15 * t, 1.48 + turn * 0.85 * t * t, 0]);
      }
      path(points);
      var color = turn ? '#c2dce8' : '#9bb9cb';
      ctx.strokeStyle = color;
      ctx.lineWidth = 2;
      ctx.stroke();
      var tip = points[8], tail = points[7];
      var wing = (tip[1] - tail[1]) * 0.7;
      face([tip, [tail[0] - wing, tail[1] - 0.19, 0], [tail[0] + wing, tail[1] + 0.19, 0]], color);
      ctx.lineWidth = 1;
      var label = project([1.35, 1.76, 0]);
      var font = Math.max(14, 9 * VIEW_WIDTH / width);
      ctx.font = '600 ' + font + 'px system-ui, sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'top';
      ctx.fillStyle = '#c2d5e2';
      ctx.fillText(turn === 0 ? 'Forward' : turn > 0 ? 'Left turn' : 'Right turn', label[0], label[1] + 7);
    }

    function trackGrid() {
      ctx.strokeStyle = '#263b4a';
      for (var x = -1; x <= 8; x++) {
        path([[x, -3.05, 0], [x, 3.05, 0]]);
        ctx.stroke();
      }
      for (var y = -3; y <= 3; y++) {
        path([[-1, y, 0], [8, y, 0]]);
        ctx.stroke();
      }
    }

    return function paint(result, phase, width) {
      var background = ctx.createLinearGradient(0, 0, 0, VIEW_HEIGHT);
      background.addColorStop(0, '#142a3a');
      background.addColorStop(1, '#0b1722');
      ctx.fillStyle = background;
      ctx.fillRect(0, 0, VIEW_WIDTH, VIEW_HEIGHT);
      ctx.lineJoin = 'round';
      ctx.lineWidth = 1;
      trackGrid();
      forwardArrow(width, result.turn);

      block(-0.97, ENGINE_END, -0.66, 0.66, 0.47, 1.44, BLOCK);
      block(-0.82, 0.51, -0.60, 0.60, 1.44, 1.77, COVER);
      block(-0.59, 0.41, -0.34, 0.34, 1.77, 1.94, BLOCK);
      for (var rib = -0.72; rib < 0.5; rib += 0.28) {
        block(rib, rib + 0.07, 0.65, 0.75, 0.57, 1.30, COVER);
      }

      // The two short shafts are drawn longer to expose each side of the clutch.
      var clutchOutput = CLUTCH_X + 0.38 + (result.clutchOpen ? 0.14 : 0);
      var driving = result.prop > 0;
      shaft('x', ENGINE_END, CLUTCH_X, 0, 0.15, phase.engine, true);
      cylinder('x', CLUTCH_X, CLUTCH_X + 0.14, 0, 0.58, phase.engine, COPPER);
      cylinder('x', clutchOutput - 0.19, clutchOutput, 0, 0.48, phase.input, COPPER);
      shaft('x', clutchOutput, GEARBOX_X, 0, 0.15, phase.input, result.input > 0);

      block(GEARBOX_X, GEARBOX_X + 0.97, -0.59, 0.59, 0.42, 1.32, GEARBOX);
      block(GEARBOX_X + 0.97, GEARBOX_END, -0.42, 0.42, 0.50, 1.16, GEARBOX);
      block(GEARBOX_X + 0.22, GEARBOX_X + 0.79, -0.43, 0.43, 1.32, 1.44, COVER);
      for (var flange = GEARBOX_X; flange < GEARBOX_X + 0.9; flange += 0.30) {
        block(flange, flange + 0.06, 0.58, 0.66, 0.51, 1.27, COVER);
      }

      // The wheel angle advances from +x (rearward) toward +z (up).
      // The bottom of each tyre then moves rearward as the vehicle rolls forward.
      var inside = '#8de8f1', outside = '#ffd680';
      var turning = driving && result.turn !== 0;
      var leftArrow = result.turn > 0 ? inside : outside;
      var rightArrow = result.turn > 0 ? outside : inside;
      wheel(-TRACK, phase.right, turning && rightArrow);
      var outputFlangeEnd = GEARBOX_END + 0.23;
      cylinder('x', GEARBOX_END, outputFlangeEnd, 0, 0.21, phase.prop, STEEL);
      shaft('x', outputFlangeEnd, 6.13, 0, 0.145, phase.prop, driving);
      cylinder('x', 5.89, 6.13, 0, 0.21, phase.prop, STEEL);
      shaft('y', -TRACK + 0.21, -0.66, AXLE, 0.13, phase.right, driving);
      differentialHousing();
      shaft('y', 0.77, TRACK - 0.21, AXLE, 0.13, phase.left, driving);
      wheel(TRACK, phase.left, turning && leftArrow);

      PARTS.filter(function (part) { return part.label; }).forEach(leader);
    };
  }

  function whole(value) {
    return Math.round(value).toLocaleString('en');
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.driveline = make;
})();
