// Side projection. Rail spacing is spread vertically to show the lever tip.
(function () {
  'use strict';
  const gates = [['1', '2'], ['3', '4'], ['5', 'R']];
  const names = {1:'First', 2:'Second', 3:'Third', 4:'Fourth', 5:'Fifth', R:'Reverse', N:'Neutral'};

  function assembly(pair, i) {
    const y = 109 + 44*i;
    return `<g transform="translate(${160 + 184*i} 0)">
      ${pair.map((name, j) => `<g transform="translate(${j ? 66 : -66} 338)">
        <rect x="-17" y="-59" width="34" height="118" rx="3"/>
        <path d="M-17 -49H17M-17 -36H17M-17 -20H17M-17 0H17M-17 20H17M-17 36H17M-17 49H17" stroke-width="1.3"/>
        <text data-name="${name}" y="97">${name}</text>
      </g>`).join('')}
      <g data-fork>
        <path d="M-8 ${y}H8V301H-8Z" fill="currentColor"/>
        <rect x="-18" y="${y-14}" width="36" height="28" rx="5" fill="currentColor"/>
        <circle cy="${y}" r="5"/>
        <path d="M-26 296H-12V305H12V296H26V380H12V371H-12V380H-26Z" fill="var(--collar)"/>
        <rect x="-9" y="285" width="18" height="65" rx="6" fill="currentColor"/>
        <path d="M-12 353V371M12 353V371" fill="none"/>
      </g>
    </g>`;
  }

  function make(root) {
    root.innerHTML = `
      <div class="coupling-controls shift-gate" role="group" aria-label="Gear lever">
        ${['1','3','5','N','2','4','R'].map((name,i) =>
          `<button type="button" style="grid-row:${i < 3 ? 1 : i === 3 ? 2 : 3}" aria-label="${names[name]}">${name}</button>`).join('')}
      </div>
      <svg viewBox="0 0 640 458" role="img" stroke="var(--fine-ink)" stroke-width="2.4"
        stroke-linejoin="round" stroke-linecap="round" fill="var(--fine-face)" text-anchor="middle">
        <text x="202" y="46">Lever</text><path d="M128 36H149"/>
        <text x="434" y="46">Selector rails</text><path d="M434 57V98"/>
        ${gates.map((_,i) => `<g transform="translate(0 ${109 + 44*i})">
          <g data-rail fill="currentColor">
            <rect x="35" y="-9" width="570" height="18" rx="5"/>
            <rect x="58" y="-16" width="42" height="32" rx="5"/>
            <path d="M68 -15V15M90 -15V15" stroke-width="1.3"/>
          </g>
        </g>`).join('')}
        <path data-lever stroke-width="10"/>
        <circle cx="79" cy="72" r="10"/>
        <circle data-knob cy="30" r="20" fill="var(--fine-ink)"/>
        <circle data-tip r="9" fill="var(--fine-paper)"/>
        <rect x="28" y="325" width="584" height="26" rx="5" fill="var(--fine-edge)"/>
        ${gates.map(assembly).join('')}
        <g data-leader><text x="0" y="257">Fork</text><path d="M-38 247H-53"/></g>
      </svg>
      <output></output>`;
    const buttons = root.querySelectorAll('button');
    const forks = root.querySelectorAll('[data-fork]');
    const rails = root.querySelectorAll('[data-rail]');
    function select(name) {
      const active = gates.findIndex(pair => pair.includes(name));
      const travel = active < 0 ? 0 : gates[active][0] === name ? -23 : 23;
      buttons.forEach(b => b.setAttribute('aria-pressed', b.textContent === name));
      gates.forEach((_, i) => {
        for (const part of [rails[i], forks[i]]) {
          part.setAttribute('transform', `translate(${i === active ? travel : 0} 0)`);
          part.setAttribute('color', i === active ? 'var(--fine-accent)' : 'var(--fine-edge)');
        }
        forks[i].style.setProperty('--collar', i === active ? '#59adcf' : '#b7dcec');
      });
      root.querySelectorAll('[data-name]').forEach(text =>
        text.setAttribute('text-decoration', text.dataset.name === name ? 'underline' : 'none'));
      const rail = active < 0 ? 1 : active;
      const x = 79 + travel, y = 109 + 44*rail;
      const knob = 79 - travel * 42 / (y - 72);
      root.querySelector('[data-knob]').setAttribute('cx', knob);
      root.querySelector('[data-tip]').setAttribute('cx', x);
      root.querySelector('[data-tip]').setAttribute('cy', y);
      root.querySelector('[data-lever]').setAttribute('d', `M${knob} 30L${x} ${y}`);
      const leader = root.querySelector('[data-leader]');
      const side = rail === 2 ? -1 : 1;
      leader.setAttribute('transform', `translate(${160+184*rail+travel+63*side} 0)`);
      leader.querySelector('path').setAttribute('transform', `scale(${side} 1)`);
      root.querySelector('svg').setAttribute('aria-label', active < 0 ? 'Neutral. All three collars are centred.' :
        `The ${gates[active].join(' and ')} fork slides its collar to engage ${names[name]}.`);
      root.querySelector('output').textContent = names[name] + (active < 0 ? ' · All collars centred' : ` · ${gates[active].join('–')} rail`);
    }
    buttons.forEach(b => b.onclick = () => select(b.textContent));
    select('5');
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['shift-linkage'] = make;
})();
