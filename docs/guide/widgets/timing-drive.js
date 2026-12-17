// Two end views of one simplified four-stroke engine. Only its inlet valve is shown.
(function () {
  'use strict';
  var count = 0;
  var RAD = Math.PI / 180;
  var camR = 48, crankR = 24, distance = 216;
  var normalY = (camR - crankR) / distance;
  var normalX = Math.sqrt(1 - normalY * normalY);
  var x = 128, top = 86, bottom = 302;
  var tx = camR * normalX, ty = camR * normalY;
  var bx = crankR * normalX, by = crankR * normalY;
  var belt = 'M' + (x + tx) + ' ' + (top + ty) + 'L' + (x + bx) + ' ' + (bottom + by)
    + 'A24 24 0 0 1 ' + (x - bx) + ' ' + (bottom + by)
    + 'L' + (x - tx) + ' ' + (top + ty)
    + 'A48 48 0 1 1 ' + (x + tx) + ' ' + (top + ty) + 'Z';
  // Convex envelope of a base circle and a rounded nose. The flat tappet
  // follows its support height; the nose is centred at 45 degrees initially.
  var baseR = 26, noseR = 5, offset = (baseR - noseR) / Math.cos(45 * RAD);
  var noseX = offset * Math.cos(45 * RAD), noseY = offset * Math.sin(45 * RAD);
  var outline = [];
  for (var i = 0; i < 720; i++) {
    var a = i * Math.PI / 360, nx = Math.cos(a), ny = Math.sin(a);
    var nose = noseX * nx + noseY * ny + noseR > baseR;
    outline.push((i ? 'L' : 'M') + ((nose ? noseX : 0) + (nose ? noseR : baseR) * nx).toFixed(3)
      + ' ' + ((nose ? noseY : 0) + (nose ? noseR : baseR) * ny).toFixed(3));
  }
  var camPath = outline.join(' ') + 'Z';
  function pulley(radius, teeth, name, cx, cy) {
    var pitch = 2 * Math.PI * radius / teeth;
    return '<g data-' + name + ' transform="translate(' + cx + ' ' + cy + ')">'
      + '<circle r="' + (radius - 2) + '" fill="var(--fig-grid)" stroke="var(--fig-ink)" stroke-width="1.5"/>'
      + '<circle r="' + radius + '" fill="none" stroke="var(--fig-blue)" stroke-width="4" stroke-dasharray="' + (pitch * .55) + ' ' + (pitch * .45) + '"/>'
      + '<circle r="6" fill="var(--fig-ink)"/>'
      + '<path d="M0 -8V-' + (radius - 6) + '" stroke="var(--fig-orange)" stroke-width="4" stroke-linecap="round"/>'
      + '</g>';
  }
  function make(root) {
    var id = 'timing-drive-' + ++count;
    root.innerHTML = `
      <div class="w-controls">
        <label for="${id}">Crankshaft angle</label>
        <input id="${id}" type="range" min="0" max="720" step="1" value="0">
        <output for="${id}" data-angle></output>
      </div>
      <svg viewBox="0 0 540 378" aria-hidden="true" focusable="false" style="display:block;max-width:40rem;margin:.65rem auto 0">
        <rect width="540" height="378" rx="8" fill="var(--fig-fill)"/>
        <path d="M270 12V366" stroke="var(--fig-grid)" stroke-width="2"/>
        <g font-family="system-ui,sans-serif" fill="var(--fig-ink)" text-anchor="middle" font-size="15" font-weight="650">
          <text x="128" y="24" style="text-anchor:middle">Timing belt</text>
          <text x="400" y="24" style="text-anchor:middle">Inside the engine</text>
        </g>
        <g>
          ${pulley(camR, 48, 'cam-pulley', x, top)}
          ${pulley(crankR, 24, 'crank-pulley', x, bottom)}
          <path data-belt d="${belt}" fill="none" stroke="var(--fig-ink)" stroke-width="6" stroke-linejoin="round"/>
          <circle data-belt-mark r="3" fill="var(--fig-orange)"/>
        </g>
        <g font-family="system-ui,sans-serif" font-size="14" text-anchor="middle" fill="var(--fig-ink)">
          <text x="128" y="155" style="text-anchor:middle">Camshaft</text>
          <text x="128" y="173" style="text-anchor:middle">48 teeth</text>
          <text x="128" y="347" style="text-anchor:middle">Crankshaft</text>
          <text x="128" y="365" style="text-anchor:middle">24 teeth</text>
        </g>
        <g stroke="var(--fig-ink)" stroke-width="1.5" stroke-linejoin="round">
          <path d="M342 174V283M450 174V283" fill="none" stroke-width="3"/>
          <path d="M335 159H386V166L378 174H335Z M457 159H406V166L414 174H457Z" fill="var(--fig-grid)"/>
          <rect x="391" y="140" width="10" height="25" fill="var(--fig-grid)"/>
          <path d="M378 174L386 166M414 174L406 166" stroke="var(--fig-muted)" stroke-width="3"/>
          <g data-cam transform="translate(396 86)">
            <path d="${camPath}" fill="var(--fig-blue)"/>
            <circle r="7" fill="var(--fig-grid)"/>
          </g>
          <g data-valve>
            <rect x="373" y="112" width="46" height="7" rx="2" fill="var(--fig-grid)"/>
            <path d="M393 119H399V165L413 174H379L393 165Z" fill="var(--fig-orange)"/>
            <path d="M383 122H409" stroke-width="3"/>
          </g>
          <path data-spring fill="none" stroke="var(--fig-muted)" stroke-width="2.5"/>
          <g data-crank transform="translate(396 302)">
            <circle r="33" fill="var(--fig-grid)"/>
            <path d="M0 0V-27" stroke="var(--fig-blue)" stroke-width="9" stroke-linecap="round"/>
            <circle r="5" fill="var(--fig-ink)"/>
          </g>
          <path data-rod fill="none" stroke="var(--fig-ink)" stroke-width="8" stroke-linecap="round"/>
          <path data-rod-inner fill="none" stroke="var(--fig-grid)" stroke-width="5" stroke-linecap="round"/>
          <g data-piston>
            <rect x="345" y="-12" width="102" height="29" rx="3" fill="var(--fig-grid)"/>
            <path d="M345 -6H447M345 -1H447" stroke="var(--fig-muted)" stroke-width="1"/>
            <circle cx="396" cy="0" r="5" fill="var(--fig-ink)"/>
          </g>
          <circle data-pin r="5" fill="var(--fig-orange)"/>
        </g>
        <g font-family="system-ui,sans-serif" fill="var(--fig-ink)" font-size="13">
          <text x="455" y="91" style="text-anchor:start">Cam</text>
          <text x="455" y="143" style="text-anchor:start">Inlet valve</text>
          <text x="455" y="222" style="text-anchor:start">Piston</text>
          <text x="396" y="355" style="text-anchor:middle">Crankshaft</text>
        </g>
        <g fill="none" stroke="var(--fig-muted)" stroke-width="1.2">
          <path d="M450 86H404"/>
          <path data-valve-line d="M450 139H426L399 151"/>
          <path data-piston-line d="M450 218H447"/>
        </g>
      </svg>
      <div class="w-readout" role="status"><strong data-stroke></strong> <span data-readout></span></div>
    `;
    function find(s) { return root.querySelector(s); }
    var slider = find('input');
    var beltPath = find('[data-belt]');
    var beltLength = beltPath.getTotalLength();
    var strokes = ['Intake', 'Compression', 'Power', 'Exhaust'];
    function update() {
      var deg = slider.valueAsNumber;
      var a = deg * RAD, camAngle = deg / 2;
      var theta = camAngle * RAD;
      var pinX = 396 + 27 * Math.sin(a), pinY = 302 - 27 * Math.cos(a);
      var pistonY = pinY - Math.sqrt(79 * 79 - Math.pow(pinX - 396, 2));
      var lift = Math.max(0, noseR + offset * Math.cos(theta - 45 * RAD) - baseR);
      var springTop = 122 + lift, springBottom = 159;
      var spring = 'M383 ' + springTop;
      for (var j = 1; j <= 8; j++) {
        spring += 'L' + (j % 2 ? 409 : 383) + ' ' + (springTop + (springBottom - springTop) * j / 8);
      }
      find('[data-cam-pulley]').setAttribute('transform', 'translate(128 86) rotate(' + camAngle + ')');
      find('[data-crank-pulley]').setAttribute('transform', 'translate(128 302) rotate(' + deg + ')');
      var mark = beltPath.getPointAtLength((crankR * a) % beltLength);
      find('[data-belt-mark]').setAttribute('cx', mark.x);
      find('[data-belt-mark]').setAttribute('cy', mark.y);
      find('[data-cam]').setAttribute('transform', 'translate(396 86) rotate(' + camAngle + ')');
      find('[data-valve]').setAttribute('transform', 'translate(0 ' + lift + ')');
      find('[data-spring]').setAttribute('d', spring);
      find('[data-crank]').setAttribute('transform', 'translate(396 302) rotate(' + deg + ')');
      find('[data-piston]').setAttribute('transform', 'translate(0 ' + pistonY + ')');
      var rod = 'M396 ' + pistonY + 'L' + pinX + ' ' + pinY;
      find('[data-rod]').setAttribute('d', rod);
      find('[data-rod-inner]').setAttribute('d', rod);
      find('[data-pin]').setAttribute('cx', pinX);
      find('[data-pin]').setAttribute('cy', pinY);
      find('[data-valve-line]').setAttribute('d', 'M450 139H426L399 ' + (151 + lift));
      find('[data-piston-line]').setAttribute('d', 'M450 218L446 ' + pistonY);
      var stroke = strokes[Math.floor(Math.min(deg, 719) / 180)];
      find('[data-angle]').textContent = deg + '°';
      find('[data-stroke]').textContent = stroke + '.';
      find('[data-readout]').textContent = 'Crankshaft: ' + deg + '° · Camshaft: ' + camAngle + '° · Inlet valve ' + (lift > .001 ? 'open' : 'closed') + '.';
      slider.setAttribute('aria-valuetext', deg + ' degrees, ' + stroke);
    }
    slider.addEventListener('input', update);
    update();
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['timing-drive'] = make;
})();
