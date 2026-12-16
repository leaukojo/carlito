// Compare two cars braking from the same speed on a shared distance scale.
(function () {
  'use strict';
  var MU = 1.05, LOCKED = 0.8, WET = 0.75, id = 0;
  function make(root) {
    var key = 'abs-stop-' + (++id);
    function car(name, colour) {
      return '<g class="' + name + '" fill="' + colour + '">' +
        '<rect x="-26" y="-10" width="26" height="20" rx="5"/>' +
        '<path d="M-17 -7h8l4 3v8l-4 3h-8z" fill="var(--surface)" opacity=".8"/>' +
        '<path d="M-23 -11h5m9 0h5m-19 22h5m9 0h5" stroke="var(--fig-ink)" stroke-width="2.5" stroke-linecap="round"/></g>';
    }
    root.innerHTML =
      '<div class="coupling-controls" role="group" aria-label="Road surface">' +
      '<button type="button" data-road="dry" aria-pressed="true">Dry asphalt</button>' +
      '<button type="button" data-road="wet" aria-pressed="false">Wet asphalt</button></div>' +
      '<div class="w-controls"><label for="' + key + '-speed">Initial speed</label>' +
      '<input id="' + key + '-speed" type="range" min="30" max="130" step="10" value="100">' +
      '<output for="' + key + '-speed"></output></div>' +
      '<svg viewBox="0 0 440 218" role="img" fill="var(--fig-ink)" font-size="14">' +
      '<text x="12" y="19" font-weight="600">With ABS</text><text class="abs-result" x="428" y="19" text-anchor="end"/>' +
      '<rect x="12" y="30" width="416" height="44" rx="5" fill="var(--fig-grid)" opacity=".6"/>' +
      '<path d="M12 52H428" stroke="var(--fig-muted)" stroke-dasharray="7 6" opacity=".4"/>' +
      '<text x="12" y="104" font-weight="600">Locked wheels</text><text class="lock-result" x="428" y="104" text-anchor="end"/>' +
      '<rect x="12" y="115" width="416" height="44" rx="5" fill="var(--fig-grid)" opacity=".6"/>' +
      '<path d="M12 137H428" stroke="var(--fig-muted)" stroke-dasharray="7 6" opacity=".4"/>' +
      '<g class="ticks" font-size="12" fill="var(--fig-muted)"/>' +
      '<path class="stop-reference" stroke="var(--fig-blue)" stroke-dasharray="4 4" stroke-width="1.5" fill="none"/>' +
      '<path class="lock-end" stroke="var(--fig-orange)" stroke-width="1.5" stroke-dasharray="4 4" fill="none"/>' +
      '<path class="abs-trail" stroke="var(--fig-blue)" stroke-width="3" fill="none"/>' +
      '<path class="lock-trail" stroke="var(--fig-orange)" stroke-width="3" fill="none"/>' +
      car('abs-car', 'var(--fig-blue)') + car('lock-car', 'var(--fig-orange)') +
      '<text x="220" y="211" text-anchor="middle" fill="var(--fig-muted)" font-size="12">Distance from start of braking (m)</text></svg>' +
      '<div class="coupling-controls"><button class="play" type="button">Play braking</button></div>' +
      '<div class="w-controls"><label for="' + key + '-time">Elapsed time</label>' +
      '<input id="' + key + '-time" type="range" min="0" max="1000" step="1" value="1000">' +
      '<output for="' + key + '-time"></output></div>' +
      '<div class="w-readout" aria-live="polite"></div>';
    var road = 'dry', speed = root.querySelector('#' + key + '-speed');
    var time = root.querySelector('#' + key + '-time'), play = root.querySelector('.play');
    var speedOut = root.querySelector('output[for="' + key + '-speed"]');
    var timeOut = root.querySelector('output[for="' + key + '-time"]');
    var svg = root.querySelector('svg'), readout = root.querySelector('.w-readout');
    var v, a, d, locked, total, extent, elapsed, frame = 0, last = null;
    function q(name) { return svg.querySelector(name); }
    function x(m) { return 40 + 370 * m / extent; }
    function stopAnimation() {
      if (frame) cancelAnimationFrame(frame);
      frame = 0; last = null;
      play.textContent = elapsed >= total - 0.001 ? 'Replay braking' : 'Play braking';
    }
    function motion(accel, t) {
      var u = Math.min(t, v / accel);
      return { distance: v * u - 0.5 * accel * u * u, speed: Math.max(0, v - accel * u) };
    }
    function show(t) {
      elapsed = Math.max(0, Math.min(t, total));
      var ab = motion(a, elapsed), lk = motion(a * LOCKED, elapsed);
      q('.abs-car').setAttribute('transform', 'translate(' + x(ab.distance) + ' 52)');
      q('.lock-car').setAttribute('transform', 'translate(' + x(lk.distance) + ' 137)');
      q('.abs-trail').setAttribute('d', 'M40 80H' + x(ab.distance));
      q('.lock-trail').setAttribute('d', 'M40 165H' + x(lk.distance));
      q('.abs-result').textContent = ab.distance.toFixed(1) + ' m · ' + Math.round(ab.speed * 3.6) + ' km/h';
      q('.lock-result').textContent = lk.distance.toFixed(1) + ' m · ' + Math.round(lk.speed * 3.6) + ' km/h';
      time.value = String(Math.round(elapsed / total * 1000));
      timeOut.textContent = elapsed.toFixed(1) + ' s';
      time.setAttribute('aria-valuetext', timeOut.textContent);
      svg.setAttribute('aria-label', 'With ABS: ' + q('.abs-result').textContent +
        '. Locked wheels: ' + q('.lock-result').textContent + '.');
    }
    function setup() {
      stopAnimation();
      v = Number(speed.value) / 3.6;
      a = MU * 9.81 * (road === 'wet' ? WET : 1);
      d = v * v / (2 * a); locked = d / LOCKED; total = v / (a * LOCKED);
      // Keep the scale unchanged when switching surfaces at a given initial speed.
      var wetLocked = v * v / (2 * MU * 9.81 * WET * LOCKED);
      var step = [2, 5, 10, 20, 25, 50].find(function (n) { return wetLocked / n <= 5; }) || 100;
      extent = Math.ceil(wetLocked / step) * step;
      var ticks = '<path d="M40 178H410" stroke="var(--fig-muted)" fill="none"/>';
      for (var m = 0; m <= extent; m += step) {
        ticks += '<path d="M' + x(m) + ' 178v5" stroke="var(--fig-muted)"/>' +
          '<text x="' + x(m) + '" y="196" text-anchor="middle">' + m + '</text>';
      }
      q('.ticks').innerHTML = ticks;
      q('.stop-reference').setAttribute('d', 'M' + x(d) + ' 28V169');
      q('.lock-end').setAttribute('d', 'M' + x(locked) + ' 113V169');
      speedOut.textContent = speed.value + ' km/h';
      speed.setAttribute('aria-valuetext', speedOut.textContent);
      // Compare speeds at the same position, not at the same instant.
      var remaining = Math.round(v * Math.sqrt(1 - LOCKED) * 3.6);
      readout.innerHTML = '<strong>' + (locked - d).toFixed(1) + ' m extra braking distance.</strong> ' +
        'At the ABS stopping point, the sliding car is still travelling at <strong>' + remaining + ' km/h</strong>.';
      show(total);
      play.textContent = 'Play braking';
    }
    function animate(now) {
      if (!root.isConnected) { stopAnimation(); return; }
      if (last === null) last = now;
      show(elapsed + (now - last) / 1000);
      last = now;
      if (elapsed >= total - 0.001) { show(total); stopAnimation(); return; }
      frame = requestAnimationFrame(animate);
    }
    play.addEventListener('click', function () {
      if (frame) { stopAnimation(); return; }
      if (elapsed >= total - 0.001) show(0);
      play.textContent = 'Pause';
      last = null; frame = requestAnimationFrame(animate);
    });
    time.addEventListener('input', function () {
      var fraction = Number(time.value) / 1000;
      stopAnimation(); show(total * fraction);
      play.textContent = elapsed >= total - 0.001 ? 'Replay braking' : 'Play braking';
    });
    speed.addEventListener('input', setup);
    var choices = root.querySelectorAll('[data-road]');
    Array.prototype.forEach.call(choices, function (button) {
      button.addEventListener('click', function () {
        road = button.getAttribute('data-road');
        Array.prototype.forEach.call(choices, function (b) {
          b.setAttribute('aria-pressed', String(b === button));
        });
        setup();
      });
    });
    setup();
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['abs-stop'] = make;
})();
