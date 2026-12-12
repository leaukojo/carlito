// Open bevel differential in cutaway. Equal illustrative side and spider tooth counts
// make spider spin on its pin equal to the speed difference of a side gear from the carrier.
(function () {
  'use strict';

  const TEETH = 12;
  const CARRIER_RPM = 120;
  const MODES = {
    straight: {
      offset: 0,
      text: 'The ring gear turns the carrier. Its cross-pin carries the spider gears around the axle. Both side gears match the carrier speed, so the spiders stay still on the pin.'
    },
    turn: {
      offset: 30,
      text: 'As the left wheel slows, the spider gears spin on the pin as the carrier turns. The left side gear slows by exactly as much as the right one speeds up.'
    },
    held: {
      offset: CARRIER_RPM,
      text: 'With the left side gear held, the spider gears roll against it. The right side gear turns twice as fast as the carrier.'
    }
  };
  const TAU = 2 * Math.PI;
  let nextId = 0;

  function project([x, y, z]) {
    const depth = z * 0.84 - x * 0.54;
    return [
      (226 + x * 0.84 + z * 0.54).toFixed(1),
      (126 - y * 0.94 + depth * 0.34).toFixed(1)
    ].join(' ');
  }

  function line(a, b) {
    return 'M' + project(a) + 'L' + project(b);
  }

  function profile(point, phase, count) {
    const vertices = [];
    for (let tooth = 0; tooth < count; tooth++) {
      [[-.5, 0], [-.28, 0], [-.18, 3], [.18, 3], [.28, 0]].forEach(function ([offset, tip]) {
        vertices.push(project(point(phase + (tooth + offset) * TAU / count, tip)));
      });
    }
    return 'M' + vertices.join('L') + 'Z';
  }

  function sidePoint(x, radius, angle) {
    return [x, radius * Math.cos(angle), radius * Math.sin(angle)];
  }

  function spiderPoint(distance, radius, phase, angle) {
    const transverse = -radius * Math.sin(angle);
    return [
      radius * Math.cos(angle),
      distance * Math.cos(phase) - transverse * Math.sin(phase),
      distance * Math.sin(phase) + transverse * Math.cos(phase)
    ];
  }

  function gear(id, colour) {
    return `
      <g data-gear="${id}" fill="none" stroke="${colour}" stroke-linejoin="round">
        <path data-rim fill="var(--fig-fill)" stroke-width="1.5"/>
        <path data-flanks opacity=".62"/>
        <path data-face fill="${colour}" fill-opacity=".22" stroke-width="1.5"/>
        <path data-index stroke-width="3.5" stroke-linecap="round"/>
      </g>`;
  }

  function make(root) {
    const id = 'diff-open-' + (++nextId);
    root.innerHTML = `
      <svg viewBox="0 0 452 253" role="img" aria-label="Cutaway of an open differential. The input ring gear and carrier carry the spider gears on a cross-pin between two side gears. Each side gear drives a wheel shaft.">
        <rect width="452" height="253" rx="12" fill="var(--fig-fill)"/>
        <path d="${line([-137, 0, 0], [137, 0, 0])}" stroke="var(--fig-muted)" stroke-dasharray="3 4"/>
        <path data-ring fill="var(--fig-blue)" fill-opacity=".12" stroke="var(--fig-blue)" stroke-width="1.5" fill-rule="evenodd"/>
        <path data-ring-index fill="none" stroke="var(--fig-blue)" stroke-width="4" stroke-linecap="round"/>
        <path data-carrier fill="none" stroke="var(--fig-blue)" stroke-width="4" stroke-linecap="round" opacity=".68"/>
        <path d="${line([-132, 0, 0], [-43, 0, 0])}${line([43, 0, 0], [132, 0, 0])}"
          stroke="var(--fig-orange)" stroke-width="8" stroke-linecap="round"/>
        <g fill="var(--fig-fill)" stroke="var(--fig-orange)" stroke-width="1.5">
          <path d="${profile(a => sidePoint(-132, 11, a), 0, 18)}"/>
          <path d="${profile(a => sidePoint(132, 11, a), 0, 18)}"/>
          <path data-left-index stroke-width="2.5" stroke-linecap="round"/>
          <path data-right-index stroke-width="2.5" stroke-linecap="round"/>
        </g>
        <g data-gears>
          ${gear('left', 'var(--fig-orange)')}
          ${gear('right', 'var(--fig-orange)')}
          ${gear('spider-a', 'var(--fig-green)')}
          ${gear('spider-b', 'var(--fig-green)')}
        </g>
        <g fill="none" stroke="var(--fig-muted)" stroke-width="1.15">
          <path d="M111 37L${project(sidePoint(-55, 63, -.5))} M96 173L${project([-111, 0, 0])} M360 88L${project([111, 0, 0])}"/>
        </g>
        <g fill="var(--fig-ink)" font-size="16">
          <text x="19" y="32">Input ring gear</text>
          <text x="19" y="188">Left wheel shaft</text>
          <text x="433" y="82" text-anchor="end">Right wheel shaft</text>
        </g>
        <g font-size="15" fill="var(--fig-ink)">
          <circle cx="25" cy="227" r="4" fill="var(--fig-blue)"/>
          <text x="37" y="232">Carrier &amp; cross-pin</text>
          <circle cx="213" cy="227" r="4" fill="var(--fig-orange)"/>
          <text x="225" y="232">Side gears</text>
          <circle cx="333" cy="227" r="4" fill="var(--fig-green)"/>
          <text x="345" y="232">Spider gears</text>
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}-mode">Driving</label>
        <select id="${id}-mode">
          <option value="straight">Straight ahead</option>
          <option value="turn">Left turn</option>
          <option value="held">Left wheel held</option>
        </select>
        <span></span>
      </div>
      <div class="coupling-controls" style="margin-top: .65rem">
        <button type="button" data-play>Play rotation</button>
        <button type="button" data-step>Step rotation</button>
      </div>
      <div class="w-readout" aria-live="polite">
        <div data-speeds></div>
        <div data-result></div>
      </div>`;
    const svg = root.querySelector('svg');
    const control = root.querySelector('select');
    const play = root.querySelector('[data-play]');
    const layer = svg.querySelector('[data-gears]');
    const gears = Array.from(layer.children, function (group) {
      return {
        group,
        rim: group.querySelector('[data-rim]'),
        face: group.querySelector('[data-face]'),
        flanks: group.querySelector('[data-flanks]'),
        index: group.querySelector('[data-index]')
      };
    });
    const ring = svg.querySelector('[data-ring]');
    const ringIndex = svg.querySelector('[data-ring-index]');
    const casePath = svg.querySelector('[data-carrier]');
    const leftIndex = svg.querySelector('[data-left-index]');
    const rightIndex = svg.querySelector('[data-right-index]');
    const speeds = root.querySelector('[data-speeds]');
    const result = root.querySelector('[data-result]');
    let mode = MODES.straight;
    let carrier = 0;
    let relative = 0;
    let visible = !('IntersectionObserver' in window);
    let playing = false;
    let frame = null;
    let lastTime = 0;

    function drawGear(part, point, phase) {
      part.rim.setAttribute('d', profile((a, t) => point(39, 39 + t, a), phase, TEETH));
      part.face.setAttribute('d', profile((a, t) => point(22, 22 + t, a), phase, TEETH));
      const edges = [];
      for (let tooth = 0; tooth < TEETH; tooth++) {
        const a = phase + tooth * TAU / TEETH;
        edges.push(line(point(39, 42, a), point(22, 25, a)));
      }
      part.flanks.setAttribute('d', edges.join(''));
      part.index.setAttribute('d', line(point(39, 42, phase), point(22, 25, phase)));
    }

    function draw() {
      const shell = (angle, radius) => sidePoint(-55, radius, angle);
      ring.setAttribute('d', profile((a, t) => shell(a, 64 + t), carrier, 36) +
        profile(a => shell(a, 55), 0, 18));
      ringIndex.setAttribute('d', line(shell(carrier, 55), shell(carrier, 66)));
      const pin = a => sidePoint(0, 61, a);
      const brackets = [carrier, carrier + Math.PI].map(function (a) {
        return line(shell(a, 61), sidePoint(55, 61, a));
      });
      casePath.setAttribute('d', brackets.join('') + line(pin(carrier), pin(carrier + Math.PI)));

      const left = carrier - relative;
      const right = carrier + relative;
      drawGear(gears[0], (d, r, a) => sidePoint(-d, r, a), left);
      drawGear(gears[1], sidePoint, right);
      leftIndex.setAttribute('d', line([-132, 0, 0], sidePoint(-132, 8, left)));
      rightIndex.setAttribute('d', line([132, 0, 0], sidePoint(132, 8, right)));
      for (let i = 0; i < 2; i++) {
        const orbit = carrier + i * Math.PI;
        drawGear(gears[2 + i], (d, r, a) => spiderPoint(d, r, orbit, a), Math.PI / TEETH - relative);
      }
      // Put the far spider behind the side gears and the near spider in front.
      const nearIndex = (Math.sin(carrier) * .84 * .94 + Math.cos(carrier) * .34) > 0 ? 2 : 3;
      const far = gears[nearIndex === 2 ? 3 : 2].group;
      const near = gears[nearIndex].group;
      if (layer.firstElementChild !== far) layer.prepend(far);
      if (layer.lastElementChild !== near) layer.appendChild(near);
    }

    function advance(angle) {
      carrier = (carrier + angle) % TAU;
      relative = (relative + angle * mode.offset / CARRIER_RPM) % TAU;
      draw();
    }

    function tick(now) {
      frame = null;
      if (!root.isConnected) return;
      // Slow the drawing down so the motion is easy to follow.
      advance(Math.min((now - lastTime) / 1000, .05) * TAU / 5);
      lastTime = now;
      frame = requestAnimationFrame(tick);
    }

    function syncAnimation() {
      if (playing && visible && frame === null) {
        lastTime = performance.now();
        frame = requestAnimationFrame(tick);
      } else if ((!playing || !visible) && frame !== null) {
        cancelAnimationFrame(frame);
        frame = null;
      }
    }

    function selectMode() {
      mode = MODES[control.value];
      speeds.textContent = 'Left ' + (CARRIER_RPM - mode.offset) + ' rpm · Carrier ' + CARRIER_RPM +
        ' rpm · Right ' + (CARRIER_RPM + mode.offset) + ' rpm';
      result.textContent = mode.text;
    }

    play.addEventListener('click', function () {
      playing = !playing;
      play.textContent = playing ? 'Pause rotation' : 'Play rotation';
      syncAnimation();
    });
    root.querySelector('[data-step]').addEventListener('click', function () {
      advance(Math.PI / 6);
    });
    control.addEventListener('change', selectMode);
    if ('IntersectionObserver' in window) {
      const observer = new IntersectionObserver(function ([entry]) {
        if (!root.isConnected) {
          observer.disconnect();
          return;
        }
        visible = entry.isIntersecting;
        syncAnimation();
      });
      observer.observe(svg);
    }
    selectMode();
    draw();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-open'] = make;
})();
