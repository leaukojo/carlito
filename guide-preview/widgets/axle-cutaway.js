// Animated section through a representative rear axle with a 4:1 final drive.
(function () {
  'use strict';

  var FINAL_DRIVE = 4;
  var TURN_OFFSET = 0.34; // Half the rear track divided by the axle midpoint's turn radius
  var RPM_PER_ANIMATION_TURN = 2400;
  var CUTAWAY_WIDTH = 600;
  var CUTAWAY_HEIGHT = 243;
  var TAU = 2 * Math.PI;
  var widgetCount = 0;

  function make(root) {
    var id = 'final-drive-' + ++widgetCount;
    root.innerHTML = `
      <canvas class="driveline-cutaway-scene" width="${CUTAWAY_WIDTH}" height="${CUTAWAY_HEIGHT}" role="img"
        aria-label="Schematic cutaway. The pinion drives the ring gear fastened to the carrier.
          Inside the carrier, two spider gears mesh with the side gears on the left and right half-shafts."></canvas>
      <div class="driveline-cutaway-speeds">
        <div><span>Left wheel</span><strong data-wheel-speed="left"></strong><small data-wheel-path="left"></small></div>
        <div><span>Pinion → carrier</span><strong data-final-drive-speeds></strong><small>${FINAL_DRIVE}:1 final drive</small></div>
        <div><span>Right wheel</span><strong data-wheel-speed="right"></strong><small data-wheel-path="right"></small></div>
      </div>
      <div class="w-controls">
        <label for="${id}-speed">Pinion speed</label>
        <input id="${id}-speed" type="range" min="0" max="4000" step="100" value="1200">
        <output for="${id}-speed" aria-live="off"></output>
      </div>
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

    var canvas = root.querySelector('canvas');
    var context = canvas.getContext('2d');
    var paint = context && cutawayPainter(context);
    var speed = root.querySelector('input[type="range"]');
    var output = root.querySelector('output');
    var showSpeeds = cutawayReadout(root);
    var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
    var phase = { prop: 0, carrier: 0, left: 0, right: 0, spider: 0 };
    var parts = ['prop', 'carrier', 'left', 'right'];
    var visible = !('IntersectionObserver' in window);
    var result, previous, frame = null;

    function update() {
      var prop = speed.valueAsNumber;
      var carrier = prop / FINAL_DRIVE;
      var turn = Number(root.querySelector('input[name="' + id + '-turn"]:checked').value);
      result = {
        prop: prop,
        carrier: carrier,
        left: carrier * (1 - turn * TURN_OFFSET),
        right: carrier * (1 + turn * TURN_OFFSET),
        turn: turn
      };
      output.value = whole(prop) + ' rpm';
      speed.setAttribute('aria-valuetext', output.value);
      showSpeeds(result);
    }

    function draw(now) {
      frame = null;
      if (!canvas.isConnected || !visible) return;
      var elapsed = previous === undefined ? 0 : Math.min((now - previous) / 1000, 0.05);
      previous = now;
      var rate = elapsed * (reducedMotion.matches ? 0.25 : 1) * TAU / RPM_PER_ANIMATION_TURN;
      parts.forEach(function (part) { phase[part] = (phase[part] + result[part] * rate) % TAU; });
      // Equal illustrative side and spider gears spin at the carrier-relative side speed.
      phase.spider = (phase.spider + (result.right - result.carrier) * rate) % TAU;

      var cssWidth = canvas.clientWidth;
      if (cssWidth > 0) {
        var width = Math.round(cssWidth * Math.min(window.devicePixelRatio || 1, 2));
        var height = Math.round(width * CUTAWAY_HEIGHT / CUTAWAY_WIDTH);
        if (canvas.width !== width || canvas.height !== height) {
          canvas.width = width;
          canvas.height = height;
        }
        context.setTransform(width / CUTAWAY_WIDTH, 0, 0, height / CUTAWAY_HEIGHT, 0, 0);
        paint(result, phase, cssWidth);
      }
      frame = requestAnimationFrame(draw);
    }

    speed.addEventListener('input', update);
    root.querySelector('.driveline-picker').addEventListener('change', update);
    update();
    if (!paint) return;
    if (visible) {
      frame = requestAnimationFrame(draw);
    } else {
      var observer = new IntersectionObserver(function (entries) {
        if (!canvas.isConnected) {
          observer.disconnect();
          return;
        }
        visible = entries[0].isIntersecting;
        if (visible && frame === null) {
          previous = undefined;
          frame = requestAnimationFrame(draw);
        }
      });
      observer.observe(canvas);
    }
  }

  function cutawayReadout(root) {
    var finalDrive = root.querySelector('[data-final-drive-speeds]');
    var wheelSpeeds = root.querySelectorAll('[data-wheel-speed]');
    var wheelPaths = root.querySelectorAll('[data-wheel-path]');
    return function (result) {
      finalDrive.textContent = whole(result.prop) + ' → ' + whole(result.carrier) + ' rpm';
      wheelSpeeds.forEach(function (element) {
        element.textContent = whole(result[element.dataset.wheelSpeed]) + ' rpm';
      });
      wheelPaths.forEach(function (element) {
        var inside = element.dataset.wheelPath === (result.turn > 0 ? 'left' : 'right');
        element.textContent = result.turn ? (inside ? 'Inside' : 'Outside') : '';
        element.dataset.position = result.turn ? (inside ? 'inside' : 'outside') : '';
      });
    };
  }

  function cutawayPainter(ctx) {
    var metal = '#7698ad';
    var drive = '#83ddd9';
    var side = '#ffda8b';
    var spider = '#b7b0fd';

    // The x-axis runs across the axle. The pinion runs at right angles to it along y.
    function point(p) {
      return [293 + 1.7 * p[0] + 0.76 * p[1], 113 - 1.18 * p[2] + 0.52 * p[1] - 0.12 * p[0]];
    }

    function path(points) {
      points.forEach(function (p, i) {
        var xy = point(p);
        if (i) ctx.lineTo(xy[0], xy[1]);
        else ctx.moveTo(xy[0], xy[1]);
      });
    }

    function line(points, color, width) {
      ctx.beginPath();
      path(points);
      ctx.strokeStyle = color;
      ctx.lineWidth = width;
      ctx.stroke();
    }

    function aroundAxle(x, radius, angle) {
      return [x, radius * Math.cos(angle), radius * Math.sin(angle)];
    }

    function arc(at, radius, start, span, steps) {
      return Array.from({ length: steps + 1 }, function (_, i) {
        return at(radius, start + span * i / steps);
      });
    }

    function gear(at, angle, teeth, radius, color, hole) {
      var outline = [];
      for (var tooth = 0; tooth < teeth; tooth++) {
        var start = angle + tooth * TAU / teeth;
        outline.push(at(radius - 2.7, start), at(radius, start + 0.18 * TAU / teeth),
          at(radius, start + 0.62 * TAU / teeth), at(radius - 2.7, start + 0.80 * TAU / teeth));
      }
      ctx.beginPath();
      path(outline);
      ctx.closePath();
      if (hole) {
        path(arc(at, hole, 0, TAU, 40));
        ctx.closePath();
      }
      ctx.fillStyle = '#182a3a';
      ctx.fill('evenodd');
      ctx.strokeStyle = color;
      ctx.lineWidth = 1.6;
      ctx.stroke();
      line([at(hole || radius * 0.24, angle), at(radius - 1, angle)], color, 3.5);
    }

    function sideGear(sign, angle) {
      function faceAt(x) { return function (r, a) { return aroundAxle(x * sign, r, a); }; }
      gear(faceAt(34), angle, 12, 28, side);
      line([aroundAxle(sign * 34, 24, angle), aroundAxle(sign * 22, 18, angle)], side, 2);
      gear(faceAt(22), angle, 12, 20, side);
    }

    function spiderGear(sign, carrier, phase) {
      var c = Math.cos(carrier), s = Math.sin(carrier);
      function faceAt(distance) {
        return function (radius, angle) {
          var cross = radius * Math.sin(angle);
          return [radius * Math.cos(angle), distance * sign * c - cross * s, distance * sign * s + cross * c];
        };
      }
      gear(faceAt(27), phase * sign, 12, 22, spider);
      gear(faceAt(18), phase * sign, 12, 15, spider);
    }

    function axleArrow(x, angle, color) {
      function at(radius, a) { return aroundAxle(x, radius, a); }
      line(arc(at, 21, angle - 1.65, 1.48, 12), color, 3.5);
      ctx.beginPath();
      path([at(21, angle + 0.18), at(26, angle - 0.29), at(16, angle - 0.29)]);
      ctx.closePath();
      ctx.fillStyle = color;
      ctx.fill();
    }

    function label(text, x, y, anchor, font) {
      var xy = point(anchor);
      ctx.font = '600 ' + font + 'px system-ui, sans-serif';
      ctx.textBaseline = 'middle';
      ctx.textAlign = 'center';
      var width = ctx.measureText(text).width + 10;
      ctx.beginPath();
      ctx.moveTo(x, y);
      ctx.lineTo(xy[0], xy[1]);
      ctx.strokeStyle = '#8aa8bd';
      ctx.lineWidth = 1;
      ctx.stroke();
      ctx.fillStyle = '#142737';
      ctx.fillRect(x - width / 2, y - font / 2 - 3, width, font + 6);
      ctx.fillStyle = '#e9f4fa';
      ctx.fillText(text, x, y);
    }

    return function paint(result, phase, width) {
      ctx.fillStyle = '#142737';
      ctx.fillRect(0, 0, CUTAWAY_WIDTH, CUTAWAY_HEIGHT);
      ctx.lineCap = 'round';
      ctx.lineJoin = 'round';

      // The ring gear is fixed to the carrier rails around the open center.
      function ring(r, a) { return aroundAxle(-42, r, a); }
      gear(ring, phase.carrier, 48, 60, drive, 47);
      [0, Math.PI].forEach(function (offset) {
        var angle = phase.carrier + offset;
        line([aroundAxle(-42, 47, angle), aroundAxle(41, 36, angle)], metal, 4);
      });
      line(arc(function (r, a) { return aroundAxle(41, r, a); }, 36, 0, TAU, 32), metal, 2);
      line([[-116, 0, 0], [-31, 0, 0]], side, 6);
      line([[31, 0, 0], [116, 0, 0]], side, 6);

      var pin = phase.carrier;
      line([aroundAxle(0, 35, pin), aroundAxle(0, 35, pin + Math.PI)], metal, 5);
      var nearerSpider = Math.cos(pin) >= 0 ? 1 : -1;
      spiderGear(-nearerSpider, pin, phase.spider);
      sideGear(-1, phase.left);
      sideGear(1, phase.right);
      spiderGear(nearerSpider, pin, phase.spider);

      // The visible pinion face sits under the ring gear's teeth.
      line([[-44, 22, -53], [-44, 86, -53]], drive, 7);
      gear(function (r, a) {
        return [-44 + r * Math.cos(a), 30, -53 + r * Math.sin(a)];
      }, -phase.prop, 12, 15, drive);

      if (result.carrier > 0) {
        axleArrow(-115, phase.left, result.turn < 0 ? side : drive);
        axleArrow(115, phase.right, result.turn > 0 ? side : drive);
      }
      var font = Math.max(14, 10 * CUTAWAY_WIDTH / width);
      label('Ring gear', 91, 28, [-42, -18, 54], font);
      label('Pinion', 108, 206, [-44, 30, -53], font);
      label('Spider gears', 350, 25, aroundAxle(0, 24, pin + (nearerSpider < 0 ? Math.PI : 0)), font);
      label('Carrier', 486, 69, [41, 0, 36], font);
      label('Side gears', 475, 180, [22, 0, -12], font);
    };
  }

  function whole(value) {
    return Math.round(value).toLocaleString('en');
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['axle-cutaway'] = make;
})();
