// Torque and power against engine speed: pick a vehicle, drag the engine speed, and see the
// full-throttle torque on the simulator's torque curve and the power it gives there.
// Plain JS and SVG, no libraries.
// Figures, all read from the simulator's specs (torque_curve, rpm -> N·m, linear between points,
// as VehicleSpec.sample_curve; idle_rpm; redline_rpm):
//   sedan_spec.tres          (900,98) (2000,154) (3200,184) (4800,185) (6000,185) (6600,170)
//                            (6800,61); idle 900, redline 6800 (VehicleSpec defaults)
//   garbage-truck_spec.tres  (700,509) (1200,826) (1800,1017) (2600,890) (2900,0); idle 700,
//                            redline 2900
//   semi_spec.tres           (600,1500) (780,1985) (1170,2308) (1560,2215) (1820,1723)
//                            (2080,577); idle 600, redline 2080
//   tractor-kenney_spec.tres (800,550) (1200,680) (1600,700) (2000,640) (2200,560) (2350,0);
//                            idle 800, redline 2350
// Power = torque x rpm x 2 pi / 60 (Drivetrain.peak_power); the best power is searched every
// 10 rpm from idle to the redline, as Drivetrain.peak_power does.
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var VEHICLES = [
    { id: 'car', icon: 'car', name: 'Saloon car (petrol)', idle: 900, red: 6800,
      curve: [[900, 98], [2000, 154], [3200, 184], [4800, 185], [6000, 185], [6600, 170], [6800, 61]] },
    { id: 'truck', icon: 'truck', name: 'Medium truck (diesel)', idle: 700, red: 2900,
      curve: [[700, 509], [1200, 826], [1800, 1017], [2600, 890], [2900, 0]] },
    { id: 'semi', icon: 'semi', name: 'Semi truck (diesel)', idle: 600, red: 2080,
      curve: [[600, 1500], [780, 1985], [1170, 2308], [1560, 2215], [1820, 1723], [2080, 577]] },
    { id: 'tractor', icon: 'tractor', name: 'Farm tractor (diesel)', idle: 800, red: 2350,
      curve: [[800, 550], [1200, 680], [1600, 700], [2000, 640], [2200, 560], [2350, 0]] }
  ];
  // Aligned plots share the usable speed range, but each starts at zero vertically.
  var X0 = 112, X1 = 576, Y0 = 205, Y1 = 76, OFFSET = 210;

  function torqueAt(curve, rpm) {
    if (rpm <= curve[0][0]) return curve[0][1];
    for (var i = 1; i < curve.length; i++) {
      if (rpm <= curve[i][0]) {
        var t = (rpm - curve[i - 1][0]) / (curve[i][0] - curve[i - 1][0]);
        return curve[i - 1][1] + (curve[i][1] - curve[i - 1][1]) * t;
      }
    }
    return curve[curve.length - 1][1];
  }
  function powerW(torque, rpm) { return torque * rpm * 2 * Math.PI / 60; }
  function el(name, attrs, parent) {
    var e = document.createElementNS(NS, name);
    for (var k in attrs) e.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(e);
    return e;
  }
  function text(parent, x, y, str, extra) {
    var t = el('text', Object.assign({ x: x, y: y, 'font-size': 30, fill: 'var(--fine-ink)' }, extra || {}), parent);
    t.textContent = str;
    return t;
  }
  function niceMax(x) {
    var mag = Math.pow(10, Math.floor(Math.log10(x)));
    var steps = [1, 1.25, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10];
    for (var i = 0; i < steps.length; i++) if (x <= steps[i] * mag) return steps[i] * mag;
    return 10 * mag;
  }
  function fmt(n) { return Math.round(n).toLocaleString('en-GB'); }
  // A share in whole percent that reads 100 only at the peak itself.
  function pct(x, peak) { return x >= peak - 1e-9 ? 100 : Math.min(99, Math.round(x / peak * 100)); }
  // The best torque (value, and the rpm span it holds over) and the best power (kW, rpm).
  function peaks(v) {
    var tMax = 0, i;
    for (i = 0; i < v.curve.length; i++) tMax = Math.max(tMax, v.curve[i][1]);
    var at = v.curve.filter(function (p) { return p[1] === tMax; });
    var best = { kw: 0, rpm: v.idle };
    for (var r = v.idle; r <= v.red; r += 10) {
      var kw = powerW(torqueAt(v.curve, r), r) / 1000;
      if (kw > best.kw) best = { kw: kw, rpm: r };
    }
    return { torque: tMax, from: at[0][0], to: at[at.length - 1][0], kw: best.kw, kwRpm: best.rpm };
  }

  function make(root) {
    root.innerHTML = '';
    GuideKit.vehiclePicker(root, VEHICLES.map(function (x) {
      return { id: x.id, icon: x.icon, name: x.name };
    }), VEHICLES[0].id, function (id) {
      for (var i = 0; i < VEHICLES.length; i++) if (VEHICLES[i].id === id) setVehicle(VEHICLES[i]);
    });

    var fine = GuideKit.fineLine();
    root.querySelectorAll('.w-veh').forEach(function (button, i) {
      button.appendChild(document.createTextNode(['Car', 'Truck', 'Semi', 'Tractor'][i]));
    });
    var vehicleName = document.createElement('div');
    vehicleName.className = 'tq-vehicle';
    root.appendChild(vehicleName);
    var svg = el('svg', { class: 'tq-chart', viewBox: '0 0 640 518', role: 'img',
      'stroke-linecap': fine.cap, 'stroke-linejoin': fine.join,
      'aria-label': 'The engine\'s full-throttle torque and its power against engine speed, with a marker at the chosen speed' }, root);

    var uid = 'tq' + Math.random().toString(36).slice(2, 8);
    var controls = document.createElement('div');
    controls.className = 'w-controls';
    controls.innerHTML =
      '<label for="' + uid + '-r">Engine speed</label><input id="' + uid + '-r" type="range" step="10">' +
      '<output for="' + uid + '-r"></output>';
    root.appendChild(controls);
    var rIn = controls.querySelector('input');
    var out = controls.querySelector('output');

    var readout = document.createElement('div');
    readout.className = 'w-readout';
    readout.setAttribute('aria-live', 'polite');
    root.appendChild(readout);

    var v, pk, tMaxAxis, pMaxAxis, guide, tDot, pDot, tValue, pValue;
    function px(rpm) { return X0 + (X1 - X0) * (rpm - v.idle) / (v.red - v.idle); }
    function pyT(nm) { return Y0 - (Y0 - Y1) * nm / tMaxAxis; }
    function pyP(kw) { return Y0 + OFFSET - (Y0 - Y1) * kw / pMaxAxis; }

    function frame(top, maximum, label, colour) {
      var bottom = top + Y0 - Y1;
      text(svg, 20, top - 31, label, { fill: colour, 'font-weight': 650, 'font-size': 34 });
      el('rect', { x: X0, y: top, width: X1 - X0, height: bottom - top, fill: fine.face }, svg);
      [0, 0.5, 1].forEach(function (fraction) {
        var y = bottom - (bottom - top) * fraction;
        el('line', { x1: X0, y1: y, x2: X1, y2: y, stroke: fine.edge, 'stroke-width': fine.outline }, svg);
        text(svg, X0 - 12, y + 10, fmt(maximum * fraction), { 'text-anchor': 'end' });
      });
      el('path', { d: 'M' + X0 + ' ' + top + 'V' + bottom + 'H' + X1,
        fill: 'none', stroke: fine.ink, 'stroke-width': fine.outline }, svg);
      el('line', { x1: X1, x2: X1, y1: top, y2: bottom, stroke: '#ae4020',
        'stroke-width': fine.outline, 'stroke-dasharray': '6 6' }, svg);
      return text(svg, 620, top - 31, '', { 'text-anchor': 'end', 'font-weight': 700, 'font-size': 34 });
    }

    function build() {
      svg.replaceChildren();
      tMaxAxis = niceMax(pk.torque * 1.08);
      pMaxAxis = niceMax(pk.kw * 1.08);
      tValue = frame(Y1, tMaxAxis, 'Torque (N·m)', '#205b99');
      pValue = frame(Y1 + OFFSET, pMaxAxis, 'Power (kW)', '#ae4020');
      [v.idle, (v.idle + v.red) / 2, v.red].forEach(function (rpm, i) {
        text(svg, px(rpm), 455, fmt(rpm), { 'text-anchor': 'middle' });
        text(svg, px(rpm), 496, ['Idle', 'rpm', 'Redline'][i],
          { 'text-anchor': 'middle', fill: i === 2 ? '#ae4020' : fine.ink });
      });

      // Break the cursor across the power heading so it never crosses its text.
      guide = el('path', { d: 'M0 ' + Y1 + 'V' + Y0 + 'M0 ' + (Y1 + OFFSET) + 'V' + (Y0 + OFFSET),
        stroke: fine.ink, 'stroke-width': 3, 'stroke-dasharray': '5 6' }, svg);
      var tPts = v.curve.map(function (p) { return px(p[0]) + ',' + pyT(p[1]); });
      var pPts = [];
      for (var q = v.idle; q <= v.red; q += 10) pPts.push(px(q) + ',' + pyP(powerW(torqueAt(v.curve, q), q) / 1000));
      el('polyline', { points: tPts.join(' '), fill: 'none', stroke: '#205b99', 'stroke-width': 6 }, svg);
      el('polyline', { points: pPts.join(' '), fill: 'none', stroke: '#ae4020', 'stroke-width': 6 }, svg);
      pDot = el('circle', { r: 11, fill: '#ae4020', stroke: fine.paper, 'stroke-width': 4 }, svg);
      tDot = el('circle', { r: 11, fill: '#205b99', stroke: fine.paper, 'stroke-width': 4 }, svg);
    }

    function draw() {
      var rpm = parseFloat(rIn.value);
      var torque = torqueAt(v.curve, rpm);
      var w = powerW(torque, rpm);
      var kw = w / 1000;
      guide.setAttribute('transform', 'translate(' + px(rpm) + ' 0)');
      tDot.setAttribute('cx', px(rpm)); tDot.setAttribute('cy', pyT(torque));
      pDot.setAttribute('cx', px(rpm)); pDot.setAttribute('cy', pyP(kw));
      out.textContent = fmt(rpm) + ' rpm';
      tValue.textContent = fmt(torque) + ' N·m';
      pValue.textContent = fmt(kw) + ' kW';
      rIn.setAttribute('aria-valuetext', out.textContent + ', ' + tValue.textContent + ' and ' + pValue.textContent);
      var span = fmt(pk.from) + (pk.from === pk.to ? '' : '–' + fmt(pk.to));
      readout.innerHTML =
        '<div><strong>Torque · ' + pct(torque, pk.torque) + '% of peak</strong>' +
        '<span>' + fmt(pk.torque) + ' N·m at ' + span + ' rpm</span></div>' +
        '<div><strong>Power · ' + pct(kw, pk.kw) + '% of peak</strong>' +
        '<span>' + fmt(pk.kw) + ' kW at ' + fmt(pk.kwRpm) + ' rpm</span></div>' +
        '<div class="tq-equation"><span>' + tValue.textContent + ' × ' + out.textContent + '</span> ' +
        '<span>× 2π ÷ 60 ≈ ' + fmt(Math.round(w / 100) * 100) + ' W</span></div>';
    }

    function setVehicle(chosen) {
      v = chosen;
      vehicleName.textContent = v.name;
      pk = peaks(v);
      rIn.min = String(v.idle);
      rIn.max = String(v.red);
      rIn.value = String(Math.round((v.idle + v.red) / 2 / 10) * 10);
      build();
      draw();
    }
    rIn.addEventListener('input', draw);
    setVehicle(VEHICLES[0]);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['torque-curve'] = make;
})();
