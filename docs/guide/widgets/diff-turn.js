// Compare driven-wheel speeds on the same turn with an open differential or a solid axle.
// Plain JS and SVG, no libraries.
// Figures, all read from the simulator's specs (GroundDriveSpec.wheel_positions: x is half the
// track, z the axle's place; max_steer_deg; driven_front / driven_rear; wheel_radius):
//   sedan_spec.tres          front and rear x 0.63, z -0.822 and 0.762 (wheelbase 1.584 m);
//                            max_steer_deg 38; front-wheel drive; wheel_radius 0.36
// A wheel's free-rolling speed = rear axle midpoint speed x wheel path radius / turn radius.
// The solid axle comparison holds the path fixed and sets both driven wheels to their mean
// free-rolling speed. This illustrates scrub, without solving for tyre forces or a new path.
// The tightest radius keeps the inner front wheel within max_steer_deg.
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var CAR = { L: 1.584, tf: 1.26, tr: 1.26, radius: 0.36, maxSteer: 38 };
  var R_MAX = 40;
  var CX = 300, RY = 187; // the middle of the rear axle, in viewBox units
  // ViewBox units per metre. The turning centre stays in view up to about 9 m.
  var SCALE = 32;

  function el(name, attrs, parent) {
    var e = document.createElementNS(NS, name);
    for (var k in attrs) e.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(e);
    return e;
  }
  function text(parent, x, y, str, extra) {
    var t = el('text', Object.assign({ x: x, y: y, 'font-size': 19, fill: 'var(--fig-muted)' }, extra || {}), parent);
    t.textContent = str;
    return t;
  }
  function minRadius(v) {
    var r = v.L / Math.tan(v.maxSteer * Math.PI / 180) + v.tf / 2;
    return Math.ceil(r * 2) / 2;
  }
  function one(n) { return (Math.round(n * 10) / 10).toFixed(1); }

  function make(root) {
    root.innerHTML = '';

    var svg = el('svg', { viewBox: '0 0 420 250', role: 'img' }, root);
    var clipId = 'dtc' + Math.random().toString(36).slice(2, 8);
    var defs = el('defs', {}, svg);
    var clip = el('clipPath', { id: clipId }, defs);
    el('rect', { x: 0, y: 0, width: 420, height: 250 }, clip);
    var layer = el('g', { 'clip-path': 'url(#' + clipId + ')' }, svg);

    var key = document.createElement('div');
    key.className = 'axle-path-key';
    root.appendChild(key);

    var uid = 'dt' + Math.random().toString(36).slice(2, 8);
    var controls = document.createElement('div');
    controls.className = 'w-controls';
    controls.innerHTML =
      '<label for="' + uid + '-r">Turn radius</label><input id="' + uid + '-r" type="range" step="0.5">' +
      '<output for="' + uid + '-r"></output>' +
      '<label for="' + uid + '-v">Speed</label><input id="' + uid + '-v" type="range" min="5" max="40" step="1" value="20">' +
      '<output for="' + uid + '-v"></output>' +
      '<div class="hst-controls axle-modes"><div role="group" aria-label="Driven axle">' +
      '<button type="button" value="open">With differential</button>' +
      '<button type="button" value="solid">Without differential</button></div></div>';
    root.appendChild(controls);
    var rIn = controls.querySelectorAll('input')[0];
    var vIn = controls.querySelectorAll('input')[1];
    var modes = controls.querySelectorAll('button');
    var solid = false;
    var outs = controls.querySelectorAll('output');

    var readout = document.createElement('div');
    readout.className = 'w-readout';
    readout.setAttribute('aria-live', 'polite');
    root.appendChild(readout);

    var v = CAR;
    function draw() {
      var R = parseFloat(rIn.value);
      var kmh = parseFloat(vIn.value);
      modes.forEach(function (button) { button.setAttribute('aria-pressed', (button.value === 'solid') === solid); });
      var s = SCALE;
      var FY = RY - v.L * s;     // the front axle's line
      var cx = CX - R * s;       // the turning centre, on the rear axle's line
      while (layer.firstChild) layer.removeChild(layer.firstChild);

      // Each wheel: [x, y (viewBox), radius of its circle (m), inner?, front?]
      var wheels = [
        [CX - v.tr / 2 * s, RY, R - v.tr / 2, true, false],
        [CX + v.tr / 2 * s, RY, R + v.tr / 2, false, false],
        [CX - v.tf / 2 * s, FY, Math.sqrt(Math.pow(R - v.tf / 2, 2) + v.L * v.L), true, true],
        [CX + v.tf / 2 * s, FY, Math.sqrt(Math.pow(R + v.tf / 2, 2) + v.L * v.L), false, true]
      ];
      var firstDriven = 2; // The saloon drives the front wheels.
      var rolling = wheels.slice(firstDriven, firstDriven + 2).map(function (w) { return kmh * w[2] / R; });
      var lockedSpeed = (rolling[0] + rolling[1]) / 2;
      var speeds = solid ? [lockedSpeed, lockedSpeed] : rolling;
      svg.setAttribute('aria-label', solid
        ? 'Vehicle turning left with a solid driven axle. The left tyre scrubs backwards and the right tyre scrubs forwards at the contact patch.'
        : 'Vehicle turning left. The driven wheels roll at different speeds with a differential.');
      wheels.forEach(function (w) {
        el('circle', { cx: cx, cy: RY, r: w[2] * s, fill: 'none',
          stroke: w[3] ? 'var(--fig-blue)' : 'var(--fig-orange)', 'stroke-width': 2,
          'stroke-dasharray': w[4] ? '6 4' : 'none' }, layer);
      });
      // Lines from the turning centre to each wheel, then the body and the wheels.
      var centreSeen = cx > 8;
      if (centreSeen) {
        wheels.forEach(function (w) {
          el('line', { x1: cx, y1: RY, x2: w[0], y2: w[1], stroke: 'var(--fig-muted)', 'stroke-width': 1, 'stroke-dasharray': '2 3' }, layer);
        });
      }
      var bw = Math.max(v.tf, v.tr) * s + 6;
      el('rect', { x: CX - bw / 2, y: FY - 0.75 * s, width: bw, height: v.L * s + 1.5 * s, rx: 8,
        fill: 'var(--fig-fill)', stroke: 'var(--fig-muted)', 'stroke-width': 1.5 }, layer);
      var left = wheels[firstDriven];
      var right = wheels[firstDriven + 1];
      el('path', { d: 'M' + left[0] + ' ' + left[1] + 'H' + right[0],
        stroke: 'var(--fig-ink)', 'stroke-width': 3 }, layer);
      if (!solid) {
        el('circle', { cx: CX, cy: left[1], r: 5, fill: 'var(--fig-fill)', stroke: 'var(--fig-ink)', 'stroke-width': 2 }, layer);
      }
      wheels.forEach(function (w, i) {
        var rad = v.radius;
        var len = 2 * rad * s, wid = Math.max(6, 0.32 * rad * s);
        var driven = i === firstDriven || i === firstDriven + 1;
        var g = el('g', { transform: 'translate(' + w[0] + ' ' + w[1] + ')' }, layer);
        if (w[4]) {
          var steer = Math.atan(v.L / (w[3] ? R - v.tf / 2 : R + v.tf / 2)) * 180 / Math.PI;
          g.setAttribute('transform', 'translate(' + w[0] + ' ' + w[1] + ') rotate(' + (-steer) + ')');
        }
        el('rect', { x: -wid / 2, y: -len / 2, width: wid, height: len, rx: 2,
          fill: driven ? 'var(--fig-ink)' : 'var(--surface)', stroke: 'var(--fig-ink)', 'stroke-width': 1.5 }, g);
        if (solid && driven) {
          // Contact-patch motion relative to the road is opposite the tread speed error.
          var slip = rolling[i - firstDriven] - lockedSpeed;
          var length = Math.min(36, 9 + Math.abs(slip) * 4);
          var x = (w[3] ? -1 : 1) * (wid / 2 + 9);
          var y = -Math.sign(slip) * length / 2;
          el('path', { d: 'M' + x + ' ' + (-y) + 'V' + y + 'm-3.5 ' + (Math.sign(slip) * 5) +
            'l3.5 ' + (-Math.sign(slip) * 5) + 'l3.5 ' + (Math.sign(slip) * 5),
            fill: 'none', stroke: 'var(--fig-ink)', 'stroke-width': 2.5, 'stroke-linecap': 'round' }, g);
        }
      });
      if (centreSeen) {
        el('circle', { cx: cx, cy: RY, r: 4.5, fill: 'var(--fig-ink)' }, layer);
        text(layer, cx, RY + 25, 'Turn centre', { 'text-anchor': cx < 66 ? 'start' : cx > 155 ? 'end' : 'middle', fill: 'var(--fig-ink)' });
      }
      key.textContent = solid ? 'Arrows show tyre scrub' : 'Dashed lines show front wheel paths';

      outs[0].textContent = one(R) + ' m';
      outs[1].textContent = kmh + ' km/h';
      readout.innerHTML = '<span>Left<strong>' + one(speeds[0]) + ' km/h</strong></span><span>Right<strong>' + one(speeds[1]) + ' km/h</strong></span>';
    }

    rIn.min = String(minRadius(v));
    rIn.max = String(R_MAX);
    rIn.value = '8';
    rIn.addEventListener('input', draw);
    vIn.addEventListener('input', draw);
    modes.forEach(function (button) {
      button.addEventListener('click', function () {
        solid = button.value === 'solid';
        draw();
      });
    });
    draw();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-turn'] = make;
})();
