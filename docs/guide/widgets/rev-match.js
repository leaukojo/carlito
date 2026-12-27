// Saloon ratios, wheel radius and full-throttle upshift from sedan_spec.tres.
// At a fixed road speed, RPM changes in proportion to the gear ratio.
(function () {
  'use strict';
  var ratios = [4.5, 2.903, 1.975, 1.431, 1.109, 0.925];
  var kmhPerRpm = 2 * Math.PI * 0.36 * 60 / (1000 * 3.9);

  function number(rpm) {
    return (Math.round(rpm / 10) * 10).toLocaleString('en-GB');
  }

  function make(root) {
    root.innerHTML = `
      <div class="rev-options">
        <label>Shift <select></select></label>
        <button type="button"></button>
      </div>
      <svg class="shift-plot" viewBox="0 0 640 445" role="img" font-size="26" fill="var(--fine-ink)" stroke-linejoin="round" stroke-linecap="round"></svg>
      <div class="rev-caption" role="status"></div>
      <div class="rev-options">Lower gear speed <output></output></div>
      <input type="range" aria-label="Lower gear speed" min="1500" max="6800" step="10" value="5900">`;
    var shift = root.querySelector('select');
    var swap = root.querySelector('button');
    var caption = root.querySelector('.rev-caption');
    var slider = root.querySelector('input');
    var rpmOutput = root.querySelector('output');
    var svg = root.querySelector('svg');
    var shiftPositions = [];
    for (var i = 1; i < ratios.length; i++) {
      shift.add(new Option(i + ' → ' + (i + 1), i));
      shift.add(new Option((i + 1) + ' → ' + i, -i));
    }

    function draw() {
      var rpm = Number(slider.value);
      var up = shift.value > 0;
      swap.textContent = up ? 'Switch to downshift' : 'Switch to upshift';
      var selected = Math.abs(shift.value) - 1;
      var speeds = ratios.map(function (ratio) { return rpm * kmhPerRpm / ratio; });
      // Scale to the chosen lower-gear speed so even a small 5–6 gap stays visible.
      var step = Math.ceil(speeds[5] / 40) * 10;
      function x(speed) { return 100 + 505 * speed / (4 * step); }
      function y(value) { return 358 - value * 249 / rpm; }
      shiftPositions = speeds.slice(0, -1).map(x);
      var road = speeds[selected].toFixed(1) + ' km/h';
      var chart = `<text x="20" y="40" font-weight="600" font-size="28">Saloon car</text>
        <text x="615" y="41" text-anchor="end" font-size="34" font-weight="750">${road}</text>
        <text x="87" y="80" text-anchor="end">rpm</text>`;
      [0, rpm / 2, rpm].forEach(function (tick) {
        chart += `<path d="M100 ${y(tick)}H605" stroke="var(--fine-edge)" stroke-width="2"/>
          <text x="87" y="${y(tick) + 9}" text-anchor="end">${tick.toLocaleString('en-GB')}</text>`;
      });
      for (var j = 0; j <= 4; j++) {
        chart += `<text x="${x(j * step)}" y="394" text-anchor="middle">${j * step}</text>`;
      }
      chart += '<text x="350" y="432" text-anchor="middle">Road speed · km/h</text>';
      chart += '<path d="M100 109V358H605" stroke="var(--fine-ink)" stroke-width="2" fill="none"/>';
      var previousX = x(900 * kmhPerRpm / ratios[0]);
      var previousY = y(900);
      var top = y(rpm);
      speeds.forEach(function (speed, gear) {
        var end = x(speed);
        var active = gear === selected || gear === selected + 1;
        chart += `<path d="M${previousX} ${previousY}L${end} ${top}" stroke="var(--fine-ink)" stroke-width="${active ? 6 : 3}"/>
          <text x="${end}" y="86" text-anchor="middle" font-weight="${active ? 800 : 450}">${gear + 1}</text>`;
        if (gear === ratios.length - 1) return;
        previousX = end;
        previousY = y(rpm * ratios[gear + 1] / ratios[gear]);
        if (gear !== selected) {
          chart += `<path d="M${end} ${top}V${previousY}" stroke="var(--fine-ink)" stroke-width="2" stroke-dasharray="4 6"/>`;
        }
      });

      var target = rpm * ratios[selected + 1] / ratios[selected];
      var sx = shiftPositions[selected];
      var bottom = y(target);
      var gap = (up ? '−' : '+') + number(rpm - target) + ' rpm';
      chart += `<g fill="var(--fine-accent)">
        <path d="M${sx} ${bottom}V358" stroke="var(--fine-ink)" stroke-width="2" stroke-dasharray="6 5"/>
        <path d="M${sx} ${top}V${bottom}" stroke="var(--fine-accent)" stroke-width="6"/>
        <circle cx="${sx}" cy="${up ? top : bottom}" r="11" stroke="var(--fine-paper)" stroke-width="3"/>
        <path transform="translate(${sx} ${up ? bottom : top}) scale(1 ${up ? 1 : -1})" d="M0 3L-12 -15H12Z"/>
      </g>`;
      var values = up ? [rpm, target] : [target, rpm];
      var gears = up ? [selected + 1, selected + 2] : [selected + 2, selected + 1];
      rpmOutput.value = number(rpm) + ' rpm';
      slider.setAttribute('aria-valuetext', rpmOutput.value);
      caption.innerHTML = `<span>D${gears[0]} · ${number(values[0])}</span> →
        <span>D${gears[1]} · ${number(values[1])} rpm</span>
        <strong>${gap} at ${road}</strong>`;
      svg.setAttribute('aria-label', 'Saloon car engine speed against road speed through six gears. At ' +
        road + ', ' + values.map(number).join(' to ') + ' rpm, ' + gap);
      svg.innerHTML = chart;
    }

    root.addEventListener('saloon-upshift', function (event) {
      shift.value = event.detail.lowerGear;
      slider.value = event.detail.rpm;
      draw();
      shift.focus({ preventScroll: true });
    });
    svg.addEventListener('click', function (event) {
      var bounds = svg.getBoundingClientRect();
      var px = (event.clientX - bounds.left) * 640 / bounds.width;
      var nearest = 0;
      for (var i = 1; i < shiftPositions.length; i++) {
        if (Math.abs(shiftPositions[i] - px) < Math.abs(shiftPositions[nearest] - px)) nearest = i;
      }
      shift.value = Math.sign(shift.value) * (nearest + 1);
      draw();
    });
    swap.addEventListener('click', function () {
      shift.value = -shift.value;
      draw();
    });
    slider.addEventListener('input', draw);
    shift.addEventListener('change', draw);
    draw();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['rev-match'] = make;
})();
