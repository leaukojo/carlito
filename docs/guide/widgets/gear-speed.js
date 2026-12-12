// Compare road speed, drive torque and ideal acceleration at idle, selected RPM and redline.
// Plain JS and SVG, no libraries.
// Figures, all read from the game's specs:
//   sedan_spec.tres    gear_ratios 4.5 2.903 1.975 1.431 1.109 0.925; final_drive 3.9 and
//                      efficiency 0.9 (CAR_BASE); wheel_radius 0.36; idle 900, redline 6800
//                      (VehicleSpec defaults); torque_curve as below; mass 1150
//   race_spec.tres     gear_ratios 3.2 2.30 1.72 1.32 0.98 0.66; final_drive 4.2; radius 0.36;
//                      idle 900, redline 6800; torque_curve as below; mass 900
//   semi_spec.tres     gear_ratios 6.5 ... 0.69 (12); final_drive 2.925; efficiency 0.9; radius
//                      0.36; idle 600, redline 2080; torque_curve as below; mass 8000 (bobtail)
//   tractor-kenney_spec.tres  gear_ratios 7 ... 1.357 (16); final_drive 12.299 at the 0.805 m
//                      driven rear (GroundDriveSpec.drive_radius); idle 800, redline 2350; mass 7000
// Road speed = rpm x 2 pi / 60 x radius / (gear x final drive) (Drivetrain.wheel_engine_rpm, in
// reverse). Wheel torque = engine torque x gear x final drive x efficiency (Drivetrain.wheel_torque).
// Ideal acceleration = wheel torque / radius / mass, with the coupling locked and without limiters,
// traction limits, or resistance.
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var VEHICLES = [
    { id: 'sedan', icon: 'car', name: 'Saloon car', ratios: [4.5, 2.903, 1.975, 1.431, 1.109, 0.925], fd: 3.9, r: 0.36,
      idle: 900, red: 6800, mass: 1150,
      curve: [[900, 98], [2000, 154], [3200, 184], [4800, 185], [6000, 185], [6600, 170], [6800, 61]] },
    { id: 'race', icon: 'race', name: 'Racing car', ratios: [3.2, 2.30, 1.72, 1.32, 0.98, 0.66], fd: 4.2, r: 0.36,
      idle: 900, red: 6800, mass: 900,
      curve: [[900, 205.8], [2000, 323.4], [3200, 386.4], [4800, 388.5], [6000, 388.5], [6600, 357], [6800, 128.1]] },
    { id: 'semi', icon: 'semi', name: 'Semi truck, no trailer', ratios: [6.5, 5.316, 4.277, 3.5, 2.849, 2.327, 1.917, 1.568, 1.26, 1.031, 0.839, 0.69],
      fd: 2.925, r: 0.36, idle: 600, red: 2080, mass: 8000,
      curve: [[600, 1500], [780, 1985], [1170, 2308], [1560, 2215], [1820, 1723], [2080, 577]] },
    { id: 'tractor', icon: 'tractor', name: 'Farm tractor', ratios: [7, 6.275, 5.625, 5.042, 4.52, 4.051, 3.632, 3.255, 2.918, 2.616, 2.345, 2.102, 1.884, 1.689, 1.514, 1.357],
      fd: 12.299, r: 0.805, idle: 800, red: 2350, mass: 7000,
      curve: [[800, 550], [1200, 680], [1600, 700], [2000, 640], [2200, 560], [2350, 0]] }
  ];
  var EFF = 0.9;
  var X0 = 70, X1 = 404;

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
  function kmh(v, gear, rpm) {
    return rpm * 2 * Math.PI / 60 * v.r / (v.ratios[gear] * v.fd) * 3.6;
  }
  function el(name, attrs, parent) {
    var e = document.createElementNS(NS, name);
    for (var k in attrs) e.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(e);
    return e;
  }
  function text(parent, x, y, str, extra) {
    var t = el('text', Object.assign({ x: x, y: y, 'font-size': 13, fill: 'var(--fig-muted)' }, extra || {}), parent);
    t.textContent = str;
    return t;
  }
  function niceMax(x) {
    var steps = [10, 20, 25, 50, 100, 150, 200, 250, 300];
    for (var i = 0; i < steps.length; i++) if (x <= steps[i]) return steps[i];
    return Math.ceil(x / 100) * 100;
  }

  function make(root) {
    root.innerHTML = '';
    GuideKit.vehiclePicker(root, VEHICLES.map(function (x, i) {
      return { id: String(i), icon: x.icon, name: x.name };
    }), '0', function (id) { setVehicle(VEHICLES[parseInt(id, 10)]); });

    var svg = el('svg', { role: 'img', 'aria-label': 'Each gear\'s road-speed range, from idle to the redline, with a marker at the chosen gear and engine speed' }, root);

    var uid = 'gs' + Math.random().toString(36).slice(2, 8);
    var controls = document.createElement('div');
    controls.className = 'w-controls';
    controls.innerHTML =
      '<label for="' + uid + '-g">Gear</label><input id="' + uid + '-g" type="range" min="1" step="1">' +
      '<output for="' + uid + '-g"></output>' +
      '<label for="' + uid + '-r">Engine speed</label><input id="' + uid + '-r" type="range" step="10">' +
      '<output for="' + uid + '-r"></output>';
    root.appendChild(controls);
    var gIn = controls.querySelectorAll('input')[0];
    var rIn = controls.querySelectorAll('input')[1];
    var outs = controls.querySelectorAll('output');

    var results = document.createElement('div');
    results.className = 'gear-speed-results';
    results.innerHTML = `
      <table aria-label="Speed, wheel torque and acceleration in the selected gear">
        <thead><tr>
          <th scope="col">Engine speed</th>
          <th scope="col">Road speed<small>km/h</small></th>
          <th scope="col">Wheel torque<small>N·m</small></th>
          <th scope="col">Theoretical acceleration</th>
        </tr></thead>
        <tbody>
          <tr><th scope="row">Idle (minimum)<small></small></th><td></td><td></td><td><span></span><small></small></td></tr>
          <tr class="gear-speed-selected" aria-live="polite" aria-atomic="true">
            <th scope="row">Selected RPM<small></small></th><td></td><td></td><td><span></span><small></small></td>
          </tr>
          <tr><th scope="row">Redline (maximum)<small></small></th><td></td><td></td><td><span></span><small></small></td></tr>
        </tbody>
      </table>`;
    root.appendChild(results);
    var rows = results.querySelectorAll('tbody tr');
    var note = document.createElement('p');
    note.className = 'gear-speed-note';
    note.textContent = 'Full throttle with the coupling locked, before limiters act. Maximum speed is the gearing limit.';
    root.appendChild(note);

    var v = VEHICLES[0];
    // The chart for one vehicle is built once (`build`); a gear or rpm change only restyles two
    // bars and moves the marker (`draw`).
    var TOP = 14;
    var bars = [], labels = [], row = 22, px = null, marker = null, guide = null, shown = -1;
    function build() {
      while (svg.firstChild) svg.removeChild(svg.firstChild);
      var n = v.ratios.length;
      row = n > 8 ? 12 : 22;
      var h = TOP + n * row + 44;
      svg.setAttribute('viewBox', '0 0 420 ' + h);
      var vmax = niceMax(kmh(v, n - 1, v.red));
      px = function (s) { return X0 + (X1 - X0) * s / vmax; };
      var y0 = TOP + n * row;
      for (var t = 0; t <= 4; t++) {
        var s = vmax * t / 4;
        el('line', { x1: px(s), y1: TOP - 4, x2: px(s), y2: y0, stroke: 'var(--fig-grid)' }, svg);
        text(svg, px(s), y0 + 16, String(Math.round(s)), { 'text-anchor': t === 4 ? 'end' : 'middle' });
      }
      text(svg, (X0 + X1) / 2, y0 + 34, 'road speed, km/h', { 'text-anchor': 'middle', fill: 'var(--fig-ink)', 'font-weight': 600 });
      bars = []; labels = []; shown = -1;
      for (var g = 0; g < n; g++) {
        var y = TOP + g * row;
        var a = kmh(v, g, v.idle), b = kmh(v, g, v.red);
        bars.push(el('rect', { x: px(a), y: y + 2, width: Math.max(1, px(b) - px(a)), height: row - 4, rx: 2 }, svg));
        labels.push(text(svg, X0 - 8, y + row / 2 + 4, 'D' + (g + 1), { 'text-anchor': 'end', 'font-size': n > 8 ? 11 : 13 }));
        style(g, false);
      }
      guide = el('line', { y1: TOP - 4, y2: y0, stroke: 'var(--fig-orange)', 'stroke-width': 1.5, 'stroke-dasharray': '3 3' }, svg);
      marker = el('circle', { r: 6, fill: 'var(--fig-orange)', stroke: 'var(--surface)', 'stroke-width': 2 }, svg);
    }
    function style(g, on) {
      var n = v.ratios.length;
      bars[g].setAttribute('fill', on ? 'var(--fig-blue)' : 'var(--fig-fill)');
      bars[g].setAttribute('stroke', on ? 'none' : 'var(--fig-grid)');
      labels[g].setAttribute('fill', on ? 'var(--fig-ink)' : 'var(--fig-muted)');
      labels[g].setAttribute('font-weight', on ? 600 : 400);
      labels[g].setAttribute('visibility', n <= 8 || on || g === 0 || g === n - 1 ? 'visible' : 'hidden');
    }
    function draw() {
      var gear = parseInt(gIn.value, 10) - 1;
      var rpm = parseFloat(rIn.value);
      if (gear !== shown) {
        if (shown >= 0) style(shown, false);
        style(gear, true);
        shown = gear;
      }
      var sp = kmh(v, gear, rpm);
      guide.setAttribute('x1', px(sp)); guide.setAttribute('x2', px(sp));
      marker.setAttribute('cx', px(sp)); marker.setAttribute('cy', TOP + gear * row + row / 2);

      outs[0].textContent = 'D' + (gear + 1);
      outs[1].textContent = rpm.toLocaleString('en-GB') + ' rpm';
      var reduction = v.ratios[gear] * v.fd;
      [v.idle, rpm, v.red].forEach(function (atRpm, i) {
        var cells = rows[i].cells;
        var torque = torqueAt(v.curve, atRpm) * reduction * EFF;
        var accel = torque / (v.r * v.mass);
        cells[0].querySelector('small').textContent = atRpm.toLocaleString('en-GB') + ' rpm';
        cells[1].textContent = kmh(v, gear, atRpm).toFixed(1);
        cells[2].textContent = Math.round(torque).toLocaleString('en-GB');
        cells[3].querySelector('span').textContent = (accel * 3.6).toFixed(1) + ' km/h per s';
        cells[3].querySelector('small').textContent = accel.toFixed(1) + ' m/s²';
      });
    }
    function setVehicle(chosen) {
      v = chosen;
      gIn.max = String(v.ratios.length);
      gIn.value = '1';
      rIn.min = String(v.idle);
      rIn.max = String(v.red);
      rIn.value = String(Math.round((v.idle + v.red) / 2 / 10) * 10);
      build();
      draw();
    }
    gIn.addEventListener('input', draw);
    rIn.addEventListener('input', draw);
    setVehicle(VEHICLES[0]);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['gear-speed'] = make;
})();
