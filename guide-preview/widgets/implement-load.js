// Static balance about the rear axle. Illustrated example, no simulator values.
// Horizontal distances share a scale. The tractor and tool silhouettes are schematic.
(function () {
  'use strict';

  function make(root) {
    const id = 'load-' + Math.random().toString(36).slice(2);
    function slider(name, label, min, max, step, value) {
      const key = id + '-' + name;
      return `<label for="${key}">${label}</label>
        <input id="${key}" type="range" min="${min}" max="${max}" step="${step}" value="${value}">
        <output for="${key}"></output>`;
    }
    root.innerHTML = `
      <svg viewBox="0 0 420 208" role="img" text-anchor="middle" font-size="15"
          stroke-linejoin="round" stroke-linecap="round">
        <path d="M10 151H410" stroke="var(--fig-grid)" stroke-width="3"/>
        <g stroke="var(--fig-ink)" fill="var(--fig-fill)" stroke-width="2">
          <path data-hood></path>
          <path d="M149 87L163 39H233L239 88Z" fill="var(--surface)"/>
          <path d="M193 39V87 M157 39H239" stroke-width="5"/>
          <path data-links fill="none" stroke="var(--fig-muted)" stroke-width="5"/>
          <g data-front>
            <circle r="25"/><circle r="12" fill="var(--surface)"/>
          </g>
          <circle cx="215" cy="112" r="39"/>
          <circle cx="215" cy="112" r="18" fill="var(--surface)"/>
        </g>
        <g data-tool fill="var(--fig-orange)">
          <path d="M-17 85H17L10 114H-10Z" fill="var(--fig-fill)" stroke="var(--fig-orange)" stroke-width="2"/>
          <circle cy="99" r="5"/>
          <path d="M0 57V79" stroke="var(--fig-orange)" stroke-width="4"/>
          <path d="M-7 72H7L0 83Z"/>
          <text y="50"></text>
        </g>
        <g fill="var(--fig-ink)">
          <path data-dim stroke="var(--fig-muted)" fill="none"/>
          <text data-base y="17"></text>
          <text data-reach y="17"></text>
          <g data-loss fill="var(--fig-blue)">
            <text y="174">Front</text><text y="195" font-weight="bold"></text>
          </g>
          <g data-gain fill="var(--fig-orange)">
            <text x="215" y="174">Rear</text><text x="215" y="195" font-weight="bold"></text>
          </g>
        </g>
      </svg>
      <div class="w-controls">
        ${slider('mass', 'Tool mass', 100, 1500, 50, 1000)}
        ${slider('reach', 'Behind rear axle', 1.2, 2.5, 0.1, 1.5)}
        ${slider('base', 'Wheelbase', 2, 3.2, 0.1, 2.5)}
      </div>
      <div class="w-readout" aria-live="polite"></div>`;
    const svg = root.querySelector('svg');
    const [mass, reach, base] = root.querySelectorAll('input');
    const kg = n => n.toLocaleString('en-GB', { maximumFractionDigits: 0 }) + ' kg';
    const metres = n => n.toFixed(1) + ' m';

    function update() {
      const m = mass.valueAsNumber, d = reach.valueAsNumber, L = base.valueAsNumber;
      const exact = m * d / L;
      const loss = Math.round(exact);
      const gain = m + loss;
      const front = 215 - L * 50, tool = 215 + d * 50;
      for (const [input, value] of [[mass, kg(m)], [reach, metres(d)], [base, metres(L)]]) {
        input.nextElementSibling.textContent = value;
        input.setAttribute('aria-valuetext', value);
      }
      svg.querySelector('[data-hood]').setAttribute('d', `M${front - 25} 117V83L149 78V87H239V117Z`);
      svg.querySelector('[data-front]').setAttribute('transform', `translate(${front} 126)`);
      svg.querySelector('[data-links]').setAttribute('d', `M227 76L${tool - 15} 89 M227 121L${tool - 9} 110`);
      svg.querySelector('[data-tool]').setAttribute('transform', `translate(${tool} 0)`);
      svg.querySelector('[data-tool] text').textContent = kg(m);
      svg.querySelector('[data-dim]').setAttribute('d',
        `M${front} 25H${tool} M${front} 20V30 M215 20V30 M${tool} 20V30`);
      const wheelbase = svg.querySelector('[data-base]');
      wheelbase.setAttribute('x', (front + 215) / 2);
      wheelbase.textContent = metres(L);
      const offset = svg.querySelector('[data-reach]');
      offset.setAttribute('x', (tool + 215) / 2);
      offset.textContent = metres(d);
      svg.querySelector('[data-loss]').setAttribute('transform', `translate(${front} 0)`);
      svg.querySelector('[data-loss] text:last-child').textContent = '−' + kg(loss);
      svg.querySelector('[data-gain] text:last-child').textContent = '+' + kg(gain);
      svg.setAttribute('aria-label',
        `A ${kg(m)} tool centred ${metres(d)} behind the rear axle takes ${kg(loss)} off the front and adds ${kg(gain)} at the rear.`);
      root.querySelector('.w-readout').innerHTML =
        `<strong>Front loss</strong> = ${kg(m)} × ${metres(d)} ÷ ${metres(L)} ${Math.abs(exact - loss) < 1e-9 ? '=' : '≈'} ${kg(loss)}<br>
         <strong>Rear gain</strong> = ${kg(m)} + ${kg(loss)} = ${kg(gain)}`;
    }
    root.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['implement-load'] = make;
})();
