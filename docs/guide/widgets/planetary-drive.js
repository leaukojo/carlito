// Ideal simple planetary set. Angles are measured looking at the shaft ends.
(function () {
  'use strict';

  const turn = 2 * Math.PI;
  const parts = ['Sun', 'Ring', 'Carrier', 'Planets'];
  const colors = ['#ef9628', '#899caf', '#368cd3', '#56ae70'];
  // For each row, the first three speeds satisfy sun + 3 * ring = 4 * carrier.
  // Whole turns make the relative speeds easy to compare in the caption.
  const modes = [
    ['Low gear', '4:1', 0, 2, [4, 0, 1]],
    ['Reduction', '4:3', 1, 2, [0, 4, 3]],
    ['Reverse', '−3:1', 0, 1, [3, -1, 0]],
    ['Direct drive', '1:1', 0, 2, [1, 1, 1]],
    ['Overdrive', '1:4', 2, 0, [4, 0, 1]],
    ['Overdrive', '3:4', 2, 1, [0, 4, 3]],
    ['Reverse', '−1:3', 1, 0, [-3, 1, 0]],
    ['Neutral', 'No drive', null, null, [0, 0, 0]]
  ];

  function disc(radius) {
    const path = new Path2D();
    path.arc(0, 0, radius, 0, turn);
    return path;
  }

  function gear(teeth, internal) {
    const path = new Path2D();
    for (let i = 0; i < teeth; i++) {
      for (const [offset, height] of [[-.34, -1], [-.15, 1], [.15, 1], [.34, -1]]) {
        const a = (i + offset) * turn / teeth;
        const r = teeth + height * (internal ? -1.9 : 1.9);
        path.lineTo(r * Math.cos(a), r * Math.sin(a));
      }
    }
    path.closePath();
    if (internal) path.addPath(disc(102));
    return path;
  }

  const wheel = gear(30, false);
  const ring = gear(90, true);
  const arm = new Path2D();
  arm.roundRect(10, -6, 58, 12, 6);
  const pins = [-turn / 4, turn / 12, 5 * turn / 12];

  // Same pitch, tooth counts and pin angles as the Basics and power-split views.
  function gearFace() {
    function outline(teeth, internal = false) {
      const points = [];
      for (let i = 0; i < teeth; i++) {
        for (const [offset, height] of [[-.34,-1],[-.15,1],[.15,1],[.34,-1]]) {
          const a = (i + offset) * turn / teeth;
          const r = teeth + height * (internal ? -1.9 : 1.9);
          points.push((r*Math.cos(a)).toFixed(2) + ' ' + (r*Math.sin(a)).toFixed(2));
        }
      }
      return 'M' + points.join('L') + 'Z';
    }
    const wheel = outline(30);
    return `<g transform="translate(320 210) scale(1.9)" stroke-width="1.15">
      <g data-ring>
        <path d="M102 0A102 102 0 1 0 -102 0A102 102 0 1 0 102 0Z${outline(90,true)}" fill-rule="evenodd" fill="#adbdc8"/>
        <circle cx="96" r="3.4" fill="white"/>
      </g>
      <g data-sun>
        <path d="${wheel}" fill="#f5b55b"/><circle r="23" fill="none"/>
        <circle cx="19" r="3.4" fill="white"/>
      </g>
      <g data-carrier>
        ${pins.map(a => `<g transform="rotate(${a*360/turn})">
          <g transform="translate(60 0)">
            <g data-planet><path d="${wheel}" fill="#9bd4a5"/><circle r="21" fill="none"/>
              <circle cx="17" r="3.4" fill="white"/></g>
          </g>
          <rect x="0" y="-5" width="66" height="10" rx="5" fill="#80c3e2"/>
          <circle cx="60" r="3" fill="white"/>
        </g>`).join('')}
        <circle r="10" fill="#80c3e2"/><path d="M0 0V-8" stroke-width="2.5"/>
      </g>
    </g>
    <g fill="none" stroke-width="2">
      <path d="M99 69H153L190 82M98 332H112L170 210H274" stroke="var(--fine-paper)" stroke-width="7"/>
      <path d="M99 69H153L190 82M98 332H112L170 210H274"/>
    </g>
    <text x="55" y="79">Ring</text><text x="55" y="342">Sun</text>`;
  }

  // Trace each member from its input clutch to the output bus or fixed case.
  function connections(input, output, held, slipping) {
    const ink = 'var(--fine-ink)', idle = 'var(--fine-edge)';
    function plates(x, y, closed, slip = false) {
      const d = closed ? 5 : 15;
      return `<g transform="translate(${x} ${y})">
        <path d="M-36 0H-${d}M${d} 0H36" stroke="${closed ? ink : idle}" stroke-width="5"/>
        <path d="M-${d} -17V17M${d} ${slip ? -26 : -17}v34" stroke="${slip ? '#a64016' : ink}" stroke-width="${closed ? 10 : 4}"/>
      </g>`;
    }
    const rows = parts.slice(0,3).map((name,i) => {
      const slip = slipping && i === 1;
      const drive = input === i || (held === -1 && i === 1) || slip;
      const out = output === i, stop = held === i;
      return `<g transform="translate(0 ${127+109*i})">
        <path d="M40 0H227" stroke="${drive ? ink : idle}" stroke-width="5"/>
        <rect x="106" y="-6" width="68" height="12" fill="var(--fine-paper)" stroke="none"/>
        ${plates(140,0,drive,slip)}
        <rect x="227" y="-31" width="163" height="62" rx="7" fill="${['#f5b55b','#adbdc8','#80c3e2'][i]}"/>
        <text x="308" y="10">${name}</text>
        <path d="M390 0H415V-25H451M523 -25H601" stroke="${out ? ink : idle}" fill="none" stroke-width="5"/>
        <path d="M390 0H415V25H451M523 25H553" stroke="${stop ? ink : idle}" fill="none" stroke-width="5"/>
        ${plates(487,-25,out)}${plates(487,25,stop)}
        <path d="M553 7V43M553 15l10 -10M553 28l10 -10M553 41l10 -10" fill="none"/>
        ${out ? '<path d="M577 -36L590 -25L577 -14" fill="none" stroke-width="5"/>' : ''}
      </g>`;
    });
    return `<text x="95" y="44">Engine</text><text x="310" y="44">Gear set</text><text x="506" y="44">Output / brake</text>
      <path d="M40 64V345M601 64V320" stroke-width="6"/>${rows.join('')}`;
  }

  // Upper half of the engine basket. A gap is an open input clutch.
  function basket(input, held, slipping) {
    const sun = input === 0, ring = input === 1 || held === -1 || slipping;
    const gap = closed => closed ? 0 : 28;
    return `<text x="141" y="50">Input basket</text><path d="M141 64V98"/>
      <path d="M22 319H64V99H326V179H305V120H86V227H172V342H22Z" fill="#e9dfb2"/>
      <path d="M${172+gap(sun)} 227h20V319H615V342H${172+gap(sun)}Z" fill="#f5b55b"/>
      <path d="M${326+gap(ring)} 99h20V277H615V301H${326+gap(ring)}Z" fill="#adbdc8"/>
      <path d="M22 351H615" stroke-dasharray="16 8" stroke-width="1.3"/>
      <text x="497" y="111">Ring clutch</text><text x="497" y="150">${slipping ? 'Slipping' : ring ? 'Closed' : 'Open'}</text>
      <path d="M389 133H${326+gap(ring)/2}"/>
      <text x="185" y="170">Sun clutch</text><text x="185" y="207">${sun ? 'Closed' : 'Open'}</text>
      <path d="M${172+gap(sun)/2} 212V262"/>
      <text x="320" y="400">${input === 2 ? 'Separate carrier input' : 'Sun shaft inside ring sleeve'}</text>`;
  }

  // The static file stacks all three sections for standalone and no-script use.
  function outputChoices(root) {
    const svg = root.closest('.page')?.querySelector('.auto-outputs');
    if (!svg || svg.parentNode.querySelector('.output-choices')) return;
    const bar = document.createElement('div');
    bar.className = 'coupling-controls output-choices';
    bar.setAttribute('role','group');
    bar.setAttribute('aria-label','Output connection');
    const rows = [...svg.querySelectorAll('[data-output-mode]')];
    const original = svg.getAttribute('aria-label');
    function select(index) {
      const all = index === rows.length;
      svg.setAttribute('viewBox', all ? '0 0 640 1320' : `0 ${440*index} 640 440`);
      svg.setAttribute('aria-label', all ? original :
        [...rows[index].querySelectorAll('text')].map(t=>t.textContent).join('. '));
      [...bar.children].forEach((button,i) => button.setAttribute('aria-pressed',i === index));
    }
    [...rows.map(row => row.dataset.outputMode),'All'].forEach((name,i) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.textContent = name;
      button.onclick = () => select(i);
      bar.append(button);
    });
    svg.before(bar);
    const resize = new ResizeObserver(() => {
      if (bar.clientWidth) select(bar.clientWidth < 480 ? 0 : rows.length);
    });
    resize.observe(bar);
    bar.addEventListener('click', () => resize.disconnect(), {once:true});
  }

  // Ideal steady states. Each illustrative range connects a different gear pair to the ring.
  function makeSplit(root) {
    root.innerHTML = `
      <div class="split-stage" style="--ring:${colors[1]};--sun:${colors[0]};--carrier:${colors[2]}">
        <div class="split-engine"><strong>Engine</strong> · 1,800 rpm</div>
        <svg viewBox="0 0 440 40" aria-hidden="true">
          <path d="M220 0V14" stroke="currentColor" stroke-width="4"/>
          <path d="M220 14H110V32" fill="none" stroke="var(--ring)" stroke-width="4"/>
          <path d="M220 14H330V32" fill="none" stroke="var(--sun)" stroke-width="4"/>
          <circle cx="220" cy="14" r="5" fill="currentColor"/>
          <path d="M102 28h16l-8 12z" fill="var(--ring)"/>
          <path d="M322 28h16l-8 12z" fill="var(--sun)"/>
        </svg>
        <div class="split-inputs">
          <label><strong>Gears</strong>
            <select aria-label="Mechanical range and gear ratio">
              <option value="3">Low · 3:1</option>
              <option value="2">Mid · 2:1</option>
              <option value="1.5">High · 1.5:1</option>
            </select>
            <span data-ring></span>
          </label>
          <label><strong>HST</strong>
            <input type="range" min="0" max="1800" step="20" value="1200" aria-label="Sun speed">
            <span data-sun></span>
          </label>
        </div>
        <div class="split-set">
          <canvas width="660" height="660" role="img" aria-label="The engine drives the ring through the selected gears and the sun through the HST. The blue planet carrier drives the wheels."></canvas>
          <svg viewBox="0 0 440 250" aria-hidden="true" fill="none" stroke-width="4">
            <path d="M110 0V32L137 59" stroke="var(--ring)"/>
            <path d="M330 0V15L241 104M220 138V242" stroke="var(--surface)" stroke-width="7"/>
            <path d="M330 0V15L241 104" stroke="var(--sun)"/>
            <path d="M220 136V242" stroke="var(--carrier)"/>
            <g stroke="var(--surface)" stroke-width="1.5">
              <path d="M125 60l13-13 5 18z" fill="var(--ring)"/>
              <path d="M241 92l12 12-17 5z" fill="var(--sun)"/>
              <path d="M211 236h18l-9 14z" fill="var(--carrier)"/>
            </g>
          </svg>
        </div>
        <div class="split-output"><strong data-carrier></strong><br>Final drive → Wheels</div>
      </div>
      <div class="w-readout">
        <strong>Share of power under load (ideal)</strong>
        <div class="split-bar"></div>
        <div class="split-shares"><span></span><span></span></div>
      </div>`;
    const canvas = root.querySelector('canvas');
    const ctx = canvas.getContext('2d');
    const slider = root.querySelector('input');
    const range = root.querySelector('select');
    const ringLabel = root.querySelector('[data-ring]');
    const sunLabel = root.querySelector('[data-sun]');
    const carrierLabel = root.querySelector('[data-carrier]');
    const bar = root.querySelector('.split-bar');
    const [mechanical, hydraulic] = root.querySelectorAll('.split-shares span');
    let rimSpeed, sunSpeed, carrierSpeed;
    let sun = 0, rim = 0, carrier = 0;

    function update() {
      rimSpeed = 1800 / Number(range.value);
      sunSpeed = slider.valueAsNumber;
      carrierSpeed = (sunSpeed + 3 * rimSpeed) / 4;
      // For the 90:30 teeth the ring takes three times the sun torque.
      // Power = torque × angular speed. Both inputs drive in this range.
      const share = Math.round(100 * sunSpeed / (4 * carrierSpeed));
      const rpm = speed => speed.toLocaleString('en-US') + ' rpm';
      ringLabel.textContent = 'Ring · ' + rpm(rimSpeed);
      sunLabel.textContent = 'Sun · ' + rpm(sunSpeed);
      slider.setAttribute('aria-valuetext', rpm(sunSpeed));
      carrierLabel.textContent = 'Carrier · ' + rpm(carrierSpeed);
      mechanical.textContent = 'Gears ' + (100 - share) + '%';
      hydraulic.textContent = 'HST ' + share + '%';
      bar.style.background = `linear-gradient(to left, ${colors[0]} ${share}%, ${colors[1]} ${share}%)`;
    }

    function part(path, color, angle, mark = 0) {
      ctx.save();
      ctx.rotate(angle);
      ctx.fillStyle = color;
      ctx.fill(path, 'evenodd');
      ctx.stroke(path);
      if (mark) {
        ctx.translate(0, -mark);
        ctx.fillStyle = 'white';
        ctx.fill(dot);
        ctx.stroke(dot);
      }
      ctx.restore();
    }

    const dot = disc(3), hub = disc(12), pin = disc(6), recess = disc(19);
    function paint() {
      ctx.setTransform(3, 0, 0, 3, 330, 330);
      ctx.clearRect(-110, -110, 220, 220);
      ctx.strokeStyle = '#203950';
      ctx.lineJoin = 'round';
      part(ring, colors[1], rim, 97);
      part(wheel, colors[0], sun, -22);
      for (const offset of pins) {
        const angle = carrier + offset;
        ctx.save();
        ctx.translate(60 * Math.cos(angle), 60 * Math.sin(angle));
        part(wheel, colors[3], 2 * carrier - sun + turn / 60);
        part(recess, '#39895c', 0);
        ctx.restore();
        part(arm, colors[2], angle);
        ctx.save();
        ctx.rotate(angle);
        ctx.translate(60, 0);
        part(pin, offset === pins[0] ? 'white' : '#a5bbce', 0);
        ctx.restore();
      }
      part(hub, colors[2], carrier);
    }

    let frame, last;
    function tick(now) {
      if (!root.isConnected) return;
      const step = Math.min(100, now - last) * turn / 6000000; // 1/100 speed
      last = now;
      sun = (sun + sunSpeed * step) % turn;
      rim = (rim + rimSpeed * step) % turn;
      carrier = (carrier + carrierSpeed * step) % turn;
      paint();
      frame = requestAnimationFrame(tick);
    }
    range.addEventListener('change', update);
    slider.addEventListener('input', update);
    update();
    paint();
    const observer = new IntersectionObserver(entries => {
      cancelAnimationFrame(frame);
      if (!root.isConnected) observer.disconnect();
      else if (entries[entries.length - 1].isIntersecting) {
        last = performance.now();
        frame = requestAnimationFrame(tick);
      }
    });
    observer.observe(root);
  }


  // General kinematics: choose any two member speeds, calculate the third.
  function makeBasics(root) {
    const rpm = n => (Math.abs(n) < 1e-8 ? 0 : n).toLocaleString('en-GB', {maximumFractionDigits: 1}) + ' rpm';
    root.innerHTML = `
      <div class="coupling-controls" role="group" aria-label="Gear set view" style="justify-content:center;margin-bottom:.65rem">
        <button type="button" data-view="front" aria-pressed="true">Front view</button>
        <button type="button" data-view="3d" aria-pressed="false">3D view</button>
        <button type="button" data-view="shafts" aria-pressed="false">Shafts</button>
        <button type="button" data-view="shafts3d" aria-pressed="false">3D shafts</button>
      </div>
      <div data-motion-panel style="display:flex;flex-wrap:wrap;gap:1rem;align-items:center">
        <div style="flex:1 1 15rem;min-width:0;display:grid;justify-items:center;gap:.35rem">
          <canvas width="660" height="660" style="display:block;width:100%;max-width:19rem;height:auto" role="img"
            aria-label="Animated end view of a planetary gear set with coloured sun, ring, planets and carrier."></canvas>
        </div>
        <div style="flex:1 1 16rem;min-width:0;display:grid;gap:.65rem">
          <div>
            <strong>Calculate speed of</strong>
            <div class="coupling-controls" role="group" aria-label="Member whose speed is calculated"
              style="display:grid;grid-template-columns:repeat(3,minmax(0,1fr));margin-top:.3rem">
              ${parts.slice(0, 3).map((name, i) => `<button type="button" data-calculate="${i}"
                aria-pressed="${i === 2}" style="padding:.35rem .2rem;min-height:2.5rem">${name}</button>`).join('')}
            </div>
          </div>
          ${parts.slice(0, 3).map((name, i) => `
            <div style="border-left:4px solid ${colors[i]};padding:.25rem .55rem;min-width:0">
              <label style="display:flex;justify-content:space-between;align-items:baseline;gap:.3rem;flex-wrap:wrap">
                <strong>${name}</strong><span data-speed style="font-variant-numeric:tabular-nums;font-weight:650"></span>
                <input type="range" min="-2000" max="2000" step="100" value="${[2000, 1000, 0][i]}"
                  aria-label="${name} speed" style="display:block;width:100%;margin:.1rem 0;min-width:0;height:1.5rem;accent-color:${colors[i]}">
              </label>
              <div data-calculated style="display:none;color:var(--muted);font-size:.85em;line-height:1.5rem;margin-top:.3rem">Calculated</div>
            </div>`).join('')}
          <div style="border-left:4px solid ${colors[3]};padding:.25rem .55rem">
            <div style="display:flex;justify-content:space-between;align-items:baseline;gap:.3rem;flex-wrap:wrap">
              <strong>Planets</strong><span data-planets style="font-variant-numeric:tabular-nums;font-weight:650"></span>
            </div>
            <div style="font-size:.85em;color:var(--muted)">Relative to the carrier</div>
          </div>
        </div>
      </div>
      <div data-motion-note class="w-readout">Positive: clockwise. Negative: anticlockwise.</div>
      <div data-shaft-panel style="display:none">
        <div class="coupling-controls" role="group" aria-label="Power flow example" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(8rem,1fr));gap:.4rem">
          ${['Combine power','Split power','Reduction','Reverse'].map((name,i) => `<button type="button" data-example="${i}" aria-pressed="false">${name}</button>`).join('')}
        </div>
        <svg data-shaft-section viewBox="0 0 560 240" role="img" aria-label="Longitudinal section showing three independent coaxial connections: sun shaft, hollow ring sleeve and carrier shaft." style="display:block;width:100%;max-width:35rem;margin:.7rem auto" font-size="15" font-weight="600" fill="currentColor">
          <!-- The dashed line is the common axis, not a physical connection. -->
          <path d="M20 125H540" stroke="var(--fig-muted)" stroke-dasharray="5 5" opacity=".55"/>
          <!-- The orange shaft passes inside the ring sleeve without touching it. -->
          <path d="M52 116H309V134H52Z" fill="${colors[0]}" stroke="#9c5013" stroke-width="1.4"/>
          <!-- Upper and lower halves of a hollow sleeve and its integral ring drum. -->
          <g fill="${colors[1]}" stroke="#526980" stroke-width="1.5" stroke-linejoin="round">
            <path d="M116 92H210V43H310V56H225V103H116Z"/>
            <path d="M116 158H210V207H310V194H225V147H116Z"/>
            <!-- Section through the internally toothed ring. -->
            <path d="M243 56H310V62H302V56H294V62H286V56H278V62H270V56H262V62H254V56H243Z"/>
            <path d="M243 194H310V188H302V194H294V188H286V194H278V188H270V194H262V188H254V194H243Z"/>
          </g>
          <!-- Sun and two planet sections. The lower planet represents another pin. -->
          <g fill="${colors[0]}" stroke="#9c5013" stroke-width="1.5">
            <path d="M252 103H309V116H252ZM252 134H309V147H252Z"/>
            <path d="M252 103V101H309V103M252 147V149H309V147" fill="none" stroke-width="3"/>
          </g>
          <g fill="${colors[3]}" stroke="#23644b" stroke-width="1.5">
            <rect x="252" y="61" width="57" height="42" rx="2"/>
            <rect x="252" y="147" width="57" height="42" rx="2"/>
            <path d="M254 64H307M254 100H307M254 150H307M254 186H307" fill="none" stroke-width="2" opacity=".75"/>
          </g>
          <!-- Carrier pins, carrier arms and its separate shaft. -->
          <g fill="${colors[2]}" stroke="#205886" stroke-width="1.5" stroke-linejoin="round">
            <path d="M275 77H337V85H275ZM275 165H337V173H275Z"/>
            <path d="M330 75H344V116H503V134H344V175H330Z"/>
          </g>
          <g stroke="var(--fig-muted)" stroke-width="1.2" fill="none">
            <path d="M87 29V112M156 211V158M402 29V116"/>
          </g>
          <g text-anchor="middle">
            <text x="87" y="20">Sun shaft</text>
            <text x="156" y="229">Ring sleeve</text>
            <text x="402" y="20">Carrier shaft</text>
          </g>
          <g data-shaft-arrows></g>
        </svg>
        <canvas data-shaft-3d width="1120" height="640" role="img" aria-label="Animated oblique view of three independent shafts and the planetary gears" style="display:none;width:100%;max-width:35rem;height:auto;margin:.7rem auto"></canvas>
        <div data-shaft-roles style="display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:.4rem">
          ${parts.slice(0,3).map((name,i) => `<div style="border-top:4px solid ${colors[i]};padding:.4rem .2rem;text-align:center;min-width:0;overflow-wrap:anywhere">
            <strong>${name}</strong><div data-role style="font-weight:650"></div>
            <div data-shaft-speed></div><div data-torque></div><div data-power style="font-size:.9em;color:var(--muted)"></div>
          </div>`).join('')}
        </div>
        <div class="w-readout"><strong data-example-title></strong><div data-example-caption></div></div>
      </div>`;
    const ctx = root.querySelector('canvas').getContext('2d');
    const calculateButtons = [...root.querySelectorAll('[data-calculate]')];
    const calculatedHints = [...root.querySelectorAll('[data-calculated]')];
    let calculated = 2;
    const viewButtons = [...root.querySelectorAll('[data-view]')];
    let view = 'front';
    const motionPanel = root.querySelector('[data-motion-panel]');
    const motionNote = root.querySelector('[data-motion-note]');
    const shaftPanel = root.querySelector('[data-shaft-panel]');
    const shaftSection = root.querySelector('[data-shaft-section]');
    const shaftCanvas = root.querySelector('[data-shaft-3d]');
    const shaftCtx = shaftCanvas.getContext('2d');
    const isShaftView = () => view === 'shafts' || view === 'shafts3d';
    const exampleButtons = [...root.querySelectorAll('[data-example]')];
    let example = 0, torqueDirection = 1;
    const inputs = [...root.querySelectorAll('input')];
    const labels = [...root.querySelectorAll('[data-speed]')];
    const planetLabel = root.querySelector('[data-planets]');
    const speeds = [2000, 1000, 1250], angles = [0, 0, 0];
    function update() {
      calculateButtons.forEach((button, i) => button.setAttribute('aria-pressed', i === calculated));
      inputs.forEach((input, i) => {
        input.style.display = i === calculated ? 'none' : 'block';
        input.disabled = i === calculated;
        calculatedHints[i].style.display = i === calculated ? 'block' : 'none';
        input.closest('label').parentElement.style.background = i === calculated ? 'var(--code-bg)' : 'transparent';
        if (i !== calculated) speeds[i] = input.valueAsNumber;
      });
      if (calculated === 0) speeds[0] = 4 * speeds[2] - 3 * speeds[1];
      if (calculated === 1) speeds[1] = (4 * speeds[2] - speeds[0]) / 3;
      if (calculated === 2) speeds[2] = (speeds[0] + 3 * speeds[1]) / 4;
      labels.forEach((label, i) => {
        label.textContent = rpm(speeds[i]);
        inputs[i].setAttribute('aria-valuetext', rpm(speeds[i]));
      });
      planetLabel.textContent = rpm(speeds[2] - speeds[0]);
      if (isShaftView()) updateShafts();
    }
    calculateButtons.forEach((button, i) => button.addEventListener('click', () => {
      if (calculated === i) return;
      inputs[calculated].value = Math.max(-2000, Math.min(2000, Math.round(speeds[calculated] / 100) * 100));
      calculated = i;
      example = -1;
      update();
    }));
    inputs.forEach(input => input.addEventListener('input', () => {
      example = -1;
      update();
    }));

    // A prescribed steady torque direction is needed: speeds alone do not
    // determine which member supplies power. External torques sum to zero.
    const examples = [
      {speeds:[2000,1000,1250], calculated:2, sign:1, title:'Two inputs, one output',
        caption:'Sun and ring torques add at the carrier: 100 + 300 = 400 N·m.'},
      {speeds:[2000,1000,1250], calculated:2, sign:-1, title:'One input, two outputs',
        caption:'The carrier drives the sun and ring. Power splits according to their speeds.'},
      {speeds:[1600,0,400], calculated:2, sign:1, title:'One member held still',
        caption:'Holding the ring gives a 4:1 reduction and four times the input torque.'},
      {speeds:[1200,-400,0], calculated:1, sign:1, title:'Reverse rotation',
        caption:'Holding the carrier makes the ring turn backwards at one third of the sun speed.'}
    ];
    const shaftRoles = [...root.querySelectorAll('[data-role]')];
    const shaftSpeeds = [...root.querySelectorAll('[data-shaft-speed]')];
    const shaftTorques = [...root.querySelectorAll('[data-torque]')];
    const shaftPowers = [...root.querySelectorAll('[data-power]')];
    const arrows = root.querySelector('[data-shaft-arrows]');
    const exampleTitle = root.querySelector('[data-example-title]');
    const exampleCaption = root.querySelector('[data-example-caption]');
    function updateShafts() {
      const torques = [100,300,-400].map(t => t * torqueDirection);
      const powers = speeds.map((n,i) => n * torques[i] * turn / 60000);
      const ink = p => p > 1e-8 ? '#a461dc' : p < -1e-8 ? 'var(--fig-green)' : '#d33948';
      // Each arrow terminates at its own shaft. The ring arrow approaches
      // the upper wall of the hollow sleeve, not the central sun shaft.
      const ports = [[18,49,125],[79,113,97],[542,506,125]];
      const lines = ports.map(([outer,inner,y],i) => {
        const p = powers[i], color = ink(p);
        if (Math.abs(p) < 1e-8) {
          return `<g stroke="${color}" stroke-width="3" stroke-linecap="round">
            <path d="M${inner} ${y-10}V${y+10}M${inner-5} ${y-10}V${y+10}"/>
          </g>`;
        }
        const from = p > 0 ? outer : inner, to = p > 0 ? inner : outer;
        const d = Math.sign(to-from);
        return `<g stroke="${color}" fill="${color}" stroke-width="3" stroke-linecap="round">
          <path d="M${from} ${y}H${to-d*7}" fill="none"/>
          <path d="M${to} ${y}l${-d*9} -5v10Z" stroke="none"/>
        </g>`;
      });
      arrows.innerHTML = lines.join('');
      powers.forEach((p,i) => {
        shaftRoles[i].textContent = p > 1e-8 ? 'Input' : p < -1e-8 ? 'Output' : example >= 2 ? 'Held still' : 'Stationary';
        shaftRoles[i].style.color = ink(p);
        shaftSpeeds[i].textContent = rpm(speeds[i]);
        shaftTorques[i].textContent = Math.abs(torques[i]) + ' N·m';
        shaftPowers[i].textContent = Math.abs(p).toFixed(1) + ' kW';
      });
      exampleButtons.forEach((button,i) => button.setAttribute('aria-pressed', i === example));
      exampleTitle.textContent = example >= 0 ? examples[example].title : 'Power flow at the current speeds';
      exampleCaption.textContent = example >= 0 ? examples[example].caption
        : 'Power flow assumes the torque direction of the last selected example.';
    }
    exampleButtons.forEach((button,i) => button.addEventListener('click', () => {
      const preset = examples[i];
      calculated = preset.calculated;
      torqueDirection = preset.sign;
      example = i;
      inputs.forEach((input,j) => {input.value = preset.speeds[j];});
      update();
    }));

    const dot = disc(3), hub = disc(12), pin = disc(6);
    function part(path, color, angle, mark = 0) {
      ctx.save();
      ctx.rotate(angle);
      ctx.fillStyle = color;
      ctx.fill(path, 'evenodd');
      ctx.stroke(path);
      if (mark) {
        ctx.translate(0, -mark);
        ctx.fillStyle = 'white';
        ctx.fill(dot);
        ctx.stroke(dot);
      }
      ctx.restore();
    }
    // Oblique orthographic projection of the same set, with axial depth.
    // The near gear faces, pins and carrier are painted in that order.
    function paint3D(context = ctx, withShafts = false) {
      const ctx = context;
      const [sun, rim, carrier] = angles;
      const planets = pins.map(offset => {
        const angle = carrier + offset;
        return {angle, x: 60 * Math.cos(angle), y: 60 * Math.sin(angle)};
      });
      const spin = 2 * carrier - sun + turn / 60;
      const depth = Math.sqrt(2 / 3);
      const squash = 1 / Math.sqrt(3);
      const edge = '#203950';
      const zoom = withShafts ? 1.46 : 2.65;
      const inclination = withShafts ? Math.PI / 12 : Math.PI / 6;
      ctx.setTransform(withShafts ? 2 * zoom : zoom, 0, 0, withShafts ? 2 * zoom : zoom,
        withShafts ? 620 : 330, withShafts ? 320 : 330);
      ctx.rotate(inclination);
      ctx.lineJoin = 'round';
      ctx.lineWidth = 1.1;
      function layer(path, color, z, angle = 0, x = 0, y = 0, face = false) {
        ctx.save();
        ctx.translate(z * depth, 0);
        ctx.scale(squash, 1);
        ctx.translate(x, y);
        ctx.rotate(angle);
        ctx.fillStyle = color;
        ctx.fill(path, 'evenodd');
        if (face) {
          ctx.strokeStyle = edge;
          ctx.stroke(path);
        }
        ctx.restore();
      }
      function shaft(radius, back, front, color, shade) {
        const section = disc(radius);
        for (let z = back; z < front; z++) layer(section, shade, z);
        layer(section, color, front, 0, 0, 0, true);
      }
      function mark(angle, radius, z, x = 0, y = 0) {
        layer(dot, '#fff', z, 0, x + radius * Math.cos(angle), y + radius * Math.sin(angle), true);
      }
      // Shaft witness stripes follow the cylindrical surface. Only draw
      // stripes on the half facing the viewer.
      function stripes(radius, back, front, angle) {
        for (let i = 0; i < 3; i++) {
          const phase = angle + i * turn / 3;
          if (Math.cos(phase) > 0) continue;
          const x = radius * Math.cos(phase) * squash;
          const y = radius * Math.sin(phase);
          ctx.strokeStyle = '#e9f4fa';
          ctx.lineWidth = 2;
          ctx.beginPath();
          ctx.moveTo(back * depth + x, y);
          ctx.lineTo(front * depth + x, y);
          ctx.stroke();
        }
        ctx.lineWidth = 1.1;
      }
      // Sun shaft extends rearwards; carrier shaft extends towards the viewer.
      shaft(11, withShafts ? -184 : -72, -9, colors[0], '#a45514');
      if (withShafts) {
        stripes(11, -178, -153, sun);
        const annulus = (outer, inner) => {
          const p = disc(outer);
          p.addPath(disc(inner));
          return p;
        };
        // A continuous annular sleeve leaves radial clearance around the
        // sun shaft. Its rear web joins the outer rim, not the sun.
        const sleeve = annulus(25, 15);
        for (let z = -116; z < -30; z++) layer(sleeve, '#526980', z);
        layer(sleeve, colors[1], -30, rim, 0, 0, true);
        stripes(25, -110, -92, rim);
        const web = annulus(102, 15);
        for (let z = -32; z < -26; z++) layer(web, '#526980', z);
        layer(web, colors[1], -26, rim, 0, 0, true);
        const drum = annulus(102, 97);
        for (let z = -25; z < -9; z++) layer(drum, '#526980', z);
      }
      // Interleave the meshing profiles in axial order, preserving their
      // relative tooth phases and showing the solid width of each gear.
      for (let z = -9; z <= 9; z++) {
        const face = z === 9;
        layer(ring, face ? colors[1] : '#526980', z, rim, 0, 0, face);
        layer(wheel, face ? colors[0] : '#a45514', z, sun, 0, 0, face);
        for (const {x, y} of planets) {
          layer(wheel, face ? colors[3] : '#23644b', z, spin, x, y, face);
        }
      }
      mark(rim - turn / 4, 97, 9);
      mark(sun + turn / 4, 22, 9);
      for (const {x, y} of planets) {
        mark(spin - turn / 4, 16, 9, x, y);
        for (let z = 10; z < 23; z++) layer(pin, '#63788c', z, 0, x, y);
        layer(pin, '#a5bbce', 23, 0, x, y, true);
      }
      for (let z = 19; z <= 24; z++) {
        const face = z === 24;
        for (const {angle} of planets) {
          layer(arm, face ? colors[2] : '#205886', z, angle, 0, 0, face);
        }
        layer(hub, face ? colors[2] : '#205886', z, carrier, 0, 0, face);
      }
      for (const {x, y} of planets) layer(disc(4), '#a5bbce', 25, 0, x, y, true);
      const carrierEnd = withShafts ? 123 : 68;
      shaft(10, 24, carrierEnd, colors[2], '#205886');
      if (withShafts) stripes(10, 89, 117, carrier);
      mark(carrier - turn / 4, 6, carrierEnd);
      if (withShafts) drawShaftLabels(ctx, zoom, inclination);
    }

    function drawShaftLabels(ctx, zoom, inclination) {
      // Convert the same axial projection to screen coordinates for
      // independent labels and arrows, which stay horizontal and readable.
      const depth = Math.sqrt(2 / 3), squash = 1 / Math.sqrt(3);
      const c = Math.cos(inclination), s = Math.sin(inclination);
      function project(z, x = 0, y = 0) {
        const u = z * depth + x * squash;
        return [310 + zoom * (c*u - s*y), 160 + zoom * (s*u + c*y)];
      }
      ctx.setTransform(2, 0, 0, 2, 0, 0);
      const theme = getComputedStyle(root);
      const muted = theme.getPropertyValue('--fig-muted').trim() || '#64748b';
      const text = theme.getPropertyValue('--ink').trim() || '#203950';
      const green = theme.getPropertyValue('--fig-green').trim() || '#268348';
      const powers = speeds.map((n,i) => n * [100,300,-400][i] * torqueDirection);
      function label(name, anchor, x, y, bend, align = 'center') {
        ctx.strokeStyle = muted;
        ctx.lineWidth = 1.2;
        ctx.beginPath();
        ctx.moveTo(...anchor);
        ctx.lineTo(...bend);
        ctx.lineTo(x, y < bend[1] ? y + 5 : y - 16);
        ctx.stroke();
        ctx.fillStyle = text;
        ctx.font = '600 15px system-ui, sans-serif';
        ctx.textAlign = align;
        ctx.fillText(name, x, y);
      }
      label('Sun shaft', project(-161, 0, -11), 103, 31, [125, 53]);
      label('Ring sleeve', project(-90, 0, 25), 119, 274, [169, 242]);
      label('Carrier shaft', project(97, 0, 10), 465, 283, [465, 245]);
      // Power enters/leaves along each independent connection. The sleeve
      // arrow is offset onto its outer wall so it cannot be read as sun drive.
      const ports = [
        [project(-225), project(-187)],
        [project(-154, 0, 24), project(-117, 0, 24)],
        [project(165), project(126)]
      ];
      ports.forEach(([outer,inner],i) => {
        const p = powers[i];
        const color = p > 0 ? '#a461dc' : p < 0 ? green : '#d33948';
        ctx.strokeStyle = ctx.fillStyle = color;
        ctx.lineWidth = 3;
        ctx.lineCap = 'round';
        if (Math.abs(p) < 1e-8) {
          const [x,y] = inner;
          ctx.beginPath();
          for (const offset of [0,5]) {
            ctx.moveTo(x-c*offset-s*9, y-s*offset+c*9);
            ctx.lineTo(x-c*offset+s*9, y-s*offset-c*9);
          }
          ctx.stroke();
          return;
        }
        const from = p > 0 ? outer : inner, to = p > 0 ? inner : outer;
        const d = Math.hypot(to[0]-from[0], to[1]-from[1]);
        const dx = (to[0]-from[0])/d, dy = (to[1]-from[1])/d;
        ctx.beginPath();
        ctx.moveTo(...from);
        ctx.lineTo(to[0]-dx*8,to[1]-dy*8);
        ctx.stroke();
        ctx.beginPath();
        ctx.moveTo(...to);
        ctx.lineTo(to[0]-dx*10-dy*5,to[1]-dy*10+dx*5);
        ctx.lineTo(to[0]-dx*10+dy*5,to[1]-dy*10-dx*5);
        ctx.closePath();
        ctx.fill();
      });
    }

    function paint() {
      if (view === 'shafts3d') {
        shaftCtx.resetTransform();
        shaftCtx.clearRect(0,0,shaftCanvas.width,shaftCanvas.height);
        return paint3D(shaftCtx, true);
      }
      if (view === 'shafts') return;
      ctx.resetTransform();
      ctx.clearRect(0, 0, ctx.canvas.width, ctx.canvas.height);
      if (view === '3d') return paint3D();
      const [sun, rim, carrier] = angles;
      ctx.setTransform(3, 0, 0, 3, 330, 330);
      ctx.strokeStyle = '#203950';
      ctx.lineJoin = 'round';
      part(ring, colors[1], rim, 97);
      part(wheel, colors[0], sun, -22);
      for (const offset of pins) {
        const angle = carrier + offset;
        ctx.save();
        ctx.translate(60 * Math.cos(angle), 60 * Math.sin(angle));
        part(wheel, colors[3], 2 * carrier - sun + turn / 60, 16);
        ctx.restore();
        part(arm, colors[2], angle);
        ctx.save();
        ctx.rotate(angle);
        ctx.translate(60, 0);
        part(pin, offset === pins[0] ? 'white' : '#a5bbce', 0);
        ctx.restore();
      }
      part(hub, colors[2], carrier);
    }
    viewButtons.forEach(button => button.addEventListener('click', () => {
      view = button.dataset.view;
      viewButtons.forEach(item => item.setAttribute('aria-pressed', item === button));
      const showShafts = isShaftView();
      shaftSection.style.display = view === 'shafts' ? 'block' : 'none';
      shaftCanvas.style.display = view === 'shafts3d' ? 'block' : 'none';
      motionPanel.style.display = showShafts ? 'none' : 'flex';
      motionNote.style.display = showShafts ? 'none' : 'block';
      shaftPanel.style.display = showShafts ? 'block' : 'none';
      if (showShafts) updateShafts();
      ctx.canvas.setAttribute('aria-label', view === '3d'
        ? 'Animated 3D view of the sun shaft, ring, planet gears, carrier pins and carrier shaft.'
        : 'Animated end view of a planetary gear set with coloured sun, ring, planets and carrier.');
      paint();
    }));
    let frame, last;
    function tick(now) {
      if (!root.isConnected) return;
      const step = Math.min(100, now - last) * turn / 6000000;
      last = now;
      speeds.forEach((speed, i) => { angles[i] = (angles[i] + speed * step) % turn; });
      paint();
      frame = requestAnimationFrame(tick);
    }
    update();
    paint();
    const observer = new IntersectionObserver(entries => {
      cancelAnimationFrame(frame);
      if (!root.isConnected) observer.disconnect();
      else if (entries[entries.length - 1].isIntersecting) {
        last = performance.now();
        frame = requestAnimationFrame(tick);
      }
    });
    observer.observe(root);
  }

  function make(root) {
    if (root.dataset.layout === 'basics') return makeBasics(root);
    if (root.dataset.layout === 'split') return makeSplit(root);
    root.classList.add('auto-drive');
    if (root.closest('.page')?.querySelector('.auto-outputs')) outputChoices(root);
    else window.addEventListener('carlito:page-ready', () => outputChoices(root), {once:true});
    root.innerHTML = `
      <div class="auto-tabs" role="tablist" aria-label="Gearbox view">
        ${['Gear set','Inputs','Connections'].map((name,i) =>
          `<button type="button" role="tab" aria-controls="auto-panel" id="auto-tab-${i}">${name}</button>`).join('')}
      </div>
      <div id="auto-panel" role="tabpanel">
        <svg viewBox="0 0 640 420" aria-hidden="true" stroke="var(--fine-ink)" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
          <g data-face>${gearFace()}</g><g data-basket></g><g data-links></g>
        </svg>
        <div class="planetary-key">
          ${parts.map((part,i) => `<div style="--part:${['#f5b55b','#adbdc8','#80c3e2','#9bd4a5'][i]}"><strong>${part}</strong><span></span></div>`).join('')}
        </div>
      </div>
      <div class="coupling-controls planetary-options" role="group" aria-label="Planetary gear arrangement">
        ${modes.map(([name,ratio]) => `<button type="button">${name}<small>${ratio}</small></button>`).join('')}
      </div>
      <div class="coupling-controls planetary-shift">
        <button type="button" data-shift>Shift from Low to Direct</button>
        <button type="button" data-motion></button>
      </div>
      <div class="auto-progress" hidden>
        <label for="auto-range">Shift progress</label><output for="auto-range" data-ratio></output>
        <input id="auto-range" type="range" min="0" max="100" value="0" aria-label="Low to Direct shift progress">
      </div>
      <div class="w-readout" aria-live="polite"><strong></strong><div></div></div>`;
    const panel = root.querySelector('#auto-panel');
    const tabs = [...root.querySelectorAll('[role=tab]')];
    const views = [...panel.querySelectorAll('svg > g')];
    function view(index) {
      tabs.forEach((tab,i) => {
        tab.setAttribute('aria-selected', i === index);
        tab.tabIndex = i === index ? 0 : -1;
        views[i].style.display = i === index ? '' : 'none';
      });
      panel.setAttribute('aria-labelledby', tabs[index].id);
    }
    tabs.forEach((tab,i) => {
      tab.onclick = () => view(i);
      tab.onkeydown = e => {
        const index = {ArrowRight:(i+1)%3, ArrowLeft:(i+2)%3, Home:0, End:2}[e.key];
        if (index === undefined) return;
        e.preventDefault();
        view(index);
        tabs[index].focus();
      };
    });
    view(0);
    const buttons = root.querySelectorAll('.planetary-options button');
    const labels = root.querySelectorAll('.planetary-key span');
    const rotors = ['sun','ring','carrier'].map(name => panel.querySelector('[data-'+name+']'));
    const planets = panel.querySelectorAll('[data-planet]');
    const motion = root.querySelector('[data-motion]');
    let playing = !matchMedia('(prefers-reduced-motion: reduce)').matches;
    function showOutput(output,input) {
      views[1].innerHTML = basket(input, held, slipping);
      views[2].innerHTML = connections(input, output, held, slipping);
      labels.forEach((label,i) => label.parentNode.classList.toggle('auto-output', i === output));
    }
    const shift = root.querySelector('[data-shift]');
    const slider = root.querySelector('#auto-range');
    const ratio = root.querySelector('[data-ratio]');
    let visible = false;
    let frame, last, speeds, held, driver;
    let progress = null;
    let advancing = false;
    let slipping = false;
    let phase;
    const angles = [0, 0, 0];
    const shiftStart = angles.slice();
    function render() {
      rotors.forEach((node,i) => node.setAttribute('transform', 'rotate(' + angles[i]*360/turn + ')'));
      // Relative to the rotating carrier, equal-sized sun and planets spin
      // in opposite directions. Each radial pin frame starts on a tooth.
      const spin = (angles[2]-angles[0])*360/turn;
      planets.forEach(node => node.setAttribute('transform', 'rotate(' + spin + ')'));
    }

    function tick(now) {
      if (!root.isConnected) return;
      const elapsed = Math.max(0, Math.min(now - last, 60));
      if (advancing) {
        showShift(Math.min(1, progress + elapsed / 9000));
      } else {
        const step = elapsed * turn / 6000;
        // A brake stops the member where it is, preserving mesh phase.
        speeds.forEach((speed, i) => {
          angles[i] = (angles[i] + speed * step) % turn;
        });
      }
      last = now;
      render();
      frame = requestAnimationFrame(tick);
    }

    function sync() {
      cancelAnimationFrame(frame);
      motion.disabled = driver === null;
      motion.textContent = playing && !motion.disabled ? 'Pause' : 'Play';
      if (playing && visible && driver !== null) {
        last = performance.now();
        frame = requestAnimationFrame(tick);
      }
    }

    function select(index) {
      progress = null;
      advancing = slipping = false;
      shift.textContent = 'Shift from Low to Direct';
      slider.parentNode.hidden = true;
      const [, , input, output, turns] = modes[index];
      driver = input;
      const neutral = input === null;
      const direct = turns.every(n => n === 1);
      buttons.forEach((button, i) => button.setAttribute('aria-pressed', i === index));
      speeds = turns.map(n => n / (turns[input] || 1));
      held = neutral ? null : turns.indexOf(0);
      root.dataset.mechanism = neutral ? 'open' : direct ? 'clutch' : 'brake';

      showOutput(output, input);
      labels.forEach((label, i) => {
        label.parentElement.classList.toggle('active', direct ? i < 2 : i === held);
        if (neutral) label.textContent = 'At rest';
        else if (i === 3) label.textContent = direct ? 'Ride with carrier' : 'Spin on pins';
        else if (direct && i < 2) label.textContent = 'Clutch closed ↻';
        else if (i === input) label.textContent = 'Input ↻';
        else if (i === output) label.textContent = turns[i] < 0 ? 'Output ↺' : 'Output ↻';
        else label.textContent = 'Held by brake';
      });
      function rotation(part) {
        const count = Math.abs(turns[part]);
        return `${count} ${count === 1 ? 'turn' : 'turns'} of the ${parts[part].toLowerCase()}`;
      }
      const direction = turns[output] < 0 ? 'opposite' : 'same';
      root.querySelector('.w-readout strong').textContent = neutral ? 'All input clutches are open.'
        : direct ? 'Both clutches close, locking the sun and ring to the same engine shaft.'
        : input === 2 ? `A separate input clutch (not shown in the cutaway) drives the carrier. The brake holds the ${parts[held].toLowerCase()} still.`
        : `The ${parts[input].toLowerCase()} clutch drives the ${input === 0 ? 'orange shaft' : 'grey drum'}. The brake holds the ${parts[held].toLowerCase()} still.`;
      root.querySelector('.w-readout div').textContent = neutral
        ? 'The engine can run while the gear set stands still.'
        : direct ? 'The whole set turns as one. The planets no longer spin on their pins.'
        : `${rotation(input)} ${turns[input] === 1 ? 'gives' : 'give'} ` +
          `${rotation(output)} in the ${direction} direction.`;
      render();
      sync();
    }

    // Slow-motion example at constant road speed. The brake unloads before
    // the ring accelerates. Sun + 3 × ring = 4 × carrier throughout.
    function showShift(value) {
      progress = value;
      const t = Math.max(0, (value - .2) / .8);
      const ringSpeed = .25 * t * t * (3 - 2 * t);
      speeds = [1 - 3 * ringSpeed, ringSpeed, .25];
      // Integrate the smooth ramp so seeking and playback give the same
      // positions. Nine seconds at one turn per six seconds spans 1.5 turns.
      const ringTravel = .25 * .8 * (t**3 - .5*t**4);
      const travel = [value - 3*ringTravel, ringTravel, value/4];
      angles.forEach((_,i) => { angles[i] = shiftStart[i] + travel[i]*1.5*turn; });
      const reading = (speeds[0] / speeds[2]).toFixed(2) + ':1';
      slider.value = Math.round(value * 100);
      slider.setAttribute('aria-valuetext', slider.value + '% through shift, speed ratio ' + reading);
      ratio.textContent = reading;
      const next = value < .08 ? 'low' : value < .2 ? 'transfer' : value < 1 ? 'slip' : 'direct';
      if (value === 1) advancing = false;
      if (next === phase) return;
      phase = next;
      const braking = phase === 'low' || phase === 'transfer';
      const direct = phase === 'direct';
      slipping = phase === 'transfer' || phase === 'slip';
      held = braking ? 1 : direct ? -1 : null;


      showOutput(2, 0);
      root.dataset.mechanism = braking ? 'brake' : direct ? 'clutch' : 'slip';
      labels[0].parentElement.classList.toggle('active', direct);
      labels[1].parentElement.classList.toggle('active', braking || direct);
      labels[0].textContent = direct ? 'Locked to ring ↻' : 'Input ↻';
      labels[1].textContent = direct ? 'Locked to sun ↻' : braking ? 'Held by brake' : 'Brake released ↻';
      labels[3].textContent = direct ? 'Ride with carrier' : 'Spin on pins';
      const captions = {
        low: ['Low gear · 4:1', 'The sun drives the carrier. The ring brake holds the drum still.'],
        transfer: ['The ring brake eases off.', 'The ring clutch starts to grip. Its plates slip while the brake still holds the ring.'],
        slip: ['The ring clutch is slipping.', 'The ring speeds up as the sun slows down. The carrier keeps turning at the same speed.'],
        direct: ['Direct drive · 1:1', 'The sun and ring now turn together. The ring clutch has stopped slipping.']
      };
      root.querySelector('.w-readout strong').textContent = captions[phase][0];
      root.querySelector('.w-readout div').textContent = captions[phase][1];
    }

    shift.addEventListener('click', () => {
      playing = true;
      select(0);
      buttons[0].setAttribute('aria-pressed', false);
      shift.textContent = 'Replay shift';
      slider.parentNode.hidden = false;
      advancing = true;
      phase = null;
      angles.forEach((angle,i) => { shiftStart[i] = angle; });
      showShift(0);
    });
    slider.addEventListener('input', () => {
      advancing = true;
      playing = false;
      sync();
      showShift(Number(slider.value) / 100);
      render();
    });
    buttons.forEach((button, i) => button.addEventListener('click', () => select(i)));
    select(0);
    new IntersectionObserver(([entry]) => {
      visible = entry.isIntersecting;
      sync();
    }).observe(panel);
    motion.onclick = () => {
      playing = !playing;
      sync();
    };
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['planetary-drive'] = make;
})();
