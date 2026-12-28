// Axial piston units viewed from the side. The illustration follows one closed oil loop.
(function () {
  'use strict';

  const ink = 'var(--fig-ink)', muted = 'var(--fig-muted)', paper = 'var(--bg)';
  const blue = 'var(--fig-blue)', orange = 'var(--fig-orange)', green = 'var(--fig-green)';
  const back = 'var(--fig-muted)';
  const tau = Math.PI * 2;

  function label(x, y, text, color = ink, size = 16) {
    return `<text x="${x}" y="${y}" text-anchor="middle" fill="${color}"
      font-size="${size}" font-weight="600">${text}</text>`;
  }

  function repeat(n, draw) {
    return Array.from({ length: n }, (_, i) => draw(i)).join('');
  }

  // Local origin is the swashplate pivot. The barrel turns with the shaft.
  function unit(x, y, sign, name) {
    return `<g transform="translate(${x} ${y}) scale(${sign} 1)">
      <rect x="-30" y="-56" width="164" height="112" rx="12" fill="${paper}" stroke="${muted}" stroke-width="2"/>
      <rect x="-90" y="-10" width="196" height="20" fill="${muted}"/>
      <g class="shaft">
        ${repeat(4, i => `<path stroke="${i ? paper : ink}" stroke-width="3" d="M-89 0H-31"/>`)}
      </g>
      <rect x="35" y="-45" width="83" height="90" rx="5" fill="${blue}" opacity=".16"/>
      <path d="M35 -42V42 M118 -47V47" stroke="${muted}" stroke-width="3"/>
      <path d="M120 -33H134 M120 33H134" stroke="${blue}" stroke-width="10"/>
      <g class="plate">
        <rect x="-8" y="-49" width="10" height="98" rx="4" fill="${orange}"/>
        <circle r="5" fill="${paper}" stroke="${orange}" stroke-width="3"/>
      </g>
      ${repeat(5, () => `<g class="piston">
        <path d="M36 0H116" stroke="${blue}" stroke-width="12" opacity=".5"/>
        <g class="rod" stroke="${ink}" fill="${paper}" stroke-width="1.6">
          <rect x="5" y="-3" width="62" height="6"/>
          <rect x="58" y="-6" width="24" height="12" rx="2" fill="${muted}"/>
          <circle cx="6" r="4" stroke="${orange}" stroke-width="2.5"/>
        </g>
      </g>`)}
    </g>
    ${label(x + sign * 51, y - 71, name)}
    ${label(x + sign * 51, y + 79, name === 'Variable pump' ? 'Tilting swashplate' : 'Fixed swashplate', orange, 15)}`;
  }

  function view(title, description, drawing) {
    return `<svg viewBox="0 0 320 266"
      role="img" aria-label="${description}" font-size="15" font-weight="600"
      text-anchor="middle" fill="${ink}">
      <text x="160" y="19" font-size="17">${title}</text>
      ${drawing}
    </svg>`;
  }

  function closeUps(root) {
    const side = view('1. From the side',
      'Oil pushes the green piston to the right. Its tip slides up the slope, lifting its cylinder with it. On the return stroke the piston squeezes oil through the same opening, now connected to the line back to the pump.',
      `<rect x="35" y="50" width="29" height="180" rx="4" fill="${muted}" opacity=".16"/>
      <g stroke-width="15" fill="none" opacity=".3" stroke="${muted}">
        <path d="M2 60H49 M2 220H49"/>
      </g>
      <text class="upper-line" x="45" y="44"></text>
      <text class="lower-line" x="43" y="245"></text>
      <g transform="translate(42 0) scale(.87 1)">
      <rect x="26" y="60" width="135" height="160" rx="8" fill="${muted}" opacity=".13"/>
      <rect x="28" y="131" width="275" height="18" fill="${muted}"/>
      <path d="M271 62L193 218" stroke="${orange}" stroke-width="15" stroke-linecap="round"/>
      <text x="242" y="45" fill="${orange}">Swashplate</text>
      <g class="cylinder">
        <rect x="26" y="-18" width="135" height="36" fill="${paper}"/>
        <rect class="oil" x="26" y="-14" height="28" fill="${blue}" opacity=".22"/>
        <path d="M26 -17H161M26 17H161" stroke="${muted}" stroke-width="6"/>
        <g class="piston" fill="${green}">
          <rect x="0" y="-5" width="117" height="10"/>
          <rect x="0" y="-14" width="23" height="28" rx="3"/>
          <circle cx="117" r="9" stroke="${paper}" stroke-width="2"/>
        </g>
        <path class="push" d="M-2 -10V-35H-7L0 -48L7 -35H2V-10Z" fill="${green}"/>
      </g>
      </g>
      <g fill="none" stroke-width="14" stroke-linejoin="round">
        <path class="passage" opacity=".35"/>
        <path class="stream" stroke-width="5" stroke-dasharray="6 10" stroke-linecap="round"/>
      </g>
      <path class="oil-arrow" d="M-9 -7L6 0L-9 7Z"/>
      <text class="action" x="199" y="245" fill="${blue}"></text>`);

    let holes = '';
    for (let i = 1; i < 5; i++) {
      holes += `<circle transform="rotate(${72 * i})" cx="-60" r="15"
        fill="${paper}" stroke="${muted}" stroke-width="2"/>`;
    }
    const end = view('2. From the shaft end',
      'The block and shaft turn together. The green piston rises on the left in forward and on the right in reverse.',
      `<g transform="translate(160 140)">
        <circle r="86" fill="${paper}" stroke="${muted}" stroke-width="3"/>
        <path class="left-slot" d="M-16 -58A60 60 0 0 0 -16 58" fill="none" stroke-width="33" opacity=".4"/>
        <path class="right-slot" d="M16 -58A60 60 0 0 1 16 58" fill="none" stroke-width="33" opacity=".4"/>
        <g class="direction"><path d="M-19 -98A100 100 0 0 1 82 -57" stroke="${ink}" stroke-width="3" fill="none"/>
        <path d="M87 -49L73 -56L84 -64Z"/></g>
        <g class="block">
          ${holes}
          <path d="M-60 0H0" stroke="${green}" stroke-width="2" stroke-dasharray="4 3"/>
          <circle r="23" fill="${muted}"/>
          <path d="M-20 0H-7" stroke="${paper}" stroke-width="5"/>
          <circle cx="-60" r="16" fill="${green}"/>
        </g>
        <path class="lift" d="M-2 -18V-43H-7L0 -56L7 -43H2V-18Z" fill="${green}"/>
      </g>
      <text class="left-label" x="36" y="145"></text>
      <text class="right-label" x="284" y="145"></text>

      <text class="motion" x="160" y="255" fill="${green}"></text>`);

    root.innerHTML = side + end;
    const find = name => root.querySelector('.' + name);
    const cylinder = find('cylinder'), piston = find('piston'), block = find('block');
    const oil = find('oil'), arrow = find('oil-arrow'), push = find('push'), lift = find('lift');
    const action = find('action'), motion = find('motion');
    const direction = find('direction');
    const upper = find('upper-line'), lower = find('lower-line');
    const passage = find('passage'), stream = find('stream');
    const ports = ['left', 'right'].map(side => [find(side + '-slot'), find(side + '-label')]);
    let lastSign;
    return function paint(angle, ratio) {
      const sign = Math.sign(ratio);
      if (lastSign !== sign) {
        lastSign = sign;
        upper.textContent = !sign ? '' : sign > 0 ? 'From pump' : 'To pump';
        lower.textContent = !sign ? '' : sign > 0 ? 'To pump' : 'From pump';
        ports.forEach(([slot, text], i) => {
          const inlet = sign === (i ? -1 : 1);
          slot.setAttribute('stroke', inlet ? blue : back);
          text.setAttribute('fill', inlet ? blue : back);
          text.textContent = !sign ? '' : inlet ? 'Oil in' : 'Oil out';
        });
      }
      const x = -60 * Math.cos(angle), y = -60 * Math.sin(angle);
      const driving = x * ratio < 0;
      direction.setAttribute('transform', `scale(${Math.sign(ratio)} 1)`);
      // The two curved ports overlap in side projection. Trace only the one
      // currently aligned with the highlighted cylinder, up to its open end.
      const top = x < 0;
      const portY = top ? 60 : 220;
      const route = `M4 ${portY}H49V${140 + y}H66`;
      const color = driving ? blue : back;
      for (const path of [passage, stream]) {
        path.setAttribute('d', route);
        path.setAttribute('stroke', color);
      }
      const open = ratio && Math.abs(x) > 3;
      passage.setAttribute('opacity', open ? .35 : 0);
      stream.setAttribute('opacity', open ? 1 : 0);
      stream.setAttribute('stroke-dashoffset', (top ? -1 : 1) * angle * 65);
      arrow.setAttribute('opacity', open ? 1 : 0);
      arrow.setAttribute('transform', `translate(22 ${portY}) scale(${driving ? 1 : -1} 1)`);
      // A 2:1 slope ties horizontal piston travel to height on the fixed plate.
      const head = 105 - y / 2;
      cylinder.setAttribute('transform', `translate(0 ${140 + y})`);
      piston.setAttribute('transform', `translate(${head} 0)`);
      oil.setAttribute('width', head - 26);
      oil.setAttribute('fill', driving ? blue : back);
      arrow.setAttribute('fill', driving ? blue : back);
      block.setAttribute('transform', `rotate(${angle * 180 / Math.PI})`);
      lift.setAttribute('transform', `translate(${x} ${y})`);
      push.setAttribute('transform', `translate(${head + 117} 0)`);
      const opacity = driving ? Math.max(0, 1 - Math.abs(y) / 40) : 0;
      lift.setAttribute('opacity', opacity);
      push.setAttribute('opacity', opacity);
      const message = !ratio ? 'Oil flow stops' : driving ? 'Oil fills the cylinder' : 'Oil returns to the pump';
      if (action.textContent !== message) {
        action.textContent = message;
        motion.textContent = !ratio ? 'The shaft stays still' : driving ? 'The piston pushes the block around' : 'The other pistons take their turn';
      }
    };
  }

  // Ideal fixed motor under a steady load. The model shows torque required at
  // the pump, avoiding an unbounded output torque as displacement approaches zero.
  function hydraulicRatio(root) {
    const volume = 40, load = 80;
    function row(name, color) {
      return `<div class="hst-row">
        <svg viewBox="-30 -30 60 60" aria-hidden="true">
          <circle r="26" fill="var(--bg)" stroke="${color}" stroke-width="3"/>
          <path d="M0 -25V-20M25 0H20M0 25V20M-25 0H-20" stroke="${muted}" stroke-width="2"/>
          <g class="pointer"><path d="M0 0V-22" stroke="${color}" stroke-width="5"/>
            <circle r="5" fill="${color}"/></g>
        </svg>
        <div><strong>${name}</strong><span class="volume"></span>
          <div class="hst-track"><div style="background:${color}"></div></div>
        </div>
        <div class="hst-values"><strong></strong><span></span></div>
      </div>`;
    }
    root.innerHTML = row('Pump', blue) + row('Motor', green) + '<p><span></span></p>';
    const rows = [...root.querySelectorAll('.hst-row')];
    const pointers = root.querySelectorAll('.pointer');
    function describe(ratio) {
      const fraction = Math.abs(ratio);
      const turns = fraction ? Number((1 / fraction).toFixed(2)) : 0;
      return !fraction ? 'No oil flows. The pump spins and the motor stays still.'
        : `${turns}:1 · ${turns === 1 ? 'One pump turn' : turns + ' pump turns'} for one motor turn${ratio < 0 ? ' in reverse' : ''}. ` +
          (fraction === 1 ? 'Both shafts have the same torque.' : `The motor delivers ${turns} times the pump torque.`);
    }
    const summary = root.querySelector('p span');
    summary.parentNode.dataset.reserve = describe(-.09);
    function readout(row, fraction, speed, torque) {
      row.querySelector('.volume').textContent = (volume * fraction).toFixed(1).replace(/\.0$/, '') + ' mL per turn';
      row.querySelector('.hst-track div').style.width = 100 * fraction + '%';
      row.querySelector('.hst-values strong').textContent = speed.toLocaleString('en-US') + ' rpm';
      row.querySelector('.hst-values span').textContent = torque === null ? '—' : Number(torque.toFixed(1)) + ' N·m';
    }
    return {
      update(ratio, rpm) {
        const fraction = Math.abs(ratio);
        readout(rows[0], fraction, rpm, fraction ? load * fraction : null);
        readout(rows[1], 1, Math.round(rpm * fraction), fraction ? load : null);
        summary.textContent = describe(ratio);
      },
      turn(input, output) {
        pointers[0].setAttribute('transform', `rotate(${input * 360 / tau})`);
        pointers[1].setAttribute('transform', `rotate(${output * 360 / tau})`);
      }
    };
  }

  function make(root) {
    root.innerHTML = `
      <div class="hst-controls">
        <div role="group" aria-label="Travel direction">
          <button type="button" value="1" aria-pressed="true">Forward</button>
          <button type="button" value="0" aria-pressed="false">Neutral</button>
          <button type="button" value="-1" aria-pressed="false">Reverse</button>
        </div>
        <label>Engine throttle <input name="throttle" type="range" min="1000" max="3000" step="100" value="2000"><output></output></label>
        <label>HST drive pedal <input name="drive" type="range" min="0" max="100" value="25"><output></output></label>
      </div>
      <div class="hst-ratio"></div>
      <div class="motion-bar">
        <div class="hst-view drive-tabs" role="group" aria-label="Hydraulic view">
          <button type="button" value="loop" aria-pressed="true">Circuit</button>
          <button type="button" value="side" aria-pressed="false">Side</button>
          <button type="button" value="end" aria-pressed="false">Shaft end</button>
          <button type="button" value="all" aria-pressed="false">All</button>
        </div>
        <button type="button" data-motion></button>
      </div>
      <div class="hst-views" data-view="loop"><div></div><div></div></div>`;
    const comparison = hydraulicRatio(root.querySelector('.hst-ratio'));
    const overview = root.querySelector('.hst-views').firstElementChild;
    const paintDetail = closeUps(overview.nextElementSibling);
    const views = root.querySelector('.hst-view');
    GuideKit.viewKeys(views);
    views.querySelectorAll('button').forEach(button => button.addEventListener('click', () => {
      overview.parentElement.dataset.view = button.value;
      views.querySelector('[aria-pressed=true]').setAttribute('aria-pressed', 'false');
      button.setAttribute('aria-pressed', 'true');
    }));
    const pipes = ['M242 72H298Q312 72 312 86V232Q312 246 298 246H86Q72 246 72 260V318Q72 332 86 332H98',
         'M98 398H52Q38 398 38 384V226Q38 212 52 212H264Q278 212 278 198V152Q278 138 264 138H242'];
    overview.innerHTML = `<svg viewBox="0 0 340 464" role="img"
      aria-label="The throttle sets engine and pump speed. The drive pedal tilts the pump swashplate to change the oil volume per turn. At zero tilt the motor shaft stops. Opposite tilt reverses flow and shaft rotation.">
      ${pipes.map(d => `<g class="line"><path d="${d}" stroke="${blue}" stroke-width="12" fill="none" opacity=".24"/>
        <path class="oil" d="${d}" stroke="${blue}" stroke-width="5" stroke-linecap="round"
          stroke-dasharray="5 16" fill="none"/></g>`).join('')}
      <g class="arrows" fill="${blue}">
        ${['170 246', '170 212', '86 332', '66 398'].map((pos, i) =>
          `<g transform="translate(${pos}) rotate(${i === 0 || i === 3 ? 180 : 0})">
            <path d="M-6 -9L9 0L-6 9Z"/>
          </g>`).join('')}
      </g>
      ${unit(108, 105, 1, 'Variable pump') + unit(232, 365, -1, 'Hydraulic motor')}
      ${label(296, 320, 'Output')}
      ${label(296, 338, 'shaft')}
      ${label(40, 78, 'Engine')}
      <g class="engine-speed">${label(40, 134, '', muted, 14)}</g>
      ${label(40, 150, 'rpm', muted, 14)}
      <g class="routes">${label(171, 270, '', blue, 15)}${label(171, 201, '', blue, 15)}</g>
    </svg>`;
    const units = [...root.querySelectorAll('.plate')].map(plate => ({
      plate, shaft: plate.parentNode.querySelectorAll('.shaft path'),
      pistons: [...plate.parentNode.querySelectorAll('.piston')]
    }));
    const flow = overview.querySelectorAll('.oil');
    const arrows = root.querySelectorAll('.arrows path');
    const lines = overview.querySelectorAll('.line');
    const routes = overview.querySelectorAll('.routes text');
    const tracked = units[1].pistons[0];
    tracked.lastElementChild.querySelectorAll('rect, circle').forEach(part => part.setAttribute('fill', green));

    function turn(unit, angle, tilt) {
      unit.plate.setAttribute('transform', `rotate(${-Math.atan(tilt) * 360 / tau})`);
      // Only the near half of the shaft is visible in this side projection.
      unit.shaft.forEach((line, i) => {
        const phase = angle + i * tau / 4;
        line.setAttribute('opacity', Math.max(0, Math.cos(phase)));
        line.setAttribute('transform', `translate(0 ${9 * Math.sin(phase)})`);
      });
      unit.pistons.forEach((piston, i) => {
        // Each shoe follows the inclined plate as its bore orbits the shaft.
        const phase = angle + i * tau / unit.pistons.length;
        const y = 36 * Math.sin(phase);
        piston.setAttribute('opacity', Math.cos(phase) < 0 ? (piston === tracked ? .7 : .3) : 1);
        piston.setAttribute('transform', `translate(0 ${y})`);
        piston.lastElementChild.setAttribute('transform', `translate(${tilt * y} 0)`);
      });
    }

    const buttons = root.querySelectorAll('.hst-controls button');
    const throttle = root.querySelector('[name="throttle"]');
    const pedal = root.querySelector('[name="drive"]');
    const engineSpeed = overview.querySelector('.engine-speed text');
    let direction = 1, travel = pedal.value, ratio, engine = 0, rotation = 0;

    function paint() {
      turn(units[0], engine, .45 * ratio);
      turn(units[1], -rotation, .45);
      flow.forEach(path => path.setAttribute('stroke-dashoffset', -rotation * 62));
      paintDetail(rotation, ratio);
      comparison.turn(engine, rotation);
    }

    function select(next) {
      if (direction) travel = pedal.value;
      direction = next;
      pedal.value = direction ? travel : 0;
      buttons.forEach(button => button.setAttribute('aria-pressed', Number(button.value) === direction));
      pedal.disabled = direction === 0;
      ratio = direction * pedal.valueAsNumber / 100;
      const rpm = throttle.valueAsNumber;
      engineSpeed.textContent = rpm.toLocaleString('en-US');
      for (const [control, text] of [[throttle, engineSpeed.textContent + ' rpm'], [pedal, pedal.value + '%']]) {
        control.nextElementSibling.textContent = text;
        control.setAttribute('aria-valuetext', text);
      }
      comparison.update(ratio, rpm);
      lines.forEach((line, i) => {
        const supply = Math.sign(ratio) === (i ? -1 : 1);
        const color = supply ? blue : back;
        line.querySelectorAll('path').forEach(path => path.setAttribute('stroke', color));
        routes[i].textContent = !ratio ? 'No flow' : supply ? 'Pump to motor' : 'Motor to pump';
        routes[i].setAttribute('fill', color);
        for (const path of [arrows[i], arrows[i + 2]]) {
          path.setAttribute('fill', color);
          path.setAttribute('transform', `scale(${Math.sign(ratio)})`);
        }
      });
      paint();
    }
    buttons.forEach(button => button.addEventListener('click', () => select(Number(button.value))));
    pedal.addEventListener('input', () => select(direction));
    throttle.addEventListener('input', () => select(direction));
    select(direction);

    GuideKit.motion(root, dt => {
      const step = dt * tau * throttle.valueAsNumber / 6000;
      engine = (engine + step) % tau;
      rotation += step * ratio;
      paint();
    });
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.hydrostatic = make;
})();
