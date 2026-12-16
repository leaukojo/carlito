// Section through the axle for the clutch and locking comparisons.
(function () {
  'use strict';

  function half(mirror, lock) {
    const wall = lock && mirror ? 'M240 95H120v63 M240 261H120v-63' : 'M240 95H85v53 M240 261H85v-53';
    return `
      <g transform="${mirror ? 'translate(480 0) scale(-1 1)' : ''}">
        <rect x="6" y="126" width="39" height="104" rx="10" fill="#374655" stroke="#8395a8"/>
        <path d="M16 136v84 M26 136v84 M36 136v84" stroke="#192a39" stroke-width="4"/>
        <path d="${wall}" fill="none" stroke="#97aabd" stroke-width="14"/>
        <path d="M45 178H181" stroke="#3189d5" stroke-width="18"/>
        <path d="M175 125l32 32v42l-32 32Z" fill="#3189d5"/>
        ${lock ? (mirror ? lockingRing() : '') : `<g data-plates>
          <path d="M123 95v61 M123 261v-61" stroke="#97aabd" stroke-width="16"/>
          <path d="M140 123v110" stroke="#3189d5" stroke-width="16"/>
          <path d="M131 123v33 M131 200v33" stroke="var(--fig-orange)" stroke-width="4"/>
        </g>`}
      </g>`;
  }

  function lockingRing() {
    return `
      <path d="M175 150h15 M175 206h15" stroke="var(--surface)" stroke-width="14"/>
      <g data-ring fill="#f07546" stroke="var(--bg)" stroke-width="2">
        <path d="M56 136h12v8h82v12H68v9H56Z M56 220h12v-8h82v-12H68v-9H56Z"/>
      </g>`;
  }

  function make(root) {
    const lock = root.hasAttribute('data-lock');
    root.innerHTML = `
      <div class="hst-controls">
        <div role="group" aria-label="Differential">
          <button type="button">Open</button>
          <button type="button">${lock ? 'Lock' : 'Add clutches'}</button>
        </div>
      </div>
      <svg viewBox="0 0 480 ${lock ? 289 : 361}" role="img" fill="currentColor" text-anchor="middle" font-size="20">
        <title>Left wheel at 90 rpm, carrier at 120 rpm, right wheel at 150 rpm.</title>
        <text x="76" y="23">${lock ? 'Left wheel' : 'Slower wheel'}</text>
        <text x="240" y="23">Carrier</text>
        <text x="404" y="23">${lock ? 'Right wheel' : 'Faster wheel'}</text>
        <g font-weight="700">
          <text data-left x="76" y="51">90 rpm</text>
          <text x="240" y="51">120 rpm</text>
          <text data-right x="404" y="51">150 rpm</text>
        </g>
        <path d="M26 63v53 M240 63v18 M454 63v53" stroke="var(--muted)" stroke-dasharray="4 4"/>
        ${half(false, lock)}${half(true, lock)}
        <path d="M240 102v152" stroke="#e49c33" stroke-width="12"/>
        <path d="M181 120h118l-32 32h-54Z M181 236h118l-32-32h-54Z" fill="#209d7d"/>
        <g data-torque transform="translate(108 0)"></g>
        <g data-torque transform="translate(372 0)"></g>
      </svg>
      <div aria-live="polite"></div>`;

    const buttons = root.querySelectorAll('button');
    const caption = root.querySelector('[aria-live]');
    function show(active) {
      buttons.forEach((button, i) => button.setAttribute('aria-pressed', Boolean(i) === active));
      if (lock) {
        root.querySelector('[data-ring]').setAttribute('transform', active ? 'translate(40 0)' : 'translate(0 0)');
        root.querySelector('[data-left]').textContent = active ? '120 rpm' : '90 rpm';
        root.querySelector('[data-right]').textContent = active ? '120 rpm' : '150 rpm';
        root.querySelector('title').textContent = active
          ? 'The pins engage the right side gear. Both wheels and the carrier turn at 120 rpm.'
          : 'The pins are clear of the side gear. The wheels turn at 90 and 150 rpm.';
        caption.textContent = active
          ? 'The orange pins hold the right side gear to the carrier. Both wheels now turn at 120 rpm.'
          : 'The orange pins stop short of the side gear. The wheels can turn at different speeds.';
        return;
      }
      const clutches = active;
      root.querySelectorAll('[data-plates]').forEach(pair => {
        pair.setAttribute('visibility', clutches ? 'visible' : 'hidden');
      });
      root.querySelectorAll('[data-torque]').forEach((label, i) => {
        const change = clutches ? (i ? ' − 75' : ' + 75') : '';
        const torque = clutches ? (i ? 100 : 250) : 175;
        label.innerHTML = `
          <text y="301">${clutches ? '175' : ''}<tspan fill="var(--fig-orange)">${change}</tspan></text>
          <text y="337" font-size="25" font-weight="700">${torque} N·m</text>`;
      });
      caption.textContent = clutches
        ? 'Where the plates touch (orange), friction pulls the slower wheel along and holds the faster wheel back. In this example one wheel gains 75 N·m and the other loses 75 N·m. The total is still 350 N·m.'
        : 'The carrier supplies 350 N·m. The green spider gears give each wheel 175 N·m, even though the wheels turn at different speeds.';
    }
    buttons[0].onclick = () => show(false);
    buttons[1].onclick = () => show(true);
    show(false);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-clutch'] = make;
})();
