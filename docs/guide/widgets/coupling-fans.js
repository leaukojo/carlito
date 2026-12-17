// From a fan and pinwheel to a fluid coupling. The speeds, load and energy split are illustrative.
// Fan input power follows the cube of its speed (Greenheck Fan Fundamentals, "Fan Laws"), with
// constant motor efficiency and an illustrative air draw of 40 W at full speed. For oil, scale
// by the rounded density ratio (Mobil Delvac Synthetic ATF at 850 kg/m³, NASA air at 1.229 kg/m³).
// In the open setup the energy bar assumes half the input torque reaches the driven wheel.
// In the housing it assumes equal torque at both wheels, as in an ideal two-wheel coupling.
// The housing's input load rises with the speed difference on an illustrative curve.
// No values come from the simulator.
(function () {
  'use strict';

  var MAX_RPM = 1200;
  var FULL_SPEED_WATTS = 40;
  var OIL_DENSITY_RATIO = 700;
  var PULL_AWAY_INPUT_RPM = 1000;
  var PULL_AWAY_OUTPUT_RPM = 300;
  var CRUISE_INPUT_RPM = 2000;
  var CRUISE_OPEN_OUTPUT_RPM = 1900;
  var EXAMPLE_INPUT_TORQUE = 100;
  var EXAMPLE_STATOR_REACTION = 60;
  // End the flow and its moving dashes at the base of the 10-unit arrowhead.
  var PULL_AWAY_RETURN = 'M348 71 C275 71 245 96 176 98 C144 99 128 102 111 112';
  var REDIRECTED_RETURN = 'M348 71 C318 71 285 89 257 102 C228 119 195 126 167 118 S128 98 111 84';
  var IMPELLER_BLADE_PITCH = 28;
  var widgetCount = 0;
  var WHEEL_BLADE_COUNT = 16;
  var blade = '<path d="M-5 -4 C-20 -13 -23 -29 -11 -38 Q0 -45 12 -37 C18 -28 8 -15 5 -5 Z"/>';
  var blades = [0, 90, 180, 270].map(function (angle) {
    return `<g transform="rotate(${angle})">${blade}</g>`;
  }).join('');
  var pinwheel = [0, 90, 180, 270].map(function (angle) {
    return `<g transform="rotate(${angle})">
      <path d="M0 0 L-34 -34 H0 Q20 -33 0 0 Z"/>
      <path d="M0 0 L-34 -34 Q-9 -28 0 0" fill="var(--fig-fill)" fill-opacity=".58"/>
      <path d="M0 0 V-34 Q20 -33 0 0" fill="var(--fig-ink)" fill-opacity=".22"/>
    </g>`;
  }).join('');

  function fanDiagram(id, inOil, housed) {
    var height = housed ? 216 : 188;
    var labelY = housed ? 25 : (inOil ? 171 : 174);
    var drawing = 'A desk fan blows air onto the folded blades of a paper pinwheel, making it spin.';
    if (housed) {
      drawing = 'With the housing, oil flows through the turbine and loops back to the impeller. In the open bath some oil misses the turbine.';
    } else if (inOil) {
      drawing = 'Oil flows from the impeller to the folded blades of the pinwheel-shaped turbine, then spreads into the bath.';
    }
    return `
      <svg viewBox="0 0 420 ${height}" role="img" aria-label="${drawing}">
        <rect x="0" y="4" width="420" height="${height - 8}" rx="10" fill="var(--fig-fill)"/>
        <defs>
          <marker id="${id}-arrow" viewBox="0 0 8 8" refX="0" refY="4" markerWidth="5" markerHeight="5" orient="auto">
            <path d="M0 0 L8 4 L0 8 Z" fill="var(--fig-blue)"/>
          </marker>
        </defs>

        ${inOil ? `<rect data-bath y="4" width="420" height="${height - 8}" rx="10"
                       fill="var(--fig-red)" fill-opacity=".14"/>` : ''}
        ${housed ? `<g data-shell stroke="var(--fig-muted)" stroke-width="3">
          <rect x="14" y="51" width="392" height="134" rx="58" fill="var(--fig-red)" fill-opacity=".14"/>
          <rect x="67" y="143" width="286" height="13" rx="6.5" fill="var(--fig-fill)"/>
        </g>
        <g data-flow fill="none" stroke="var(--fig-blue)">
          <g data-shell>
            <g data-flow-motion stroke-width="3" stroke-dasharray="5 19" stroke-linecap="round">
              <path d="M86 72 H334 C407 72 407 170 334 170 H86 C13 170 13 72 86 72 Z"/>
              <path d="M48 157 Q38 121 86 121 H334 Q382 121 372 157"/>
            </g>
            <path d="M237 170 H178" stroke-width="2.5" marker-end="url(#${id}-arrow)"/>
            <path d="M381 114 l7 12 6 -13 Z M26 126 l6 -13 7 12 Z" fill="var(--fig-blue)"/>
          </g>
          <g data-bath data-return-motion opacity=".45" stroke-width="2" stroke-dasharray="5 19" stroke-linecap="round">
            <path d="M86 72 H334 Q369 72 382 56 M86 121 H334 Q369 121 382 137"/>
            <path d="M106 64 C210 64 241 39 352 39 M106 129 C210 129 241 158 352 158"/>
          </g>
          <g data-shell stroke-width="2.5" marker-end="url(#${id}-arrow)">
            <path d="M178 72 H237"/>
            <path d="M178 121 H237"/>
          </g>
          <g fill="var(--fig-ink)" stroke="none" font-size="15" text-anchor="middle">
            <text data-shell x="210" y="102">Through the turbine</text>
          </g>
        </g>` : ''}

        ${inOil ? '' : `<g fill="none" stroke="var(--fig-muted)" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
          <path d="M79 98 V151 M54 151 H104"/>
          <path d="M334 97 V154" stroke-width="5"/>
          <rect x="47" y="85" width="35" height="23" rx="5" fill="var(--fig-fill)"/>
          <path d="M47 96 H38 Q29 96 29 87 V75"/>
        </g>`}

        <g transform="translate(86 97) scale(.62 1)">
          ${inOil ? '' : '<circle r="49" fill="var(--fig-fill)" stroke="var(--fig-muted)" stroke-width="2.5"/>'}
          <g data-powered-rotation fill="var(--fig-orange)">${blades}</g>
          <circle r="7" fill="var(--fig-ink)"/>
        </g>
        <g transform="translate(334 97) scale(${inOil ? '.68 .85' : '.83 1'})">
          <g data-driven-rotation fill="var(--fig-blue)" transform="rotate(24)">${pinwheel}</g>
          <circle r="${inOil ? 7 : 5}" fill="var(--fig-ink)"/>
        </g>

        ${housed ? '' : `<g data-flow aria-hidden="true">
          <text x="210" y="64" fill="var(--fig-ink)" font-size="14" text-anchor="middle">${inOil ? 'Oil flow' : 'Airflow'}</text>
          <g fill="none" stroke="var(--fig-blue)" stroke-width="${inOil ? 3 : 2}" marker-end="url(#${id}-arrow)">
            <path d="M126 78 H279"/>
            <path d="M126 97 H279"/>
            <path d="M126 116 H279"/>
          </g>
          <path data-flow-motion d="M126 78 H279 M126 97 H279 M126 116 H279" fill="none"
                stroke="var(--fig-blue)" stroke-width="4" stroke-dasharray="6 18"/>
          ${inOil ? `<g fill="none" stroke="var(--fig-blue)" stroke-width="1.5"
             opacity=".6" marker-end="url(#${id}-arrow)">
            <path d="M368 86 Q387 74 385 60"/>
            <path d="M368 108 Q387 120 385 134"/>
          </g>` : ''}
        </g>`}

        <g fill="var(--fig-ink)" font-size="16" text-anchor="middle">
          <text x="86" y="${labelY}">${inOil ? 'Impeller' : 'Desk fan'}</text>
          <text x="334" y="${labelY}">${inOil ? 'Turbine' : 'Pinwheel'}</text>
          ${housed ? '<text data-shell x="210" y="205">Back to the impeller</text><text data-bath x="210" y="205">Oil spreads into the bath</text>' : ''}
        </g>
      </svg>`;
  }

  // One oblique projection, viewed from the engine end. The impeller's back
  // faces us, while the turbine hides the near end of its shaft.
  function rotatingWheels(id) {
    function shaft(start, end) {
      var outline = `M${start} -10 H${end} a5.5 10 0 0 1 0 20 H${start} Z`;
      return `
        <g stroke="currentColor" stroke-width="1.5">
          <path d="${outline}" fill="var(--fig-fill)"/>
          <path d="${outline}" fill="currentColor" fill-opacity=".4"/>
          <path d="${outline}" fill="url(#${id}-shaft-shade)"/>
          <path data-stripe d="M${start} 0 H${end}" stroke-width="3"/>
        </g>`;
    }
    function plane(x) {
      return `<rect data-plane x="${x}" y="-89" width="42" height="178"
                    stroke="var(--fig-green)" stroke-width="1.6" fill="var(--fig-green)"
                    fill-opacity=".21" vector-effect="non-scaling-stroke"/>`;
    }
    var ribs = Array.from({ length: 8 }, function (_, i) {
      return `<path transform="rotate(${i * 45})" d="M29 0 H60" stroke-width="4" stroke-linecap="round"/>`;
    }).join('');
    var vanes = Array.from({ length: WHEEL_BLADE_COUNT }, function (_, i) {
      return `<path transform="rotate(${i * 360 / WHEEL_BLADE_COUNT})" d="M20 0 L79 0 L75 5 Z"/>`;
    }).join('');
    return `
      <svg viewBox="0 0 360 268" role="img" aria-label="From the engine end, the impeller and turbine are shown apart. The green planes indicate the longitudinal section. In Show blades mode the planes remain fixed while the wheels turn.">
        <defs>
          <linearGradient id="${id}-shaft-shade" x2="0" y2="100%">
            <stop offset="0" stop-color="white" stop-opacity=".15"/>
            <stop offset=".25" stop-color="white" stop-opacity=".56"/>
            <stop offset=".55" stop-color="white" stop-opacity="0"/>
            <stop offset="1" stop-color="black" stop-opacity=".28"/>
          </linearGradient>
        </defs>
        <rect y="4" width="360" height="260" rx="10" fill="var(--fig-fill)"/>
        <g data-powered-rotation data-wheel-view transform="translate(120 118)" color="var(--fig-orange)">
          <g stroke="currentColor" stroke-width="1.6" fill="currentColor">
            <path d="M0 -84 A46.2 84 0 0 1 0 84 C-84 84 -84 -84 0 -84 Z" fill-opacity=".42"/>
            <ellipse cx="-12" rx="44" ry="79" fill="var(--fig-fill)"/>
            <g transform="translate(-20 0) scale(.55 1)">
              <circle r="68" fill-opacity=".22" stroke-width="2.5"/>
              <g data-wheel-detail stroke-opacity=".52">${ribs}</g>
            </g>
            <ellipse cx="-30" rx="12" ry="22" fill="var(--fig-fill)"/>
            <ellipse cx="-30" rx="12" ry="22" fill-opacity=".4"/>
          </g>
          ${plane(-34)}
          ${shaft(-105, -30)}
          <g transform="translate(-105 0) scale(.55 1)" stroke="currentColor" stroke-width="2">
            <circle r="10" fill="var(--fig-fill)"/>
            <circle r="10" fill="currentColor" fill-opacity=".3"/>
            <path data-end-mark d="M7 0 H3" stroke="var(--fig-ink)" stroke-width="3" stroke-linecap="round"/>
          </g>
        </g>
        <g data-driven-rotation data-wheel-view transform="translate(240 118)" color="var(--fig-blue)">
          ${shaft(42, 105)}
          <path d="M0 -84 C84 -84 84 84 0 84 Z" fill="var(--fig-fill)"/>
          <path d="M0 -84 C84 -84 84 84 0 84 Z" fill="currentColor" fill-opacity=".45" stroke="currentColor" stroke-width="1.5"/>
          <g transform="scale(.55 1)" stroke="currentColor" stroke-width="2">
            <circle r="84" fill="var(--fig-fill)"/>
            <circle r="79" fill="currentColor" fill-opacity=".12"/>
            <g data-wheel-detail fill="currentColor" fill-opacity=".45" stroke-width="1.2">${vanes}</g>
            <circle r="53" fill="none" stroke="var(--fig-fill)" stroke-width="12"/>
            <circle r="53" fill="none" stroke-width="12" stroke-opacity=".4"/>
            <circle r="22" fill="var(--fig-fill)"/>
            <circle r="16" fill="currentColor" fill-opacity=".4"/>
            <circle r="8" fill="var(--fig-ink)"/>
          </g>
          ${plane(-8)}
        </g>
        <g fill="var(--fig-ink)" text-anchor="middle" font-size="16">
          <text x="111" y="229">Impeller</text><text x="249" y="229">Turbine</text>
          <text x="111" y="251" data-input-rpm/><text x="249" y="251" data-output-rpm/>
        </g>
      </svg>`;
  }

  function couplingCutaway(id, { compareStator = false, showLockup = false } = {}) {
    // A section through both sides of the two half-doughnut shells and their inner rings.
    var acrossCentre = 'translate(0 236) scale(1 -1)';
    // Trace the shaft and wheel as one outline only when they turn together.
    var hub = compareStator ? 'V107 H134.44 V129 H190 V130' : 'V130';
    var shell = `M207 14 C171 14 145 34 145 60 C145 83 163 99 190 106 ${hub} ` +
      'C163 137 145 153 145 176 C145 202 171 222 207 222 V214 ' +
      'C176 214 153 198 153 176 C153 156 172 142 198 137 V99 ' +
      'C172 94 153 80 153 60 C153 38 176 22 207 22 Z';
    var channel = 'M207 22 C176 22 153 38 153 60 C153 80 172 94 198 99 H207 Z';
    var innerRing = 'M207 45 C191 45 179 51 179 60 C179 69 191 75 207 75 Z';
    var wheel = `
      <g fill="currentColor">
        <path d="${channel}" fill-opacity=".12"/>
        <path d="${channel}" fill-opacity=".12" transform="${acrossCentre}"/>
      </g>
      <g fill="currentColor" fill-opacity=".32" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round">
        <path d="${shell}"/>
        <path d="${innerRing}"/>
        <path d="${innerRing}" transform="${acrossCentre}"/>
      </g>`;
    var loop = 'M210 33 C238 33 256 45 256 60 C256 75 235 87 210 87 ' +
      'C185 87 164 75 164 60 C164 45 182 33 210 33 Z';
    var arrows = 'M209 29 L219 33 L209 37 Z M211 83 L201 87 L211 91 Z';
    // These blade edges frame the return channel. The oil crosses between them.
    var statorBlades = 'M197 73 C205 76 214 73 223 71 L222 78 C213 81 204 83 197 80 Z ' +
      'M197 95 C205 96 214 92 223 93 L220 99 C212 98 206 103 197 102 Z';
    var mirror = 'translate(420 0) scale(-1 1)';
    var leftWheel = showLockup ? 'blue' : 'orange';
    var rightWheel = showLockup ? 'orange' : 'blue';
    var height = showLockup ? 284 : 268;
    var drawing = 'A section through the two curved wheels of a fluid coupling, with a short rotating shaft on each side. Blue arrows show oil flowing outward through the orange impeller, crossing the gap into the blue turbine at the rim, and flowing inward through the turbine before crossing back near the centre.';
    if (compareStator) drawing = 'A cutaway of the fluid coupling with an optional stator. A dashed box marks the oil return passage shown in the close-up below.';
    if (showLockup) drawing = 'A torque converter cutaway. The orange cover turns with the engine and drives the impeller at the right. The blue clutch plate sits between the cover and turbine and is connected to the gearbox shaft.';

    var split = !compareStator && !showLockup;
    var bladeSection = `<path d="${channel} ${innerRing}" fill-rule="evenodd"
                              fill="url(#${id}-hatch)" stroke="currentColor" stroke-width="1.5"/>`;
    if (split) drawing = 'Fixed cutaway. Oil flows out through the impeller, across the rim and back through the turbine.';
    function shaftStripe(side, length) {
      return `<path data-${side}-rotation data-shaft-stripe d="M0 0 H${length}"
              stroke="currentColor" stroke-width="2.5"/>`;
    }

    return `
      ${split ? `<div class="coupling-views">
        <div>3D view${rotatingWheels(id)}</div>
        <svg class="coupling-view-arrow" viewBox="0 0 36 30" aria-hidden="true">
          <path d="M3 15 H32 M21 4 L32 15 L21 26" fill="none" stroke="currentColor"
                stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
        <div><div class="coupling-force-help">Longitudinal section (green planes)</div>` : '<div class="coupling-section-help"></div>'}
      <svg viewBox="${split ? '30 0 360' : '0 0 420'} ${height}" role="img" aria-label="${drawing}">
        <rect x="0" y="4" width="420" height="${height - 8}" rx="10" fill="var(--fig-fill)"/>
        ${showLockup ? `
          <path d="M86 40 Q86 7 119 7 H217 V14 H119 Q93 14 93 40 V196 Q93 222 119 222 H217 V229 H119 Q86 229 86 196 V129 H37 V107 H86 Z"
                fill="var(--fig-orange)" fill-opacity=".35" stroke="var(--fig-orange)" stroke-width="1.5"/>` : ''}
        <g transform="translate(210 0) scale(1.35 1) translate(-210 0)">
          <g color="var(--fig-${leftWheel})">${wheel}</g>
          <g color="var(--fig-${rightWheel})" transform="${mirror}">${wheel}</g>
          ${split ? `<g data-blade-sections display="none" aria-hidden="true">
            <defs>
              <pattern id="${id}-hatch" patternUnits="userSpaceOnUse" width="6" height="6">
                <path d="M0 6 L6 0" stroke="var(--fig-ink)" stroke-opacity=".48" stroke-width="1.6"/>
              </pattern>
              <g id="${id}-blade-pair">${bladeSection}<g transform="${acrossCentre}">${bladeSection}</g></g>
            </defs>
            <use data-impeller-blades href="#${id}-blade-pair" color="var(--fig-orange)"/>
            <use data-turbine-blades href="#${id}-blade-pair" color="var(--fig-blue)" transform="${mirror}"/>
          </g>` : ''}
          ${compareStator || showLockup ? `<g data-stator ${compareStator ? 'style="display:none"' : ''} fill="var(--fig-green)"
                ${showLockup ? `transform="${mirror}"` : ''}>
            <path d="M207 98 H213 V138 H207 Z"/>
            <path d="${statorBlades}"/>
            <path d="${statorBlades}" transform="${acrossCentre}"/>
          </g>` : ''}

          <g data-flow aria-hidden="true" ${showLockup ? `transform="${mirror}"` : ''}>
            <g fill="none" stroke="var(--fig-blue)" stroke-width="1.6" opacity=".55">
              <path d="${loop}"/>
              <path d="${loop}" transform="${acrossCentre}"/>
            </g>
            <g data-flow-motion fill="none" stroke="var(--fig-blue)" stroke-width="3" stroke-dasharray="6 18">
              <path d="${loop}"/>
              <path d="${loop}" transform="${acrossCentre}"/>
            </g>
            <g fill="var(--fig-blue)">
              <path d="${arrows}"/>
              <path d="${arrows}" transform="${acrossCentre}"/>
            </g>
          </g>
          ${compareStator ? `<rect x="184" y="76" width="52" height="23" rx="4"
                fill="none" stroke="var(--fig-muted)" stroke-width="1.2" stroke-dasharray="3 3"/>` : ''}
        </g>

        ${showLockup ? `
          <!-- The turbine shaft passes freely through the stator and impeller hubs. -->
          <path d="M180 111 H200 V109 H240 V127 H200 V125 H180 Z" fill="var(--fig-fill)"/>
          <path d="M115 112 H183 V111 H194 V112 H312 V124 H194 V125 H183 V124 H115Z"
                fill="var(--fig-blue)" fill-opacity=".32"/>
          <path d="M115 112 H183 V110 M194 110 V112 H312 V124 H194 V126 M183 126 V124 H115"
                fill="none" stroke="var(--fig-blue)" stroke-width="1.6"/>` : ''}
        ${split ? '' : `<g color="var(--fig-orange)" transform="translate(${showLockup ? 37 : 108} 118)">
          ${shaftStripe('powered', showLockup ? 49 : 75)}
        </g>
        <g color="var(--fig-blue)" transform="translate(312 118) scale(-1 ${showLockup ? 0.5 : 1})">
          ${shaftStripe('driven', showLockup ? 197 : 75)}
        </g>`}
        ${showLockup ? `
          <g data-lockup-disc style="transition: transform 160ms ease">
            <path d="M110 40 H116 V111 H132 V125 H116 V196 H110 Z" fill="var(--fig-blue)"/>
            <path d="M107 40 H110 V83 H107 Z M107 153 H110 V196 H107 Z" fill="var(--fig-ink)"/>
          </g>
          <g fill="var(--fig-ink)" font-size="14" text-anchor="middle">
            <text x="40" y="35">Cover</text>
            <path d="M63 33 L86 41" fill="none" stroke="var(--fig-muted)"/>
            <text x="40" y="70">Lock-up</text>
            <text x="40" y="88">clutch</text>
            <path data-lockup-leader d="M66 80 H106" fill="none" stroke="var(--fig-muted)" stroke-dasharray="2 2"/>
            <text x="41" y="147">Engine</text>
            <text x="347" y="147">Gearbox</text>
            <text x="143" y="250">Turbine</text>
            <text x="278" y="250">Impeller</text>
          </g>` : `<g fill="var(--fig-ink)" font-size="16" text-anchor="middle">
          <text x="${split ? 93 : 73}" y="${split ? 123 : 157}">Impeller</text>
          <text x="${split ? 327 : 347}" y="${split ? 123 : 157}">Turbine</text>
        </g>`}
        <g transform="translate(${compareStator ? 112 : 172} ${showLockup ? 267 : 246})" aria-hidden="true">
          <path d="M0 0 H19" stroke="var(--fig-blue)" stroke-width="2"/>
          <path d="M17 -4 L26 0 L17 4 Z" fill="var(--fig-blue)"/>
          <text x="33" y="5" font-size="14" fill="var(--fig-ink)">Oil flow</text>
        </g>
        ${compareStator ? `
          <g data-stator-key style="display:none" aria-hidden="true">
            <path d="M234 241 H247 V251 H234 Z" fill="var(--fig-green)"/>
            <text x="254" y="251" font-size="14" fill="var(--fig-ink)">Stator</text>
          </g>` : ''}
      </svg>
      ${split ? `</div>
        <div class="coupling-blade-choice" role="radiogroup" aria-label="Longitudinal section">
          <label><input type="radio" name="${id}-section" checked> Flow only</label>
          <label><input type="radio" name="${id}-section" data-show-blades> Show blades</label>
        </div>
      </div>` : ''}`;
  }

  function returnPassage(id) {
    var impellerBlade = 'M53 75 Q71 84 96 92 L96 99 Q70 91 53 83 Z';
    var statorBlade = 'M252 91 C224 110 193 117 167 107 L160 102 C191 108 220 100 247 84 Z';
    var turbineBlades = 'M348 57 Q366 50 381 54 V61 Q364 57 348 64 Z M348 80 Q369 75 381 79 V86 Q365 81 348 87 Z';
    return `
      <svg viewBox="0 0 420 202" role="img" aria-label="Close-up of the boxed passage. Oil returns from the turbine on the right toward the rising orange impeller blades on the left.">
        <defs>
          <clipPath id="${id}-impeller-window"><rect x="50" y="46" width="49" height="94"/></clipPath>
          <marker id="${id}-passage-arrow" viewBox="0 0 9 9" markerWidth="10" markerHeight="10"
                  markerUnits="userSpaceOnUse" refX="0" refY="4.5" orient="auto">
            <path d="M0 0 L9 4.5 L0 9 Z" fill="var(--fig-blue)"/>
          </marker>
        </defs>
        <rect x="0" y="4" width="420" height="194" rx="10" fill="var(--fig-fill)"/>
        <g font-size="14" fill="var(--fig-ink)" text-anchor="middle">
          <text x="210" y="27" font-weight="600">Close-up of the return passage</text>
          <text x="74" y="52">Impeller</text>
          <text x="360" y="52">Turbine</text>
        </g>
        <g transform="translate(0 19)">
        <g clip-path="url(#${id}-impeller-window)">
          <g data-impeller-travel fill="var(--fig-orange)">
            ${[-1, 0, 1, 2, 3].map(function (i) {
              return `<path d="${impellerBlade}" transform="translate(0 ${i * IMPELLER_BLADE_PITCH})"/>`;
            }).join('')}
          </g>
        </g>
        <path d="${turbineBlades}" fill="var(--fig-blue)" fill-opacity=".65"/>
        <g data-passage-stator style="display:none">
          <g fill="var(--fig-green)">
            <path d="${statorBlade}"/>
            <path d="${statorBlade}" transform="translate(0 25)"/>
          </g>
          <text x="207" y="33" fill="var(--fig-green)" font-size="14" text-anchor="middle">Fixed stator</text>
        </g>
        <path data-return-path fill="none" stroke="var(--fig-blue)" stroke-width="1.8"
              marker-end="url(#${id}-passage-arrow)"/>
        <path data-return-motion fill="none" stroke="var(--fig-blue)" stroke-width="3.5" stroke-dasharray="6 18"/>
        </g>
        <g data-oil-force font-size="15" font-weight="600">
          <path data-force-vector d="M38 137 V88 H34 L40 76 L46 88 H42 V137 Z"/>
          <path data-force-key d="M118.5 186 V174 H115 L120 166 L125 174 H121.5 V186 Z"/>
          <text x="132" y="182">Oil force on the blade</text>
        </g>
      </svg>`;
  }

  function rotationRenderer(element) {
    if (element.hasAttribute('data-shaft-stripe')) {
      return function (angle) {
        var phase = angle * Math.PI / 180;
        element.setAttribute('transform', `translate(0 ${9 * Math.sin(phase)})`);
        element.setAttribute('opacity', Math.max(0, Math.cos(phase)));
      };
    }
    if (!element.hasAttribute('data-wheel-view')) {
      return function (angle) { element.setAttribute('transform', `rotate(${angle})`); };
    }
    var plane = element.querySelector('[data-plane]');
    var detail = element.querySelector('[data-wheel-detail]');
    var end = element.querySelector('[data-end-mark]');
    var stripe = element.querySelector('[data-stripe]');
    return function (angle, fixedPlane) {
      // In Flow only, rotate the diameter to illustrate the invariant trough profile.
      // In Show blades, use a common stationary vertical section for both wheels.
      var phase = angle * Math.PI / 180;
      var sin = Math.sin(phase);
      var cos = Math.cos(phase);
      plane.setAttribute('transform', fixedPlane ? 'matrix(1 0 0 1 0 0)' :
        `matrix(1 0 ${-0.55 * sin} ${cos} 0 0)`);
      detail.setAttribute('transform', `rotate(${angle})`);
      if (end) end.setAttribute('transform', `rotate(${angle})`);
      stripe.setAttribute('transform', `translate(${5.5 * cos} ${9 * sin}) scale(1 ${Math.max(0, cos)})`);
    };
  }

  function animateMotion(root) {
    var poweredRotation = rotationRenderer(root.querySelector('[data-powered-rotation]'));
    var drivenRotation = rotationRenderer(root.querySelector('[data-driven-rotation]'));
    var impellerTravel = root.querySelector('[data-impeller-travel]');
    var flowMotion = root.querySelector('[data-flow-motion]');
    var returnMotion = root.querySelector('[data-return-motion]');
    var poweredRpm = 0;
    var drivenRpm = 0;
    var poweredAngle = 0;
    var drivenAngle = 24;
    var impellerOffset = 0;
    var freewheeling = false;
    var flowOffset = 0;
    var frame = null;
    var previousTime = null;
    var choice = root.querySelector('[data-show-blades]');
    var sections = root.querySelector('[data-blade-sections]');
    var impellerBlades = root.querySelector('[data-impeller-blades]');
    var turbineBlades = root.querySelector('[data-turbine-blades]');

    // The vertical plane crosses opposite blades together. With 16 blades,
    // crossings occur at multiples of the blade pitch (including 90 degrees).
    // Soften the edges of each crossing.
    function bladeOpacity(angle) {
      return Math.pow((1 + Math.cos(angle * WHEEL_BLADE_COUNT * Math.PI / 180)) / 2, 3);
    }

    function drawBlades() {
      impellerBlades.setAttribute('opacity', bladeOpacity(poweredAngle));
      turbineBlades.setAttribute('opacity', bladeOpacity(drivenAngle));
    }

    function updateBladeView() {
      sections.setAttribute('display', choice.checked ? 'inline' : 'none');
      if (choice.checked) drawBlades();
      // Redraw immediately, even when the speed slider is at zero.
      poweredRotation(poweredAngle, choice.checked);
      drivenRotation(drivenAngle, choice.checked);
    }

    if (choice) {
      choice.closest('.coupling-blade-choice').addEventListener('change', updateBladeView);
      updateBladeView();
    }

    function animate(now) {
      frame = null;
      if (!root.isConnected || poweredRpm === 0) return;

      // Cap the step when returning from a background tab, and slow rotation for visibility.
      var elapsed = previousTime === null ? 0 : Math.min((now - previousTime) / 1000, 0.05);
      previousTime = now;
      var showingBlades = choice && choice.checked;
      // Use the same slow playback rate in both section views; the radio
      // buttons change visibility, not the speed. Keep other stages unchanged.
      var playback = choice ? 0.035 / 0.16 : 1;
      var rotationRate = 0.16 * playback;
      poweredAngle = (poweredAngle + poweredRpm * elapsed * rotationRate) % 360;
      drivenAngle = (drivenAngle + drivenRpm * elapsed * rotationRate) % 360;
      if (showingBlades) drawBlades();
      poweredRotation(poweredAngle, showingBlades);
      drivenRotation(drivenAngle, showingBlades);
      var flowRate = (freewheeling ? 0.035 : 0.07) * playback;
      flowOffset = (flowOffset + poweredRpm * elapsed * flowRate) % 24;
      flowMotion.setAttribute('stroke-dashoffset', -flowOffset);
      if (returnMotion) returnMotion.setAttribute('stroke-dashoffset', -flowOffset);
      if (impellerTravel) {
        // One blade leaves the window as the next enters at the bottom.
        impellerOffset = (impellerOffset + elapsed * poweredRpm * 0.035) % IMPELLER_BLADE_PITCH;
        impellerTravel.setAttribute('transform', `translate(0 ${-impellerOffset})`);
      }
      frame = requestAnimationFrame(animate);
    }

    return function setSpeeds(inputRpm, outputRpm, statorFreewheels = false) {
      poweredRpm = inputRpm;
      drivenRpm = outputRpm;
      freewheeling = statorFreewheels;
      if (poweredRpm > 0 && frame === null) {
        previousTime = null;
        frame = requestAnimationFrame(animate);
      }
    };
  }

  function updateReturnPassage(root) {
    var stator = root.querySelector('[data-stator]');
    var key = root.querySelector('[data-stator-key]');
    var passageStator = root.querySelector('[data-passage-stator]');
    var returnPath = root.querySelector('[data-return-path]');
    var returnMotion = root.querySelector('[data-return-motion]');
    return function drawPassage(path, installed) {
      stator.style.display = key.style.display = passageStator.style.display = installed ? '' : 'none';
      returnPath.setAttribute('d', path);
      returnMotion.setAttribute('d', path);
    };
  }

  function makeStatorComparison(root, id) {
    root.innerHTML = `
      ${couplingCutaway(id, { compareStator: true })}
      <div class="coupling-controls coupling-stator-choice" role="group" aria-label="Compare the return flow">
        <button type="button" data-no-stator>Without stator</button>
        <button type="button" data-with-stator>With stator</button>
      </div>
      ${returnPassage(id)}
      <div class="w-readout" aria-live="polite">
        <div data-return-status></div>
        <div>Impeller at ${PULL_AWAY_INPUT_RPM} rpm · <strong>${EXAMPLE_INPUT_TORQUE} N·m</strong></div>
        <div>Turbine at ${PULL_AWAY_OUTPUT_RPM} rpm · <strong data-output-torque></strong></div>
      </div>`;

    var without = root.querySelector('[data-no-stator]');
    var withStator = root.querySelector('[data-with-stator]');
    var force = root.querySelector('[data-oil-force]');
    var vector = root.querySelector('[data-force-vector]');
    var key = root.querySelector('[data-force-key]');
    var outputTorque = root.querySelector('[data-output-torque]');
    var status = root.querySelector('[data-return-status]');
    var drawPassage = updateReturnPassage(root);

    function update(installed) {
      without.setAttribute('aria-pressed', String(!installed));
      withStator.setAttribute('aria-pressed', String(installed));
      // Only the tangential component of the returning oil's force is shown.
      force.setAttribute('fill', installed ? 'var(--fig-green)' : 'var(--fig-red)');
      vector.setAttribute('transform', installed ? '' : 'rotate(180 40 106.5)');
      key.setAttribute('transform', installed ? '' : 'rotate(180 120 176)');
      drawPassage(installed ? REDIRECTED_RETURN : PULL_AWAY_RETURN, installed);
      outputTorque.textContent = (EXAMPLE_INPUT_TORQUE + (installed ? EXAMPLE_STATOR_REACTION : 0)) + ' N·m';
      status.textContent = installed ? 'The stator turns the oil upward so it pushes the impeller blades in the direction they move.' :
        'The returning oil pushes down against the rising impeller blades.';
    }

    without.addEventListener('click', function () { update(false); });
    withStator.addEventListener('click', function () { update(true); });
    update(false);
    var setSpeeds = animateMotion(root);
    setSpeeds(PULL_AWAY_INPUT_RPM, PULL_AWAY_OUTPUT_RPM);
  }

  function makeLockupComparison(root, id) {
    root.innerHTML = `
      ${couplingCutaway(id, { showLockup: true })}
      <div class="coupling-controls" role="group" aria-label="Compare lock-up clutch positions">
        <button type="button" data-lockup-open>Clutch open</button>
        <button type="button" data-lockup-closed>Clutch locked</button>
      </div>
      <div class="w-readout" aria-live="polite">
        <div data-lockup-status></div>
        <div>Impeller at ${CRUISE_INPUT_RPM} rpm · Turbine at <span data-turbine-speed></span> rpm</div>
        <div><strong data-lockup-slip></strong> rpm of slip</div>
        <div class="fan-energy">
          <div class="fan-energy-bar" aria-hidden="true">
            <span data-fan-turning></span><span data-fan-air-heat></span>
          </div>
          <div class="fan-energy-labels">
            <span><strong data-fan-turning-share></strong> reaches the gearbox</span>
            <span><strong data-fan-air-heat-share></strong> becomes slip heat</span>
          </div>
        </div>
      </div>`;

    var open = root.querySelector('[data-lockup-open]');
    var closed = root.querySelector('[data-lockup-closed]');
    var disc = root.querySelector('[data-lockup-disc]');
    var leader = root.querySelector('[data-lockup-leader]');
    var flow = root.querySelector('[data-flow]');
    var status = root.querySelector('[data-lockup-status]');
    var turbineSpeed = root.querySelector('[data-turbine-speed]');
    var slip = root.querySelector('[data-lockup-slip]');
    var outputBar = root.querySelector('[data-fan-turning]');
    var heatBar = root.querySelector('[data-fan-air-heat]');
    var outputShare = root.querySelector('[data-fan-turning-share]');
    var heatShare = root.querySelector('[data-fan-air-heat-share]');
    var setSpeeds = animateMotion(root);

    function show(locked) {
      var outputRpm = locked ? CRUISE_INPUT_RPM : CRUISE_OPEN_OUTPUT_RPM;
      var outputPercent = Math.round(100 * outputRpm / CRUISE_INPUT_RPM);
      open.setAttribute('aria-pressed', String(!locked));
      closed.setAttribute('aria-pressed', String(locked));
      disc.style.transform = locked ? 'translateX(-14px)' : 'translateX(0px)';
      leader.setAttribute('d', locked ? 'M66 80 H92' : 'M66 80 H106');
      flow.style.display = locked ? 'none' : '';
      status.textContent = locked ? 'The clutch drives the gearbox shaft directly. The impeller and turbine now turn at the same speed, so the oil spins with them and very little circulates between them.' :
        'The clutch is clear of the cover. Moving oil drives the turbine.';
      turbineSpeed.textContent = outputRpm;
      slip.textContent = CRUISE_INPUT_RPM - outputRpm;
      outputBar.style.width = outputShare.textContent = outputPercent + '%';
      heatBar.style.width = heatShare.textContent = (100 - outputPercent) + '%';
      setSpeeds(CRUISE_INPUT_RPM, outputRpm, true);
    }

    open.addEventListener('click', function () { show(false); });
    closed.addEventListener('click', function () { show(true); });
    show(false);
  }

  function make(root) {
    var id = 'coupling-fans-' + ++widgetCount;
    var stage = root.dataset.couplingStage;
    if (stage === 'stator') {
      makeStatorComparison(root, id);
      return;
    }
    if (stage === 'lockup') {
      makeLockupComparison(root, id);
      return;
    }
    var cutaway = stage === 'shaped-wheels';
    var compareHousing = stage === 'housing';
    var housed = cutaway || compareHousing;
    var inOil = housed || stage === 'oil';
    root.innerHTML = `
      ${cutaway ? couplingCutaway(id) : fanDiagram(id, inOil, compareHousing)}
      ${compareHousing ? '<label><input type="checkbox" data-housing checked> Fit the housing</label>' : ''}
      <div class="w-controls">
        <label for="${id}-speed" data-speed-label></label>
        <input id="${id}-speed" data-speed type="range" min="0" max="${MAX_RPM}" step="50" value="800">
        <output for="${id}-speed" data-speed-value></output>
        <label for="${id}-resistance" data-resistance-label></label>
        <input id="${id}-resistance" data-resistance type="range" min="0" max="100" step="5" value="0">
        <output for="${id}-resistance" data-resistance-value></output>
      </div>
      <div class="w-readout" aria-live="polite">
        <div><span data-power-label></span> <strong data-fan-watts></strong> <span data-power-context></span></div>
        <div data-fan-status></div>
        <div class="fan-energy">
          <strong data-energy-title></strong>
          <div class="fan-energy-bar" aria-hidden="true">
            <span data-fan-turning></span><span data-fan-air-heat></span>
          </div>
          <div class="fan-energy-labels" data-fan-energy-labels>
            <span><strong data-fan-turning-share></strong> <span data-turning-label></span></span>
            <span><strong data-fan-air-heat-share></strong> <span data-heat-label></span></span>
          </div>
          <div data-fan-no-airflow hidden>The fluid is still.</div>
        </div>
      </div>`;

    var speed = root.querySelector('[data-speed]');
    var resistance = root.querySelector('[data-resistance]');
    var speedValue = root.querySelector('[data-speed-value]');
    var resistanceValue = root.querySelector('[data-resistance-value]');
    var powerValue = root.querySelector('[data-fan-watts]');
    var readout = root.querySelector('[data-fan-status]');
    var flow = root.querySelector('[data-flow]');
    var turningSegment = root.querySelector('[data-fan-turning]');
    var airHeatSegment = root.querySelector('[data-fan-air-heat]');
    var turningShare = root.querySelector('[data-fan-turning-share]');
    var airHeatShare = root.querySelector('[data-fan-air-heat-share]');
    var energyLabels = root.querySelector('[data-fan-energy-labels]');
    var noAirflow = root.querySelector('[data-fan-no-airflow]');
    var setSpeeds = animateMotion(root);

    function update() {
      var drag = resistance.valueAsNumber;
      var freeSpeedRatio = housed ? 0.94 : (inOil ? 0.85 : 0.6);
      var speedRatio = freeSpeedRatio * (1 - drag / 100);
      var poweredRpm = speed.valueAsNumber;
      var drivenRpm = poweredRpm * speedRatio;
      if (cutaway) {
        root.querySelector('[data-input-rpm]').textContent = poweredRpm + ' rpm';
        root.querySelector('[data-output-rpm]').textContent = Math.round(drivenRpm) + ' rpm';
      }
      setSpeeds(poweredRpm, drivenRpm);
      var blowing = poweredRpm > 0;
      var loadFactor = housed ? 0.65 + 0.7 * (1 - speedRatio) : 1;
      var watts = FULL_SPEED_WATTS * (poweredRpm / MAX_RPM) ** 3 * (inOil ? OIL_DENSITY_RATIO : 1) * loadFactor;
      speedValue.textContent = poweredRpm + ' rpm';
      if (watts >= 1000) {
        powerValue.textContent = Math.round(watts / 100) / 10 + ' kW';
      } else {
        powerValue.textContent = (blowing && watts < 0.1 ? 'less than 0.1' : Math.round(watts * 10) / 10) + ' W';
      }
      resistanceValue.textContent = drag === 100 ? 'Held still' : drag + '%';
      resistance.setAttribute('aria-valuetext', resistanceValue.textContent);
      flow.style.display = blowing ? '' : 'none';

      if (!blowing) {
        readout.textContent = inOil ? 'Both wheels are stopped.' : 'The fan and pinwheel are stopped.';
      } else if (drag === 100) {
        readout.textContent = inOil ? 'The moving oil still pushes on the stationary turbine.' :
          'The fan keeps blowing while you hold the pinwheel still.';
      } else {
        var drivenPart = inOil ? 'oil turns the turbine' : 'air turns the pinwheel';
        readout.textContent = 'The moving ' + drivenPart + ' at ' + Math.round(drivenRpm) + ' rpm.';
      }

      var torqueShare = housed ? 1 : 0.5;
      var turningPercent = blowing ? Math.round(100 * torqueShare * speedRatio) : 0;
      var airHeatPercent = blowing ? 100 - turningPercent : 0;
      turningSegment.style.width = turningShare.textContent = turningPercent + '%';
      airHeatSegment.style.width = airHeatShare.textContent = airHeatPercent + '%';
      energyLabels.hidden = !blowing;
      noAirflow.hidden = blowing;
    }

    function updateLayout() {
      var medium = inOil ? 'oil' : 'air';
      root.querySelector('[data-speed-label]').textContent = inOil ? 'Impeller speed' : 'Fan speed';
      root.querySelector('[data-resistance-label]').textContent = inOil ? 'Turbine resistance' : 'Pinwheel resistance';
      root.querySelector('[data-power-label]').textContent = inOil ? 'Impeller needs' : 'Fan draws';
      root.querySelector('[data-power-context]').textContent = inOil ? 'to hold this speed.' : 'from the socket.';
      root.querySelector('[data-energy-title]').textContent = inOil ? "Where the oil's energy goes" :
        "Where the airflow's energy goes";
      root.querySelector('[data-turning-label]').textContent = inOil ? 'turns the turbine' : 'turns the pinwheel';
      root.querySelector('[data-heat-label]').textContent = housed ? 'warms the oil' : medium + ' motion and heat';
      update();
    }

    if (compareHousing) {
      var housing = root.querySelector('[data-housing]');
      function showHousing() {
        housed = housing.checked;
        root.querySelectorAll('[data-shell], [data-bath]').forEach(function (part) {
          part.style.display = part.hasAttribute('data-shell') === housed ? '' : 'none';
        });
        updateLayout();
      }
      housing.addEventListener('change', showHousing);
      showHousing();
    } else {
      updateLayout();
    }
    speed.addEventListener('input', update);
    resistance.addEventListener('input', update);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['coupling-fans'] = function (root) {
    make(root);
    var host = root.querySelector('.coupling-section-help, .coupling-force-help');
    if (!host) return;
    var help = GuideKit.helpButton(host);
    var force = host.classList.contains('coupling-force-help');
    help.button.title = force ? 'What turns the turbine?' : 'Where is the cut?';
    help.button.setAttribute('aria-label', help.button.title);
    help.panel.setAttribute('aria-label', help.button.title);
    if (force) {
      help.panel.innerHTML = `
        <p>The blue arrows in the section show how the oil circulates. The impeller
        also sets the oil spinning. As the turbine blades redirect the oil, the oil
        pushes on them.</p>
        <img src="img/fluid-coupling-wheels.svg#fc-force"
             alt="Looking into the turbine, a push to the right on the far blade turns the wheel clockwise.">
        <p>The green arrow shows the part of that push that turns the turbine.
        This <strong>tangential force</strong> points into or out of the page at the
        cut, so you can’t see it in the section.</p>`;
      return;
    }
    var view = root.dataset.couplingStage === 'lockup' ? 'fc-lockup' : 'fc-cut';
    help.panel.innerHTML = `
      <p>This illustration shows a slice along the shaded plane. Imagine placing the wheels
      face to face, then looking straight at the cut with the shafts horizontal.
      The cutaway hides the impeller and turbine blades so you can follow the oil flow
      more easily.</p>
      <img src="img/fluid-coupling-wheels.svg#${view}"
           alt="The cutting plane passes through each hub and crosses the trough on both sides.">`;
  };
})();
