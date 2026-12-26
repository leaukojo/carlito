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
  function pulley(fine, radius, teeth, name, cy) {
    var pitch = 2 * Math.PI * radius / teeth;
    return `<g data-${name} transform="translate(${x} ${cy})">
      <circle r="${radius - 5}" fill="${fine.edge}"/>
      <circle r="${radius - 5}" fill="none" stroke-width="6" stroke-linecap="butt"
        stroke-dasharray="${pitch * .5} ${pitch * .5}" pathLength="${pitch * teeth}"/>
      <circle r="${radius - 10}" fill="${fine.face}" stroke-width="${fine.seam}"/>
      <path d="M0 0V-${radius - 9}" stroke="${fine.accent}" stroke-width="6"/>
      <circle r="6" fill="${fine.paper}"/>
    </g>`;
  }

  function make(root) {
    var id = 'timing-drive-' + ++count;
    var fine = GuideKit.fineLine();
    var strokes = ['Intake', 'Compression', 'Power', 'Exhaust'];
    root.innerHTML = `
      <div class="wt-plate td-plate">
        <div class="td-head"><b>Timing belt</b><b>Inside the engine</b></div>
        <svg viewBox="60 24 410 324" role="img" aria-label="The belt drives the large camshaft pulley from the small crankshaft pulley. The cam pushes the inlet valve down."
          stroke="${fine.ink}" stroke-linecap="${fine.cap}" stroke-linejoin="${fine.join}" stroke-width="${fine.outline}" fill="${fine.face}">
          <rect x="60" y="24" width="410" height="324" stroke="none" fill="${fine.paper}"/>
          ${pulley(fine, camR, 48, 'cam-pulley', top)}
          ${pulley(fine, crankR, 24, 'crank-pulley', bottom)}
          <path data-belt d="${belt}" fill="none" stroke-width="6"/>
          <circle data-belt-mark r="5" fill="${fine.accent}" stroke="${fine.paper}" stroke-width="${fine.seam}"/>
          <g fill="${fine.edge}">
            <path d="M342 174V283M450 174V283" fill="none" stroke-width="3"/>
            <path d="M335 159H386V166L378 174H335Z M457 159H406V166L414 174H457Z" fill="${fine.face}"/>
            <rect x="391" y="140" width="10" height="25" fill="${fine.face}"/>
            <path d="M378 174L386 166M414 174L406 166" stroke="${fine.ink}" stroke-width="3"/>
            <g data-cam transform="translate(396 86)">
              <path d="${camPath}" fill="${fine.edge}"/>
              <circle r="7" fill="${fine.face}"/>
            </g>
            <g data-valve>
              <rect x="373" y="112" width="46" height="7" rx="2" fill="${fine.face}"/>
              <path d="M393 119H399V165L413 174H379L393 165Z" fill="${fine.accent}"/>
              <path d="M383 122H409" stroke-width="3"/>
            </g>
            <path data-spring fill="none" stroke="${fine.ink}" stroke-width="2.5"/>
            <g data-crank transform="translate(396 302)">
              <circle r="33" fill="${fine.face}"/>
              <path d="M0 0V-27" stroke="${fine.edge}" stroke-width="9" stroke-linecap="round"/>
              <circle r="5" fill="${fine.ink}"/>
            </g>
            <path data-rod fill="none" stroke="${fine.ink}" stroke-width="8" stroke-linecap="round"/>
            <path data-rod-inner fill="none" stroke="${fine.face}" stroke-width="5" stroke-linecap="round"/>
            <g data-piston>
              <rect x="345" y="-12" width="102" height="29" rx="3" fill="${fine.face}"/>
              <path d="M345 -6H447M345 -1H447" stroke="${fine.ink}" stroke-width="${fine.seam}"/>
              <circle cx="396" cy="0" r="5" fill="${fine.ink}"/>
            </g>
            <circle data-pin r="5" fill="${fine.accent}"/>
          </g>
          <g fill="none" stroke-width="${fine.seam}">
            <path d="M184 86H194M316 86H356M164 302H187M323 302H358"/>
            <path data-valve-line/>
            <path data-piston-line/>
          </g>
          <g fill="${fine.ink}" stroke="none" font-size="20" text-anchor="middle">
            <text x="255" y="92" font-weight="650">Camshaft</text>
            <text x="255" y="117">48 teeth</text>
            <text x="255" y="164">Inlet valve</text>
            <text x="255" y="228">Piston</text>
            <text x="255" y="308" font-weight="650">Crankshaft</text>
            <text x="255" y="333">24 teeth</text>
          </g>
        </svg>
      <div class="wt-facing">2 crankshaft turns = 1 camshaft turn</div>
      </div>
      <div class="wt-modes td-stages" role="group" aria-label="Start of stroke">
        ${strokes.map((name, i) => `<button type="button" value="${i * 180}">${name}</button>`).join('')}
      </div>
      <div class="w-controls td-angle">
        <label for="${id}">Crankshaft angle</label>
        <input id="${id}" type="range" min="0" max="720" step="1" value="0">
        <output for="${id}" data-angle></output>
      </div>
      <div class="td-result" role="status">
        <span>Camshaft <b data-cam-angle></b></span>
        <span>Inlet valve <b data-inlet></b></span>
      </div>
    `;
    function find(s) { return root.querySelector(s); }
    var slider = find('input');
    var beltPath = find('[data-belt]');
    var beltLength = beltPath.getTotalLength();
    var buttons = root.querySelectorAll('button');
    buttons.forEach(function (button, i) {
      button.addEventListener('click', function () {
        slider.value = button.value;
        update();
      });
      button.addEventListener('keydown', function (event) {
        if (event.key !== 'ArrowRight' && event.key !== 'ArrowLeft') return;
        event.preventDefault();
        var next = buttons[(i + (event.key === 'ArrowRight' ? 1 : -1) + buttons.length) % buttons.length];
        next.focus();
        next.click();
      });
    });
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
      find('[data-valve-line]').setAttribute('d', 'M315 158H320L334 180H373L391 ' + (174 + lift));
      find('[data-piston-line]').setAttribute('d', 'M295 222H310L345 ' + pistonY);
      var stroke = strokes[Math.floor(Math.min(deg, 719) / 180)];
      find('[data-angle]').textContent = deg + '°';
      buttons.forEach(function (button) {
        button.setAttribute('aria-pressed', button.textContent === stroke);
      });
      find('[data-cam-angle]').textContent = camAngle + '°';
      find('[data-inlet]').textContent = lift > .001 ? 'open' : 'closed';
      slider.setAttribute('aria-valuetext', deg + ' degrees, ' + stroke);
    }
    slider.addEventListener('input', update);
    update();
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['timing-drive'] = make;
})();
