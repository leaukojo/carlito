// Fuel burn against engine load: choose a road speed, a slope, wind and a gear, and see how much fuel
// a saloon car burns, per hour and per 100 km, using a steady-speed model. Plain JS and SVG,
// no libraries.
// Figures, all read from the simulator:
//   sedan_spec.tres     mass 1150 kg; wheel_radius 0.36 m; drag_area 0.65 m²; rolling_resistance
//                       0.012; gear_ratios 4.5 2.903 1.975 1.431 1.109 0.925; torque_curve as below;
//                       engine_friction_frac 0.07, engine_brake_frac 0.25
//   VehicleSpec         final_drive 3.9, efficiency 0.9, idle_rpm 900, redline_rpm 6800 (defaults,
//                       the sedan's); fuel_type PETROL
//   VehicleTelemetry    FUEL_INDICATED_EFFICIENCY 0.41, FUEL_HEATING_MJ_KG 41.05,
//                       FUEL_DENSITY_KG_L 0.757 (petrol)
//   VehicleMath         AIR_DENSITY 1.225; BrakeSizing.G 9.8
// The burn is VehicleTelemetry.fuel_rate_lph: the fuel's torque is the engine's net torque plus
// its friction (Drivetrain.motoring_torque, linear in rpm from 0.07 to 0.25 of the peak torque
// between idle and redline), and the fuel's power is that torque's power over 0.41. The load is
// steady driving (no acceleration): rolling resistance, air drag and the slope.
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var MASS = 1150, R = 0.36, CDA = 0.65, CRR = 0.012, G = 9.8, RHO = 1.225;
  var RATIOS = [4.5, 2.903, 1.975, 1.431, 1.109, 0.925], FD = 3.9, EFF = 0.9;
  var IDLE = 900, RED = 6800;
  var CURVE = [[900, 98], [2000, 154], [3200, 184], [4800, 185], [6000, 185], [6600, 170], [6800, 61]];
  var PEAK_T = 185, FRIC_IDLE = 0.07, FRIC_RED = 0.25;
  var ETA = 0.41, LHV = 41.05e6, DENSITY = 0.757;
  var AUTO_MIN_RPM = 1200; // the gear the widget picks: the highest that keeps the engine above this
  var X0 = 43, X1 = 404, Y0 = 218, Y1 = 46, VMIN = 0, VMAX = 150;

  function torqueAt(rpm) {
    if (rpm <= CURVE[0][0]) return CURVE[0][1];
    for (var i = 1; i < CURVE.length; i++) {
      if (rpm <= CURVE[i][0]) {
        var t = (rpm - CURVE[i - 1][0]) / (CURVE[i][0] - CURVE[i - 1][0]);
        return CURVE[i - 1][1] + (CURVE[i][1] - CURVE[i - 1][1]) * t;
      }
    }
    return CURVE[CURVE.length - 1][1];
  }
  function friction(rpm) {
    var f = Math.min(1, Math.max(0, (rpm - IDLE) / (RED - IDLE)));
    return (FRIC_IDLE + (FRIC_RED - FRIC_IDLE) * f) * PEAK_T;
  }
  // One steady state. gear: 0-based, or -1 for idling in neutral at a standstill.
  function solve(kmh, slopePct, gear, wind) {
    var v = kmh / 3.6;
    var th = Math.atan(slopePct / 100);
    var fRoll = CRR * MASS * G * Math.cos(th);
    var fSlope = MASS * G * Math.sin(th);
    // Positive wind is a headwind; a tailwind faster than the car pushes it forward.
    var relativeAir = (kmh + wind) / 3.6;
    var fAir = 0.5 * RHO * CDA * relativeAir * Math.abs(relativeAir);
    var pWheels = (fRoll + fSlope + fAir) * v;
    var rpm = IDLE, pEngine = 0;
    if (gear >= 0) {
      rpm = v / R * RATIOS[gear] * FD * 60 / (2 * Math.PI);
      if (rpm < IDLE) return { ok: false, why: 'low', rpm: rpm };
      if (rpm > RED) return { ok: false, why: 'high', rpm: rpm };
      pEngine = pWheels >= 0 ? pWheels / EFF : pWheels * EFF;
    }
    var omega = rpm * 2 * Math.PI / 60;
    var torque = pEngine / omega;
    if (torque > torqueAt(rpm)) return { ok: false, why: 'weak', rpm: rpm };
    var fric = friction(rpm);
    // Excess downhill power beyond engine braking goes to the service brakes.
    var brakePower = Math.max(0, -fric * omega / EFF - pWheels);
    var fuelTorque = Math.max(0, torque + fric);
    var pChem = fuelTorque * omega / ETA;
    var lph = pChem / (LHV * DENSITY) * 3600;
    return {
      ok: true, rpm: rpm, kmh: kmh, gear: gear, pWheels: pWheels, pEngine: pEngine,
      pFric: fric * omega, pChem: pChem, lph: lph, l100: kmh > 0 ? lph / kmh * 100 : null,
      fAir: fAir, fRoll: fRoll, fSlope: fSlope, torque: torque, brakePower: brakePower
    };
  }
  function autoGear(kmh, slopePct, wind) {
    if (kmh <= 0) return -1;
    var lowest = -1;
    for (var g = RATIOS.length - 1; g >= 0; g--) {
      var s = solve(kmh, slopePct, g, wind);
      if (s.ok && s.rpm >= AUTO_MIN_RPM) return g;
      if (s.ok && lowest < 0) lowest = g;
    }
    return lowest;
  }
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
  function niceMax(x) {
    var steps = [10, 15, 20, 25, 30, 40, 50, 60, 80, 100];
    for (var i = 0; i < steps.length; i++) if (x <= steps[i]) return steps[i];
    return Math.ceil(x / 50) * 50;
  }
  function kw(w) { return (Math.abs(w) < 9500 ? (Math.round(w / 100) / 10).toFixed(1) : Math.round(w / 1000)) + ' kW'; }

  function selectedGear(kmh, slope, mode, wind) {
    return kmh === 0 ? -1 : mode === 'auto' ? autoGear(kmh, slope, wind) : Number(mode) - 1;
  }
  function operatingPoint(kmh, slope, mode, wind) {
    var gear = selectedGear(kmh, slope, mode, wind);
    if (kmh > 0 && gear < 0) {
      // At crawling speeds even first gear may require clutch slip.
      var first = solve(kmh, slope, 0, wind);
      return { ok: false, why: first.why === 'low' ? 'crawl' : 'weak' };
    }
    return solve(kmh, slope, gear, wind);
  }
  function curvePoints(slope, mode, wind) {
    var pts = [], top = 0;
    // L/100 km is undefined at standstill, so start at the first positive speed.
    for (var k = VMIN + 1; k <= VMAX; k++) {
      var s = operatingPoint(k, slope, mode, wind);
      pts.push(s.ok ? s : null);
      if (s.ok) top = Math.max(top, s.l100);
    }
    return { pts: pts, top: top };
  }
  // Minimise over the feasible speeds in the plotted range. Preserve separate
  // zero-fuel intervals rather than implying a unique optimum on a descent.
  function optimum(pts) {
    var best = null, zeros = [], run = null;
    pts.forEach(function (p) {
      if (p && (!best || p.l100 < best.l100)) best = p;
      if (p && p.lph === 0) {
        if (!run) { run = []; zeros.push(run); }
        run.push(p);
      } else { run = null; }
    });
    return { best: best, zeros: zeros };
  }
  function optimumText(result, mode) {
    if (!result.best) return 'No feasible cruising speed in the plotted range.';
    if (result.zeros.length) {
      var ranges = result.zeros.map(function (run) {
        var a = run[0].kmh, b = run[run.length - 1].kmh;
        return a === b ? String(a) : a + '–' + b;
      }).join(', ');
      return 'Lowest consumption: 0 L/100 km at ' + ranges + ' km/h' +
        (mode === 'auto' ? ' (Auto).' : ' in gear ' + mode + '.') +
        ' Fuel cut-off.';
    }
    var b = result.best;
    return 'Under these conditions, lowest modelled consumption: ' + formatRate(b.l100) +
      ' L/100 km at ' + b.kmh + ' km/h in gear ' + (b.gear + 1) + '.';
  }
  function formatRate(v) {
    if (v === 0) return '0';
    if (v < 0.01) return '&lt;0.01';
    if (v < 0.1) return v.toFixed(2);
    return v.toFixed(1);
  }
  function make(root) {
    root.innerHTML = '';
    var chart = document.createElement('div');
    chart.className = 'burn-chart';
    chart.innerHTML = '<div class="burn-key"><span>Current</span><span>Lowest</span><span>Gear change</span></div>';
    root.appendChild(chart);
    var svg = el('svg', { viewBox: '0 0 420 260', role: 'img',
      'aria-label': 'Modelled fuel consumption per 100 km against road speed, with gear changes marked by dashed lines' }, chart);
    var px = function (k) { return X0 + (X1 - X0) * (k - VMIN) / (VMAX - VMIN); };
    var ymax = 10;
    var py = function (l) { return Y0 - (Y0 - Y1) * l / ymax; };
    var grid = el('g', {}, svg);
    var changes = el('g', { stroke: '#6d7777', 'stroke-width': 1.8, 'stroke-dasharray': '6 5' }, svg);
    el('path', { d: 'M' + X0 + ',' + (Y1 - 6) + ' L' + X0 + ',' + Y0 + ' L' + (X1 + 4) + ',' + Y0,
      fill: 'none', stroke: 'var(--fig-ink)', 'stroke-width': 1.5 }, svg);
    [0, 50, 100, 150].forEach(function (k) {
      text(svg, px(k), Y0 + 26, String(k), { 'text-anchor': k === 150 ? 'end' : 'middle' });
    });
    text(svg, X0, 25, 'L/100 km', { fill: 'var(--fig-ink)', 'font-weight': 650 });
    text(svg, X1, 25, 'Speed in km/h', { 'text-anchor': 'end', fill: 'var(--fig-ink)', 'font-weight': 650 });
    var curve = el('path', { fill: 'none', stroke: 'var(--fig-blue)', 'stroke-width': 2.5, 'stroke-linejoin': 'round', 'stroke-linecap': 'round' }, svg);
    var optimumLayer = el('g', { 'aria-hidden': 'true' }, svg);
    var marker = el('circle', { r: 6.5, fill: 'var(--fig-orange)', stroke: 'var(--surface)', 'stroke-width': 2 }, svg);
    var uid = 'fb' + Math.random().toString(36).slice(2, 8);
    var controls = document.createElement('div');
    controls.className = 'w-controls';
    controls.innerHTML =
      '<label for="' + uid + '-v">Speed</label><input id="' + uid + '-v" type="range" min="0" max="150" step="1" value="90">' +
      '<output for="' + uid + '-v"></output>' +
      '<label for="' + uid + '-s">Slope</label><input id="' + uid + '-s" type="range" min="-8" max="8" step="1" value="0">' +
      '<output for="' + uid + '-s"></output>' +
      '<label for="' + uid + '-w">Wind</label><input id="' + uid + '-w" type="range" min="-50" max="50" step="5" value="0">' +
      '<output for="' + uid + '-w"></output>' +
      '<span>Gear</span><output></output>' +
      '<div class="burn-gears" role="group" aria-label="Gear">' +
      ['auto', '1', '2', '3', '4', '5', '6'].map(function (value) {
        var label = value === 'auto' ? 'Auto' : value;
        return '<button type="button" value="' + value + '" aria-label="' +
          (value === 'auto' ? 'Automatic gear selection' : 'Gear ' + value) + '">' + label + '</button>';
      }).join('') + '</div>';
    root.appendChild(controls);
    var ins = controls.querySelectorAll('input');
    var vIn = ins[0], sIn = ins[1], wIn = ins[2], mode = 'auto';
    var gears = controls.querySelectorAll('button');
    var outs = controls.querySelectorAll('output');
    var readout = document.createElement('div');
    readout.className = 'w-readout';
    readout.setAttribute('aria-live', 'polite');
    root.appendChild(readout);
    var bestReadout = document.createElement('div');
    bestReadout.className = 'w-readout';
    bestReadout.setAttribute('aria-live', 'polite');
    readout.classList.add('burn-current');
    bestReadout.classList.add('burn-best');
    root.appendChild(bestReadout);
    var shifts = document.createElement('details');
    shifts.className = 'burn-shifts';
    shifts.innerHTML = '<summary>Gear changes on the curve</summary><ul></ul>';
    root.appendChild(shifts);
    var list = shifts.querySelector('ul');
    function drawGrid() {
      while (grid.firstChild) grid.removeChild(grid.firstChild);
      var step = ymax <= 10 ? 2 : ymax <= 30 ? 5 : ymax <= 60 ? 10 : 20;
      for (var l = 0; l <= ymax + 1e-6; l += step) {
        el('line', { x1: X0, y1: py(l), x2: X1, y2: py(l), stroke: 'var(--fig-grid)' }, grid);
        text(grid, X0 - 6, py(l) + 6, String(l), { 'text-anchor': 'end' });
      }
    }
    function update() {
      var kmh = Number(vIn.value), slope = Number(sIn.value), wind = Number(wIn.value);
      gears.forEach(function (button) { button.setAttribute('aria-pressed', button.value === mode); });
      var gear = selectedGear(kmh, slope, mode, wind);
      outs[0].textContent = kmh + ' km/h';
      outs[1].textContent = (slope > 0 ? '+' : '') + slope + ' %';
      outs[2].textContent = wind === 0 ? 'Still air' :
        Math.abs(wind) + ' km/h ' + (wind > 0 ? 'headwind' : 'tailwind');
      outs[3].textContent = kmh === 0 ? 'N (idle)' : gear < 0 ? '—' : 'Gear ' + (gear + 1);
      ins.forEach(function (control, i) { control.setAttribute('aria-valuetext', outs[i].textContent); });
      var c = curvePoints(slope, mode, wind), s = operatingPoint(kmh, slope, mode, wind);
      ymax = niceMax(Math.max(c.top, s.ok && s.l100 !== null ? s.l100 : 0, 1));
      drawGrid();
      changes.replaceChildren();
      list.replaceChildren();
      var previous = null;
      curve.setAttribute('d', c.pts.map(function (p) {
        if (!p) { previous = null; return ''; }
        // Use adjacent feasible samples. Under high load Auto may also shift down.
        if (previous && previous.gear !== p.gear) {
          el('path', { d: 'M' + px(p.kmh) + ' ' + Y1 + 'V' + Y0 }, changes);
          var item = document.createElement('li');
          item.textContent = p.kmh + ' km/h · Gear ' + (previous.gear + 1) + ' → ' + (p.gear + 1);
          list.appendChild(item);
        }
        var command = previous ? 'L' : 'M';
        previous = p;
        return command + px(p.kmh) + ',' + py(p.l100);
      }).join(' '));
      if (!list.childElementCount) {
        var note = document.createElement('li');
        note.textContent = mode === 'auto' ? 'No shifts in the feasible range.' : 'Gear ' + mode + ' is fixed.';
        list.appendChild(note);
      }
      var best = optimum(c.pts);
      while (optimumLayer.firstChild) optimumLayer.removeChild(optimumLayer.firstChild);
      var green = 'var(--fig-green, #27864b)';
      function bestDot(p) {
        el('circle', { cx: px(p.kmh), cy: py(p.l100), r: 10, fill: 'none',
          stroke: green, 'stroke-width': 2.5 }, optimumLayer);
      }
      if (best.zeros.length) {
        best.zeros.forEach(function (run) {
          if (run.length === 1) { bestDot(run[0]); return; }
          el('line', { x1: px(run[0].kmh), x2: px(run[run.length - 1].kmh),
            y1: py(0), y2: py(0), stroke: green, 'stroke-width': 5,
            'stroke-linecap': 'round' }, optimumLayer);
        });
      } else if (best.best) { bestDot(best.best); }
      bestReadout.innerHTML = optimumText(best, mode);
      var onPlot = s.ok && s.l100 !== null && kmh > VMIN;
      marker.style.display = onPlot ? '' : 'none';
      if (onPlot) { marker.setAttribute('cx', px(kmh)); marker.setAttribute('cy', py(s.l100)); }
      if (!s.ok) {
        readout.textContent = s.why === 'crawl' ? 'Too slow to drive with the clutch fully engaged.'
          : s.why === 'low' ? 'This gear would put the engine below idle speed.'
          : s.why === 'high' ? 'This gear would put the engine above its maximum RPM.'
          : 'Not enough engine torque to maintain this speed and slope in the selected gear.';
        return;
      }
      var line1 = '<strong>' + Math.round(s.rpm) + ' RPM · ' + formatRate(s.lph) + ' L/h · ' +
        (s.l100 === null ? '— L/100 km' : formatRate(s.l100) + ' L/100 km') + '</strong>';
      var line2 = kmh === 0 ? 'Idling in neutral.' : s.lph === 0 ? 'Fuel cut-off.' : '';
      if (s.brakePower > 1) line2 += (line2 ? ' ' : '') + 'Braking needed to hold speed: ' + kw(s.brakePower) + '.';
      readout.innerHTML = line1 + (line2 ? '<br>' + line2 : '');
    }
    vIn.addEventListener('input', update);
    sIn.addEventListener('input', update);
    wIn.addEventListener('input', update);
    gears.forEach(function (button) {
      button.addEventListener('click', function () {
        mode = button.value;
        update();
      });
    });
    update();
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['fuel-burn'] = make;
})();
