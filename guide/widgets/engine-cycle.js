// Four-stroke petrol and diesel engines with an inline-four overview. Valve and injection timing are simplified.
(function () {
  'use strict';

  var strokes = [
    { name: 'Intake', colour: 'var(--fig-blue)',
      text: 'The piston moves down. The left valve opens and lets fresh air and fuel in.',
      dieselText: 'The piston moves down. The left valve opens and lets fresh air in.' },
    { name: 'Compression', colour: 'var(--fig-blue)',
      text: 'Both valves close. The piston moves up and squeezes the air and fuel into a small space.',
      dieselText: 'Both valves close. The rising piston squeezes the air, making it hot.' },
    { name: 'Power', colour: 'var(--fig-orange)',
      text: 'The spark plug lights the fuel. The hot gas pushes the piston down, and the rod pushes the crank around.',
      dieselText: 'The injector sprays fuel into the hot air, where it ignites. The hot gas pushes the piston down and turns the crankshaft.' },
    { name: 'Exhaust', colour: 'var(--fig-muted)', text: 'The gray shading shows exhaust gas still in the cylinder. The piston moves up and pushes it out through the open valve.' }
  ];

  // https://afdc.energy.gov/vehicles/how-do-diesel-cars-work
  var engineModes = {
    petrol: {
      name: 'Petrol', intake: 'Air and fuel in', ignition: 'Spark plug',
      parts: {
        inlet: 'Opens during intake. In this petrol example, fuel is mixed with the incoming air before it enters the cylinder.',
        ignition: 'Makes a spark that lights the air and fuel at the start of the power stroke.'
      }
    },
    diesel: {
      name: 'Diesel', intake: 'Air in', ignition: 'Fuel injector',
      parts: {
        inlet: 'Opens during intake to let air into the cylinder. The injector adds fuel later.',
        ignition: 'Sprays fuel into the hot, compressed air near the end of compression. The heat ignites the fuel.'
      }
    }
  };

  var partDescriptions = {
    outlet: 'Opens during the exhaust stroke so the rising piston can push burned gases out.',
    cylinder: 'The round chamber where fuel burns and the piston slides up and down.',
    piston: 'The hot gas pushes the piston down. A stroke is one trip of the piston, either up or down.',
    rod: 'Links the piston to a pin off centre on the crankshaft, like a bicycle pedal pushing on a crank.',
    crankshaft: 'The shaft that turns as the connecting rod pushes on the offset pin. It turns twice during one four-stroke cycle.',
    flywheel: 'A heavy disc attached to the crankshaft. It stores energy as it spins and helps keep the crankshaft turning between power strokes.'
  };

  // Cycle delays for cylinders 1 through 4 give firing order 1-3-4-2.
  var cylinderDelays = [0, 540, 180, 360];
  var cylinderPositions = [61, 160, 259, 358];
  var tooltipCount = 0;

  function phaseName(index) {
    return 'Phase ' + (index + 1) + ': ' + strokes[index].name;
  }

  function pistonHeight(angle) {
    var offset = 29 * Math.sin(angle);
    return 246 - 29 * Math.cos(angle) - Math.sqrt(104 * 104 - offset * offset);
  }

  function make(root) {
    root.innerHTML = `
      <div class="engine-mode-picker" role="group" aria-label="Engine type">
        <button type="button" data-engine-mode="petrol" aria-pressed="true">Petrol</button>
        <button type="button" data-engine-mode="diesel" aria-pressed="false">Diesel</button>
      </div>
      <div class="w-controls">
        <span>0°</span>
        <input type="range" min="0" max="720" value="0" aria-label="Crankshaft angle">
        <span>720°</span>
      </div>
      <div class="w-readout engine-readout">
        <div class="engine-stroke">
          ${strokes.map(function (stroke, index) {
            var heading = '<strong>' + phaseName(index) + '.</strong> ';
            return [stroke.text, stroke.dieselText].filter(Boolean).map(function (text) {
              return '<div aria-hidden="true">' + heading + text + '</div>';
            }).join('');
          }).join('')}
          <div role="status" aria-atomic="true"><strong data-stroke></strong> <span data-stroke-text></span></div>
        </div>
        <span class="engine-angle" aria-hidden="true"></span>
      </div>
      <div class="engine-cutaway">
      <svg class="engine-diagram" viewBox="0 0 420 324" role="group"
           aria-label="Petrol engine cutaway viewed along the crankshaft. The connecting rod links the piston to a pin that circles the centre of the flywheel.">
        <rect width="420" height="324" rx="12" fill="var(--fig-fill)"/>

        <g fill="var(--fig-grid)" stroke="var(--fig-ink)" stroke-width="2">
          <path data-engine-part="cylinder" d="M157 188V65h106v123h-10V79h-86v109z"/>
          <g data-engine-part="flywheel">
            <circle cx="210" cy="246" r="54"/>
            <circle cx="210" cy="246" r="47" fill="var(--fig-fill)"/>
          </g>
        </g>
        <rect data-gas x="168" y="80" width="84"/>

        <g fill="none" stroke="var(--fig-ink)" stroke-width="3" stroke-linecap="round">
          <path data-inlet data-engine-part="inlet" d="m179 52 10 26m-8 2 16-5"/>
          <path data-outlet data-engine-part="outlet" d="m241 52-10 26m-8-3 16 5"/>
          <g data-engine-part="ignition">
            <g data-spark-plug stroke="var(--fig-orange)" stroke-width="2">
              <path d="M210 47v4m-5 0h10v10h-10Z" fill="var(--fig-fill)"/>
              <path d="M202 61h16v6h-16Z" fill="var(--fig-orange)"/>
              <path d="M206 67h8v9h-8Z" fill="var(--fig-fill)"/>
              <path d="M210 76v4"/>
            </g>
            <path data-injector d="M206 49h8v20l-4 9-4-9Z" fill="var(--fig-grid)"/>
          </g>
        </g>
        <path data-spark data-engine-part="ignition" d="m212 82-8 11h5l-2 8 9-12h-6z" fill="var(--fig-orange)"/>
        <path data-fuel-spray data-engine-part="ignition" d="M209 81l-8 12m9-12v13m1-13 8 12"
              fill="none" stroke="var(--fig-blue)" stroke-width="2" stroke-dasharray="2 3"/>
        <g stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" font-size="14" font-weight="650">
          <g data-intake-flow>
            <path d="M137 55q24 0 42 35m-8-3 8 3 1-8" fill="none" stroke="var(--fig-blue)"/>
            <text data-intake-label x="132" y="60" text-anchor="end" fill="var(--fig-blue)">Air and fuel in</text>
          </g>
          <g data-exhaust-flow>
            <path d="M240 90q17-35 43-35m-6-5 6 5-6 5" fill="none" stroke="var(--fig-muted)"/>
            <text x="289" y="60" fill="var(--fig-muted)">Exhaust gas out</text>
          </g>
        </g>

        <g data-crank data-engine-part="crankshaft">
          <path d="M210 246v-29" stroke="var(--fig-blue)" stroke-width="13" stroke-linecap="round"/>
          <path d="M210 286v8" stroke="var(--fig-blue)" stroke-width="4" stroke-linecap="round"/>
        </g>
        <circle data-engine-part="crankshaft" cx="210" cy="246" r="6" fill="var(--fig-ink)"/>
        <g data-engine-part="rod">
          <path data-rod stroke="var(--fig-ink)" stroke-width="10" stroke-linecap="round"/>
          <path data-rod stroke="var(--fig-grid)" stroke-width="6" stroke-linecap="round"/>
        </g>
        <circle data-pin data-engine-part="crankshaft" r="5" fill="var(--fig-blue)"/>

        <g data-piston data-engine-part="piston" fill="var(--fig-grid)" stroke="var(--fig-ink)" stroke-width="2">
          <path d="M169-15h82v21h-17l-13 9h-22l-13-9h-17z"/>
          <path d="M169-9h82"/>
          <circle cx="210" cy="0" r="4"/>
        </g>
        <path data-direction fill="none" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>

        <g fill="none" stroke="var(--fig-muted)" stroke-width="1.2" pointer-events="none">
          <path d="M103 40h57l18 17m139-17h-57l-18 17M210 34v12M94 100h63"/>
          <path data-piston-label/>
          <path data-rod-label/>
          <path d="M94 270h52l59-22m55 21 21 15h19"/>
        </g>
        <g class="engine-part-labels" fill="var(--fig-ink)" font-size="16" font-weight="600">
          <text data-engine-part="inlet" role="button" tabindex="0" x="22" y="44">Inlet valve</text>
          <text data-engine-part="ignition" role="button" tabindex="0" x="210" y="28" text-anchor="middle">Spark plug</text>
          <text data-engine-part="outlet" role="button" tabindex="0" x="322" y="44">Outlet valve</text>
          <text data-engine-part="cylinder" role="button" tabindex="0" x="22" y="105">Cylinder</text>
          <text data-engine-part="piston" role="button" tabindex="0" x="22" y="160">Piston</text>
          <text data-engine-part="rod" role="button" tabindex="0" x="310" y="205">Connecting <tspan x="310" dy="18">rod</tspan></text>
          <text data-engine-part="crankshaft" role="button" tabindex="0" x="16" y="275">Crankshaft</text>
          <text data-engine-part="flywheel" role="button" tabindex="0" x="305" y="289">Flywheel</text>
        </g>
      </svg>
      <div class="engine-part-tooltip" id="engine-part-tooltip-${++tooltipCount}" role="tooltip" hidden>
        <strong data-part-name></strong>
        <div data-part-text></div>
      </div>
      </div>
      <svg class="engine-diagram engine-bank" viewBox="0 0 420 159" role="img"
           aria-label="Four pistons share one crankshaft. Orange marks the cylinder giving the crankshaft a push.">
        <rect width="420" height="159" rx="12" fill="var(--fig-fill)"/>
        <g fill="var(--fig-ink)" font-size="15" font-weight="600">
          <text x="18" y="22">Four cylinders take turns pushing</text>
        </g>
        <path data-bank-crank fill="none" stroke="var(--fig-blue)" stroke-width="6"
              stroke-linecap="round" stroke-linejoin="round"/>
        ${cylinderPositions.map(function (x, index) {
          return `<g data-cylinder transform="translate(${x} 0)">
            <path d="M-24 94V37h48v57" fill="none" stroke="var(--fig-ink)" stroke-width="2"/>
            <rect data-charge x="-23" y="38" width="46" fill-opacity=".4"/>
            <path data-bank-rod stroke="var(--fig-ink)" stroke-width="4" stroke-linecap="round"/>
            <rect data-bank-piston x="-22" width="44" height="12" rx="2" fill="var(--fig-grid)"
                  stroke="var(--fig-ink)" stroke-width="2"/>
            <text x="0" y="32" text-anchor="middle" fill="var(--fig-ink)" font-size="12" font-weight="600"
                  dy="19">${index + 1}</text>
            <text data-bank-stroke x="0" y="143" text-anchor="middle" fill="var(--fig-ink)"
                  font-size="14" font-weight="600"></text>
          </g>`;
        }).join('')}
      </svg>
      <div class="engine-timing" role="group" aria-label="Engine speed and timing">
        <div class="w-controls">
          <span>RPM</span>
          <input data-rpm type="range" min="600" max="6000" step="100" value="900" aria-label="Engine speed in RPM">
          <output data-rpm-value aria-hidden="true"></output>
        </div>
        <dl>
          <div><dt>One stroke (180°)</dt><dd data-stroke-time></dd></div>
          <div><dt>One crankshaft turn (360°)</dt><dd data-turn-time></dd></div>
          <div><dt>One cylinder’s full cycle (720°)</dt><dd data-cycle-time></dd></div>
        </dl>
      </div>`;

    var modeButtons = root.querySelectorAll('[data-engine-mode]');
    var slider = root.querySelector('input[aria-label="Crankshaft angle"]');
    var rpmSlider = root.querySelector('[data-rpm]');
    var rpmValue = root.querySelector('[data-rpm-value]');
    var strokeTime = root.querySelector('[data-stroke-time]');
    var turnTime = root.querySelector('[data-turn-time]');
    var cycleTime = root.querySelector('[data-cycle-time]');
    var bankCrank = root.querySelector('[data-bank-crank]');
    var cylinders = Array.from(root.querySelectorAll('[data-cylinder]'), function (cylinder) {
      return {
        charge: cylinder.querySelector('[data-charge]'),
        piston: cylinder.querySelector('[data-bank-piston]'),
        rod: cylinder.querySelector('[data-bank-rod]'),
        label: cylinder.querySelector('[data-bank-stroke]')
      };
    });
    var angleReadout = root.querySelector('.engine-angle');
    var strokeName = root.querySelector('[data-stroke]');
    var strokeText = root.querySelector('[data-stroke-text]');
    var gas = root.querySelector('[data-gas]');
    var inlet = root.querySelector('[data-inlet]');
    var outlet = root.querySelector('[data-outlet]');
    var intakeFlow = root.querySelector('[data-intake-flow]');
    var intakeLabel = root.querySelector('[data-intake-label]');
    var exhaustFlow = root.querySelector('[data-exhaust-flow]');
    var sparkPlug = root.querySelector('[data-spark-plug]');
    var injector = root.querySelector('[data-injector]');
    var spark = root.querySelector('[data-spark]');
    var fuelSpray = root.querySelector('[data-fuel-spray]');
    var crank = root.querySelector('[data-crank]');
    var rod = root.querySelectorAll('[data-rod]');
    var pin = root.querySelector('[data-pin]');
    var piston = root.querySelector('[data-piston]');
    var pistonLabel = root.querySelector('[data-piston-label]');
    var rodLabel = root.querySelector('[data-rod-label]');
    var direction = root.querySelector('[data-direction]');
    var engineType;
    var previousStroke;

    var cutaway = root.querySelector('.engine-cutaway');
    var cutawayDiagram = cutaway.querySelector('.engine-diagram');
    var tooltip = cutaway.querySelector('.engine-part-tooltip');
    var partName = root.querySelector('[data-part-name]');
    var partText = root.querySelector('[data-part-text]');
    var partLabels = {};
    var activeLabel;
    var hideTimer;

    function hidePart() {
      clearTimeout(hideTimer);
      if (!activeLabel) return;
      activeLabel.classList.remove('engine-part-active');
      activeLabel.removeAttribute('aria-describedby');
      activeLabel = null;
      tooltip.hidden = true;
      document.removeEventListener('pointerdown', dismissOutside);
      document.removeEventListener('keydown', dismissOnEscape);
    }

    function dismissOutside(event) {
      if (tooltip.contains(event.target)) return;
      if (cutaway.contains(event.target) && event.target.closest('[data-engine-part]')) return;
      hidePart();
    }

    function dismissOnEscape(event) {
      if (event.key === 'Escape') hidePart();
    }

    function scheduleHide() {
      clearTimeout(hideTimer);
      // Leave time to move the pointer across the gap into the tooltip.
      hideTimer = setTimeout(hidePart, 180);
    }

    function showPart(label, part, x, y) {
      clearTimeout(hideTimer);
      if (activeLabel !== label) {
        hidePart();
        activeLabel = label;
        label.classList.add('engine-part-active');
        partName.textContent = label.textContent;
        partText.textContent = engineModes[engineType].parts[part] || partDescriptions[part];
        tooltip.hidden = false;
        label.setAttribute('aria-describedby', tooltip.id);
        document.addEventListener('pointerdown', dismissOutside);
        document.addEventListener('keydown', dismissOnEscape);
      }

      var frame = cutaway.getBoundingClientRect();
      var margin = 8;
      var gap = 12;
      var height = tooltip.offsetHeight;
      var rightEdge = document.documentElement.clientWidth - tooltip.offsetWidth - margin;
      var bottomEdge = document.documentElement.clientHeight - height - margin;
      var left = Math.max(margin, Math.min(x + gap, rightEdge));
      var top = Math.max(margin, y + gap <= bottomEdge ? y + gap : y - gap - height);
      tooltip.style.left = (left - frame.left) + 'px';
      tooltip.style.top = (top - frame.top) + 'px';
    }

    tooltip.addEventListener('pointerenter', function () { clearTimeout(hideTimer); });
    tooltip.addEventListener('pointerleave', scheduleHide);
    root.querySelectorAll('.engine-part-labels [data-engine-part]').forEach(function (label) {
      partLabels[label.dataset.enginePart] = label;
    });
    root.querySelectorAll('[data-engine-part]').forEach(function (element) {
      var part = element.dataset.enginePart;
      var label = partLabels[part];
      function showByLabel() {
        var bounds = label.getBoundingClientRect();
        showPart(label, part, bounds.left, bounds.bottom);
      }
      element.addEventListener('pointerenter', function (event) {
        if (event.pointerType !== 'touch') showPart(label, part, event.clientX, event.clientY);
      });
      element.addEventListener('pointerleave', scheduleHide);
      element.addEventListener('click', function (event) {
        if (event.detail) showPart(label, part, event.clientX, event.clientY);
        else showByLabel();
      });
      if (element === label) {
        label.addEventListener('focus', showByLabel);
        label.addEventListener('blur', scheduleHide);
        label.addEventListener('keydown', function (event) {
          if (event.key !== 'Enter' && event.key !== ' ') return;
          event.preventDefault();
          showByLabel();
        });
      }
    });

    function draw(degrees, index) {
      var angle = degrees * Math.PI / 180;
      var offset = 29 * Math.sin(angle);
      var pinX = 210 + offset;
      var pinY = 246 - 29 * Math.cos(angle);
      var pistonY = pistonHeight(angle);
      crank.setAttribute('transform', 'rotate(' + degrees + ' 210 246)');
      rod.forEach(function (line) {
        line.setAttribute('d', 'M210 ' + pistonY + 'L' + pinX + ' ' + pinY);
      });
      pin.setAttribute('cx', pinX);
      pin.setAttribute('cy', pinY);
      piston.setAttribute('transform', 'translate(0 ' + pistonY + ')');
      pistonLabel.setAttribute('d', 'M72 155h44L169 ' + pistonY);
      // The label follows a point partway down the moving rod.
      rodLabel.setAttribute('d', 'M305 200h-26L' + (210 + offset * .65) + ' ' + (pistonY * .35 + pinY * .65));

      var down = index % 2 === 0;
      var arrowTip = pistonY + (down ? 10 : -10);
      var arrowTail = pistonY + (down ? -10 : 10);
      var arrowBack = arrowTip + (down ? -5 : 5);
      direction.setAttribute('stroke', index === 2 ? 'var(--fig-orange)' : 'var(--fig-ink)');
      direction.setAttribute('d', 'M269 ' + arrowTail + 'V' + arrowTip +
        'm-5 ' + (arrowBack - arrowTip) + 'L269 ' + arrowTip + 'l5 ' + (arrowBack - arrowTip));
      gas.setAttribute('height', pistonY - 95);
      gas.setAttribute('fill', strokes[index].colour);
      gas.setAttribute('fill-opacity', index === 3 ? .58 : .28);
      inlet.setAttribute('transform', index === 0 ? 'translate(3 8)' : '');
      outlet.setAttribute('transform', index === 3 ? 'translate(-3 8)' : '');
      intakeFlow.style.display = index === 0 ? '' : 'none';
      exhaustFlow.style.display = index === 3 ? '' : 'none';
      var firing = index === 2 && degrees <= 405;
      spark.style.display = firing && engineType === 'petrol' ? '' : 'none';
      fuelSpray.style.display = firing && engineType === 'diesel' ? '' : 'none';
    }

    function update() {
      var angle = slider.valueAsNumber;
      // Hold the last drawing at the slider's endpoint instead of starting another cycle.
      var illustratedAngle = Math.min(angle, 719);
      var index = Math.floor(illustratedAngle / 180);
      var stroke = strokes[index];
      draw(illustratedAngle, index);
      var crankPath = 'M32 117';
      cylinders.forEach(function (cylinder, i) {
        var phase = (illustratedAngle + 720 - cylinderDelays[i]) % 720;
        var radians = phase * Math.PI / 180;
        var cylinderStroke = strokes[Math.floor(phase / 180)];
        var pistonTop = 54 + (pistonHeight(radians) - 113) * .45;
        var pinY = 117 - 13 * Math.cos(radians);
        var x = cylinderPositions[i];
        crankPath += `H${x - 22}L${x - 13} ${pinY}H${x + 13}L${x + 22} 117`;
        cylinder.piston.setAttribute('y', pistonTop);
        cylinder.rod.setAttribute('d', 'M0 ' + (pistonTop + 12) + 'V' + pinY);
        cylinder.charge.setAttribute('height', pistonTop - 38);
        cylinder.charge.setAttribute('fill', cylinderStroke.colour);
        if (cylinder.label.textContent !== cylinderStroke.name) {
          cylinder.label.textContent = cylinderStroke.name;
        }
      });
      bankCrank.setAttribute('d', crankPath + 'H388');
      angleReadout.textContent = angle + '°';
      slider.setAttribute('aria-valuetext', angle + ' degrees, ' + phaseName(index));
      if (previousStroke !== index) {
        strokeName.textContent = phaseName(index) + '.';
        strokeText.textContent = engineType === 'diesel' && stroke.dieselText ? stroke.dieselText : stroke.text;
        previousStroke = index;
      }
    }

    function updateTiming() {
      var rpm = rpmSlider.valueAsNumber;
      var turnMilliseconds = 60000 / rpm;
      rpmValue.textContent = rpm.toLocaleString();
      strokeTime.textContent = '≈ ' + Math.round(turnMilliseconds / 2) + ' ms';
      turnTime.textContent = '≈ ' + Math.round(turnMilliseconds) + ' ms';
      cycleTime.textContent = '≈ ' + Math.round(turnMilliseconds * 2) + ' ms';
    }

    function setEngineType(type) {
      if (engineType === type) return;
      hidePart();
      engineType = type;
      var mode = engineModes[type];
      modeButtons.forEach(function (button) {
        button.setAttribute('aria-pressed', button.dataset.engineMode === type);
      });
      intakeLabel.textContent = mode.intake;
      partLabels.ignition.textContent = mode.ignition;
      cutawayDiagram.setAttribute('aria-label', mode.name + ' engine cutaway viewed along the crankshaft. The connecting rod links the piston to a pin that circles the centre of the flywheel.');
      sparkPlug.style.display = type === 'petrol' ? '' : 'none';
      injector.style.display = type === 'diesel' ? '' : 'none';
      previousStroke = undefined;
      update();
    }

    modeButtons.forEach(function (button) {
      button.addEventListener('click', function () { setEngineType(button.dataset.engineMode); });
    });
    slider.addEventListener('input', update);
    rpmSlider.addEventListener('input', updateTiming);
    setEngineType('petrol');
    updateTiming();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['engine-cycle'] = make;
})();
