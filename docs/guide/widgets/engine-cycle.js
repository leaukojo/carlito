// Four-stroke petrol and diesel engines with an inline-four overview. Valve and injection timing are simplified.
(function () {
  'use strict';

  var strokes = [
    { name: 'Intake', colour: '#205b99',
      text: 'The piston moves down. The left valve opens and lets fresh air and fuel in.',
      dieselText: 'The piston moves down. The left valve opens and lets fresh air in.' },
    { name: 'Compression', colour: '#205b99',
      text: 'Both valves close. The piston moves up and squeezes the air and fuel into a small space.',
      dieselText: 'Both valves close. The rising piston squeezes the air, making it hot.' },
    { name: 'Power', colour: 'var(--fine-accent)',
      text: 'The spark plug lights the fuel. The hot gas pushes the piston down, and the rod pushes the crank around.',
      dieselText: 'The injector sprays fuel into the hot air, where it ignites. The hot gas pushes the piston down and turns the crankshaft.' },
    { name: 'Exhaust', colour: '#526568', text: 'The gray shading shows exhaust gas still in the cylinder. The piston moves up and pushes it out through the open valve.' }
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
  var cycleCount = 0;

  function phaseName(index) {
    return 'Phase ' + (index + 1) + ': ' + strokes[index].name;
  }

  function pistonHeight(angle) {
    var offset = 29 * Math.sin(angle);
    return 246 - 29 * Math.cos(angle) - Math.sqrt(104 * 104 - offset * offset);
  }

  function make(root) {
    var fine = GuideKit.fineLine();
    var id = 'cycle-' + ++cycleCount;
    // Keep the original crank geometry in the 420-unit coordinate system.
    var outline = fine.outline * 420 / 640;
    var seam = fine.seam * 420 / 640;
    root.innerHTML = `
      <div class="wt-modes engine-mode-picker" role="group" aria-label="Engine type">
        <button type="button" data-engine-mode="petrol" aria-pressed="true">Petrol</button>
        <button type="button" data-engine-mode="diesel" aria-pressed="false">Diesel</button>
      </div>
      <div class="wt-plate engine-plate">
        <div class="engine-cutaway">
        <svg class="engine-diagram" viewBox="0 -9 420 333" stroke-linecap="${fine.cap}" stroke-linejoin="${fine.join}" role="group"
             aria-label="Petrol engine cutaway viewed along the crankshaft. The connecting rod links the piston to a pin that circles the centre of the flywheel.">
          <rect width="420" height="324" rx="12" fill="${fine.paper}"/>

          <g fill="${fine.edge}" stroke="${fine.ink}" stroke-width="${outline}">
            <path data-engine-part="cylinder" d="M157 188V65h106v123h-10V79h-86v109z"/>
            <g data-engine-part="flywheel">
              <circle cx="210" cy="246" r="54"/>
              <circle cx="210" cy="246" r="47" fill="${fine.face}"/>
              <circle cx="210" cy="246" r="29" fill="none" stroke-dasharray="3 4" stroke-width="${seam}"/>
            </g>
          </g>
          <rect data-gas x="168" y="80" width="84"/>

          <g fill="none" stroke="${fine.ink}" stroke-width="3" stroke-linecap="round">
            <path data-inlet data-engine-part="inlet" d="m179 52 10 26m-8 2 16-5"/>
            <path data-outlet data-engine-part="outlet" d="m241 52-10 26m-8-3 16 5"/>
            <g data-engine-part="ignition">
              <g data-spark-plug stroke="${fine.accent}" stroke-width="${outline}">
                <path d="M210 47v4m-5 0h10v10h-10Z" fill="${fine.paper}"/>
                <path d="M202 61h16v6h-16Z" fill="${fine.accent}"/>
                <path d="M206 67h8v9h-8Z" fill="${fine.paper}"/>
                <path d="M210 76v4"/>
              </g>
              <path data-injector d="M206 49h8v20l-4 9-4-9Z" fill="${fine.edge}"/>
            </g>
          </g>
          <path data-spark data-engine-part="ignition" d="m212 82-8 9h5l-2 6 9-10h-6z" fill="${fine.accent}"/>
          <path data-fuel-spray data-engine-part="ignition" d="M209 81l-8 12m9-12v13m1-13 8 12"
                fill="none" stroke="#205b99" stroke-width="${outline}" stroke-dasharray="2 3"/>
          <g stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" font-size="17" font-weight="650">
            <g data-intake-flow>
              <path d="M146 55q15 0 33 35m-8-3 8 3 1-8" fill="none" stroke="#205b99"/>
              <text data-intake-label x="141" y="61" text-anchor="end" fill="#205b99">Air and fuel in</text>
            </g>
            <g data-exhaust-flow>
              <path d="M240 90q17-35 37-35m-6-5 6 5-6 5" fill="none" stroke="#526568"/>
              <text x="282" y="61" fill="#526568">Exhaust gas out</text>
            </g>
          </g>

          <g data-crank data-engine-part="crankshaft">
            <path d="M210 246v-29" stroke="#205b99" stroke-width="12" stroke-linecap="round"/>
          </g>
          <circle data-engine-part="crankshaft" cx="210" cy="246" r="6" fill="${fine.ink}"/>
          <g data-engine-part="rod">
            <path data-rod stroke="${fine.ink}" stroke-width="10" stroke-linecap="round"/>
            <path data-rod stroke="${fine.edge}" stroke-width="6" stroke-linecap="round"/>
          </g>
          <!-- Match the timing drive's top mark, including when the rod crosses it. -->
          <path data-crank-mark d="M210 199v-7" stroke="${fine.accent}" stroke-width="5" pointer-events="none"/>
          <circle data-pin data-engine-part="crankshaft" r="5" fill="${fine.accent}" stroke="${fine.ink}" stroke-width="${outline}"/>

          <g data-piston data-engine-part="piston" fill="${fine.edge}" stroke="${fine.ink}" stroke-width="${outline}">
            <path d="M169-15h82v21h-17l-13 9h-22l-13-9h-17z"/>
            <path d="M169-9h82m-82 4h82" stroke-width="${seam}"/>
            <circle cx="210" cy="0" r="4"/>
          </g>
          <path data-direction fill="none" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>

          <g fill="none" stroke="#526568" stroke-width="${seam}" pointer-events="none">
            <path d="M118 24h12l48 33M285 24h-4l-39 33M210 26v20M103 100h54"/>
            <path data-piston-label/>
            <path data-rod-label/>
            <path d="M129 270h17l59-22m55 21 21 15h19"/>
          </g>
          <g class="engine-part-labels" fill="${fine.ink}" font-size="20" font-weight="600">
            <text data-engine-part="inlet" role="button" tabindex="0" x="9" y="28">Inlet valve</text>
            <text data-engine-part="ignition" role="button" tabindex="0" x="210" y="18" text-anchor="middle">Spark plug</text>
            <text data-engine-part="outlet" role="button" tabindex="0" x="411" y="28" text-anchor="end">Outlet valve</text>
            <text data-engine-part="cylinder" role="button" tabindex="0" x="10" y="106">Cylinder</text>
            <text data-engine-part="piston" role="button" tabindex="0" x="10" y="161">Piston</text>
            <text data-engine-part="rod" role="button" tabindex="0" x="410" y="205" text-anchor="end">Connecting <tspan x="410" dy="23">rod</tspan></text>
            <text data-engine-part="crankshaft" role="button" tabindex="0" x="10" y="276">Crankshaft</text>
            <text data-engine-part="flywheel" role="button" tabindex="0" x="305" y="289">Flywheel</text>
          </g>
        </svg>
        <div class="engine-part-tooltip" id="${id}-tooltip" role="tooltip" hidden>
          <strong data-part-name></strong>
          <div data-part-text></div>
        </div>
        </div>
        <div class="wt-facing"><strong>Four cylinders take turns pushing</strong></div>
        <svg class="engine-diagram engine-bank" viewBox="0 6 420 132" role="img"
             stroke-linecap="${fine.cap}" stroke-linejoin="${fine.join}"
             aria-label="Four pistons share one crankshaft. The downward arrow marks the power stroke.">
          <path data-bank-crank fill="none" stroke="#205b99" stroke-width="5"
                stroke-linecap="round" stroke-linejoin="round"/>
          ${cylinderPositions.map(function (x, index) {
            return `<g data-cylinder transform="translate(${x} 0)">
              <path d="M-24 94V37h48v57" fill="none" stroke="${fine.ink}" stroke-width="${outline}"/>
              <rect data-charge x="-23" y="38" width="46" fill-opacity=".4"/>
              <path data-bank-rod stroke="${fine.ink}" stroke-width="4" stroke-linecap="round"/>
              <rect data-bank-piston x="-22" width="44" height="12" rx="2" fill="${fine.edge}"
                    stroke="${fine.ink}" stroke-width="${outline}"/>
              <text x="0" y="31" text-anchor="middle" fill="${fine.ink}" font-size="22" font-weight="650">${index + 1}</text>
              <path data-push d="M36 48v30m-7-8 7 8 7-8" fill="none" stroke="${fine.accent}" stroke-width="4"/>
            </g>`;
          }).join('')}
        </svg>
        <div class="engine-phases">
          ${cylinderPositions.map(function (_, i) {
            return `<span>${i + 1} · <b data-bank-stroke></b></span>`;
          }).join('')}
        </div>
      </div>
      <div class="wt-facing">2 crankshaft turns = 1 camshaft turn</div>
      <div class="wt-modes td-stages" role="group" aria-label="Start of stroke">
        ${strokes.map(function (stroke, i) {
          return `<button type="button" data-stage="${i * 180}">${stroke.name}</button>`;
        }).join('')}
      </div>
      <div class="wt-controls">
        <div class="w-controls">
          <label for="${id}-angle">Crankshaft angle</label>
          <input id="${id}-angle" type="range" min="0" max="720" value="0" aria-label="Crankshaft angle">
          <output class="engine-angle" for="${id}-angle" aria-hidden="true"></output>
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
        </div>
        <div class="w-controls">
          <label for="${id}-rpm">RPM</label>
          <input id="${id}-rpm" data-rpm type="range" min="600" max="6000" step="100" value="900" aria-label="Engine speed in RPM">
          <output data-rpm-value for="${id}-rpm" aria-hidden="true"></output>
        </div>
      </div>
      <div class="engine-timing" role="group" aria-label="Engine speed and timing">
        <dl>
          <div><dt>One stroke (180°)</dt><dd data-stroke-time></dd></div>
          <div><dt>One crankshaft turn (360°)</dt><dd data-turn-time></dd></div>
          <div><dt>One cylinder’s full cycle (720°)</dt><dd data-cycle-time></dd></div>
        </dl>
      </div>`;

    var modeButtons = root.querySelectorAll('[data-engine-mode]');
    var stages = root.querySelectorAll('[data-stage]');
    var phaseLabels = root.querySelectorAll('[data-bank-stroke]');
    var slider = root.querySelector('input[aria-label="Crankshaft angle"]');
    var rpmSlider = root.querySelector('[data-rpm]');
    var rpmValue = root.querySelector('[data-rpm-value]');
    var strokeTime = root.querySelector('[data-stroke-time]');
    var turnTime = root.querySelector('[data-turn-time]');
    var cycleTime = root.querySelector('[data-cycle-time]');
    var bankCrank = root.querySelector('[data-bank-crank]');
    var cylinders = Array.from(root.querySelectorAll('[data-cylinder]'), function (cylinder, i) {
      return {
        charge: cylinder.querySelector('[data-charge]'),
        piston: cylinder.querySelector('[data-bank-piston]'),
        rod: cylinder.querySelector('[data-bank-rod]'),
        push: cylinder.querySelector('[data-push]'),
        label: phaseLabels[i]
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
    var crankMark = root.querySelector('[data-crank-mark]');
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
      var rotation = 'rotate(' + degrees + ' 210 246)';
      crank.setAttribute('transform', rotation);
      crankMark.setAttribute('transform', rotation);
      rod.forEach(function (line) {
        line.setAttribute('d', 'M210 ' + pistonY + 'L' + pinX + ' ' + pinY);
      });
      pin.setAttribute('cx', pinX);
      pin.setAttribute('cy', pinY);
      piston.setAttribute('transform', 'translate(0 ' + pistonY + ')');
      pistonLabel.setAttribute('d', 'M80 155h36L169 ' + pistonY);
      // The label follows a point partway down the moving rod.
      rodLabel.setAttribute('d', 'M284 200h-9L' + (210 + offset * .65) + ' ' + (pistonY * .35 + pinY * .65));

      var down = index % 2 === 0;
      var arrowTip = pistonY + (down ? 10 : -10);
      var arrowTail = pistonY + (down ? -10 : 10);
      var arrowBack = arrowTip + (down ? -5 : 5);
      direction.setAttribute('stroke', index === 2 ? fine.accent : fine.ink);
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
        cylinder.push.style.display = cylinderStroke === strokes[2] ? '' : 'none';
        if (cylinder.label.textContent !== cylinderStroke.name) {
          cylinder.label.textContent = cylinderStroke.name;
        }
      });
      bankCrank.setAttribute('d', crankPath + 'H388');
      angleReadout.textContent = angle + '°';
      slider.setAttribute('aria-valuetext', angle + ' degrees, ' + phaseName(index));
      if (previousStroke !== index) {
        stages.forEach(function (button, i) {
          button.setAttribute('aria-pressed', i === index);
        });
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
    stages.forEach(function (button) {
      button.addEventListener('click', function () {
        slider.value = button.dataset.stage;
        update();
      });
    });
    modeButtons.forEach(function (button, i) {
      button.addEventListener('keydown', function (event) {
        if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return;
        event.preventDefault();
        var next = modeButtons[1 - i];
        next.focus();
        next.click();
      });
    });
    slider.addEventListener('input', update);
    rpmSlider.addEventListener('input', updateTiming);
    setEngineType('petrol');
    updateTiming();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['engine-cycle'] = make;
})();
