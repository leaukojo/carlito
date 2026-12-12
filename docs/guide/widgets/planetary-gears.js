// Ideal simple planetary gear set with illustrative tooth counts. No simulator values.
(function () {
  'use strict';

  const SUN_TEETH = 30;
  const RING_TEETH = 90;
  const PLANET_TEETH = (RING_TEETH - SUN_TEETH) / 2;
  const RADIUS_PER_TOOTH = 1.08;
  const PLANET_ORBIT = (SUN_TEETH + PLANET_TEETH) * RADIUS_PER_TOOTH;
  const LOW_RATIO = 1 + RING_TEETH / SUN_TEETH;
  const REVERSE_RATIO = -RING_TEETH / SUN_TEETH;
  const MODES = {
    low: {
      carrier: 1 / LOW_RATIO, ring: 0,
      sunLabel: 'Input ↻', carrierLabel: 'Output ↻', ringLabel: 'Held by brake',
      result: 'Low gear, 4:1. The planets walk around the fixed ring. The carrier turns once for every four turns of the sun.'
    },
    direct: {
      carrier: 1, ring: 1,
      sunLabel: 'Input ↻', carrierLabel: 'Output ↻', ringLabel: 'Locked to sun ↻',
      result: 'Direct drive, 1:1. A clutch joins the sun and ring. The planets ride with the carrier without spinning on their pins.'
    },
    reverse: {
      carrier: 0, ring: 1 / REVERSE_RATIO,
      sunLabel: 'Input ↻', carrierLabel: 'Held by brake', ringLabel: 'Output ↺',
      result: 'Reverse, −3:1. The planets spin on fixed pins. The ring turns backwards once for every three turns of the sun.'
    }
  };
  const PLANET_POSITIONS = [0, 120, 240];
  let nextId = 0;

  function teeth(count, inner) {
    const radius = count * RADIUS_PER_TOOTH;
    const profile = [[-0.5, -1], [-0.27, -1], [-0.16, 1], [0.16, 1], [0.27, -1]];
    const points = [];
    for (let tooth = 0; tooth < count; tooth++) {
      profile.forEach(function ([offset, height]) {
        const angle = (tooth + offset) * 2 * Math.PI / count;
        const r = radius + height * (inner ? -2.2 : 2.2);
        points.push((r * Math.cos(angle)).toFixed(2) + ' ' + (r * Math.sin(angle)).toFixed(2));
      });
    }
    return 'M' + points.join('L') + 'Z';
  }

  function parts(id) {
    const ringOutside = RING_TEETH * RADIUS_PER_TOOTH + 10;
    return `
      <defs>
        <g id="${id}-ring" stroke="var(--fig-muted)">
          <path d="M${-ringOutside} 0a${ringOutside} ${ringOutside} 0 1 0 ${2 * ringOutside} 0a${ringOutside} ${ringOutside} 0 1 0 ${-2 * ringOutside} 0Z${teeth(RING_TEETH, true)}"
            fill="var(--fig-fill)" fill-rule="evenodd" stroke-width="1.4"/>
          <path d="M${ringOutside - 5} -4v8m-${2 * (ringOutside - 5)} -8v8" stroke-width="2.4" stroke-linecap="round"/>
        </g>
        <g id="${id}-carrier" fill="none" stroke="var(--fig-blue)">
          ${PLANET_POSITIONS.map(function (angle) {
            return `<g transform="rotate(${angle})">
              <path d="M10 0H${PLANET_ORBIT}" stroke-width="6" stroke-linecap="round"/>
              <circle cx="${PLANET_ORBIT}" r="5.5" fill="var(--fig-blue)" stroke="var(--fig-fill)" stroke-width="1"/>
            </g>`;
          }).join('')}
          <circle r="10" stroke-width="3"/>
        </g>
        <g id="${id}-sun" stroke="var(--fig-orange)" stroke-width="1.5">
          <path d="${teeth(SUN_TEETH, false)}" fill="var(--fig-fill)"/>
          <circle r="24" fill="var(--fig-orange)" fill-opacity=".14"/>
          <path d="M0 0V-20" stroke-width="2.7" stroke-linecap="round"/>
          <circle r="4" fill="var(--fig-orange)"/>
        </g>
        <g id="${id}-planet" stroke="var(--fig-green)" stroke-width="1.5">
          <path d="${teeth(PLANET_TEETH, false)}" fill="var(--fig-fill)"/>
          <circle r="24" fill="var(--fig-green)" fill-opacity=".12"/>
          <path d="M0 0V-20" stroke-width="2.7" stroke-linecap="round"/>
        </g>
      </defs>`;
  }

  function gearLayer(id, rear) {
    return `
      <g data-gear-layer ${rear ? 'data-rear opacity=".54"' : ''}>
        <g data-ring><use href="#${id}-ring"/></g>
        <g data-sun><use href="#${id}-sun"/></g>
        <g data-orbit>
          ${PLANET_POSITIONS.map(function (angle) {
            return `<g transform="rotate(${angle}) translate(${PLANET_ORBIT} 0)">
              <g data-planet><use href="#${id}-planet"/></g>
            </g>`;
          }).join('')}
        </g>
        <g data-carrier><use href="#${id}-carrier" opacity=".78"/></g>
      </g>`;
  }

  function make(root) {
    const id = 'planetary-gears-' + (++nextId);
    root.innerHTML = `
      <svg viewBox="0 0 420 234" aria-hidden="true" focusable="false">
        ${parts(id)}
        <rect width="420" height="234" rx="14" fill="var(--fig-fill)"/>
        ${gearLayer(id, true)}
        ${gearLayer(id, false)}
        <g font-family="system-ui, sans-serif" font-size="16">
          <g fill="var(--fig-ink)" font-weight="650">
            <circle cx="265" cy="40" r="4" fill="var(--fig-orange)"/>
            <text x="278" y="45">Sun gear</text>
            <circle cx="265" cy="91" r="4" fill="var(--fig-blue)"/>
            <text x="278" y="96">Carrier</text>
            <circle cx="265" cy="142" r="4" fill="var(--fig-muted)"/>
            <text x="278" y="147">Ring gear</text>
            <circle cx="265" cy="193" r="4" fill="var(--fig-green)"/>
            <text x="278" y="198">Planet gears</text>
          </g>
          <g fill="var(--fig-muted)" font-size="15">
            <text x="278" y="64" data-sun-label></text>
            <text x="278" y="115" data-carrier-label></text>
            <text x="278" y="166" data-ring-label></text>
            <text x="278" y="217">On carrier pins</text>
          </g>
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}-mode">Gear</label>
        <select id="${id}-mode">
          <option value="low">Low gear</option>
          <option value="direct">Direct drive</option>
          <option value="reverse">Reverse</option>
        </select>
        <span></span>
        <label for="${id}-view">View</label>
        <select id="${id}-view">
          <option value="front">Face-on</option>
          <option value="iso">Isometric</option>
        </select>
      </div>
      <div class="coupling-controls" style="margin-top: .65rem">
        <button type="button" data-toggle>Play rotation</button>
      </div>
      <div class="w-readout" aria-live="polite"></div>`;

    const modeControl = root.querySelector('#' + id + '-mode');
    const viewControl = root.querySelector('#' + id + '-view');
    const toggle = root.querySelector('[data-toggle]');
    const status = root.querySelector('.w-readout');
    const sunLabel = root.querySelector('[data-sun-label]');
    const carrierLabel = root.querySelector('[data-carrier-label]');
    const ringLabel = root.querySelector('[data-ring-label]');
    const layers = Array.from(root.querySelectorAll('[data-gear-layer]'), function (layer) {
      return {
        group: layer,
        rear: layer.hasAttribute('data-rear'),
        carrier: layer.querySelector('[data-carrier]'),
        ring: layer.querySelector('[data-ring]'),
        sun: layer.querySelector('[data-sun]'),
        orbit: layer.querySelector('[data-orbit]'),
        planets: layer.querySelectorAll('[data-planet]')
      };
    });
    let mode = MODES.low;
    let angle = 0;
    let lastFrame;
    let frame = null;
    let playing = false;
    let visible = !('IntersectionObserver' in window);

    function renderRotation() {
      const carrierAngle = angle * mode.carrier;
      // At the external mesh, the planet counter-rotates relative to the carrier.
      const planetSpin = 180 / PLANET_TEETH - (angle - carrierAngle) * SUN_TEETH / PLANET_TEETH;
      layers.forEach(function (layer) {
        layer.sun.setAttribute('transform', 'rotate(' + angle + ')');
        layer.ring.setAttribute('transform', 'rotate(' + angle * mode.ring + ')');
        layer.carrier.setAttribute('transform', 'rotate(' + carrierAngle + ')');
        layer.orbit.setAttribute('transform', 'rotate(' + carrierAngle + ')');
        layer.planets.forEach(function (planet) {
          planet.setAttribute('transform', 'rotate(' + planetSpin + ')');
        });
      });
    }

    function renderView() {
      const isometric = viewControl.value === 'iso';
      layers.forEach(function (layer) {
        layer.group.style.display = !isometric && layer.rear ? 'none' : '';
        const y = layer.rear ? 125 : 110;
        const view = isometric ? `matrix(.74 .427 -.74 .427 129 ${y})` : 'translate(129 117)';
        layer.group.setAttribute('transform', view);
      });
    }

    function selectMode() {
      mode = MODES[modeControl.value];
      angle = 0;
      sunLabel.textContent = mode.sunLabel;
      carrierLabel.textContent = mode.carrierLabel;
      ringLabel.textContent = mode.ringLabel;
      status.textContent = mode.result;
      renderRotation();
    }

    function step(now) {
      if (!root.isConnected) {
        frame = null;
        return;
      }
      const seconds = Math.max(0, Math.min((now - lastFrame) / 1000, 0.05));
      lastFrame = now;
      // Twelve sun turns bring all three modes back to their starting angles.
      angle = (angle + 90 * seconds) % 4320;
      renderRotation();
      frame = requestAnimationFrame(step);
    }

    function syncAnimation() {
      if (playing && visible) {
        if (frame !== null) return;
        lastFrame = performance.now();
        frame = requestAnimationFrame(step);
      } else if (frame !== null) {
        cancelAnimationFrame(frame);
        frame = null;
      }
    }

    toggle.addEventListener('click', function () {
      playing = !playing;
      toggle.textContent = playing ? 'Pause rotation' : 'Play rotation';
      syncAnimation();
    });
    if ('IntersectionObserver' in window) {
      const observer = new IntersectionObserver(function (entries) {
        if (!root.isConnected) {
          observer.disconnect();
          return;
        }
        visible = entries[entries.length - 1].isIntersecting;
        syncAnimation();
      });
      observer.observe(root.querySelector('svg'));
    }
    modeControl.addEventListener('change', selectMode);
    viewControl.addEventListener('change', renderView);
    renderView();
    selectMode();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['planetary-gears'] = make;
})();
