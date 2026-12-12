// Illustrated pulley dimensions, with an open belt of constant length. No simulator data.
(function () {
  'use strict';

  const centreDistance = 174;
  const equalRadius = 40;
  const beltLength = 2 * centreDistance + 2 * Math.PI * equalRadius;
  const rimRadius = 62;
  const hubRadius = 17;
  const coneSlope = 0.25;
  const xProjection = Math.sqrt(3) / 2;
  const projection = `matrix(${xProjection} 0.5 ${-xProjection} 0.5 0 0)`;
  const cutX = rimRadius * Math.sqrt(2) * xProjection;
  const hubX = hubRadius * Math.sqrt(2) * xProjection;
  const coneRise = coneSlope * (rimRadius - hubRadius);
  let widgetCount = 0;

  function pulley(shaft, x) {
    const cx = 210 + x * xProjection;
    const cy = 121 + x * 0.5;
    return {
      lower: `<g transform="translate(${cx} ${cy})">
        <path d="M0 -44V49" stroke="var(--fig-muted)" stroke-width="9"/>
        <g data-${shaft}-lower fill="var(--fig-grid)" stroke="var(--fig-muted)" stroke-width="1.5">
          <g transform="${projection}"><circle r="${rimRadius}"/></g>
          <g transform="translate(0 ${-coneRise}) ${projection}">
            <circle r="${hubRadius}" fill="var(--fig-fill)"/>
          </g>
        </g>
      </g>`,
      upper: `<g transform="translate(${cx} ${cy})">
        <g data-${shaft}-upper fill="var(--fig-fill)" stroke="var(--fig-blue)" stroke-width="1.8">
          <g transform="${projection} rotate(-45)">
            <path d="M${-rimRadius} 0A${rimRadius} ${rimRadius} 0 0 1 ${rimRadius} 0Z"/>
          </g>
          <path d="M${-cutX} 0L${-hubX} ${coneRise}H${hubX}L${cutX} 0Z" fill="var(--fig-grid)"/>
        </g>
        <path d="M0 -43V-5" stroke="var(--fig-muted)" stroke-width="8" stroke-linecap="round"/>
        <circle cy="-43" r="4" fill="var(--fig-ink)"/>
      </g>`
    };
  }

  function beltPath(inputRadius, outputRadius) {
    // Each straight span is an external common tangent to the pulley contact circles.
    const normalX = (inputRadius - outputRadius) / centreDistance;
    const normalY = Math.sqrt(1 - normalX * normalX);
    const left = -centreDistance / 2 + inputRadius * normalX;
    const right = centreDistance / 2 + outputRadius * normalX;
    const leftHeight = inputRadius * normalY;
    const rightHeight = outputRadius * normalY;
    return `M${left} ${-leftHeight}L${right} ${-rightHeight}
      A${outputRadius} ${outputRadius} 0 ${Number(outputRadius > inputRadius)} 1 ${right} ${rightHeight}
      L${left} ${leftHeight}
      A${inputRadius} ${inputRadius} 0 ${Number(inputRadius > outputRadius)} 1 ${left} ${-leftHeight}Z`;
  }

  function make(root) {
    const id = 'belt-cvt-ratio-' + ++widgetCount;
    const input = pulley('input', -centreDistance / 2);
    const output = pulley('output', centreDistance / 2);
    root.innerHTML = `
      <svg viewBox="0 0 420 245" aria-hidden="true" focusable="false">
        ${input.lower}${output.lower}
        <g transform="translate(210 121) ${projection}" fill="none" stroke-linejoin="round">
          <path data-belt-shadow transform="translate(0 4)" stroke="var(--fig-ink)" stroke-width="10"/>
          <path data-belt stroke="var(--fig-orange)" stroke-width="8"/>
        </g>
        ${input.upper}${output.upper}
        <g font-family="system-ui, sans-serif" font-size="14" font-weight="600" fill="var(--fig-ink)">
          <text x="135" y="158" text-anchor="middle">Engine pulley</text>
          <text x="285" y="239" text-anchor="middle">Output pulley</text>
          <path d="M297 32h19" stroke="var(--fig-orange)" stroke-width="5" stroke-linecap="round"/>
          <text x="324" y="37">Belt</text>
        </g>
      </svg>
      <div class="w-controls">
        <label for="${id}">Low to high</label>
        <input id="${id}" type="range" min="0" max="100" value="0">
        <output for="${id}"></output>
      </div>
      <div class="w-readout" aria-live="polite"></div>`;

    const slider = root.querySelector('input');
    const ratio = root.querySelector('output');
    const readout = root.querySelector('.w-readout');
    const belt = root.querySelector('[data-belt]');
    const beltShadow = root.querySelector('[data-belt-shadow]');
    const pulleys = ['input', 'output'].map(function (shaft) {
      return {
        lower: root.querySelector(`[data-${shaft}-lower]`),
        upper: root.querySelector(`[data-${shaft}-upper]`)
      };
    });

    function draw() {
      const difference = 38 * (1 - 2 * Number(slider.value) / 100);
      const straightLength = Math.sqrt(centreDistance ** 2 - difference ** 2);
      const extraWrap = 2 * difference * Math.asin(difference / centreDistance);
      const sum = (beltLength - 2 * straightLength - extraWrap) / Math.PI;
      const radii = [(sum - difference) / 2, (sum + difference) / 2];
      pulleys.forEach(function (parts, index) {
        const gap = 11 + coneSlope * (rimRadius - radii[index]);
        parts.upper.setAttribute('transform', `translate(0 ${-gap})`);
        parts.lower.setAttribute('transform', `translate(0 ${gap})`);
      });
      const path = beltPath(radii[0], radii[1]);
      belt.setAttribute('d', path);
      beltShadow.setAttribute('d', path);

      ratio.value = `${(radii[1] / radii[0]).toFixed(2)}:1`;
      slider.setAttribute('aria-valuetext', `${ratio.value} input to output`);
      const state = difference > 0 ? 'The belt runs higher on the output pulley. The output turns slower than the engine.'
        : difference < 0 ? 'The belt runs higher on the engine pulley. The output turns faster than the engine.'
        : 'The belt runs at the same radius on both pulleys. The shafts turn at the same speed.';
      if (readout.textContent !== state) readout.textContent = state;
    }

    slider.addEventListener('input', draw);
    draw();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['belt-cvt'] = make;
})();
