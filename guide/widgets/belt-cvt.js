// Isometric cutaway. Dimensions and shaft speeds are illustrative.
(function () {
  'use strict';

  const distance = 216;
  const equalRadius = 42;
  const length = 2 * distance + 2 * Math.PI * equalRadius;
  const pitch = length / 48;
  const rim = 70;
  const hub = 13;
  const slope = 0.22;
  const halfWidth = 12;
  const beltDepth = 10;
  const rpm = 20;

  // Distance from the belt midplane to either cone at this radius.
  function clearance(radius, contact) {
    return halfWidth + slope * (radius - contact);
  }
  // Work in the horizontal plane, then foreshorten depth by 1/sqrt(3).
  const lift = Math.sqrt(2);
  const centres = distance / Math.sqrt(2);
  let count = 0;

  function geometry(value) {
    // Solve the open belt length for the sum of radii at a given difference.
    const delta = 38 * (1 - value / 50);
    const span = Math.sqrt(distance ** 2 - delta ** 2);
    const sum = (length - 2 * span - 2 * delta * Math.asin(delta / distance)) / Math.PI;
    return [(sum - delta) / 2, (sum + delta) / 2];
  }

  function belt(a, b, id, flat) {
    // Common tangents in the shaft plane, rotated 45 degrees. Split at the
    // left and right silhouettes to draw the visible vertical belt face.
    const angle = Math.acos((a - b) / distance);
    function edge(theta, sweep, y, offset = 0) {
      const left = a + offset, right = b + offset;
      const x = Math.cos(theta);
      const z = Math.sin(theta);
      return `A${left} ${left} 0 0 ${sweep} ${left * x} ${left * z + y}
        L${centres + right * x} ${centres + right * z + y} A${right} ${right} 0 0 ${sweep} ${centres + right} ${centres + y}`;
    }
    function reverse(theta, sweep, y, offset = 0) {
      const left = a + offset, right = b + offset;
      const x = Math.cos(theta);
      const z = Math.sin(theta);
      return `A${right} ${right} 0 0 ${sweep} ${centres + right * x} ${centres + right * z + y}
        L${left * x} ${left * z + y} A${left} ${left} 0 0 ${sweep} ${-left} ${y}`;
    }
    const front = Math.PI / 4 + angle;
    const back = Math.PI / 4 - angle;
    const h = flat ? 0 : halfWidth * lift;
    // The visible run shows the outside of the V-belt, the return run its inside.
    function wall(theta, sweep, fill) {
      if (flat) return '';
      const offset = (sweep ? -1 : 1) * beltDepth / 2;
      const height = clearance(offset, 0) * lift;
      // Join the two radii across the sloped top face, behind the tread marks.
      const inner = beltDepth / 2;
      const high = clearance(inner, 0) * lift;
      const low = clearance(-inner, 0) * lift;
      return `<path d="M${-a - offset} ${height} ${edge(theta, sweep, height, offset)} v${-2 * height}
        ${reverse(theta, 1 - sweep, -height, offset)}Z" fill="${fill}" stroke="none"/>
        <path d="M${-a - inner} ${-high} ${edge(theta, sweep, -high, inner)} L${centres + b - inner} ${centres - low}
          ${reverse(theta, 1 - sweep, -low, -inner)}Z" fill="#f79436" stroke="none"/>`;
    }
    function tread(path, offset) {
      return `<g transform="translate(0 ${-h})" fill="none" stroke-dashoffset="${offset}" data-offset="${offset}">
        <path d="${path}" stroke="#ad4d10" stroke-width="10"/>
        <path d="${path}" stroke="#f79436" stroke-width="8"/>
        <path d="${path}" stroke="#ffcf82" stroke-width="7" stroke-dasharray="2 ${pitch - 2}"/>
        <path d="${path}" stroke="#fff6d4" stroke-width="8" stroke-dasharray="8 ${length - 8}"/>
      </g>`;
    }
    const backLength = a * (Math.PI + back) + distance * Math.sin(angle) - b * back;
    return {
      rear: wall(back, 1, '#8e4019') + tread(`M${-a} 0 ${edge(back, 1, 0)}`, 0),
      front: wall(front, 0, `url(#${id}-rubber)`) +
        tread(`M${centres + b} ${centres} ${reverse(front, 1, 0)}`, backLength)
    };
  }

  function rings() {
    return [28, 42, 56, 67].map(radius =>
      `<circle r="${radius}" cy="${(radius - rim) * slope * lift}" fill="none" stroke="#486884" opacity=".38"/>`
    ).join('');
  }

  function section(r, id, zoom = false) {
    const gap = clearance(rim, r);
    const neck = clearance(hub, r);
    const inner = r - beltDepth / 2;
    const outer = r + beltDepth / 2;
    const inside = clearance(inner, r);
    const outside = clearance(outer, r);
    const cone = `<path d="M${-rim} ${gap + 8}H${rim}V${gap}L${hub} ${neck}H${-hub}L${-rim} ${gap}Z"
      fill="url(#${id}-section)"/>`;
    const slice = `<path d="M${inner} ${-inside}L${outer} ${-outside}V${outside}L${inner} ${inside}Z"
      fill="#f79436" stroke="#71340e"/>`;
    if (zoom) {
      // Magnify the right half of the engine section. The two sloping sides
      // of the same belt slice remain flush against the moving cones.
      const contact = `M${inner} ${-inside}L${outer} ${-outside}M${inner} ${inside}L${outer} ${outside}`;
      const labelX = r < equalRadius ? 274 : 148;
      const x = 28 + 4 * r;
      return `<g transform="translate(27 0)"><g transform="translate(28 169) scale(4)" stroke-width=".45">
        <clipPath id="${id}-half"><rect x="0" y="-34" width="72" height="68"/></clipPath>
        <g clip-path="url(#${id}-half)">
          ${cone}<g transform="scale(1 -1)">${cone}</g>
          <rect x="0" y="-33" width="${hub}" height="66" rx="1" fill="url(#${id}-steel)"/>
          ${slice}
          <path d="${contact}" stroke="#075747" stroke-width="1.8"/>
          <path d="${contact}" stroke="#54f1bd" stroke-width="1"/>
        </g>
      </g>
      <g text-anchor="middle" font-size="15" stroke="none" fill="var(--fig-ink)">
        <text x="54" y="169" transform="rotate(-90 54 169)" fill="white" stroke="#304c68"
          stroke-width="3" paint-order="stroke">Engine shaft</text>
        <text x="194" y="${169 - 4 * (gap + 4) + 5}" fill="#173956" font-weight="650">Upper cone</text>
        <text x="194" y="${169 + 4 * (gap + 4) + 5}" fill="#173956" font-weight="650">Lower cone</text>
        <text x="${x}" y="169" transform="rotate(-90 ${x} 169)" fill="#422109" font-weight="650">Belt</text>
        <path d="M${x} 121L${labelX} 156 M${x} 217L${labelX} 182"
          fill="none" stroke="var(--fig-green)" stroke-width="1.6"/>
        <text x="${labelX}" y="174" fill="var(--fig-green)" font-weight="650">Grip</text>
      </g></g>`;
    }
    return `<g transform="translate(0 158)">
      ${cone}<g transform="scale(1 -1)">${cone}</g>
      <rect x="-13" y="-40" width="26" height="80" rx="2" fill="url(#${id}-steel)"/>
      ${slice}<g transform="scale(-1 1)">${slice}</g>
    </g>`;
  }

  function plan(radii, loop, id) {
    const pulleys = radii.map((r, i) => `
      <g transform="translate(${i * distance} 0)">
        <circle r="${rim}" fill="url(#${id}-face)"/>
        <circle r="${r}" fill="#416e99" fill-opacity=".22" stroke="#355b7f" stroke-dasharray="3 3"/>
        <g data-rotor>
          <path d="M0 0V${-r}" stroke="#254464" stroke-width="3"/>
          <circle r="${hub}" fill="#254464"/>
          <path d="M0 0V-10" stroke="white" stroke-linecap="round" stroke-width="4"/>
        </g>
        <path d="M${-r} 77v47 M${r} 77v47" stroke="var(--fig-muted)" stroke-dasharray="3 4"/>
        ${section(r, id)}
      </g>`);
    return `<g transform="translate(87 101)">
      ${pulleys.join('')}
      <g transform="rotate(-45)">${loop.rear}${loop.front}</g>
      <g fill="var(--fig-muted)" stroke="none" font-size="14" text-anchor="middle">
        <text x="108" y="-62">Top view</text>
        <text x="108" y="106">Cross-section</text>
      </g>
    </g>`;
  }

  function pulley(r, index, id) {
    const at = index * centres;
    // The cone surface meets the belt edge at r on both sides.
    const gap = clearance(rim, r) * lift;
    const rise = (rim - hub) * slope * lift;
    const steel = `url(#${id}-steel)`;
    const face = `url(#${id}-face)`;
    const lower = `
      <g transform="translate(${at} ${at})">
        <g transform="translate(0 ${gap})">
          <path d="M-70 0v10a70 70 0 0 0 140 0V0" fill="${steel}"/>
          <circle r="70" fill="${face}"/>
          ${rings()}
          <circle cy="${-rise}" r="13" fill="#61798e"/>
        </g>
      </g>`;
    const upper = `
      <g transform="translate(${at} ${at})">
        <g data-cone transform="translate(0 ${-gap})">
          <path d="M-70 -10a70 70 0 0 1 140 0Z" fill="${face}"/>
          <path d="M-66 -10a66 66 0 0 1 132 0" fill="none" stroke="#fff" opacity=".65"/>
          <path d="M-70 -10H70V0L13 ${rise}H-13L-70 0Z" fill="url(#${id}-section)"/>
        </g>
        <path d="M-12 -66V${gap - rise}a12 12 0 0 0 24 0V-66" fill="${steel}"/>
        <g transform="translate(0 -66)">
          <circle r="12" fill="#527ea3"/>
          <g data-rotor stroke="#fff" stroke-linecap="round" stroke-width="3.5">
            <path d="M0 0V-9"/>
          </g>
        </g>
      </g>`;
    return { lower, upper };
  }

  function make(root) {
    const id = 'belt-cvt-' + ++count;
    root.innerHTML = `
      <div class="coupling-controls">
        <button type="button" data-flat>Top &amp; section</button>
        <button type="button" data-iso>Isometric</button>
        <button type="button" data-zoom>Close-up</button>
      </div>
      <svg viewBox="0 0 390 314" aria-hidden="true" focusable="false">
        <defs>
          <linearGradient id="${id}-steel">
            <stop stop-color="#45627e"/><stop offset=".25" stop-color="#aec7da"/>
            <stop offset=".55" stop-color="#7395b5"/><stop offset="1" stop-color="#304c68"/>
          </linearGradient>
          <linearGradient id="${id}-face" x2="1" y2=".65">
            <stop stop-color="#7b9ab7"/><stop offset=".42" stop-color="#e0eef7"/>
            <stop offset=".8" stop-color="#8fadc8"/><stop offset="1" stop-color="#c8ddeb"/>
          </linearGradient>
          <linearGradient id="${id}-rubber">
            <stop stop-color="#733610"/><stop offset=".23" stop-color="#d46b19"/>
            <stop offset=".8" stop-color="#ad4810"/><stop offset="1" stop-color="#642e11"/>
          </linearGradient>
          <pattern id="${id}-section" width="6" height="6" patternUnits="userSpaceOnUse">
            <rect width="6" height="6" fill="#a9c6dc"/>
            <path d="M0 6L6 0" stroke="#6586a2"/>
          </pattern>
        </defs>
        <g data-model stroke="#304c68" stroke-width="1.25" stroke-linejoin="round"></g>
        <g text-anchor="middle" font-size="15" font-weight="650" fill="var(--fig-ink)">
          <text x="87" y="22">Engine · ${rpm} rpm</text>
          <text data-speed x="303" y="22"></text>
        </g>
      </svg>
      <div class="coupling-controls">
        <button type="button" data-value="0">Low</button>
        <button type="button" data-value="50">1:1</button>
        <button type="button" data-value="100">High</button>
        <button type="button" data-cover>Hide upper cones</button>
      </div>
      <div class="w-controls">
        <label for="${id}">Ratio</label>
        <input id="${id}" type="range" min="0" max="100" value="0">
        <output for="${id}"></output>
      </div>
      <div class="w-readout" aria-live="polite"></div>`;

    const slider = root.querySelector('input');
    const cover = root.querySelector('[data-cover]');
    const model = root.querySelector('[data-model]');
    const presets = root.querySelectorAll('[data-value]');
    const views = ['flat', 'iso', 'zoom'];
    let view = 'flat';
    const angles = [0, 0];
    let radii, rotors, treads;
    let travel = 0;
    let covered = true;
    let frame, last;

    function paint() {
      rotors.forEach((part, i) => part.setAttribute('transform', `rotate(${angles[i]})`));
      treads.forEach(part => part.setAttribute('stroke-dashoffset', Number(part.dataset.offset) - travel));
    }

    function draw() {
      radii = geometry(Number(slider.value));
      const [a, b] = radii;
      if (view === 'zoom') {
        model.innerHTML = section(a, id, true);
      } else if (view === 'flat') {
        model.innerHTML = plan(radii, belt(a, b, id, true), id);
      } else {
        const loop = belt(a, b, id, false);
        const parts = radii.map((r, i) => pulley(r, i, id));
        model.innerHTML = `<g transform="translate(106 120) scale(1.16 ${1.16 / Math.sqrt(3)})">
          ${parts[0].lower}${parts[1].lower}${loop.rear}${parts[0].upper}${parts[1].upper}${loop.front}
        </g>`;
      }
      views.forEach(name => root.querySelector(`[data-${name}]`).setAttribute('aria-pressed', view === name));
      cover.hidden = view !== 'iso';
      presets.forEach(button => button.setAttribute('aria-pressed', slider.value === button.dataset.value));
      rotors = model.querySelectorAll('[data-rotor]');
      treads = model.querySelectorAll('[data-offset]');
      model.querySelectorAll('[data-cone]').forEach(part => part.style.display = covered ? '' : 'none');
      cover.textContent = covered ? 'Hide upper cones' : 'Show upper cones';
      paint();

      const speed = (rpm * a / b).toFixed(1);
      const ratio = (b / a).toFixed(2);
      root.querySelector('[data-speed]').textContent = 'Output · ' + speed + ' rpm';
      root.querySelector('output').value = ratio + ':1';
      slider.setAttribute('aria-valuetext', `${ratio} to 1, output ${speed} rpm`);
      const state = view === 'zoom'
        ? 'The green edges show where the cones grip the belt. Friction carries it around with the pulley. The closer the cones get, the farther the belt rides from the shaft.'
        : a === b ? 'The belt runs at the same radius on both pulleys. The shafts turn together.'
        : a < b ? 'The engine pulls a short length of belt per turn. The larger circle on the output needs more belt for one turn, so it turns slower.'
        : 'The engine pulls more belt per turn. The smaller circle on the output needs less belt for one turn, so it turns faster.';
      const readout = root.querySelector('.w-readout');
      if (readout.textContent !== state) readout.textContent = state;
    }

    function tick(now) {
      if (!root.isConnected) return;
      const dt = Math.min((now - last) / 1000, 0.1);
      last = now;
      const step = dt * rpm * 2 * Math.PI * radii[0] / 60;
      travel = (travel + step) % length;
      radii.forEach((r, i) => angles[i] = (angles[i] + step / r * 180 / Math.PI) % 360);
      paint();
      frame = requestAnimationFrame(tick);
    }

    presets.forEach(button => button.addEventListener('click', () => {
      slider.value = button.dataset.value;
      draw();
    }));
    views.forEach(name => root.querySelector(`[data-${name}]`).addEventListener('click', () => {
      view = name;
      draw();
    }));
    slider.addEventListener('input', draw);
    cover.addEventListener('click', () => { covered = !covered; draw(); });
    draw();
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

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['belt-cvt'] = make;
})();
