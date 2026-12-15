// Three pressure-control states in a simplified hydraulic ABS wheel circuit.
(function () {
  'use strict';
  function make(root) {
    root.innerHTML =
      '<div class="coupling-controls" role="group" aria-label="Brake pressure control">' +
      '<button type="button" data-mode="increase" aria-pressed="true">Increase</button>' +
      '<button type="button" data-mode="hold" aria-pressed="false">Hold</button>' +
      '<button type="button" data-mode="reduce" aria-pressed="false">Reduce</button></div>' +
      '<svg viewBox="0 0 420 242" role="img" font-size="14" fill="var(--fig-ink)">' +
      '<rect x="8" y="48" width="99" height="52" rx="6" fill="var(--fig-fill)" stroke="var(--fig-ink)"/>' +
      '<text x="57.5" y="69" text-anchor="middle">Master<tspan x="57.5" dy="17">cylinder</tspan></text>' +
      '<rect x="312" y="48" width="100" height="52" rx="6" fill="var(--fig-fill)" stroke="var(--fig-ink)"/>' +
      '<text x="362" y="69" text-anchor="middle">Wheel<tspan x="362" dy="17">brake</tspan></text>' +
      '<rect x="204" y="190" width="124" height="40" rx="6" fill="var(--fig-fill)" stroke="var(--fig-ink)"/>' +
      '<text x="266" y="215" text-anchor="middle">Accumulator</text>' +
      '<path d="M107 74H312 M266 74V190" stroke="var(--fig-muted)" stroke-width="2.5" opacity=".55" fill="none"/>' +
      '<path class="active-pipe" stroke-width="3.5" fill="none" stroke-linejoin="round"/>' +
      '<path class="flow-arrow" stroke-width="2.4" fill="none" stroke-linejoin="round" stroke-linecap="round"/>' +
      '<path d="M204 210H122V74" stroke="var(--fig-green)" stroke-width="2.5" stroke-dasharray="5 4" fill="none" stroke-linejoin="round"/>' +
      '<path d="M182 204l-7 6 7 6 M116 121l6 -7 6 7" stroke="var(--fig-green)" stroke-width="2.3" fill="none" stroke-linecap="round" stroke-linejoin="round"/>' +
      '<circle cx="122" cy="164" r="16" stroke="var(--fig-green)" stroke-width="2" fill="var(--fig-fill)"/>' +
      '<path d="M115 169l7 -12 7 12Z" fill="var(--fig-green)"/>' +
      '<text x="100" y="160" text-anchor="end">Return<tspan x="100" dy="17">pump</tspan></text>' +
      '<circle cx="122" cy="74" r="3.5" fill="var(--fig-ink)"/>' +
      '<circle cx="266" cy="74" r="3.5" fill="var(--fig-ink)"/>' +
      '<rect x="143" y="62" width="28" height="24" rx="3" fill="var(--fig-fill)" stroke="var(--fig-ink)"/>' +
      '<path class="inlet-symbol" stroke-width="3" stroke-linecap="round" fill="none"/>' +
      '<text x="157" y="42" text-anchor="middle">Inlet valve</text>' +
      '<text class="inlet-status" x="157" y="104" text-anchor="middle" font-weight="600"/>' +
      '<rect x="252" y="124" width="28" height="24" rx="3" fill="var(--fig-fill)" stroke="var(--fig-ink)"/>' +
      '<path class="outlet-symbol" stroke-width="3" stroke-linecap="round" fill="none"/>' +
      '<text x="241" y="131" text-anchor="end">Outlet valve</text>' +
      '<text class="outlet-status" x="241" y="149" text-anchor="end" font-weight="600"/>' +
      '</svg><div class="w-readout" aria-live="polite"></div>';
    var svg = root.querySelector('svg');
    var buttons = root.querySelectorAll('button[data-mode]');
    var readout = root.querySelector('.w-readout');
    var states = {
      increase: {
        inlet: true, outlet: false,
        pipe: 'M107 74H312', arrows: 'M192 68l7 6 -7 6 M289 68l7 6 -7 6',
        colour: 'var(--fig-red)',
        description: 'The inlet valve opens. Pressurised fluid from the master cylinder reaches the wheel brake, increasing braking force.'
      },
      hold: {
        inlet: false, outlet: false,
        pipe: 'M171 74H312 M266 74V124', arrows: '',
        colour: 'var(--fig-red)',
        description: 'Both valves close. Fluid is trapped in the wheel brake circuit, keeping brake pressure approximately constant.'
      },
      reduce: {
        inlet: false, outlet: true,
        pipe: 'M312 74H266V190', arrows: 'M296 68l-7 6 7 6 M260 162l6 7 6 -7',
        colour: 'var(--fig-blue)',
        description: 'The outlet valve opens while the inlet remains closed. Fluid leaves the wheel brake circuit and enters the accumulator, reducing brake pressure.'
      }
    };
    function q(name) { return svg.querySelector(name); }
    function update(mode) {
      var state = states[mode];
      Array.prototype.forEach.call(buttons, function (button) {
        button.setAttribute('aria-pressed', String(button.getAttribute('data-mode') === mode));
      });
      q('.active-pipe').setAttribute('d', state.pipe);
      q('.active-pipe').setAttribute('stroke', state.colour);
      q('.flow-arrow').setAttribute('d', state.arrows);
      q('.flow-arrow').setAttribute('stroke', state.colour);
      q('.inlet-symbol').setAttribute('d', state.inlet ? 'M146 74H168' : 'M157 65V83');
      q('.inlet-symbol').setAttribute('stroke', state.inlet ? state.colour : 'var(--fig-ink)');
      q('.outlet-symbol').setAttribute('d', state.outlet ? 'M266 127V145' : 'M255 136H277');
      q('.outlet-symbol').setAttribute('stroke', state.outlet ? state.colour : 'var(--fig-ink)');
      q('.inlet-status').textContent = state.inlet ? 'Open' : 'Closed';
      q('.outlet-status').textContent = state.outlet ? 'Open' : 'Closed';
      q('.inlet-status').setAttribute('fill', state.inlet ? state.colour : 'var(--fig-ink)');
      q('.outlet-status').setAttribute('fill', state.outlet ? state.colour : 'var(--fig-ink)');
      readout.textContent = state.description;
      svg.setAttribute('aria-label', state.description + ' The return pump can move stored fluid from the accumulator back upstream of the inlet valve in any valve state.');
    }
    Array.prototype.forEach.call(buttons, function (button) {
      button.addEventListener('click', function () { update(button.getAttribute('data-mode')); });
    });
    update('increase');
  }
  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['abs-modulator'] = make;
})();
