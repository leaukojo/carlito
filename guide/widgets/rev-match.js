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
      <svg viewBox="0 0 420 268" role="img" font-size="14" fill="var(--muted)"></svg>
      <div class="rev-caption" role="status"></div>
      <div class="rev-options">Lower gear RPM <output></output></div>
      <input type="range" aria-label="Lower gear RPM" min="1500" max="6800" step="50" value="5900">`;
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
      root.style.setProperty('--shift-color', up ? 'var(--fig-green)' : 'var(--fig-red)');
      swap.textContent = up ? 'Switch to downshift' : 'Switch to upshift';
      var selected = Math.abs(shift.value) - 1;
      var speeds = ratios.map(function (ratio) { return rpm * kmhPerRpm / ratio; });
      var step = Math.ceil(speeds[5] / 5 / 10) * 10;
      function x(speed) { return 54 + 348 * speed / (5 * step); }
      shiftPositions = speeds.slice(0, -1).map(x);
      function y(value) { return 218 - value * 190 / 7000; }
      var chart = '<text x="54" y="16">Engine speed (RPM)</text>' +
        '<text x="228" y="263" text-anchor="middle">Road speed (km/h)</text>';
      for (var tick = 0; tick <= 6000; tick += 2000) {
        chart += `<path d="M54 ${y(tick)}h348" stroke="var(--rule)"/>
          <text x="47" y="${y(tick) + 5}" text-anchor="end">${number(tick)}</text>`;
      }
      for (var j = 0; j <= 5; j++) {
        chart += `<text x="${x(j * step)}" y="238" text-anchor="middle">${j * step}</text>`;
      }
      chart += '<path d="M54 28V218H402" stroke="currentColor" fill="none"/>';
      var previousX = x(900 * kmhPerRpm / ratios[0]);
      var previousY = y(900);
      var top = y(rpm);
      speeds.forEach(function (speed, gear) {
        var end = x(speed);
        chart += `<path d="M${previousX} ${previousY}L${end} ${top}" stroke="var(--accent)" stroke-width="3"/>
          <text x="${end}" y="${top - 9}" text-anchor="middle" fill="var(--accent)" font-weight="600">${gear + 1}</text>`;
        if (gear === 5) return;
        previousX = end;
        previousY = y(rpm * ratios[gear + 1] / ratios[gear]);
        if (gear !== selected) {
          chart += `<path d="M${end} ${top}V${previousY}" stroke="var(--shift-color)" stroke-width="2" opacity=".55"/>`;
        }
      });

      var target = rpm * ratios[selected + 1] / ratios[selected];
      var sx = shiftPositions[selected];
      var bottom = y(target);
      var difference = number(rpm - target) + ' RPM';
      var gap = (up ? '−' : '+') + difference;
      var labelY = Math.min(205, bottom + 32);
      // Keep the callout clear of the long first-gear line.
      var firstLineX = 54 + (shiftPositions[0] - 54) * (218 - labelY + 13) / (218 - top);
      var labelX = Math.max(firstLineX + 57, sx);
      chart += `<g stroke="var(--shift-color)" fill="var(--shift-color)">
        <path d="M${sx} ${bottom}V218" stroke-dasharray="4 4"/>
        <path d="M${sx} ${top}V${bottom}" stroke-width="4"/>
        <circle cx="${sx}" cy="${up ? top : bottom}" r="4"/>
        <path transform="translate(${sx} ${up ? bottom : top}) scale(1 ${up ? 1 : -1})" d="M0 2L-6 -7H6Z"/>
        <rect x="${labelX - 52}" y="${labelY - 13}" width="104" height="26" rx="5" stroke="none"/>
        </g>
        <text x="${labelX}" y="${labelY + 5}" fill="var(--bg)" font-weight="600" text-anchor="middle">${gap}</text>`;
      var values = up ? [rpm, target] : [target, rpm];
      rpmOutput.value = number(rpm);
      caption.textContent = 'At the same road speed, the engine needs to ' +
        (up ? 'slow down' : 'speed up') + ' by ' + difference + '.';
      svg.setAttribute('aria-label', 'Engine RPM against road speed through six gears. At ' +
        speeds[selected].toFixed(1) + ' km/h, ' + values.map(number).join(' to ') + ' RPM, ' + gap);
      svg.innerHTML = chart;
    }

    svg.addEventListener('click', function (event) {
      var bounds = svg.getBoundingClientRect();
      var px = (event.clientX - bounds.left) * 420 / bounds.width;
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
