// Illustrative two- and six-speed constant-mesh gearboxes. Tooth counts and speed are teaching values.
(function () {
  'use strict';

  var INPUT_RPM = 14; // Slow enough to follow the rotation marks.
  var GEAR_PAIRS = [
    { x: 115, input: 16, output: 32 },
    { x: 269, input: 20, output: 28 }
  ];
  // The same 48-tooth total keeps the shaft spacing constant. The steps
  // get closer towards the two overdrive gears.
  var SIX_SPEED = [
    { x: 67, input: 12, output: 36 },
    { x: 181, input: 17, output: 31 },
    { x: 259, input: 20, output: 28 },
    { x: 373, input: 23, output: 25 },
    { x: 447, input: 26, output: 22 },
    { x: 561, input: 28, output: 20 }
  ];
  var GEARS = ['Neutral', 'First', 'Second', 'Third', 'Fourth', 'Fifth', 'Sixth'];
  var widgetCount = 0;

  // Work along the shafts, then rotate the whole assembly. In this projection
  // the second axis is 120 degrees from the first and the third points up-left.
  var GAP = 72;
  var DX = -GAP * 0.544;
  var DY = GAP * 0.943;
  var FACE = 'matrix(-.544 .943 -.544 -.943 0 0)';

  function gearOutline(teeth) {
    var points = [];
    for (var tooth = 0; tooth < teeth; tooth++) {
      [-0.5, -0.23, -0.12, 0.12, 0.23].forEach(function (offset, edge) {
        var angle = (tooth + offset) * 2 * Math.PI / teeth;
        var radius = 1.5 * teeth + (edge === 2 || edge === 3 ? 1.6 : -1.8);
        points.push([Math.cos(angle) * radius, Math.sin(angle) * radius]);
      });
    }
    return points;
  }

  // Join each visible edge of the rotating outline to its matching edge
  // on the rear face. The two faces are 12 drawing units apart.
  function gearSides(points, degrees) {
    var angle = degrees * Math.PI / 180;
    var a = Math.cos(angle) + Math.sin(angle);
    var b = Math.cos(angle) - Math.sin(angle);
    var path = '';
    var x, y;
    for (var i = 0; i <= points.length; i++) {
      var p = points[i % points.length];
      var nextX = Math.round(-.544 * (a * p[0] + b * p[1]) * 10) / 10;
      var nextY = Math.round(.943 * (b * p[0] - a * p[1]) * 10) / 10;
      if (i && nextY < y) {
        path += `M${x - 6} ${y}h12L${nextX + 6} ${nextY}h-12Z`;
      }
      x = nextX;
      y = nextY;
    }
    return path;
  }

  function gear(id, teeth, rotation) {
    var radius = 1.5 * teeth;
    var shape = id + '-' + rotation;
    return `
      <g color="var(--fig-ink)" data-gear="${rotation}">
        <defs><polygon id="${shape}" points="${gearOutline(teeth).join(' ')}"/></defs>
        <g transform="translate(-6 0) ${FACE}">
          <g data-rotation="${rotation}">
            <use href="#${shape}" fill="var(--fig-grid)" stroke="var(--fig-muted)"/>
          </g>
        </g>
        <path data-sides="${rotation}" data-teeth="${teeth}" fill="var(--fig-grid)"
          stroke="var(--fig-muted)" stroke-width=".7" stroke-linejoin="round"/>
        <g transform="translate(6 0) ${FACE}">
          <g data-rotation="${rotation}">
            <use href="#${shape}" fill="var(--fig-fill)" stroke="currentColor" stroke-width="1.4"/>
            <circle r="${radius - 4}" fill="currentColor" fill-opacity="var(--tint, .05)" stroke="currentColor"/>
            <path d="M13 0H${radius - 6}" stroke="currentColor" stroke-width="3" stroke-linecap="round"/>
            <circle cx="${-radius + 7}" r="2.4" fill="currentColor"/>
          </g>
          <circle r="11" fill="var(--fig-grid)" stroke="currentColor" stroke-width="2"/>
        </g>
      </g>`;
  }

  // A round section seen end-on projects to an ellipse. The flanks carry
  // longitudinal marks so the shaft's spin is visible between the gears.
  function cylinder(start, end, radius, color, stripes) {
    var rx = .77 * radius;
    var ry = 1.334 * radius;
    return `
      <g fill="${color}" stroke="var(--fig-muted)" stroke-width=".9">
        <path d="M${start} ${-ry}H${end}V${ry}H${start}A${rx} ${ry} 0 0 1 ${start} ${-ry}Z"/>
        <ellipse cx="${end}" rx="${rx}" ry="${ry}"/>
        <path d="M${start} ${-ry + 2}H${end}" stroke="white" stroke-opacity=".45" stroke-width="1.6"/>
        ${stripes ? `<path data-stripes="${stripes}" data-start="${start}" data-end="${end}"
          data-radius="${radius}" stroke="var(--fine-ink)"
          stroke-width="2" fill="none"/>` : ''}
      </g>`;
  }

  function shaft(start, end, rotation) {
    return cylinder(start, end, 6, 'var(--fig-grid)', rotation) + `
      <g transform="translate(${end} 0) ${FACE}">
        <path data-rotation="${rotation}" d="M0 0H5" stroke="var(--fig-ink)" stroke-width="2"/>
      </g>`;
  }

  function collar(id) {
    var blue = 'var(--mg-collar)';
    return `<g data-collar>
      <clipPath id="${id}-sleeve"><path d="M-34 -25H33V-12H21A6.93 12 0 0 0 21 12H33V25H-34Z"/></clipPath>
      <g clip-path="url(#${id}-sleeve)">
      ${cylinder(-21, -14, 12, blue, 'output')}
      ${cylinder(-14, -6, 17, blue, 'output')}
      ${cylinder(-6, 6, 14, blue, 'output')}
      ${cylinder(6, 14, 17, blue, 'output')}
      ${cylinder(14, 21, 12, blue, 'output')}
      </g>
    </g>`;
  }

  function gearRPM(pair) {
    return INPUT_RPM * pair.input / pair.output;
  }

  function shaftAssembly(id, pairs, output, end) {
    var rotation = output ? 'output' : 'input';
    var parts = shaft(output ? pairs[0].x - 63 : 0, pairs[0].x - 6, rotation);
    pairs.forEach(function (pair, i) {
      var name = (output ? 'loose' : 'fixed') + i;
      parts += `<g transform="translate(${pair.x} 0)">${gear(id, pair[rotation], name)}</g>`;
      var next = pairs[i + 1];
      var stop = next ? next.x - 6 : end;
      if (output && i % 2 === 0) {
        parts += cylinder(pair.x + 6, stop, 9, 'var(--fig-grid)', 'output');
        parts += collar(id + '-' + i);
      } else {
        parts += shaft(pair.x + 6, stop, rotation);
      }
    });
    return parts;
  }

  // Face-on comparison. Keep shaft spacing and the 2:1 reduction the same.
  function reverseView(reverse) {
    var input = reverse ? 14 : 16;
    var output = 2 * input;
    var idler = 12;
    var x = 36, y = 76;
    var title = reverse ? 'Reverse' : 'Forward';
    var description = reverse
      ? 'The input turns clockwise, the idler anticlockwise and the output clockwise.'
      : 'The input turns clockwise and the output anticlockwise.';

    function wheel(cx, cy, teeth, phase, clockwise, color) {
      var radius = 1.5 * teeth;
      var r = radius * .56;
      var sign = clockwise ? 1 : -1;
      var period = 60 * teeth / (INPUT_RPM * input);
      return `<g transform="translate(${cx} ${cy})" color="var(--fig-${color})">
        <g transform="rotate(${phase})">
          <g class="reverse-rotor" style="animation-duration:${period}s;animation-direction:${clockwise ? 'normal' : 'reverse'}">
            <polygon points="${gearOutline(teeth).join(' ')}" fill="currentColor" fill-opacity=".12" stroke="currentColor"/>
            <path d="M${r + 2} 0H${radius - 5}" stroke="currentColor" stroke-width="2.5"/>
            <circle cx="${radius - 5}" r="2.3" fill="currentColor"/>
          </g>
        </g>
        <circle r="4" fill="var(--fig-grid)" stroke="currentColor"/>
        <g transform="scale(${sign} 1)" fill="currentColor">
          <path d="M${-r} 0A${r} ${r} 0 1 1 ${r} 0" fill="none" stroke="currentColor" stroke-width="2"/>
          <path d="M${r - 3.5} -1h7l-3.5 6Z"/>
        </g>
      </g>`;
    }

    var outputPhase = 180 / output;
    var extra = '';
    if (reverse) {
      // Locate the idler at the intersection of the two pitch-distance circles.
      var a = 1.5 * (input + idler);
      var b = 1.5 * (idler + output);
      var dx = (a * a - b * b + GAP * GAP) / (2 * GAP);
      var dy = Math.sqrt(a * a - dx * dx);
      // A tooth on one gear faces a gap on its neighbour at each contact.
      var first = Math.atan2(-dy, dx) * 180 / Math.PI;
      var second = Math.atan2(dy, GAP - dx) * 180 / Math.PI;
      var phase = ((input + idler) * first - 180) / idler;
      outputPhase = ((idler + output) * second - idler * phase - 180) / output;
      extra = wheel(x + dx, y - dy, idler, phase, false, 'green') +
        '<text x="55" y="15" fill="var(--fig-green)">Idler</text>';
    }
    return `<div><strong>${title}</strong>
      <svg viewBox="0 0 165 146" role="img" aria-label="${description}" text-anchor="middle" font-size="11" font-weight="600" fill="var(--fig-ink)">
        ${wheel(x, y, input, 0, true, 'blue')}
        ${extra}
        ${wheel(x + GAP, y, output, outputPhase, reverse, 'orange')}
        <text x="${x}" y="140">Input</text>
        <text x="${x + GAP}" y="140">Output</text>
      </svg>
      <span>${reverse ? 'Two meshes · same direction' : 'One mesh · opposite directions'}</span></div>`;
  }

  function make(root) {
    var playing = !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    function playback(update) {
      var bar = document.createElement('div');
      bar.className = 'coupling-controls mg-play';
      var button = document.createElement('button');
      button.type = 'button';
      bar.appendChild(button);
      root.appendChild(bar);
      function sync() {
        root.classList.toggle('mg-paused', !playing);
        button.textContent = playing ? 'Pause gears' : 'Play gears';
        if (update) update();
      }
      button.addEventListener('click', function () {
        playing = !playing;
        sync();
      });
      sync();
    }
    if (root.dataset.mode === 'reverse') {
      root.innerHTML = reverseView(false) + reverseView(true);
      playback();
      return;
    }
    var id = 'manual-gearbox-' + ++widgetCount;
    var six = root.dataset.gears === '6';
    var pairs = six ? SIX_SPEED : GEAR_PAIRS;
    var end = six ? 642 : 394;
    var controls = six ? `
      <div class="coupling-controls gear-selector" role="group" aria-label="Select a gear">
        ${[0, 1, 2, 3, 4, 5, 6].map(function (n) {
          return `<button type="button" data-select="${n}" aria-label="${n ? 'Gear ' + n : 'Neutral'}">${n || 'N'}</button>`;
        }).join('')}
      </div>` : `
      <div class="w-controls">
        <label for="${id}-collar">Slide the collar</label>
        <input id="${id}-collar" type="range" min="0" max="2" step="1" value="2">
        <output for="${id}-collar"></output>
      </div>`;
    root.innerHTML = `
      <div class="mg-readout"><span>Input <b>${INPUT_RPM} rpm</b></span>
        <span>Output <b data-result></b></span></div>
      <svg data-diagram viewBox="${six ? '-10 -16 676 326' : '0 -13 401 309'}" aria-hidden="true" focusable="false">
        <g data-assembly>
          <g transform="${six ? 'translate(53 34) rotate(9)' : 'translate(47 36) rotate(20)'}">
            ${shaftAssembly(id, pairs, false, six ? 609 : 326)}
            <g transform="translate(${DX} ${DY})">
              ${shaftAssembly(id, pairs, true, end)}
              ${pairs.map(function (pair, i) {
                // Project a vertical leader from the gear centre onto a common baseline.
                var offset = six ? 151 - pair.x * Math.tan(Math.PI / 20) : 89;
                var x = pair.x + offset * Math.tan((six ? 9 : 20) * Math.PI / 180);
                return `<g transform="translate(${x} ${offset})">
                  <text data-number text-anchor="middle" dominant-baseline="central"
                    font-size="${six ? 33 : 20}" font-weight="650" fill="var(--fine-ink)">
                    ${six ? i + 1 : gearRPM(pair) + ' rpm'}
                  </text></g>`;
              }).join('')}
            </g>
            <path data-drive fill="none" stroke="var(--fine-accent)" stroke-width="3.5"/>
          </g>
        </g>
      </svg>
      ${controls}
      ${six ? '<output class="mg-selected"></output>' : ''}`;

    var svg = root.querySelector('[data-diagram]');
    var slider = root.querySelector('input');
    var buttons = root.querySelectorAll('[data-select]');
    var sleeves = svg.querySelectorAll('[data-collar]');
    var drive = svg.querySelector('[data-drive]');
    var outputRPM = root.querySelector('[data-result]');
    var marks = svg.querySelectorAll('[data-number]');
    function layout() {
      var vertical = six && svg.clientWidth < 480;
      if (six) {
        svg.setAttribute('viewBox', vertical ? '0 0 326 676' : '-10 -16 676 326');
        svg.querySelector('[data-assembly]').setAttribute('transform',
          vertical ? 'translate(310 10) rotate(90)' : 'translate(0 0)');
      }
      marks.forEach(function (mark) {
        mark.setAttribute('transform', 'rotate(' + (six ? (vertical ? -99 : -9) : -20) + ')');
      });
    }
    layout();
    if (six) new ResizeObserver(layout).observe(root);
    var rotors = Array.from(svg.querySelectorAll('[data-rotation]'));
    var sides = Array.from(svg.querySelectorAll('[data-sides]'), function (el) {
      return { el: el, points: gearOutline(Number(el.dataset.teeth)) };
    });
    var stripes = Array.from(svg.querySelectorAll('[data-stripes]'));
    var outputGears = pairs.map(function (_, i) {
      return svg.querySelector('[data-gear="loose' + i + '"]');
    });
    var angles = { input: 0, output: 0 };
    pairs.forEach(function (pair, i) {
      // Centre a tooth gap opposite the input tooth at the mesh point.
      angles['loose' + i] = 180 / pair.output - 180;
    });
    var selected = null;
    var frame = null;
    var previousTime = null;

    // Only the collar for the selected gear moves away from centre.
    function selectGear(number) {
      selected = pairs[number - 1] || null;
      var label = GEARS[number];
      root.querySelector('output').textContent = label;
      if (slider) slider.setAttribute('aria-valuetext', label);
      var rpm = selected ? gearRPM(selected) : 0;
      outputRPM.textContent = Number(rpm.toFixed(1)) + ' rpm';
      marks.forEach(function (mark, i) {
        mark.setAttribute('text-decoration', i + 1 === number ? 'underline' : 'none');
      });
      buttons.forEach(function (button) {
        button.setAttribute('aria-pressed', Number(button.dataset.select) === number);
      });
      sleeves.forEach(function (sleeve, i) {
        var left = pairs[2 * i];
        var right = pairs[2 * i + 1];
        var center = (left.x + right.x) / 2;
        if (selected === left) center = left.x + 27;
        if (selected === right) center = right.x - 27;
        sleeve.classList.toggle('mg-engaged', selected === left || selected === right);
        sleeve.setAttribute('transform', 'translate(' + center + ' 0)');
      });
      var pair = selected;
      drive.setAttribute('display', pair ? 'inline' : 'none');
      if (pair) drive.setAttribute('d', `M0 0H${pair.x}l${DX} ${DY}H${end + DX}`);
      outputGears.forEach(function (el, i) {
        var free = pair !== pairs[i];
        el.setAttribute('color', free ? 'var(--fig-green)' : 'var(--fig-orange)');
        el.style.setProperty('--tint', free ? '.32' : '.05');
      });
    }

    function drawMotion() {
      sides.forEach(function (side) {
        side.el.setAttribute('d', gearSides(side.points, angles[side.el.dataset.sides]));
      });
      rotors.forEach(function (rotor) {
        rotor.setAttribute('transform', 'rotate(' + angles[rotor.dataset.rotation] + ')');
      });
      stripes.forEach(function (path) {
        var data = path.dataset;
        var d = '';
        // Only the near half of each cylinder is visible.
        for (var i = 0; i < 3; i++) {
          var angle = (angles[data.stripes] + 120 * i - 45) * Math.PI / 180;
          if (Math.cos(angle) <= 0) continue;
          var x = -.77 * data.radius * Math.cos(angle);
          var y = -1.334 * data.radius * Math.sin(angle);
          d += `M${+data.start + x} ${y}H${+data.end + x}`;
        }
        path.setAttribute('d', d);
      });
    }

    function step(now) {
      if (!root.isConnected) return;
      var turn = previousTime === null ? 0 : Math.min((now - previousTime) / 1000, 0.05) * INPUT_RPM * 6;
      previousTime = now;
      angles.input = (angles.input + turn) % 360;
      var pair = selected;
      if (pair) angles.output = (angles.output - turn * pair.input / pair.output) % 360;
      pairs.forEach(function (gears, i) {
        angles['fixed' + i] = angles.input;
        var name = 'loose' + i;
        angles[name] = (angles[name] - turn * gears.input / gears.output) % 360;
      });
      drawMotion();
      frame = requestAnimationFrame(step);
    }

    if (slider) slider.addEventListener('input', function () {
      selectGear([1, 0, 2][slider.valueAsNumber]);
    });
    buttons.forEach(function (button) {
      button.addEventListener('click', function () {
        selectGear(Number(button.dataset.select));
      });
    });
    selectGear(2);
    var visible = true;
    function schedule() {
      cancelAnimationFrame(frame);
      previousTime = null;
      if (playing && visible) frame = requestAnimationFrame(step);
    }
    step(0); // Initialise every rotor even with reduced motion.
    playback(schedule);
    var observer = new IntersectionObserver(function (entries) {
      if (!root.isConnected) observer.disconnect();
      visible = entries[entries.length - 1].isIntersecting;
      schedule();
    });
    observer.observe(svg);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['manual-gearbox'] = make;
})();
