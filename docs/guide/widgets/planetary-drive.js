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

  function draw(ctx, input, held, slipping, engine, sun, rim, carrier) {
    ctx.resetTransform();
    ctx.clearRect(0, 0, ctx.canvas.width, ctx.canvas.height);
    const scale = ctx.canvas.width / 480;
    ctx.setTransform(scale, 0, 0, scale, 318 * scale, 196 * scale);
    ctx.rotate(Math.PI / 6);
    const steel = '#a5bbce';
    const edge = '#203950';

    // Project parallel cross sections onto the screen. The shaft points towards
    // the viewer, so the nearest section of each part is painted last.
    function solid(path, color, back, front, angle = 0, x = 0, y = 0, face = true) {
      ctx.save();
      ctx.scale(1 / Math.sqrt(3), 1);
      ctx.translate(x, y);
      for (let z = back; z <= front; z++) {
        ctx.save();
        ctx.translate(z * Math.SQRT2, 0);
        ctx.rotate(angle);
        if (face && z === front) {
          const light = ctx.createLinearGradient(-18, -32, 18, 32);
          light.addColorStop(0, color);
          light.addColorStop(.42, '#ffffff');
          light.addColorStop(1, color);
          ctx.fillStyle = color;
          ctx.fill(path, 'evenodd');
          ctx.globalAlpha = .35;
          ctx.fillStyle = light;
          ctx.fill(path, 'evenodd');
          ctx.globalAlpha = 1;
          ctx.lineWidth = 1.1;
          ctx.strokeStyle = edge;
          ctx.stroke(path);
        } else if (face) {
          const shade = ctx.createLinearGradient(0, -18, 0, 18);
          shade.addColorStop(0, edge);
          shade.addColorStop(.35, color);
          shade.addColorStop(1, edge);
          ctx.fillStyle = shade;
          ctx.fill(path, 'evenodd');
        } else {
          ctx.fillStyle = color;
          ctx.fill(path, 'evenodd');
        }
        ctx.restore();
      }
      ctx.restore();
    }

    function marker(angle, radius, x = 0, y = 0, z = 8) {
      solid(disc(3), '#fff', z, z, 0, x + radius * Math.cos(angle), y + radius * Math.sin(angle));
    }

    // Match the shaft positions in planetary-shafts.svg.
    const shaftEnd = 155;
    function shaft(back, front, color, radius = 12) {
      const depth = Math.sqrt(2 / 3);
      const shade = ctx.createLinearGradient(0, -radius, 0, radius);
      shade.addColorStop(0, edge);
      shade.addColorStop(.35, color);
      shade.addColorStop(1, edge);
      ctx.fillStyle = shade;
      ctx.beginPath();
      ctx.ellipse(back * depth, 0, radius / Math.sqrt(3), radius, 0, Math.PI / 2, 3 * Math.PI / 2);
      ctx.lineTo(front * depth, -radius);
      ctx.lineTo(front * depth, radius);
      ctx.fill();
    }
    // A common input basket surrounds two independent clutches. The inner
    // plate drives the long sun shaft. The outer plate drives a hollow sleeve.
    const gold = '#e4b324';
    const collar = -108;
    const depth = Math.sqrt(2 / 3);
    function annulus(outer, inner) {
      const path = disc(outer);
      path.addPath(disc(inner));
      return path;
    }
    function clutch(z, plate, engaged, sliding = false) {
      // Leave an axial gap between the plates of a released clutch.
      const end = engaged ? z - 5 : z - 19;
      solid(plate, engaged ? '#8337b9' : '#9baabd', end - 5, end);
      solid(plate, sliding ? '#ffb84a' : engaged ? '#c28af9' : '#c2ccda', z - 4, z);
    }
    shaft(-412, -346, gold);
    solid(disc(52), gold, -354, -346);
    marker(engine + turn / 4, 40, 0, 0, -346);
    shaft(-346, input === 0 ? -310 : -323, gold);
    clutch(-302, disc(26), input === 0);
    shaft(-302, -158, colors[0]);
    // Cross section of the gold basket. Its outer lip carries the ring
    // clutch while the sun shaft runs freely through the middle.
    const ringEngaged = input === 1 || held === -1 || slipping;
    ctx.fillStyle = gold;
    for (const y of [-52, 45]) {
      const length = (ringEngaged ? 111 : 100) * depth;
      ctx.fillRect(-350 * depth, y, length, 7);
      ctx.strokeStyle = '#795419';
      ctx.lineWidth = 1;
      ctx.strokeRect(-350 * depth, y, length, 7);
    }
    clutch(-232, annulus(52, 17), ringEngaged, slipping);
    shaft(-232, -158, colors[1], 24);
    solid(annulus(24, 16), colors[1], -232, -229);
    // The back plate and ring are one rotating drum. Leave the near half of
    // its cylindrical wall cut away to expose the separate sun shaft.
    function drawDrum() {
      const back = -158;
      solid(annulus(102, 16), colors[1], back - 6, back);
      solid(annulus(23, 16), colors[1], back, back + 6);
      ctx.save();
      ctx.translate(back * depth, 0);
      ctx.scale(1 / Math.sqrt(3), 1);
      ctx.rotate(rim);
      for (let i = 0; i < 6; i++) {
        ctx.rotate(turn / 6);
        ctx.fillStyle = '#526980';
        ctx.fillRect(24, -4, 72, 8);
      }
      ctx.restore();
      const wall = new Path2D();
      wall.ellipse(back * depth, 0, 102 / Math.sqrt(3), 102, 0, -Math.PI / 2, Math.PI / 2);
      wall.ellipse(-7 * depth, 0, 102 / Math.sqrt(3), 102, 0, Math.PI / 2, -Math.PI / 2, true);
      wall.closePath();
      const metal = ctx.createLinearGradient(0, -102, 0, 102);
      metal.addColorStop(0, '#849bb0');
      metal.addColorStop(.5, '#35475a');
      metal.addColorStop(1, '#9caec0');
      ctx.fillStyle = metal;
      ctx.fill(wall);
      ctx.lineWidth = 1.5;
      ctx.strokeStyle = edge;
      ctx.stroke(wall);
      for (let i = 0; i < 12; i++) {
        const a = rim + i * turn / 12;
        if (Math.cos(a) < 0) continue;
        ctx.fillStyle = '#aec1d5';
        ctx.fillRect(back * depth + 58 * Math.cos(a), 100 * Math.sin(a), 151 * depth, 2);
      }
      ctx.fillStyle = colors[1];
      for (const y of [-102, 95]) ctx.fillRect(back * depth, y, 158 * depth, 7);
    }
    drawDrum();
    // A collar gives the shaft and sun identical, front-facing witness marks.
    const sunMark = sun + turn / 4;
    shaft(-161, collar, colors[0]);
    solid(disc(30), colors[0], collar - 7, collar);
    marker(sunMark, 23, 0, 0, collar);
    shaft(collar, -7, colors[0]);
    const planets = pins.map(offset => {
      const a = carrier + offset;
      return { a, x: 60 * Math.cos(a), y: 60 * Math.sin(a) };
    });
    // Equal sun and planet tooth counts. Offset by half a tooth to mesh.
    const spin = 2 * carrier - sun + turn / 60;
    // Interleave all four gears and the ring so the near teeth hide the far ones.
    for (let z = -7; z <= 7; z++) {
      const face = z === 7;
      solid(ring, face ? colors[1] : '#526980', z, z, rim, 0, 0, face);
      solid(wheel, face ? colors[0] : '#a45514', z, z, sun, 0, 0, face);
      for (const { x, y } of planets) {
        solid(wheel, face ? colors[3] : '#23644b', z, z, spin, x, y, face);
      }
    }
    marker(rim + turn / 4, 96);
    marker(sunMark, 23);
    for (const { a, x, y } of planets) {
      solid(disc(21), '#529568', 7, 7, 0, x, y);
      marker(spin + turn / 4, 16, x, y);
      solid(disc(6), steel, 8, 15, 0, x, y);
      solid(arm, colors[2], 15, 20, a);
      solid(disc(4), steel, 20, 21, 0, x, y);
    }
    solid(disc(17), colors[2], 14, 34);
    shaft(34, shaftEnd, colors[2]);
    solid(disc(12), colors[2], shaftEnd, shaftEnd);
    solid(disc(2.5), '#fff', shaftEnd, shaftEnd, 0, 7 * Math.cos(carrier), 7 * Math.sin(carrier));

    // Schematic highlights on the ring face, sun shaft and carrier sleeve.
    if (held === null) return;
    const locked = held === -1;
    ctx.save();
    // Keep the ring highlight behind the projecting carrier shaft.
    if (locked || held === 1) {
      const visible = new Path2D();
      visible.rect(-180, -110, 360, 220);
      visible.rect(34, -12, 120, 24);
      ctx.clip(visible, 'evenodd');
    }
    ctx.scale(1 / Math.sqrt(3), 1);
    const highlight = new Path2D();
    function outline(z, radius) {
      const x = z * Math.SQRT2;
      highlight.moveTo(x + radius, 0);
      highlight.arc(x, 0, radius, 0, turn);
    }
    if (locked || held === 0) outline(collar, 30);
    if (locked || held === 1) outline(7, 102);
    if (held === 2) outline(shaftEnd, 12);
    for (const [color, width] of [['#fff', 6], [locked ? '#863fc4' : '#c42d40', 3.5]]) {
      ctx.strokeStyle = color;
      ctx.lineWidth = width;
      ctx.stroke(highlight);
    }
    ctx.restore();
  }

  // Fixed ports. Input, brake and output connections are alternatives on each
  // row. The cutaway below shows how the three members interact inside the set.
  function connections(input, output, held, slipping = false) {
    const muted = 'var(--fig-muted)';
    const idle = 'var(--rule)';
    function coupling(x, engaged, color) {
      const gap = engaged ? 2.5 : 9;
      return `<g transform="translate(${x} 0)">
        <path d="M-27 0H-${gap}M${gap} 0H27" stroke="${engaged ? color : idle}" stroke-width="${engaged && color === 'var(--fig-green)' ? 5 : 3}"/>
        <path d="M-${gap} -9V9M${gap} -9V9" stroke="${engaged ? color : muted}" stroke-width="${engaged && color === 'var(--fig-green)' ? 6 : 4}"/>
      </g>`;
    }
    const rows = parts.slice(0, 3).map((name, i) => {
      const sliding = slipping && i === 1;
      const driven = i === input || (held === -1 && i === 1) || sliding;
      const stopped = i === held;
      const turning = i === output;
      const drive = sliding ? '#d88910' : driven ? '#a461dc' : idle;
      const brake = stopped ? '#d33948' : idle;
      const out = turning ? 'var(--fig-green)' : idle;
      return `<g transform="translate(0 ${47 + 48 * i})">
        <path d="M66 0H97M151 0H178" stroke="${drive}" stroke-width="3"/>
        ${coupling(124, driven, drive)}
        ${driven ? `<path d="M177 0l-9 -5v10Z" fill="${drive}"/>` : ''}
        ${turning ? `<rect x="174" y="-20" width="100" height="40" rx="9" fill="none" stroke="${out}" stroke-width="2.5"/>` : ''}
        <rect x="178" y="-16" width="92" height="32" rx="6" fill="var(--bg)" stroke="${colors[i]}" stroke-width="2.5"/>
        <text x="224" y="5">${name}</text>
        <path d="M282 0V-10H299M353 -10H395" stroke="${out}" fill="none" stroke-width="${turning ? 5 : 3}"/>
        <g transform="translate(0 -10)">${coupling(326, turning, out)}</g>
        ${turning ? `<path d="M395 -10l-9 -5v10Z" fill="${out}"/>` : ''}
        <path d="M282 0V12H299M353 12H365" stroke="${brake}" fill="none" stroke-width="3"/>
        <path d="M270 0H282" stroke="${stopped ? brake : out}" stroke-width="${turning ? 5 : 3}"/>
        <g transform="translate(0 12)">${coupling(326, stopped, brake)}</g>
        <path d="M365 4V20M365 8l5 -5M365 15l5 -5M365 21l5 -5" stroke="${stopped ? brake : muted}" stroke-width="1.7"/>
      </g>`;
    });
    return `
      <text x="124" y="17">Input clutches</text>
      <text x="224" y="17">Gear set</text>
      <text x="326" y="17">Output / brake</text>
      <text x="30" y="100">Engine</text>
      <text x="431" y="90" fill="${output === null ? muted : 'var(--fig-green)'}">Output</text>
      <path d="M66 45V145" stroke="#dca622" stroke-width="5"/>
      <path d="M395 35V135M395 85H404" stroke="${output === null ? idle : 'var(--fig-green)'}" stroke-width="${output === null ? 3 : 5}" fill="none"/>
      ${rows.join('')}`;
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
    root.innerHTML = `
      <div class="coupling-controls planetary-options" role="group" aria-label="Planetary gear arrangement">
        ${modes.map(([name, ratio]) => `<button type="button">${name}<small>${ratio}</small></button>`).join('')}
      </div>
      <div class="coupling-controls planetary-shift">
        <button type="button" data-shift>Shift from Low to Direct</button>
        <input type="range" min="0" max="100" value="0" aria-label="Low to Direct shift progress">
        <span data-ratio></span>
      </div>
      <svg class="planetary-connections" viewBox="0 0 464 174" fill="currentColor" font-size="14" font-weight="600" text-anchor="middle" aria-hidden="true"></svg>
      <div class="planetary-stage">
        <div class="planetary-cutaway">
          <canvas width="1440" height="1020" role="img" aria-label="Cutaway of the sun shaft passing through the hollow ring drum. The gold basket carries the sun and ring clutches."></canvas>
          <svg viewBox="0 0 480 340" aria-hidden="true" font-size="18" font-weight="600" fill="currentColor">
            <path d="M111 26H186M95 86L58 131H13M127 116L112 193H13"
              fill="none" stroke="currentColor" stroke-width="1.5"/>
            <circle cx="111" cy="26" r="3"/><circle cx="95" cy="86" r="3"/><circle cx="127" cy="116" r="3"/>
            <text x="192" y="32" data-input-basket>Engine drive</text>
            <text x="13" y="152">Sun clutch</text>
            <text x="13" y="214">Ring clutch</text>
            <text x="13" y="173" data-sun-state></text>
            <text x="13" y="235" data-ring-state></text>
            <g data-output-callout fill="var(--fig-green)" stroke="var(--fig-green)"></g>
            <g data-carrier-input fill="var(--clutch-ink)" stroke="var(--clutch-ink)"></g>
          </svg>
        </div>
        <div class="planetary-key">
          ${parts.map((part, i) => `<div style="--part:${colors[i]}"><strong>${part}</strong><span></span></div>`).join('')}
        </div>
      </div>
      <div class="w-readout" aria-live="polite"><strong></strong><div></div></div>`;
    const ctx = root.querySelector('canvas').getContext('2d');
    const clutchLabels = root.querySelectorAll('[data-sun-state], [data-ring-state]');
    const buttons = root.querySelectorAll('.planetary-options button');
    const labels = root.querySelectorAll('.planetary-key span');
    const diagram = root.querySelector('.planetary-connections');
    const outputCallout = root.querySelector('[data-output-callout]');
    const carrierInput = root.querySelector('[data-carrier-input]');
    const inputBasket = root.querySelector('[data-input-basket]');
    function showOutput(output, input) {
      // Project a point on the visible sun shaft, ring face or carrier shaft.
      // Output clutches themselves are represented in the connection diagram.
      const callouts = [
        {path:'M270 168L218 269H148',x:148,y:291,anchor:'start',point:[270,168],name:'Sun output'},
        {path:'M374 111L407 65H466',x:466,y:56,anchor:'end',point:[374,111],name:'Ring output'},
        {path:'M428 259L438 293H466',x:466,y:315,anchor:'end',point:[428,259],name:'Carrier output'}
      ];
      const c = callouts[output];
      outputCallout.innerHTML = c ? `<path d="${c.path}" fill="none" stroke="var(--bg)" stroke-width="5" stroke-linejoin="round"/>
        <path d="${c.path}" fill="none" stroke-width="2.5" stroke-linejoin="round"/>
        <circle cx="${c.point[0]}" cy="${c.point[1]}" r="4.5" stroke="var(--bg)" stroke-width="1.5"/>
        <text x="${c.x}" y="${c.y}" text-anchor="${c.anchor}" stroke="var(--bg)" stroke-width="4" paint-order="stroke" font-size="17">${c.name}</text>` : '';
      inputBasket.textContent = input === 2 ? 'Input basket' : 'Engine drive';
      carrierInput.innerHTML = input === 2 ? `<path d="M428 259L438 293H466" fill="none" stroke="var(--bg)" stroke-width="5" stroke-linejoin="round"/>
        <path d="M428 259L438 293H466" fill="none" stroke-width="2.5" stroke-linejoin="round"/>
        <circle cx="428" cy="259" r="4.5" stroke="var(--bg)" stroke-width="1.5"/>
        <text x="466" y="315" text-anchor="end" stroke="var(--bg)" stroke-width="4" paint-order="stroke" font-size="17">Carrier input</text>` : '';
      labels.forEach((label,i) => {
        const selected = i === output;
        label.parentElement.style.outline = selected ? '2px solid var(--fig-green)' : '';
        label.parentElement.style.outlineOffset = selected ? '3px' : '';
        label.style.color = selected ? 'var(--fig-green)' : '';
        label.style.fontWeight = selected ? '650' : '';
      });
    }
    const shift = root.querySelector('[data-shift]');
    const slider = root.querySelector('.planetary-shift input');
    const ratio = root.querySelector('[data-ratio]');
    let visible = false;
    let frame, last, speeds, held, driver;
    let progress = null;
    let advancing = false;
    let slipping = false;
    let phase;
    const angles = [0, 0, 0];
    let engine = 0;

    function render() {
      draw(ctx, driver, held, slipping, engine, ...angles);
    }

    function tick(now) {
      if (!root.isConnected) return;
      const elapsed = Math.max(0, Math.min(now - last, 60));
      if (advancing) showShift(Math.min(1, progress + elapsed / 9000));
      const step = elapsed * turn / 6000;
      engine = (engine + step * speeds[driver]) % turn;
      // Preserve tooth phase across changes. A brake stops a member where it is.
      speeds.forEach((speed, i) => {
        angles[i] = (angles[i] + speed * step) % turn;
      });
      last = now;
      render();
      frame = requestAnimationFrame(tick);
    }

    function sync() {
      cancelAnimationFrame(frame);
      if (visible && driver !== null) {
        last = performance.now();
        frame = requestAnimationFrame(tick);
      }
    }

    function select(index) {
      progress = null;
      advancing = slipping = false;
      shift.textContent = 'Shift from Low to Direct';
      slider.hidden = ratio.hidden = true;
      const [, , input, output, turns] = modes[index];
      driver = input;
      const neutral = input === null;
      const direct = turns.every(n => n === 1);
      buttons.forEach((button, i) => button.setAttribute('aria-pressed', i === index));
      speeds = turns.map(n => n / (turns[input] || 1));
      held = neutral ? null : turns.indexOf(0);
      root.dataset.mechanism = neutral ? 'open' : direct ? 'clutch' : 'brake';
      diagram.innerHTML = connections(input, output, held);
      showOutput(output, input);
      clutchLabels.forEach((label, i) => {
        const engaged = input === i || direct;
        label.textContent = engaged ? 'Closed' : 'Open';
        label.setAttribute('fill', engaged ? 'var(--clutch-ink)' : 'var(--muted)');
      });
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
      const reading = (speeds[0] / speeds[2]).toFixed(2) + ':1';
      slider.value = Math.round(value * 100);
      slider.setAttribute('aria-valuetext', slider.value + '% through shift, speed ratio ' + reading);
      ratio.textContent = reading;
      const next = value < .08 ? 'low' : value < .2 ? 'transfer' : value < 1 ? 'slip' : 'direct';
      if (next === phase) return;
      phase = next;
      const braking = phase === 'low' || phase === 'transfer';
      const direct = phase === 'direct';
      slipping = phase === 'transfer' || phase === 'slip';
      held = braking ? 1 : direct ? -1 : null;
      if (direct) advancing = false;
      diagram.innerHTML = connections(0, 2, held, slipping);
      showOutput(2, 0);
      root.dataset.mechanism = braking ? 'brake' : direct ? 'clutch' : 'slip';
      clutchLabels[1].textContent = slipping ? 'Slipping' : direct ? 'Closed' : 'Open';
      clutchLabels[1].setAttribute('fill', slipping ? 'var(--fig-orange)' : direct ? 'var(--clutch-ink)' : 'var(--muted)');
      labels[0].parentElement.classList.toggle('active', direct);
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
      select(0);
      buttons[0].setAttribute('aria-pressed', false);
      shift.textContent = 'Replay shift';
      slider.hidden = ratio.hidden = false;
      advancing = true;
      phase = null;
      showShift(0);
    });
    slider.addEventListener('input', () => {
      advancing = false;
      showShift(Number(slider.value) / 100);
      render();
    });
    buttons.forEach((button, i) => button.addEventListener('click', () => select(i)));
    select(0);
    new IntersectionObserver(([entry]) => {
      visible = entry.isIntersecting;
      sync();
    }).observe(ctx.canvas);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['planetary-drive'] = make;
})();
