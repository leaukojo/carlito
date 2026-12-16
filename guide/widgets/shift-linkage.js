// A direct selector with three rails and constant-mesh reverse.
(function () {
  'use strict';
  var count = 0;
  var gates = [['1', '2'], ['3', '4'], ['5', 'R']];

  function make(root) {
    var id = 'linkage-' + ++count;
    var steel = 'url(#' + id + '-steel)';
    var blue = 'url(#' + id + '-blue)';

    function drum(x, width, r, fill, face) {
      return `<g transform="translate(${x} 156)" stroke="#30465e" stroke-width="1.3">
        <path d="M0 -${r}h${width}v${2*r}H0a${r*.42} ${r} 0 0 1 0 -${2*r}Z" fill="${fill}"/>
        <ellipse cx="${width}" rx="${r*.42}" ry="${r}" fill="${face}"/>
      </g>`;
    }

    function assembly(pair, i) {
      var y = 26 * i;
      return `<g transform="translate(${92 + 144*i} 0)">
        ${drum(-58, 19, 39, steel, '#8498ac')}
        ${drum(-39, 78, 10, steel, '#8498ac')}
        <g data-fork>
          <rect x="-10" y="${y}" width="20" height="${127-y}" rx="5" fill="currentColor"/>
          <rect x="-16" y="${y-10}" width="32" height="20" rx="5" fill="currentColor"/>
          <circle cy="${y}" r="4" fill="#354b62"/>
          ${drum(-18, 10, 28, blue, '#4687c9')}
          ${drum(-8, 16, 22, blue, '#225286')}
          <path d="M-13 162A14 29 0 1 1 13 162" stroke="currentColor" stroke-width="9" fill="none" stroke-linecap="round"/>
          ${drum(8, 10, 28, blue, '#72b4ef')}
          <g data-shaft>${drum(18, 21, 10, steel, '#8498ac')}</g>
        </g>
        ${drum(39, 19, 39, steel, '#8498ac')}
        ${pair.map(function (name, j) {
          return `<text data-name="${name}" x="${j ? 49 : -49}" y="220">${name}</text>`;
        }).join('')}
      </g>`;
    }

    root.innerHTML = `
      <div class="coupling-controls shift-gate" role="group" aria-label="Gear lever">
        ${['1','3','5','N','2','4','R'].map(function (name, i) {
          var label = name === 'R' ? 'Reverse' : name === 'N' ? 'Neutral' : 'Gear ' + name;
          return `<button type="button" style="grid-row:${i < 3 ? 1 : i === 3 ? 2 : 3}" aria-label="${label}">${name}</button>`;
        }).join('')}
      </div>
      <svg viewBox="0 0 552 390" role="img" font-size="18" text-anchor="middle" fill="var(--fig-ink)">
        <defs>
          <linearGradient id="${id}-steel" x2="0" y2="1">
            <stop stop-color="#657d96"/><stop offset=".3" stop-color="#e1ebf6"/><stop offset="1" stop-color="#506982"/>
          </linearGradient>
          <linearGradient id="${id}-blue" x2="0" y2="1">
            <stop stop-color="#205493"/><stop offset=".3" stop-color="#84cdff"/><stop offset="1" stop-color="#2163a8"/>
          </linearGradient>
        </defs>
        <g transform="translate(69 104) rotate(7)">
          ${gates.map(function (_, i) {
            return `<g data-rail>
              <rect x="-32" y="${26*i-6}" width="476" height="12" rx="6" fill="currentColor"/>
              <path d="M-10 ${26*i-8}v14h20v-14" stroke="currentColor" stroke-width="6" fill="none"/>
            </g>`;
          }).join('')}
          ${drum(-16, 489, 10, steel, '#8498ac')}
          ${gates.map(assembly).join('')}
          <text x="206" y="-25">Selector rails</text>
          <path d="M206-18V-6" stroke="var(--fig-muted)" stroke-width="2"/>
          <text x="308" y="104">Fork</text>
          <path data-leader stroke="var(--fig-ink)" stroke-width="2"/>
        </g>
        <path data-lever stroke="var(--fig-ink)" stroke-width="8" stroke-linecap="round"/>
        <circle cx="66" cy="69" r="9" fill="${steel}" stroke="#425871"/>
        <circle data-knob cy="23" r="17" fill="#516e8c" stroke="var(--fig-ink)" stroke-width="2"/>
        <text x="160" y="30">Gear lever</text>
      </svg>`;

    var buttons = root.querySelectorAll('button');
    var forks = root.querySelectorAll('[data-fork]');
    var rails = root.querySelectorAll('[data-rail]');
    function select(name) {
      var active = gates.findIndex(function (pair) { return pair.includes(name); });
      var travel = active < 0 ? 0 : gates[active][0] === name ? -21 : 21;
      buttons.forEach(function (b) { b.setAttribute('aria-pressed', b.textContent === name); });
      gates.forEach(function (_, i) {
        var offset = i === active ? travel : 0;
        [rails[i], forks[i]].forEach(function (part) {
          part.setAttribute('transform', 'translate(' + offset + ' 0)');
          part.setAttribute('color', i === active ? 'var(--fig-orange)' : '#8398ad');
        });
        var shaft = forks[i].querySelector('[data-shaft]');
        shaft.setAttribute('visibility', offset === 21 ? 'hidden' : 'visible');
        shaft.setAttribute('transform', offset < 0 ? 'translate(-18 0) scale(2 1)' : 'translate(0 0)');
      });
      root.querySelector('[data-leader]').setAttribute('d', 'M333 98H' + (370 + (active === 2 ? travel : 0)));
      root.querySelectorAll('[data-name]').forEach(function (text) {
        text.setAttribute('fill', text.dataset.name === name ? 'var(--fig-orange)' : 'var(--fig-ink)');
      });
      var rail = active < 0 ? 1 : active;
      var x = 69 + travel * .993 - rail * 3.17;
      var y = 104 + rail * 25.81 + travel * .122;
      var knob = 66 - (x - 66) * 46 / (y - 69);
      root.querySelector('[data-knob]').setAttribute('cx', knob);
      root.querySelector('[data-lever]').setAttribute('d', `M${knob} 23L${x} ${y}`);
      root.querySelector('svg').setAttribute('aria-label', active < 0 ? 'Neutral. All three collars are centred.' :
        `The ${gates[active].join(' and ')} fork slides its collar to engage ${name}.`);
    }
    buttons.forEach(function (b) { b.onclick = function () { select(b.textContent); }; });
    select('5');
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['shift-linkage'] = make;
})();
