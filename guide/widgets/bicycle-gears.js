// One chainring and four example rear sprockets. The rear sprocket and wheel turn together while pedalling.
(function () {
  'use strict';

  var FRONT_TEETH = 32;
  var RADIUS_PER_TOOTH = 1.12;
  var FRONT_X = 77;
  var REAR_X = 264;
  var AXLE_Y = 76;
  var SPROCKETS = [
    { teeth: 12, use: 'Fast riding. Each pedal turn takes you farther.' },
    { teeth: 16, use: 'Cruising on level ground.' },
    { teeth: 24, use: 'Gentle climb or pulling away.' },
    { teeth: 36, use: 'Steep climb. Easier to pedal against a load.' }
  ];
  var widgetCount = 0;

  function sprocket(teeth, x) {
    var radius = teeth * RADIUS_PER_TOOTH;
    var toothRadius = radius - 1.5;
    var pitch = 2 * Math.PI * toothRadius / teeth;
    return `<g transform="translate(${x} ${AXLE_Y})" stroke="var(--fig-blue)">
      <circle r="${radius - 3}" fill="var(--bg)" stroke-width="1.6"/>
      <circle r="${toothRadius}" fill="none" stroke-width="3" stroke-dasharray="${pitch * 0.45} ${pitch * 0.55}"/>
      <circle r="4" fill="var(--fig-ink)" stroke="none"/>
    </g>`;
  }

  function chainPath(rearTeeth) {
    var frontRadius = FRONT_TEETH * RADIUS_PER_TOOTH;
    var rearRadius = rearTeeth * RADIUS_PER_TOOTH;
    // The top and bottom spans share a tangent with the pitch circle of each sprocket.
    var normalX = (frontRadius - rearRadius) / (REAR_X - FRONT_X);
    var normalY = Math.sqrt(1 - normalX * normalX);
    var frontX = FRONT_X + frontRadius * normalX;
    var rearX = REAR_X + rearRadius * normalX;
    var frontY = frontRadius * normalY;
    var rearY = rearRadius * normalY;
    var frontLongArc = frontRadius > rearRadius ? 1 : 0;
    var rearLongArc = rearRadius > frontRadius ? 1 : 0;
    return `M${frontX} ${AXLE_Y - frontY} L${rearX} ${AXLE_Y - rearY}
      A${rearRadius} ${rearRadius} 0 ${rearLongArc} 1 ${rearX} ${AXLE_Y + rearY}
      L${frontX} ${AXLE_Y + frontY}
      A${frontRadius} ${frontRadius} 0 ${frontLongArc} 1 ${frontX} ${AXLE_Y - frontY} Z`;
  }

  function make(root) {
    var id = 'bicycle-gears-' + ++widgetCount;
    var defaultIndex = SPROCKETS.findIndex(function (gear) { return gear.teeth === 16; });
    root.innerHTML = `
      <div class="w-controls bicycle-gears-controls">
        <label for="${id}">Rear sprocket</label>
        <input id="${id}" type="range" min="0" max="${SPROCKETS.length - 1}" step="1" value="${defaultIndex}" list="${id}-stops">
        <datalist id="${id}-stops">
          ${SPROCKETS.map(function (_, i) { return `<option value="${i}"></option>`; }).join('')}
        </datalist>
        <output for="${id}" aria-live="off" data-teeth></output>
      </div>
      <svg viewBox="0 0 344 163" aria-hidden="true" focusable="false" style="max-width:32rem; margin:0.65rem auto 0">
        <rect width="344" height="163" rx="8" fill="var(--fig-fill)"/>
        <g transform="translate(${REAR_X} ${AXLE_Y})" fill="none" stroke="var(--fig-muted)">
          <circle r="54" stroke-width="2"/>
          <circle r="49"/>
          <path d="M-49 0H49M0 -49V49M-34.6 -34.6l69.2 69.2M34.6 -34.6l-69.2 69.2" opacity="0.45"/>
        </g>
        ${sprocket(FRONT_TEETH, FRONT_X)}
        <g data-rear></g>
        <path data-chain fill="none" stroke="var(--fig-orange)" stroke-width="3"/>
        <path d="M${FRONT_X} ${AXLE_Y}l-14 17h-7" fill="none" stroke="var(--fig-ink)" stroke-width="3" stroke-linecap="round"/>
        <g fill="var(--fig-ink)" font-size="13" text-anchor="middle">
          <text x="${FRONT_X}" y="149">Front (${FRONT_TEETH} teeth)</text>
          <text x="${REAR_X}" y="149" data-rear-label></text>
        </g>
      </svg>
      <div class="w-readout" role="status"><strong data-gear-ratio></strong> <span data-gear-use></span></div>`;

    var slider = root.querySelector('input');
    var teeth = root.querySelector('[data-teeth]');
    var rear = root.querySelector('[data-rear]');
    var rearLabel = root.querySelector('[data-rear-label]');
    var chain = root.querySelector('[data-chain]');
    var ratio = root.querySelector('[data-gear-ratio]');
    var use = root.querySelector('[data-gear-use]');

    function update() {
      var gear = SPROCKETS[slider.valueAsNumber];
      var wheelTurns = FRONT_TEETH / gear.teeth;
      var roundedTurns = Math.round(wheelTurns * 100) / 100;
      var equals = roundedTurns === wheelTurns ? '=' : '≈';
      var teethLabel = gear.teeth + ' teeth';
      slider.setAttribute('aria-valuetext', teethLabel);
      teeth.textContent = teethLabel;
      rear.innerHTML = sprocket(gear.teeth, REAR_X);
      rearLabel.textContent = `Rear (${teethLabel})`;
      chain.setAttribute('d', chainPath(gear.teeth));
      ratio.textContent = `${FRONT_TEETH} ÷ ${gear.teeth} ${equals} ${roundedTurns} wheel turns per pedal turn.`;
      use.textContent = gear.use;
    }

    slider.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['bicycle-gears'] = make;
})();
