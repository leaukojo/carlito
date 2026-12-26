// Cam phasing only: a fixed-duration, fixed-lift illustrative inlet event.
(function () {
  'use strict';
  var count = 0;
  var openAt = -10, closeAt = 220;
  var min = -60, max = 300;
  function x(a) { return 62 + (a - min) * 438 / (max - min); }
  function curve(shift) {
    var d = 'M' + x(min) + ' 276 L' + x(openAt - shift) + ' 276';
    for (var i = 0; i <= 100; i++) {
      var t = i / 100;
      var angle = openAt + (closeAt - openAt) * t - shift;
      var lift = (1 - Math.cos(2 * Math.PI * t)) / 2;
      d += ' L' + x(angle).toFixed(2) + ' ' + (276 - 74 * lift).toFixed(2);
    }
    return d + ' L' + x(max) + ' 276';
  }
  function make(root) {
    var id = 'vvt-' + ++count;
    var fine = GuideKit.fineLine();
    root.innerHTML = `
      <div class="wt-plate vvt-plate">
        <strong>Camshaft phaser</strong>
        <svg class="vvt-phaser" viewBox="0 0 320 140" role="img" aria-label="The inner camshaft mark moves relative to the fixed outer pulley mark."
          stroke="${fine.ink}" stroke-linejoin="${fine.join}" stroke-linecap="${fine.cap}" stroke-width="${fine.outline}" fill="${fine.face}">
          <g transform="translate(70 70)">
            <circle r="61" fill="${fine.edge}"/>
            <circle r="55" fill="none" stroke-width="6" pathLength="96" stroke-dasharray="1 1" stroke-linecap="butt"/>
            <circle r="43" fill="${fine.paper}"/>
            <path d="M0 -61V-46" stroke-width="5"/>
            <g data-rotor>
              <circle r="36"/>
              <circle r="24" fill="${fine.edge}" stroke-width="${fine.seam}"/>
              <path d="M0 0V-35" stroke="${fine.accent}" stroke-width="7"/>
              <circle r="7"/>
            </g>
          </g>
          <path d="M118 33H150M102 86L135 100H150" stroke-width="${fine.seam}" fill="none"/>
          <g fill="${fine.ink}" stroke="none" font-size="20">
            <text x="158" y="40">Outer pulley</text>
            <text x="158" y="107">Inner rotor</text>
          </g>
        </svg>
        <div data-offset></div>
        <strong>Inlet valve lift</strong>
        <div class="vvt-key"><span>Reference</span><span>Adjusted</span></div>
        <svg viewBox="48 184 466 137" role="img" aria-label="Inlet valve lift against crankshaft angle. The dots mark opening and closing on the baseline."
          stroke="${fine.ink}" stroke-linejoin="${fine.join}" stroke-linecap="${fine.cap}" stroke-width="${fine.seam}" fill="none">
          <rect x="${x(0)}" y="192" width="${x(180)-x(0)}" height="84" fill="${fine.edge}" opacity=".5" stroke="none"/>
          <path d="M62 192V276H500M${x(0)} 192V285M${x(180)} 192V285"/>
          <path data-curve stroke="${fine.accent}" stroke-width="6"/>
          <path d="${curve(0)}" stroke-width="${fine.outline}" stroke-dasharray="8 7"/>
          <g fill="${fine.accent}" stroke-width="${fine.outline}">
            <circle data-open r="7" cy="276"/><circle data-close r="7" cy="276"/>
          </g>
          <g fill="${fine.ink}" stroke="none" font-size="28" text-anchor="middle">
            <text x="${x(0)}" y="312">0°</text>
            <text x="${x(180)}" y="312">180°</text>
          </g>
        </svg>
        <div class="vvt-phases"><span>Exhaust</span><b>Intake</b><span>Compression</span></div>
        <div>Crankshaft angle · Intake starts at 0°</div>
      </div>
      <div class="w-controls vvt-control">
        <label for="${id}">Timing adjustment (crankshaft degrees)</label>
        <input id="${id}" type="range" min="-40" max="40" step="2" value="0">
        <output for="${id}" data-adjustment></output>
      </div>
      <div class="vvt-result" role="status">
        <strong data-events></strong>
        <span>Open for 230° of crankshaft rotation</span>
      </div>
    `;
    function find(s) { return root.querySelector(s); }
    var slider = find('input');
    function angle(a) { return (a < 0 ? '−' + Math.abs(a) : a) + '°'; }
    function update() {
      var shift = slider.valueAsNumber;
      var state = shift === 0 ? 'Reference' : shift > 0 ? 'Advanced' : 'Retarded';
      find('[data-adjustment]').textContent = state + (shift ? ' ' + Math.abs(shift) + '°' : '');
      find('[data-offset]').textContent = shift ? 'Camshaft: ' + Math.abs(shift / 2) + '° ' + (shift > 0 ? 'ahead' : 'behind') : 'Camshaft: 0° offset';
      find('[data-rotor]').setAttribute('transform', 'rotate(' + shift / 2 + ')');
      find('[data-curve]').setAttribute('d', curve(shift));
      find('[data-open]').setAttribute('cx', x(openAt - shift));
      find('[data-close]').setAttribute('cx', x(closeAt - shift));
      find('[data-events]').textContent = 'Opens at ' + angle(openAt - shift) + ', closes at ' + angle(closeAt - shift) + '.';
      slider.setAttribute('aria-valuetext', state + ' by ' + Math.abs(shift) + ' crankshaft degrees');
    }
    slider.addEventListener('input', update);
    update();
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['variable-valve-timing'] = make;
})();
