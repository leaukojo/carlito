// Direct-acting cam and tappet. Dimensions and cam profile are illustrative.
(function () {
  'use strict';
  var count = 0;
  var points = [];
  var base = 28;
  var extra = 20;
  // Smooth raised lobe centred on the top of the base circle.
  for (var i = 0; i < 720; i++) {
    var a = i * Math.PI / 360;
    var d = Math.atan2(Math.sin(a + Math.PI / 2), Math.cos(a + Math.PI / 2));
    var halfWidth = 75 * Math.PI / 180;
    var radius = base + (Math.abs(d) < halfWidth
      ? extra * (1 + Math.cos(Math.PI * d / halfWidth)) / 2 : 0);
    points.push([radius * Math.cos(a), radius * Math.sin(a)]);
  }
  var outline = points.map(function (p, i) {
    return (i ? 'L' : 'M') + p[0].toFixed(3) + ' ' + p[1].toFixed(3);
  }).join(' ') + 'Z';

  function make(root) {
    var id = 'camshaft-' + ++count;
    var fine = GuideKit.fineLine();
    var stages = [[0, 'Closed'], [135, 'Opening'], [180, 'Full lift'], [225, 'Closing']];
    var messages = [
      ['Valve closed.', 'The spring holds the valve against its seat.'],
      ['Valve open.', 'The lobe displaces the tappet and compresses the spring.']
    ];
    // The photo uses these same seven numbers on its two inclined valves.
    function label(number, name, y, right) {
      var x = right ? 611 : 29;
      return `<circle cx="${x}" cy="${y}" r="21" fill="${fine.edge}"/>
        <text x="${x}" y="${y + 10}" text-anchor="middle" font-weight="700">${number}</text>
        <text x="${right ? 578 : 62}" y="${y + 10}" text-anchor="${right ? 'end' : 'start'}">${name}</text>`;
    }
    root.innerHTML = `
      <svg viewBox="0 0 640 552" role="img" aria-label="A cam lobe pushes a tappet and valve down against a spring. Numbers match the cylinder head photo."
           stroke-linecap="${fine.cap}" stroke-linejoin="${fine.join}">
        <rect width="640" height="552" rx="14" fill="${fine.paper}"/>
        <!-- Keep cam, follower and spring together in the original mechanism coordinates. -->
        <g transform="translate(320 115) scale(1.85) translate(-210 -68)"
           stroke="${fine.ink}" stroke-width="${fine.outline / 1.85}" fill="${fine.face}">
          <path d="M133 191H197V231L182 245H133Z M287 191H223V231L238 245H287Z"/>
          <path d="M133 191H197V197H133Z M223 191H287V197H223Z" fill="${fine.edge}"/>
          <path d="M182 245L197 231M238 245L223 231" stroke-width="3"/>
          <path d="M172 190H248" stroke-width="2"/>
          <rect x="201" y="177" width="18" height="46" rx="2" fill="${fine.edge}"/>
          <g data-cam>
            <path d="${outline}" fill="${fine.edge}"/>
            <circle r="12"/>
            <circle r="7" fill="${fine.edge}"/>
            <path d="M0 -18V-40" stroke="${fine.accent}" stroke-width="4"/>
          </g>
          <g data-valve>
            <rect x="169" y="96" width="82" height="12" rx="3" fill="${fine.edge}"/>
            <path d="M173 104H247" stroke-width="${fine.seam / 1.85}"/>
            <path d="M206 108H214V224Q214 231 223 231L238 245H182L197 231Q206 231 206 224Z"
                  fill="#f6c9ac"/>
            <path d="M192 241H228" stroke-width="${fine.seam / 1.85}"/>
            <rect x="182" y="121" width="56" height="7" rx="2" fill="${fine.edge}"/>
          </g>
          <path data-spring fill="none" stroke-width="2.3"/>
          <g fill="none" stroke-width="${fine.seam / 1.85}">
            <path data-lobe-line/>
            <path d="M275 68H222"/>
            <path data-tappet-line/>
            <path data-spring-line/>
            <path data-stem-line/>
            <path d="M294 211H219"/>
            <path d="M162 259H166L189 238"/>
            <path data-valve-line/>
          </g>
        </g>
        <g font-family="system-ui,sans-serif" font-size="31" font-weight="550" fill="${fine.ink}">
          ${label(5, 'Cam lobe', 62)}
          <text x="453" y="125">Camshaft</text>
          ${label(4, 'Tappet', 197)}
          ${label(2, 'Stem', 287)}
          ${label(3, 'Spring', 285, true)}
          ${label(7, 'Guide', 380, true)}
          ${label(6, 'Valve seat', 468)}
          ${label(1, 'Valve head', 493, true)}
          <text x="320" y="535" text-anchor="middle">Cylinder</text>
        </g>
      </svg>
      <div class="cam-stages" role="group" aria-label="Camshaft positions">
        ${stages.map(function (stage) {
          return `<button type="button" data-stage="${stage[0]}">${stage[1]}</button>`;
        }).join('')}
      </div>
      <div class="w-controls">
        <label for="${id}">Camshaft angle</label>
        <input id="${id}" type="range" min="0" max="360" step="1" value="0">
        <output for="${id}" data-angle></output>
      </div>
      <div class="w-readout" role="status">
        <div><strong data-state></strong> <span data-explanation></span></div>
        ${messages.map(function (msg) {
          return `<div aria-hidden="true"><strong>${msg[0]}</strong> ${msg[1]}</div>`;
        }).join('')}
      </div>
    `;
    var slider = root.querySelector('input');
    function find(s) { return root.querySelector(s); }
    function update() {
      var angle = slider.valueAsNumber;
      var theta = angle * Math.PI / 180;
      var sin = Math.sin(theta), cos = Math.cos(theta);
      // A flat tappet follows the lowest point of the rotating outline.
      var reach = Math.max.apply(null, points.map(function (p) {
        return p[0] * sin + p[1] * cos;
      }));
      var lift = Math.max(0, reach - base);
      var top = 128 + lift;
      var spring = 'M185 ' + top;
      for (var j = 1; j <= 12; j++) {
        spring += ' L' + (j % 2 ? 235 : 185) + ' ' + (top + (190 - top) * j / 12);
      }
      find('[data-cam]').setAttribute('transform', 'translate(210 68) rotate(' + angle + ')');
      find('[data-valve]').setAttribute('transform', 'translate(0 ' + lift + ')');
      find('[data-spring]').setAttribute('d', spring);
      // Point to the outer profile from the left, not across the rotating cam.
      var edge = points.reduce(function (best, p) {
        var x = p[0] * cos - p[1] * sin;
        return x < best[0] ? [x, p[0] * sin + p[1] * cos] : best;
      }, [Infinity, 0]);
      find('[data-lobe-line]').setAttribute('d', 'M155 39H161L' + (210 + edge[0]) + ' ' + (68 + edge[1]));
      find('[data-tappet-line]').setAttribute('d', 'M133 112H150L169 ' + (102 + lift));
      find('[data-spring-line]').setAttribute('d', 'M287 160H260L235 ' + (top + (190 - top) * 5 / 12));
      // Keep the stem leader in the exposed gap above the spring retainer.
      find('[data-stem-line]').setAttribute('d', 'M125 161H152L176 ' + (114 + lift) + 'H206');
      find('[data-valve-line]').setAttribute('d', 'M250 272H245L226 ' + (242 + lift));
      find('[data-angle]').textContent = angle + '°';
      var closed = lift < 0.05;
      var message = messages[closed ? 0 : 1];
      find('[data-state]').textContent = message[0];
      find('[data-explanation]').textContent = message[1];
      buttons.forEach(function (button) {
        button.setAttribute('aria-pressed', Number(button.dataset.stage) === angle % 360);
      });
      slider.setAttribute('aria-valuetext', angle + ' degrees, valve ' + (closed ? 'closed' : 'open'));
    }
    var buttons = root.querySelectorAll('[data-stage]');
    buttons.forEach(function (button) {
      button.addEventListener('click', function () {
        slider.value = button.dataset.stage;
        update();
      });
    });
    slider.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.camshaft = make;
})();
