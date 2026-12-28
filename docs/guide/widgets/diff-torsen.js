// Side view of one gear. Show the force in the tangent plane at the
// contact, omitting the radial force and the mating gear for clarity.
(function () {
  'use strict';

  function make(root) {
    root.innerHTML = `
      <div class="hst-controls">
        <div role="group" aria-label="Tooth shape and load">
          <button type="button">Straight teeth</button>
          <button type="button">Angled teeth</button>
          <button type="button">More torque</button>
        </div>
      </div>
      <svg viewBox="0 0 480 260" role="img" fill="currentColor" font-size="27" text-anchor="middle">
        <title>Push on a gear tooth and contact with the carrier</title>
        <defs>
          <clipPath id="torsen-face"><rect x="90" y="65" width="244" height="184" rx="5"/></clipPath>
          <linearGradient id="torsen-shade" x2="0" y2="1">
            <stop stop-color="#0a223d" stop-opacity=".65"/>
            <stop offset=".23" stop-color="#a8daff" stop-opacity=".25"/>
            <stop offset=".5" stop-color="#0a223d" stop-opacity="0"/>
            <stop offset="1" stop-color="#0a223d" stop-opacity=".75"/>
          </linearGradient>
        </defs>
        <text x="210" y="28">Side gear</text>
        <text x="404" y="28">Carrier</text>
        <path d="M210 35v23 M404 35v19h-44v10" stroke="var(--muted)" fill="none"/>
        <rect x="25" y="139" width="429" height="36" rx="4" fill="#3189d5"/>
        <path d="M448 73H350v55 M448 241H350v-55" fill="none" stroke="#97aabd" stroke-width="32"/>
        <g clip-path="url(#torsen-face)">
          <rect x="90" y="65" width="244" height="184" fill="#113b64"/>
          <g data-teeth stroke="#3189d5" stroke-width="24"></g>
          <rect x="90" y="65" width="244" height="184" fill="url(#torsen-shade)"/>
        </g>
        <path data-contact d="M334 69v59 M334 186v59" stroke="var(--fig-orange)"/>
        <g transform="translate(208 177)" data-force></g>

      </svg>
      <div data-key></div>
      <div class="w-readout" aria-live="polite"><span></span></div>`;

    const buttons = root.querySelectorAll('button');
    const teeth = root.querySelector('[data-teeth]');
    for (let row = -7; row <= 7; row++) {
      teeth.insertAdjacentHTML('beforeend', `<path d="M-40 ${177 + row * 37}H460"/>`);
    }
    function show(index) {
      buttons.forEach((button, i) => button.setAttribute('aria-pressed', i === index));
      const angled = index > 0;
      const load = index === 2 ? 1.7 : 1;
      // Keep the white force perpendicular to the tooth. The horizontal
      // component is the axial thrust, proportional to the turning force.
      const slope = angled ? .75 : 0;
      const angle = Math.atan(slope) * 180 / Math.PI;
      teeth.setAttribute('transform', `rotate(${angle} 208 177)`);
      const up = 56 * load, across = up * slope;
      const length = Math.hypot(up, across);
      root.querySelector('[data-force]').innerHTML = `
        ${angled ? `
          <path d="M${across} 0V${-up}" stroke="white" stroke-width="2" stroke-dasharray="5 4"/>
          <path d="M0 -4H${across-13}v-6L${across} 0l-13 10v-6H0Z" fill="#ffad42" stroke="#43290b"/>` : ''}
        <path transform="rotate(${angle})" fill="white" stroke="#14314d" stroke-width="1.5"
          d="M-5 0V${16-length}h-7L0 ${-length}l12 16h-7V0Z"/>
        <circle r="6" fill="white" stroke="#14314d" stroke-width="2"/>`;
      root.querySelector('[data-contact]').setAttribute('stroke-width', angled ? 5 * load : 0);
      root.querySelector('[data-key]').textContent = angled
        ? 'White = tooth push     ·     Orange = sideways push'
        : 'White = tooth push';
      const captions = [
        'With straight teeth, the push turns the gear without pressing it sideways against the carrier.',
        'The push is at right angles to the tooth. Tilt the tooth and part of the push now presses the gear against the grey carrier.',
        'More drive torque means a harder push at the teeth. The gear presses harder against the carrier, so friction can resist more torque.'
      ];
      const caption = root.querySelector('.w-readout');
      caption.dataset.reserve = captions[2];
      caption.firstChild.textContent = captions[index];
    }
    buttons.forEach((button, i) => button.onclick = () => show(i));
    show(0);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-torsen'] = make;
})();
