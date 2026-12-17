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
    root.innerHTML = `
      <div class="w-controls">
        <label for="${id}">Timing adjustment</label>
        <input id="${id}" type="range" min="-40" max="40" step="2" value="0">
        <output for="${id}" data-adjustment></output>
      </div>
      <svg viewBox="0 0 540 360" aria-hidden="true" focusable="false" style="display:block;max-width:38rem;margin:.65rem auto 0">
        <rect width="540" height="360" rx="8" fill="var(--fig-fill)"/>
        <g font-family="system-ui,sans-serif" fill="var(--fig-ink)" font-size="14">
          <text x="18" y="24" font-weight="650">Camshaft phaser</text>
          <g transform="translate(120 92)">
            <circle r="55" fill="var(--fig-grid)" stroke="var(--fig-ink)" stroke-width="2"/>
            <circle r="51" fill="none" stroke="var(--fig-muted)" stroke-width="4" stroke-dasharray="4 4"/>
            <circle r="37" fill="var(--fig-fill)" stroke="var(--fig-ink)" stroke-width="1.5"/>
            <path d="M0 -55V-40" stroke="var(--fig-ink)" stroke-width="4" stroke-linecap="round"/>
            <g data-rotor>
              <circle r="29" fill="var(--fig-blue)" opacity=".22"/>
              <circle r="29" fill="none" stroke="var(--fig-blue)" stroke-width="2"/>
              <path d="M0 -5V-28" stroke="var(--fig-blue)" stroke-width="5" stroke-linecap="round"/>
              <circle r="5" fill="var(--fig-blue)"/>
            </g>
          </g>
          <path d="M178 62H201M148 103L180 116H201" fill="none" stroke="var(--fig-muted)" stroke-width="1.2"/>
          <text x="208" y="67">Outer pulley (reference)</text>
          <text x="208" y="121" fill="var(--fig-blue)">Inner part and camshaft</text>
          <text x="208" y="92" data-offset font-weight="650"></text>
          <path d="M16 160H524" stroke="var(--fig-grid)" stroke-width="1.5"/>
          <text x="18" y="183" font-weight="650">Inlet valve opening</text>
          <path d="M292 179H316" stroke="var(--fig-muted)" stroke-dasharray="5 4" stroke-width="2"/>
          <text x="321" y="183" font-size="12">Reference</text>
          <path d="M402 179H426" stroke="var(--fig-blue)" stroke-width="3"/>
          <text x="431" y="183" font-size="12">Adjusted</text>
          <rect x="${x(min)}" y="192" width="${x(0)-x(min)}" height="84" fill="var(--fig-muted)" opacity=".09"/>
          <rect x="${x(0)}" y="192" width="${x(180)-x(0)}" height="84" fill="var(--fig-blue)" opacity=".08"/>
          <rect x="${x(180)}" y="192" width="${x(max)-x(180)}" height="84" fill="var(--fig-muted)" opacity=".09"/>
          <g fill="none" stroke="var(--fig-muted)" stroke-width="1">
            <path d="M62 192V276H500"/>
            <path d="M${x(0)} 192V276M${x(180)} 192V276" stroke-dasharray="3 4"/>
          </g>
          <text x="48" y="207" font-size="12" text-anchor="end" style="text-anchor:end">Open</text>
          <text x="48" y="276" font-size="12" text-anchor="end" style="text-anchor:end">Closed</text>
          <path d="${curve(0)}" fill="none" stroke="var(--fig-muted)" stroke-width="2" stroke-dasharray="5 4"/>
          <path data-curve fill="none" stroke="var(--fig-blue)" stroke-width="3"/>
          <g fill="var(--fig-blue)">
            <circle data-open r="4" cy="276"/><circle data-close r="4" cy="276"/>
          </g>
          <g font-size="12" text-anchor="middle">
            <text x="${(x(min)+x(0))/2}" y="291" style="text-anchor:middle">Exhaust</text>
            <text x="${(x(0)+x(180))/2}" y="291" style="text-anchor:middle">Intake</text>
            <text x="${(x(180)+x(max))/2}" y="291" style="text-anchor:middle">Compression</text>
            <text x="${x(0)}" y="308" style="text-anchor:middle">0°</text>
            <text x="${x(180)}" y="308" style="text-anchor:middle">180°</text>
            <text x="281" y="327" style="text-anchor:middle">Crankshaft angle (0° = start of intake stroke)</text>
          </g>
          <text x="281" y="348" font-size="12" text-anchor="middle" style="text-anchor:middle" fill="var(--fig-muted)">Illustrative timing, not a particular engine</text>
        </g>
      </svg>
      <div class="w-readout" role="status"><strong data-events></strong> <span>Duration: 230° of crankshaft rotation.</span></div>
    `;
    function find(s) { return root.querySelector(s); }
    var slider = find('input');
    function angle(a) { return (a < 0 ? '−' + Math.abs(a) : a) + '°'; }
    function update() {
      var shift = slider.valueAsNumber;
      var state = shift === 0 ? 'Reference' : shift > 0 ? 'Advanced' : 'Retarded';
      find('[data-adjustment]').textContent = state + (shift ? ' ' + Math.abs(shift) + '°' : '');
      find('[data-offset]').textContent = shift ? Math.abs(shift / 2) + '° ' + (shift > 0 ? 'ahead' : 'behind') : 'No angular offset';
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
