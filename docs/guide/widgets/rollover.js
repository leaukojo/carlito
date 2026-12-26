// Wheel lift and rollover: a vehicle from behind, cornering. The weight (down) and the body's
// carrying on (outwards) add up to one push through the centre of mass (drawn beside the vehicle); while its line reaches the
// road between the wheels the vehicle stands, and once it lands outside the outside wheel the
// vehicle tips. The tyres can only give mu x g sideways, so a low, wide vehicle slides first.
// Plain JS and SVG, no libraries.
// Figures: none from the simulator. The two examples are the page's worked ones: a car (track
// 1.6 m, centre of mass 0.5 m high) and a loaded truck (track 2 m, centre of mass 2 m high).
// Drawing only: the vehicle is rigid (it does not lean on its springs, so its wheels lift and it
// tips at the same moment), the tipped pose is a fixed 8 degrees, the body's height and the wheels'
// size are only a drawing.
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var G = 9.81;
  // Fixed scale includes the tilted roof and the landing point at maximum grip and height.
  var S = 116, CX = 248, GROUND = 423;
  var FORCE_PX = 94, IX = 504, IY = 36;
  var LOAD_PX = 100, LOAD_TIP = GROUND + 14;
  var HEAD = 16, HEAD_W = 9;
  var BAR_Y = 26, BAR_X0 = 32, BAR_X1 = 608, BAR_MAX = 20;
  var TIP_DEG = 8;
  var VEHICLES = {
    car: { name: 'Car', icon: 'car', track: 1.6, h: 0.5, wheel: 0.3 },
    truck: { name: 'Loaded truck', icon: 'truck', track: 2, h: 2, wheel: 0.5 }
  };

  function el(name, attrs, parent) {
    var e = document.createElementNS(NS, name);
    for (var k in attrs) e.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(e);
    return e;
  }
  // An arrow whose tip lands exactly on its end point (see widgets/weight-transfer.js).
  function makeArrow(parent, width, colour, dashed) {
    var g = el('g', {}, parent);
    var shaft = el('line', { 'stroke-width': width, stroke: colour, 'stroke-dasharray': dashed ? '6 4' : 'none' }, g);
    var head = el('path', { fill: colour }, g);
    return function (x1, y1, x2, y2) {
      var dx = x2 - x1, dy = y2 - y1, len = Math.sqrt(dx * dx + dy * dy);
      g.style.display = len < 4 ? 'none' : '';
      if (len < 4) return;
      var ux = dx / len, uy = dy / len, hl = Math.min(HEAD, len), hw = HEAD_W * hl / HEAD;
      var bx = x2 - ux * hl, by = y2 - uy * hl;
      shaft.setAttribute('x1', x1); shaft.setAttribute('y1', y1);
      shaft.setAttribute('x2', bx); shaft.setAttribute('y2', by);
      head.setAttribute('d', 'M' + x2 + ',' + y2 + ' L' + (bx - uy * hw) + ',' + (by + ux * hw) +
        ' L' + (bx + uy * hw) + ',' + (by - ux * hw) + ' Z');
    };
  }
  function fmt(n, digits) {
    return n.toLocaleString('en-GB', { minimumFractionDigits: digits || 0, maximumFractionDigits: digits || 0 });
  }
  // A small positive load still holds the wheel down, even if it rounds to zero.
  function share(percent) {
    if (percent > 0 && percent < 0.5) return '<1 %';
    if (percent >= 99.5 && percent < 100) return '>99 %';
    return fmt(percent) + ' %';
  }
  function barX(a) { return BAR_X0 + (BAR_X1 - BAR_X0) * Math.min(a, BAR_MAX) / BAR_MAX; }

  function make(root) {
    root.innerHTML = '';
    var uid = 'ro' + Math.random().toString(36).slice(2, 8);
    var current = 'car';
    GuideKit.vehiclePicker(root, Object.keys(VEHICLES).map(function (id) {
      return { id: id, icon: VEHICLES[id].icon, name: VEHICLES[id].name };
    }), current, function (id) {
      current = id;
      inT.value = VEHICLES[id].track;
      inH.value = VEHICLES[id].h;
      update();
    });
    root.querySelectorAll('.w-veh').forEach(function (button) {
      button.append(button.title);
    });
    var fine = GuideKit.fineLine();
    var blue = '#205b99', red = '#ae3024', green = '#196843';
    var plate = document.createElement('div');
    plate.className = 'wt-plate ro-plate';
    plate.innerHTML = '<div class="wt-facing">Rear view · turning left ←</div>';
    root.appendChild(plate);
    var svg = el('svg', { viewBox: '0 0 640 548', role: 'img',
      'stroke-linecap': fine.cap, 'stroke-linejoin': fine.join }, plate);
    el('line', { x1: 16, y1: GROUND, x2: 628, y2: GROUND, stroke: fine.ink, 'stroke-width': fine.outline }, svg);
    var veh = el('g', { stroke: fine.ink, 'stroke-width': fine.outline }, svg);
    var wheels = [0, 1].map(function () { return el('rect', { rx: 6, fill: fine.edge }, veh); });
    var body = el('path', { fill: fine.face }, veh);
    var detail = el('path', { fill: fine.edge, 'stroke-width': fine.seam }, veh);
    var lamps = el('path', { fill: fine.accent, 'stroke-width': fine.seam }, veh);

    var reach = el('line', { stroke: fine.ink, 'stroke-width': 4, 'stroke-dasharray': '10 7' }, svg);
    var land = el('circle', { r: 8 }, svg);
    var weight = makeArrow(svg, 5, fine.accent, false);
    var carry = makeArrow(svg, 5, blue, true);
    var both = makeArrow(svg, 4, fine.ink, false);
    var com = el('g', {}, svg);
    el('circle', { r: 12, fill: fine.paper, stroke: fine.ink, 'stroke-width': fine.outline }, com);
    el('path', { d: 'M0,-12 A12,12 0 0 1 12,0 H0 Z M0,12 A12,12 0 0 1 -12,0 H0 Z', fill: fine.ink }, com);

    plate.insertAdjacentHTML('beforeend',
      '<div class="wt-changes"><div>Inside <b></b></div><div>Outside <b></b></div></div>' +
      '<div class="wt-key"><span>Weight</span><span>Body motion</span><span>Combined push</span><span>Load at rest</span></div>');
    var loads = [red, green].map(function (colour, i) {
      var label = plate.querySelectorAll('b')[i];
      label.style.color = colour;
      return {
        arrow: makeArrow(svg, 7, colour, false),
        rest: el('line', { stroke: fine.ink, 'stroke-width': 3, 'stroke-dasharray': '3 6' }, svg),
        label: label
      };
    });

    // Opposite sides of the scale keep the two thresholds distinct even at equal grip and lift.
    var scale = el('svg', { viewBox: '0 0 640 52', 'aria-hidden': 'true' }, plate);
    el('line', { x1: BAR_X0, y1: BAR_Y, x2: BAR_X1, y2: BAR_Y, stroke: fine.edge, 'stroke-width': 7 }, scale);
    for (var t = 0; t <= BAR_MAX; t += 5) {
      el('line', { x1: barX(t), x2: barX(t), y1: 19, y2: 33, stroke: fine.ink, 'stroke-width': 2 }, scale);
    }
    var slideMark = el('path', { fill: '#924300', d: 'M0 17 l-12 -15 h24 Z' }, scale);
    var tipMark = el('path', { fill: red }, scale);
    var nowMark = el('circle', { r: 9, cy: BAR_Y, fill: blue, stroke: fine.paper, 'stroke-width': 2 }, scale);
    plate.insertAdjacentHTML('beforeend',
      '<div class="ro-ticks"><span>0</span><span>5</span><span>10</span><span>15</span><span>20</span></div>' +
      '<div class="ro-values"><span>● Now <b></b></span><span>▼ Grip <b></b></span><span>▲ Lift <b></b></span> m/s²</div>');
    var values = plate.querySelectorAll('.ro-values b');

    var controls = document.createElement('div');
    controls.className = 'wt-controls';
    function row(id, label, min, max, step, value) {
      return '<div class="w-controls"><label for="' + uid + '-' + id + '">' + label + '</label>' +
        '<input id="' + uid + '-' + id + '" type="range" min="' + min + '" max="' + max + '" step="' + step +
        '" value="' + value + '"><output for="' + uid + '-' + id + '"></output></div>';
    }
    controls.innerHTML =
      row('a', 'Cornering (<i>a</i>)', 0, 15, 0.1, 8) +
      row('h', 'Centre height (<i>h</i>)', 0.3, 2.2, 0.05, 0.5) +
      row('t', 'Track (<i>L</i>)', 1, 2.6, 0.05, 1.6) +
      row('mu', 'Tyre grip (<i>μ</i>)', 0.1, 1.2, 0.05, 1);
    root.appendChild(controls);
    function input(id) { return controls.querySelector('#' + uid + '-' + id); }
    function output(id) { return controls.querySelector('output[for="' + uid + '-' + id + '"]'); }
    var inA = input('a'), inH = input('h'), inT = input('t'), inMu = input('mu');

    var readout = document.createElement('div');
    readout.className = 'w-readout';
    readout.setAttribute('aria-live', 'polite');
    root.appendChild(readout);

    function update() {
      var a = parseFloat(inA.value), h = parseFloat(inH.value);
      var track = parseFloat(inT.value), mu = parseFloat(inMu.value);
      output('a').textContent = fmt(a, 1) + ' m/s² (' + fmt(a / G, 2) + ' g)';
      output('h').textContent = fmt(h, 2) + ' m';
      output('t').textContent = fmt(track, 2) + ' m';
      output('mu').textContent = fmt(mu, 2);

      var aGrip = mu * G, aLift = G * (track / 2) / h;
      var aNow = Math.min(a, aGrip);           // the tyres cannot give more
      var slides = a > aGrip && aGrip < aLift;
      var tips = aNow >= aLift;
      var shift = Math.min(aNow / G * h / (track / 2), 1); // load moved, as a share of half the weight

      // The vehicle, upright or tipped about its outside contact point.
      var wR = VEHICLES[current].wheel * S, wW = 0.26 * S, half = track / 2 * S;
      // A fixed roof allowance leaves the centre marker inside even at the lowest setting.
      var top = GROUND - (h + 0.95) * S, floor = GROUND - Math.min(0.3, h - 0.15) * S;
      var left = CX - half - 20, right = CX + half + 20;
      if (current === 'truck') {
        body.setAttribute('d', 'M' + left + ' ' + floor + ' V' + top + ' H' + right + ' V' + floor + ' Z');
        detail.setAttribute('d', 'M' + (left + 10) + ' ' + (floor - 28) + ' V' + (top + 10) +
          ' H' + (right - 10) + ' V' + (floor - 28) + ' Z M' + CX + ' ' + (top + 10) + ' V' + (floor - 28));
      } else {
        body.setAttribute('d', 'M' + left + ' ' + floor + ' v-54 L' + (left + 32) + ' ' + top +
          ' H' + (right - 32) + ' L' + right + ' ' + (floor - 54) + ' V' + floor + ' Z');
        detail.setAttribute('d', 'M' + (left + 15) + ' ' + (floor - 54) + ' L' + (left + 40) + ' ' +
          (top + 10) + ' H' + (right - 40) + ' L' + (right - 15) + ' ' + (floor - 54) + ' Z');
      }
      lamps.setAttribute('d', 'M' + (left + 8) + ' ' + (floor - 20) + ' h25 v11 h-25 Z M' +
        (right - 8) + ' ' + (floor - 20) + ' h-25 v11 h25 Z');
      [CX - half, CX + half].forEach(function (x, i) {
        wheels[i].setAttribute('x', x - wW / 2); wheels[i].setAttribute('width', wW);
        wheels[i].setAttribute('y', GROUND - 2 * wR); wheels[i].setAttribute('height', 2 * wR);
      });
      var pivotX = CX + half + wW / 2, ang = tips ? TIP_DEG : 0, rad = ang * Math.PI / 180;
      veh.setAttribute('transform', 'rotate(' + ang + ' ' + pivotX + ' ' + GROUND + ')');
      var cx0 = CX - pivotX, cy0 = -h * S;
      var comX = pivotX + cx0 * Math.cos(rad) - cy0 * Math.sin(rad);
      var comY = GROUND + cx0 * Math.sin(rad) + cy0 * Math.cos(rad);
      com.setAttribute('transform', 'translate(' + comX + ',' + comY + ')');

      // Weight down, carrying on outwards, and the two added up; on the vehicle, the line of that
      // push runs from the centre of mass to the road.
      var fx = FORCE_PX * aNow / G;
      weight(IX, IY, IX, IY + FORCE_PX);
      carry(IX, IY, IX + fx, IY);
      both(IX, IY, IX + fx, IY + FORCE_PX);
      var hitX = comX + (GROUND - comY) * aNow / G;
      reach.setAttribute('x1', comX); reach.setAttribute('y1', comY);
      reach.setAttribute('x2', hitX); reach.setAttribute('y2', GROUND);
      land.setAttribute('cx', hitX); land.setAttribute('cy', GROUND);
      land.setAttribute('fill', tips ? red : fine.ink);

      [[CX - half, 1 - shift], [CX + half, 1 + shift]].forEach(function (d, i) {
        var o = loads[i], len = LOAD_PX * d[1] / 2, x = d[0];
        o.arrow(x, LOAD_TIP + len, x, LOAD_TIP);
        o.rest.setAttribute('x1', x - 20); o.rest.setAttribute('x2', x + 20);
        o.rest.setAttribute('y1', LOAD_TIP + LOAD_PX / 2); o.rest.setAttribute('y2', LOAD_TIP + LOAD_PX / 2);
        o.label.textContent = i === 0 && tips ? 'lifts' : share(d[1] * 50);
      });

      slideMark.setAttribute('transform', 'translate(' + barX(aGrip) + ' 0)');
      tipMark.setAttribute('transform', 'translate(' + barX(aLift) + ' 0)');
      tipMark.setAttribute('d', aLift > BAR_MAX ? 'M0 34 l18 8 -18 8 Z' : 'M0 35 l-12 15 h24 Z');
      nowMark.setAttribute('cx', barX(aNow));
      [aNow, aGrip, aLift].forEach(function (value, i) { values[i].textContent = fmt(value, 1); });

      var said = 'The tyres can give up to ' + fmt(aGrip, 1) + ' m/s² sideways, and the inside wheels lift at ' +
        fmt(aLift, 1) + ' m/s². ';
      said += tips ? '<strong>It tips:</strong> the combined push lands outside the outside wheels.'
        : slides ? '<strong>It slides:</strong> the tyres give up before the vehicle can tip.'
        : '<strong>It holds:</strong> the inside wheels still carry ' + share((1 - shift) * 50) + ' of the weight.';
      // The point of no return: the lean that puts the centre of mass right above the outside wheels.
      said += ' Past a lean of <strong>' + fmt(Math.atan((track / 2) / h) * 180 / Math.PI) + '°</strong>, ' +
        'its centre of mass is above the outside wheels and it falls over even without the push.';
      readout.innerHTML = said;
      svg.setAttribute('aria-label', 'A vehicle from behind, turning left. ' + readout.textContent);
    }
    [inA, inH, inT, inMu].forEach(function (i) { i.addEventListener('input', update); });
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.rollover = make;
})();
