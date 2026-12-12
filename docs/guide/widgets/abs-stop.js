// Same sedan and tyre curve as slip-grip.js. Ideal straight stop, constant tyre force
// until rest. GroundDriveSpec.grip_curve gives 1 at 0.12 slip and 0.8 at lock.
(function () {
  'use strict';
  var MASS = 1150, MU = 1.05, LOCKED = 0.8;
  var START = 100 / 3.6; // m/s
  var DRY = MU * 9.81, WET = 0.75;
  var DURATION = START / (DRY * WET * LOCKED); // longest stop, locked on wet asphalt

  function make(root) {
    var id = 'stop' + Math.random().toString(36).slice(2, 8);
    root.innerHTML =
      '<svg viewBox="0 0 400 316" role="img" fill="var(--fig-ink)" font-size="17">' +
        '<text x="4" y="16" font-weight="600">Car speed (km/h)</text>' +
        '<path d="M38 32H384 M38 102H384" stroke="var(--fig-grid)"/>' +
        '<path d="M38 32V172H384" fill="none" stroke="currentColor"/>' +
        '<g text-anchor="end"><text x="30" y="37">100</text><text x="30" y="107">50</text><text x="30" y="177">0</text></g>' +
        '<text x="38" y="192" text-anchor="middle">0</text>' +
        '<text x="211" y="213" text-anchor="middle">Time since braking began (s)</text>' +
        '<path class="cursor" stroke="var(--fig-muted)" stroke-dasharray="3 3"/>' +
        '<text x="4" y="240" font-weight="600">Tyre friction during braking</text>' +
      '</svg>' +
      '<div class="w-controls">' +
        '<label for="' + id + '-time">Time</label>' +
        '<input id="' + id + '-time" type="range" min="0" max="100" value="60">' +
        '<output for="' + id + '-time"></output>' +
        '<label for="' + id + '-road">Road</label>' +
        '<select id="' + id + '-road"><option>Dry asphalt</option><option>Wet road</option></select>' +
      '</div>' +
      '<div class="w-readout" aria-live="polite"></div>';
    var svg = root.querySelector('svg');
    var slider = root.querySelector('input'), road = root.querySelector('select');
    var out = root.querySelector('output'), readout = root.querySelector('.w-readout');
    var cursor = svg.querySelector('.cursor');

    function draw(name, attrs) {
      var node = document.createElementNS('http://www.w3.org/2000/svg', name);
      for (var key in attrs) node.setAttribute(key, attrs[key]);
      svg.appendChild(node);
      return node;
    }

    // Keep the same time axis when changing road surface.
    function x(fraction) { return 38 + 346 * fraction; }
    [1, 2, 3, 4].forEach(function (second) {
      var px = x(second / DURATION);
      draw('path', { d: 'M' + px + ' 32V172', stroke: 'var(--fig-grid)' });
      draw('text', { x: px, y: 192, 'text-anchor': 'middle' }).textContent = second;
    });

    function series(label, grip, colour, y, dash) {
      var line = { stroke: colour, 'stroke-width': 3, 'stroke-dasharray': dash, fill: 'none' };
      var trace = draw('path', line);
      var dot = draw('circle', { fill: colour, r: 5, stroke: 'var(--surface)', 'stroke-width': 1.5 });
      draw('path', Object.assign({ d: 'M4 ' + y + 'h26' }, line));
      draw('text', { x: 36, y: y + 5 }).textContent = label;
      draw('rect', { x: 156, y: y - 7, width: 170, height: 14, fill: 'var(--fig-grid)' });
      var bar = draw('rect', { x: 156, y: y - 7, height: 14, fill: colour });
      var force = draw('text', { x: 396, y: y + 5, 'text-anchor': 'end' });

      return function (fraction, surface) {
        var a = DRY * surface * grip;
        var end = WET * LOCKED / (surface * grip);
        trace.setAttribute('d', 'M38 32L' + x(end) + ' 172H384');
        var speed = START * Math.max(0, 1 - fraction / end);
        var distance = (START * START - speed * speed) / (2 * a);
        dot.setAttribute('cx', x(fraction));
        dot.setAttribute('cy', 172 - 140 * speed / START);
        bar.setAttribute('width', 170 * a / DRY);
        force.textContent = (MASS * a / 1000).toFixed(1) + ' kN';
        return '<strong>' + label + '</strong> · ' + Math.round(speed * 3.6) + ' km/h · ' +
          distance.toFixed(1) + ' m';
      };
    }

    var abs = series('With ABS', 1, 'var(--fig-blue)', 264, 'none');
    var locked = series('Without ABS', LOCKED, 'var(--fig-orange)', 294, '8 4');

    function update() {
      var surface = road.selectedIndex ? WET : 1;
      var peak = DRY * surface;
      var fraction = Number(slider.value) / 100;
      out.textContent = (DURATION * fraction).toFixed(2) + ' s';
      slider.setAttribute('aria-valuetext', out.textContent);
      cursor.setAttribute('d', 'M' + x(fraction) + ' 32V172');
      readout.innerHTML = abs(fraction, surface) + '<br>' + locked(fraction, surface);
      svg.setAttribute('aria-label', 'Both cars start at 100 km/h. With ABS, tyre friction is ' +
        (MASS * peak / 1000).toFixed(1) + ' kN and the car stops in ' + (START / peak).toFixed(2) +
        ' s. Without ABS, all four wheels lock. Tyre friction is ' +
        (MASS * peak * LOCKED / 1000).toFixed(1) + ' kN and the car stops in ' + (START / (peak * LOCKED)).toFixed(2) + ' s.');
    }
    slider.addEventListener('input', update);
    road.addEventListener('change', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['abs-stop'] = make;
})();
