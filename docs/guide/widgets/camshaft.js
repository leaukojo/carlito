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
    root.innerHTML = `
      <div class="w-controls">
        <label for="${id}">Camshaft angle</label>
        <input id="${id}" type="range" min="0" max="360" step="1" value="0">
        <output for="${id}" data-angle></output>
      </div>
      <svg viewBox="-40 0 500 320" aria-hidden="true" focusable="false" style="max-width:34rem;margin:0.65rem auto 0">
        <rect x="-40" width="500" height="320" rx="8" fill="var(--fig-fill)"/>
        <g stroke="var(--fig-ink)" stroke-width="1.5" stroke-linejoin="round">
          <!-- Head and valve seat: the valve opens down into the cylinder. -->
          <path d="M97 191H197V231L182 245H97Z M323 191H223V231L238 245H323Z"
            fill="var(--fig-grid)"/>
          <rect x="201" y="177" width="18" height="53" rx="2" fill="var(--fig-grid)"/>
          <path d="M182 245L197 231M238 245L223 231" fill="none" stroke="var(--fig-muted)" stroke-width="4"/>
          <path d="M172 190H248" fill="none" stroke-width="3"/>
          <g data-cam transform="translate(210 68)">
            <path d="${outline}" fill="var(--fig-blue)" stroke="var(--fig-ink)"/>
            <circle r="10" fill="var(--fig-grid)"/>
            <path d="M0 -13V-38" stroke="var(--fig-fill)" stroke-width="2.5" stroke-linecap="round"/>
          </g>
          <g data-valve>
            <rect x="169" y="96" width="82" height="12" rx="3" fill="var(--fig-grid)"/>
            <path d="M206 108H214V231L237 245H183L206 231Z" fill="var(--fig-orange)"/>
            <rect x="184" y="121" width="52" height="7" rx="2" fill="var(--fig-grid)"/>
          </g>
          <path data-spring fill="none" stroke="var(--fig-muted)" stroke-width="3" stroke-linejoin="round"/>
        </g>
        <g fill="none" stroke="var(--fig-muted)" stroke-width="1.2">
          <path d="M82 44H130L182 68" data-lobe-line/>
          <path d="M328 68H220"/>
          <path d="M82 122H143L169 102" data-tappet-line/>
          <path d="M328 155H265L235 155" data-spring-line/>
          <path d="M91 281H137L184 243"/>
          <path d="M328 278H265L232 242" data-valve-line/>
        </g>
        <g font-family="system-ui,sans-serif" font-size="16" font-weight="550" fill="var(--fig-ink)">
          <text x="74" y="49" text-anchor="end">Cam lobe</text>
          <text x="336" y="73">Camshaft</text>
          <text x="74" y="127" text-anchor="end">Tappet</text>
          <text x="336" y="160">Spring</text>
          <text x="-20" y="286" text-anchor="start" style="text-anchor:start">Valve seat</text>
          <text x="336" y="283">Valve</text>
          <text x="210" y="307" text-anchor="middle" fill="var(--fig-muted)">Cylinder</text>
        </g>
      </svg>
      <div class="w-readout" role="status"><strong data-state></strong> <span data-explanation></span></div>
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
      find('[data-lobe-line]').setAttribute('d', 'M82 44H130L' + (210 + edge[0]) + ' ' + (68 + edge[1]));
      find('[data-tappet-line]').setAttribute('d', 'M82 122H143L169 ' + (102 + lift));
      find('[data-spring-line]').setAttribute('d', 'M328 155H265L235 ' + (top + (190 - top) * 5 / 12));
      find('[data-valve-line]').setAttribute('d', 'M328 278H265L232 ' + (242 + lift));
      find('[data-angle]').textContent = angle + '°';
      var closed = lift < 0.05;
      find('[data-state]').textContent = closed ? 'Valve closed.' : 'Valve open.';
      find('[data-explanation]').textContent = closed
        ? 'The spring holds the valve against its seat.'
        : 'The lobe displaces the tappet and compresses the spring.';
      slider.setAttribute('aria-valuetext', angle + ' degrees, valve ' + (closed ? 'closed' : 'open'));
    }
    slider.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.camshaft = make;
})();
