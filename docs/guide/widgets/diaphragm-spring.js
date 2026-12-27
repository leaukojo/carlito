// Oblique cutaway of a push-type clutch, viewed from the gearbox side.
(function () {
  'use strict';

  var CUT_START = 151;
  var CUT_END = 407;
  var FACE_SCALE = 0.64;
  var AXIS_SLOPE = 0.24;
  var FLYWHEEL_BACK = 135;
  var CRANK_THROW = 13;
  var PLATE_FACE = 184;
  var PIVOT = 192;
  var FINGER_TIP = 205;
  var TIP_RADIUS = 19;
  var BEARING_CLEARANCE = 19;
  var BEARING_FACE = FINGER_TIP + BEARING_CLEARANCE;
  var BEARING_BACK = BEARING_FACE + 19;
  var BEARING_RADIUS = 23;
  var BEARING_CUT_START = 137;
  var BEARING_CUT_END = 415;
  var SLEEVE_START = 183;
  var SLEEVE_END = 334;
  var SLEEVE_RADIUS = 13;
  var SHAFT_RADIUS = 7;
  var SLEEVE_BORE = 8.5;
  var TANGENT_ANGLE = Math.atan2(1, FACE_SCALE * AXIS_SLOPE) * 180 / Math.PI;
  var FREE_TRAVEL = 0.2;
  var widgetCount = 0;

  function axisY(axial) {
    return 155 - (axial - 200) * AXIS_SLOPE;
  }

  function point(axial, radius, angle) {
    var radians = angle * Math.PI / 180;
    var x = axial + FACE_SCALE * radius * Math.cos(radians);
    var y = axisY(axial) + radius * Math.sin(radians);
    return x.toFixed(2) + ' ' + y.toFixed(2);
  }

  function arc(axial, radius, start, end) {
    var large = Math.abs(end - start) > 180 ? 1 : 0;
    var sweep = end > start ? 1 : 0;
    return `A${FACE_SCALE * radius} ${radius} 0 ${large} ${sweep} ${point(axial, radius, end)}`;
  }

  // Join two circular edges in the same or different axial planes.
  function band(first, firstRadius, second, secondRadius, start, end) {
    return `M${point(first, firstRadius, start)}${arc(first, firstRadius, start, end)}` +
      `L${point(second, secondRadius, end)}${arc(second, secondRadius, end, start)}Z`;
  }

  function cylinderSide(first, second, radius) {
    return band(first, radius, second, radius, TANGENT_ANGLE, TANGENT_ANGLE + 180);
  }

  function bearingCutFace(angle) {
    return `M${point(BEARING_FACE, SLEEVE_RADIUS, angle)}L${point(BEARING_FACE, BEARING_RADIUS, angle)}` +
      `L${point(BEARING_BACK, BEARING_RADIUS, angle)}L${point(BEARING_BACK, SLEEVE_RADIUS, angle)}Z`;
  }

  function ring(axial, outer, inner) {
    return [outer, inner].map(function (radius) {
      return `M${point(axial, radius, 0)}${arc(axial, radius, 0, 180)}${arc(axial, radius, 180, 360)}Z`;
    }).join('');
  }

  function fingers(tips, start, stop, outerRadius) {
    var drawing = '';
    for (var angle = start; angle < stop - 2; angle += 18) {
      var end = Math.min(angle + 16, stop);
      drawing += `<path d="${band(PIVOT, outerRadius, tips, TIP_RADIUS, angle, end)}"/>`;
    }
    return drawing;
  }

  function profileX(axial) {
    // Match the magnified plate travel. At rest its right edge is at x = 207.
    return 207 + 5 * (axial - PLATE_FACE);
  }

  function springProfile(rim, tip) {
    return `M${profileX(rim)} 60L247 90L${profileX(tip)} 150`;
  }

  function make(root) {
    var id = 'diaphragm-pedal-' + ++widgetCount;
    var steel = 'var(--fine-face)';
    var side = 'var(--fine-edge)';
    var bearingSide = '#b2d5e5';
    var sleeveSide = '#91aaa6';
    root.innerHTML = `
      <div class="w-controls">
        <label for="${id}">Clutch pedal</label>
        <input id="${id}" type="range" min="0" max="100" value="0">
        <output for="${id}" aria-live="off"></output>
      </div>
      <svg viewBox="0 0 440 283" role="img" aria-label="Angled cutaway of a clutch viewed from the gearbox side. The crankshaft connects to the engine flywheel. The release bearing wraps around the guide sleeve and slides along it. The cut end of the sleeve shows the gearbox input shaft inside.">
        <rect width="440" height="283" rx="10" fill="var(--fig-fill)"/>
        <g stroke="var(--fig-muted)" stroke-width="1.3" stroke-linejoin="round">
          <path d="M${point(14, 0, 0)}L${point(370, 0, 0)}" stroke-dasharray="5 4"/>
          <g>
            <path d="${cylinderSide(22, 31, 8)} ${cylinderSide(31, 37, 19)}" fill="${sleeveSide}"/>
            <ellipse cx="37" cy="${axisY(37)}" rx="${19 * FACE_SCALE}" ry="19" fill="${steel}"/>
            <path d="${cylinderSide(37, 61, 8)}" transform="translate(0 ${-CRANK_THROW})" fill="${sleeveSide}"/>
            <path d="${cylinderSide(61, 68, 19)}" fill="${sleeveSide}"/>
            <ellipse cx="68" cy="${axisY(68)}" rx="${19 * FACE_SCALE}" ry="19" fill="${steel}"/>
            <path d="${cylinderSide(68, FLYWHEEL_BACK, 10)}" fill="${sleeveSide}"/>
          </g>
          <path d="${cylinderSide(FLYWHEEL_BACK, 149, 89)}" fill="${side}"/>
          <ellipse cx="149" cy="${axisY(149)}" rx="${89 * FACE_SCALE}" ry="89" fill="${steel}"/>
          <ellipse cx="149" cy="${axisY(149)}" rx="${83 * FACE_SCALE}" ry="83" fill="none" stroke-dasharray="3 3"/>
          <g data-disc>
            <path d="${cylinderSide(149, 166, 77)}" fill="${bearingSide}"/>
            <path d="${ring(166, 77, 53)}" fill="var(--fig-blue)" fill-rule="evenodd"/>
            <ellipse cx="166" cy="${axisY(166)}" rx="${70 * FACE_SCALE}" ry="70" fill="none" stroke="var(--fig-fill)" stroke-dasharray="4 3" opacity=".65"/>
            <path d="${ring(166, 53, 11)}" fill="${side}" fill-rule="evenodd"/>
            <path d="${cylinderSide(166, 177, 11)}" fill="${bearingSide}"/>
            <path d="${ring(177, 11, SHAFT_RADIUS)}" fill="var(--fig-blue)" fill-rule="evenodd"/>
          </g>
          <path d="${cylinderSide(177, SLEEVE_START, SHAFT_RADIUS)}" fill="var(--fig-blue)"/>
          <path d="${cylinderSide(SLEEVE_START, BEARING_FACE, SLEEVE_RADIUS)}" fill="${sleeveSide}"/>
          <g data-plate>
            <path d="${band(166, 73, PLATE_FACE, 73, 141, 270)}" fill="${side}"/>
            <path d="${band(PLATE_FACE, 73, PLATE_FACE, 45, 141, 436)}" fill="#ed9c58"/>
          </g>
          <g fill="var(--fig-orange)" stroke="var(--fig-fill)" stroke-width=".9">
            <path data-rim/>
            <g data-fingers></g>
          </g>
          <path d="${band(PIVOT, 56, PIVOT, 52.5, CUT_START, CUT_END)}" fill="${side}"/>
          <g data-bearing>
            <path d="${band(BEARING_FACE, BEARING_RADIUS, BEARING_BACK, BEARING_RADIUS, BEARING_CUT_START, TANGENT_ANGLE + 180)}" fill="${bearingSide}"/>
            <path d="${bearingCutFace(BEARING_CUT_START)} ${bearingCutFace(BEARING_CUT_END)}" fill="${bearingSide}"/>
            <path d="${band(BEARING_BACK, BEARING_RADIUS, BEARING_BACK, SLEEVE_RADIUS, BEARING_CUT_START, BEARING_CUT_END)}" fill="${steel}"/>
            <path d="M${point(BEARING_BACK, 18, BEARING_CUT_START)}${arc(BEARING_BACK, 18, BEARING_CUT_START, BEARING_CUT_END)}" fill="none"/>
          </g>
          <path data-sleeve-beyond-bearing fill="${sleeveSide}"/>
          <ellipse cx="${SLEEVE_END}" cy="${axisY(SLEEVE_END)}" rx="${SLEEVE_RADIUS * FACE_SCALE}" ry="${SLEEVE_RADIUS}" fill="var(--fig-fill)" stroke="none"/>
          <path d="${ring(SLEEVE_END, SLEEVE_RADIUS, SLEEVE_BORE)}" fill="${steel}" fill-rule="evenodd"/>
          <ellipse data-shaft cx="${SLEEVE_END}" cy="${axisY(SLEEVE_END)}" rx="${SHAFT_RADIUS * FACE_SCALE}" ry="${SHAFT_RADIUS}" fill="var(--fig-blue)"/>
        </g>
        <g fill="none" stroke="var(--fig-muted)" stroke-width="1.15" stroke-linejoin="round">
          <path d="M63 57L${point(149, 89, 225)} M55 99L${point(51, CRANK_THROW, 270)}
            M309 211L${point(PIVOT, 54, 35)} M349 106L${point(SLEEVE_END, SHAFT_RADIUS, 300)}
            M320 147L${point(290, SLEEVE_RADIUS, 90)}"/>
          <path data-disc-label/>
          <path data-plate-label/>
          <path data-spring-label/>
          <path data-bearing-label/>
        </g>
        <g fill="var(--fig-ink)" font-size="16" font-weight="600">
          <text x="19" y="51">Flywheel</text>
          <text x="6" y="93">Crankshaft</text>
          <text x="274" y="61">2 Diaphragm spring</text>
          <text x="269" y="100">Gearbox input shaft</text>
          <text x="321" y="159">Guide sleeve</text>
          <text x="282" y="189">3 Release bearing</text>
          <text x="314" y="218">Pivot ring</text>
          <text x="18" y="269">4 Friction disc</text>
          <text x="268" y="251">Pressure plate<tspan x="268" dy="21">in assembly 1</tspan></text>
        </g>
      </svg>
      <svg viewBox="0 0 440 228" role="img" aria-label="Clutch in side section. The upper half of the release bearing shows a ball between the rotating contact ring and the sliding carrier. The ring pushes the spring fingers left and the pressure plate lifts off the disc.">
        <rect width="440" height="228" rx="10" fill="var(--fig-fill)"/>
        <g font-size="16" font-weight="600">
          <g fill="var(--fig-muted)">
            <path fill="var(--fine-edge)" stroke="var(--fine-ink)" stroke-width="1.6" d="M24 184H144V36H165V208H144V200H24Z"/>
            <text x="59" y="66">Flywheel</text>
            <rect data-section-plate x="185" y="41" width="22" height="38" fill="#ed9c58" stroke="var(--fine-ink)" stroke-width="1.6"/>
            <path data-section-plate-label stroke="var(--fig-muted)"/>
            <text x="186" y="22" text-anchor="middle" fill="var(--fig-orange)">Pressure plate</text>
          </g>
          <g fill="var(--fig-blue)">
            <rect x="168" y="185" width="248" height="14"/>
            <path d="M171 189H246M171 195H246" stroke="var(--fig-fill)" stroke-width="1.5"/>
            <g data-section-disc>
              <path d="M165 41H185V79H179V177H201V184H169V79H165Z M169 200H201V207H169Z"/>
              <path d="M116 130L175 106" stroke="var(--fig-fill)" stroke-width="4"/>
              <path d="M116 130L175 106" stroke="var(--fig-blue)" stroke-width="1.5"/>
            </g>
            <text x="16" y="139">Friction disc</text>
            <text x="247" y="219">Gearbox input shaft</text>
          </g>
          <text x="278" y="22" fill="var(--fig-orange)">Diaphragm spring</text>
          <g fill="none" stroke-linecap="round" stroke-linejoin="round">
            <path data-profile stroke="var(--fig-orange)" stroke-width="5"/>
            <g stroke="var(--fig-muted)" stroke-width="1.15">
              <path d="M291 90H247"/>
              <path data-rim-label/>
              <path data-finger-label/>
            </g>
          </g>
          <circle cx="247" cy="90" r="4" fill="var(--fig-ink)" stroke="var(--fig-fill)"/>
          <g stroke="var(--fig-muted)" stroke-width="1.2" stroke-linejoin="round">
            <rect x="232" y="174" width="184" height="5" fill="${sleeveSide}"/>
            <g data-section-bearing>
              <path d="M13 135H43V163H52V173H8V165H32V141H13Z" fill="${sleeveSide}"/>
              <path d="M23 141H34V165H23V159A9.25 9.25 0 0 0 23 141Z" fill="${steel}"/>
              <path d="M16 140H8V145H5A5 5 0 0 0 5 155H8V161H16V158A9 9 0 0 1 16 142Z" fill="var(--fig-orange)" stroke="var(--fig-orange)"/>
              <circle cx="21" cy="150" r="8.5" fill="${steel}" stroke="var(--fig-ink)"/>
            </g>
            <path data-ball-label stroke="var(--fig-ink)" stroke-width="1.5"/>
          </g>
          <g fill="var(--fig-ink)">
            <text x="297" y="58">Outer rim</text>
            <text x="297" y="95">Pivot</text>
            <text x="319" y="126">Inner fingers</text>
            <text x="390" y="155">Ball</text>
          </g>
        </g>
      </svg>
      <div class="w-readout" role="status">
        <div><strong data-state></strong> <span data-explanation></span></div>
        <div aria-hidden="true"><strong>Spring pivoting.</strong> The disc can slide along the shaft’s splines as the pressure plate moves.</div>
        <div aria-hidden="true"><strong>Clutch released.</strong> The disc can float in the gap and still turns with the gearbox input shaft.</div>
      </div>`;

    var pedal = root.querySelector('input');
    var output = root.querySelector('output');
    var plate = root.querySelector('[data-plate]');
    var disc = root.querySelector('[data-disc]');
    var discLabel = root.querySelector('[data-disc-label]');
    var sectionDisc = root.querySelector('[data-section-disc]');
    var sectionPlate = root.querySelector('[data-section-plate]');
    var sectionPlateLabel = root.querySelector('[data-section-plate-label]');
    var bearing = root.querySelector('[data-bearing]');
    var rim = root.querySelector('[data-rim]');
    var springFingers = root.querySelector('[data-fingers]');
    var sleeveBeyondBearing = root.querySelector('[data-sleeve-beyond-bearing]');
    var profile = root.querySelector('[data-profile]');
    var plateLabel = root.querySelector('[data-plate-label]');
    var springLabel = root.querySelector('[data-spring-label]');
    var bearingLabel = root.querySelector('[data-bearing-label]');
    var rimLabel = root.querySelector('[data-rim-label]');
    var fingerLabel = root.querySelector('[data-finger-label]');
    var sectionBearing = root.querySelector('[data-section-bearing]');
    var ballLabel = root.querySelector('[data-ball-label]');
    var state = root.querySelector('[data-state]');
    var explanation = root.querySelector('[data-explanation]');

    var discTravel = 0;

    function update() {
      var position = pedal.valueAsNumber;
      var travel = position / 100;
      var springTravel = Math.max(0, (travel - FREE_TRAVEL) / (1 - FREE_TRAVEL));
      var clearance = BEARING_CLEARANCE * Math.max(0, 1 - travel / FREE_TRAVEL);
      var plateLift = 6 * springTravel;
      // Show the free disc floating midway as the gap opens. On closing
      // it stays put until the plate catches it, even if the pedal reverses.
      discTravel = Math.min(plateLift, Math.max(discTravel, plateLift / 2));
      var fingerTip = FINGER_TIP - 16 * springTravel;
      var bearingTravel = BEARING_FACE - fingerTip - clearance;
      var bearingBack = BEARING_BACK - bearingTravel;
      var outerRim = PLATE_FACE + plateLift;

      plate.setAttribute('transform', `translate(${plateLift} ${-plateLift * AXIS_SLOPE})`);
      disc.setAttribute('transform', `translate(${discTravel} ${-discTravel * AXIS_SLOPE})`);
      discLabel.setAttribute('d', `M130 262L${point(166 + discTravel, 73, 103)}`);
      sectionDisc.setAttribute('transform', `translate(${discTravel * 5} 0)`);
      var rimX = profileX(outerRim);
      sectionPlate.setAttribute('transform', `translate(${rimX - 207} 0)`);
      sectionPlateLabel.setAttribute('d', `M196 27L${rimX - 11} 38`);
      bearing.setAttribute('transform', `translate(${-bearingTravel} ${bearingTravel * AXIS_SLOPE})`);
      // The spring's two ends move in opposite directions around the same pivot.
      rim.setAttribute('d', band(outerRim, 70, PIVOT, 54, CUT_START, CUT_END));
      springFingers.innerHTML = fingers(fingerTip, CUT_START, CUT_END, 54.5);
      sleeveBeyondBearing.setAttribute('d', cylinderSide(bearingBack, SLEEVE_END, SLEEVE_RADIUS));
      profile.setAttribute('d', springProfile(outerRim, fingerTip));
      plateLabel.setAttribute('d', `M262 246L${point(outerRim, 70, 61)}`);
      springLabel.setAttribute('d', `M292 67L${point(PIVOT + (fingerTip - PIVOT) * 0.35, 42, 268)}`);
      bearingLabel.setAttribute('d', `M277 184L${point(bearingBack, BEARING_RADIUS, 38)}`);
      rimLabel.setAttribute('d', `M291 53L${rimX} 60`);
      var tipX = profileX(fingerTip);
      fingerLabel.setAttribute('d', `M313 121L${247 + (tipX - 247) * 0.55} 123`);
      // The rounded contact face meets the end of the 5px spring stroke.
      var bearingX = tipX + 3 + clearance;
      sectionBearing.setAttribute('transform', `translate(${bearingX} 0)`);
      ballLabel.setAttribute('d', `M385 150H${bearingX + 29.5}`);

      var pedalText = 'Released';
      var label = 'Clutch engaged.';
      var message = 'The pressure plate clamps the disc against the flywheel.';
      if (position === 100) {
        pedalText = 'Fully pressed';
        label = 'Clutch released.';
        message = 'The disc can float in the gap and still turns with the gearbox input shaft.';
      } else if (position > 0) {
        pedalText = position + '% pressed';
        if (springTravel === 0) {
          label = clearance > 0 ? 'Taking up clearance.' : 'Bearing contacts the fingers.';
          message = 'The plate still clamps the disc.';
        } else {
          label = 'Spring pivoting.';
          message = 'The disc can slide along the shaft’s splines as the pressure plate moves.';
        }
      }
      output.textContent = pedalText;
      pedal.setAttribute('aria-valuetext', pedalText);
      if (state.textContent !== label) {
        state.textContent = label;
        explanation.textContent = message;
      }
    }

    pedal.addEventListener('input', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diaphragm-spring'] = make;
})();
