// One chainring and four example rear sprockets. The rear sprocket and wheel turn together while pedalling.
(function () {
  'use strict';

  var FRONT_TEETH = 32;
  var RADIUS_PER_TOOTH = 2.8;
  var FRONT_X = 471;
  var REAR_X = 152;
  var AXLE_Y = 215;
  var SPROCKETS = [
    { teeth: 12, use: 'Fast riding. Each pedal turn takes you farther.' },
    { teeth: 16, use: 'Cruising on level ground.' },
    { teeth: 24, use: 'Gentle climb or pulling away.' },
    { teeth: 36, use: 'Steep climb. Easier to pedal against a load.' }
  ];
  var widgetCount = 0;

  function sprocket(teeth, x) {
    var radius = teeth * RADIUS_PER_TOOTH;
    var holes = '';
    for (var i = 0; i < 5; i++) {
      holes += `<circle transform="rotate(${72 * i})" cy="${-radius * .59}" r="${Math.min(radius * .23, radius * .41 - 11)}" fill="var(--fine-paper)"/>`;
    }
    return `<g transform="translate(${x} ${AXLE_Y})">
      <circle r="${radius - 3}" fill="var(--fine-edge)"/>
      <circle r="${radius - 8}" fill="var(--fine-face)" stroke-width="var(--fine-seam)"/>
      ${holes}
      <circle r="11" fill="var(--fine-edge)"/>
      <circle r="5" fill="var(--fine-ink)"/>
    </g>`;
  }

  function turns(count) {
    var marks = '';
    for (var i = 0; i < Math.ceil(count); i++) {
      var fraction = Math.min(1, count - i);
      marks += `<g transform="translate(${(i - (Math.ceil(count) - 1) / 2) * 58} 0)">
        <circle r="21" stroke="var(--fine-edge)" stroke-width="4"/>
        <circle r="21" pathLength="1" stroke-dasharray="${fraction} 1" transform="rotate(-90)" stroke-width="5"/>
        <path transform="rotate(${fraction * 360})" d="M-8 -28L1 -21L-8 -14" stroke-width="4" stroke="var(--fine-accent)"/>
      </g>`;
    }
    return marks;
  }

  function chainPath(rearTeeth) {
    var frontRadius = FRONT_TEETH * RADIUS_PER_TOOTH;
    var rearRadius = rearTeeth * RADIUS_PER_TOOTH;
    // The top and bottom spans share a tangent with the pitch circle of each sprocket.
    var normalX = (rearRadius - frontRadius) / (FRONT_X - REAR_X);
    var normalY = Math.sqrt(1 - normalX * normalX);
    var frontX = FRONT_X + frontRadius * normalX;
    var rearX = REAR_X + rearRadius * normalX;
    var frontY = frontRadius * normalY;
    var rearY = rearRadius * normalY;
    var frontLongArc = frontRadius > rearRadius ? 1 : 0;
    var rearLongArc = rearRadius > frontRadius ? 1 : 0;
    return `M${frontX} ${AXLE_Y - frontY} L${rearX} ${AXLE_Y - rearY}
      A${rearRadius} ${rearRadius} 0 ${rearLongArc} 0 ${rearX} ${AXLE_Y + rearY}
      L${frontX} ${AXLE_Y + frontY}
      A${frontRadius} ${frontRadius} 0 ${frontLongArc} 0 ${frontX} ${AXLE_Y - frontY} Z`;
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
      <svg viewBox="0 0 640 500" aria-hidden="true" focusable="false" class="bike-drive">
        <g fill="none" stroke="var(--fine-ink)" stroke-width="var(--fine-outline)" stroke-linejoin="round" stroke-linecap="round">
          <g transform="translate(${REAR_X} ${AXLE_Y})">
            <circle r="137" fill="var(--fine-edge)"/>
            <circle r="125" fill="var(--fine-paper)"/>
            <circle r="119"/>
            <path stroke-width="var(--fine-seam)" d="M-119 0H119M0 -119V119M-103 -59.5L103 59.5M-103 59.5L103 -59.5M-59.5 -103L59.5 103M-59.5 103L59.5 -103"/>
          </g>
          <path d="M152 210L471 204V226L152 220Z" fill="#c5e1ec"/>
          ${sprocket(FRONT_TEETH, FRONT_X)}
          <g data-rear></g>
          <g stroke-width="11">
            <path id="${id}-chain" data-chain/>
            <use href="#${id}-chain" stroke="var(--fine-face)" stroke-width="6"/>
            <use href="#${id}-chain" stroke-width="4" stroke-dasharray=".1 ${2 * Math.PI * RADIUS_PER_TOOTH - .1}"/>
          </g>
          <path d="M461 225Q451 211 470 201L568 156Q584 154 580 170L482 227Q472 233 461 225Z" fill="#f8d8bc"/>
          <circle cx="471" cy="215" r="7" fill="var(--fine-face)"/>
          <rect x="548" y="155" width="64" height="18" rx="4" fill="var(--fine-edge)"/>
          <path d="M558 161H601M558 167H601" stroke-width="var(--fine-seam)"/>
          <path d="M317 97H393M378 86L393 97L378 108" stroke-width="5" stroke="var(--fine-accent)"/>
          <path d="M24 368H616" stroke="var(--fine-edge)"/>
          <g transform="translate(152 410)" data-turns></g>
          <g transform="translate(471 410)">${turns(1)}</g>
        </g>
        <g fill="var(--fine-ink)" font-size="32" font-weight="600" text-anchor="middle">
          <text x="152" y="49" data-rear-label></text>
          <text x="471" y="49">Front · ${FRONT_TEETH}</text>
          <text x="152" y="474" data-wheel></text>
          <text x="471" y="474">1 pedal turn</text>
        </g>
      </svg>
      <div class="bike-result" role="status">
        ${SPROCKETS.map(function (gear) {
          var turnsPerPedal = FRONT_TEETH / gear.teeth;
          var rounded = Math.round(turnsPerPedal * 100) / 100;
          var equals = rounded === turnsPerPedal ? '=' : '≈';
          return `<div aria-hidden="true"><strong>${FRONT_TEETH} ÷ ${gear.teeth} ${equals} ${rounded} wheel turns per pedal turn.</strong> ${gear.use}</div>`;
        }).join('')}
      </div>`;

    var slider = root.querySelector('input');
    var teeth = root.querySelector('[data-teeth]');
    var rear = root.querySelector('[data-rear]');
    var rearLabel = root.querySelector('[data-rear-label]');
    var chain = root.querySelector('[data-chain]');
    var results = root.querySelectorAll('.bike-result > div');

    function update() {
      var gear = SPROCKETS[slider.valueAsNumber];
      var wheelTurns = FRONT_TEETH / gear.teeth;
      var roundedTurns = Math.round(wheelTurns * 100) / 100;
      var teethLabel = gear.teeth + ' teeth';
      slider.setAttribute('aria-valuetext', teethLabel);
      teeth.textContent = teethLabel;
      rear.innerHTML = sprocket(gear.teeth, REAR_X);
      rearLabel.textContent = `Rear · ${gear.teeth}`;
      root.querySelector('[data-turns]').innerHTML = turns(wheelTurns);
      root.querySelector('[data-wheel]').textContent = `${roundedTurns} wheel turns`;
      chain.setAttribute('d', chainPath(gear.teeth));
      results.forEach(function (result, index) {
        result.setAttribute('aria-hidden', index !== slider.valueAsNumber);
      });
    }

    slider.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['bicycle-gears'] = make;
})();
