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
  var PASSAGE_BLADE_PITCH = 28;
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
    var drawing = inOil ? 'Oil passes from the impeller to the turbine. In an open bath it disperses. A housing guides it back below the wheels.' :
      'A desk fan blows air onto the folded blades of a paper pinwheel, making it spin.';
    // Both open views use the same streamlines. In the casing, follow one
    // continuous circuit clockwise, including the return below the divider.
    return `
      <svg class="fan-section" viewBox="0 0 420 244" role="img" aria-label="${drawing}">
        <defs>
          <marker id="${id}-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerUnits="userSpaceOnUse"
                  markerWidth="13" markerHeight="13" orient="auto">
            <path d="M0 0L10 5L0 10L2 5Z" fill="var(--fig-blue)"/>
          </marker>
          <path id="${id}-loop" d="M80 95H340 A42 42 0 0 1 340 179H80 A42 42 0 0 1 80 95Z"/>
          <g id="${id}-jet"><path d="M130 95H288"/><path d="M130 115H288"/><path d="M130 135H288"/></g>
        </defs>
        <g fill="var(--fine-ink)" font-size="20" text-anchor="middle" font-weight="600">
          <text x="80" y="30">${inOil ? 'Impeller' : 'Desk fan'}</text>
          <text x="340" y="30">${inOil ? 'Turbine' : 'Pinwheel'}</text>
        </g>
        ${inOil ? `<g data-bath fill="#faefdd" stroke="var(--fine-ink)" stroke-width="1.6">
          <path d="M10 48V196H410V48" />
          <path d="M10 48H410" stroke-dasharray="9 5" stroke-width=".9"/>
        </g>` : `<g fill="var(--fine-edge)" stroke="var(--fine-ink)" stroke-width="1.6">
          <path d="M46 112H55V185H82Q89 185 89 193H24Q24 185 32 185H46Z"/>
          <rect x="25" y="99" width="55" height="32" rx="6"/>
          <path d="M34 106V123M40 106V123M46 106V123M337 115H343V194H337Z"/>
          <ellipse cx="80" cy="115" rx="37" ry="58" fill="var(--fine-face)"/>
          <ellipse cx="80" cy="115" rx="34" ry="54" fill="none" stroke-width=".85"/>
        </g>`}
        ${housed ? `<g data-shell fill="var(--fine-edge)" stroke="var(--fine-ink)" stroke-width="1.6">
          <rect x="9" y="47" width="402" height="153" rx="66"/>
          <rect x="15" y="53" width="390" height="141" rx="60" fill="#faefdd"/>
          <rect x="115" y="151" width="190" height="10" rx="5"/>
        </g>` : ''}
        <g data-flow fill="none" stroke="var(--fig-blue)" stroke-width="1.6">
          ${housed ? `<g data-shell>
            <use href="#${id}-loop"/>
            <use href="#${id}-loop" data-flow-motion stroke-width="3" stroke-dasharray="6 18"/>
            <g marker-end="url(#${id}-arrow)"><path d="M176 95H240"/><path d="M244 179H180"/><path d="M382 134V142"/><path d="M38 142V134"/></g>
          </g>` : ''}
          <g data-bath>
            <use href="#${id}-jet" marker-end="url(#${id}-arrow)"/>
            <use href="#${id}-jet" ${housed ? 'data-return-motion' : 'data-flow-motion'} stroke-width="3" stroke-dasharray="6 18"/>
            ${inOil ? `<g marker-end="url(#${id}-arrow)"><path d="M370 90Q395 81 395 60"/><path d="M370 140Q395 149 395 176"/></g>` : ''}
          </g>
          <g stroke="none" fill="var(--fine-ink)" text-anchor="middle" font-size="19">
            <text x="210" y="79">${inOil ? 'Oil flow' : 'Airflow'}</text>
            ${housed ? '<text data-shell x="210" y="230">Back to the impeller</text>' : ''}
            <text data-bath x="210" y="230">${inOil ? 'Oil spreads into the bath' : 'Air reaches the pinwheel'}</text>
          </g>
        </g>
        <g stroke="var(--fine-ink)" stroke-width="1.6" stroke-linejoin="round">
          <g transform="translate(80 115) scale(.75 1.18)">
            <g data-powered-rotation fill="#ed9c58">${blades}</g>
            <circle r="8" fill="var(--fine-face)"/><circle r="3" fill="var(--fine-ink)"/>
          </g>
          <g transform="translate(340 115) scale(.73 1.12)">
            <g data-driven-rotation fill="#88bad3" transform="rotate(24)">${pinwheel}</g>
            <circle r="6" fill="var(--fine-face)"/>
          </g>
        </g>
      </svg>`;
  }

  // Viewed from the engine end. The impeller back faces us.
  function rotatingWheels(id) {
    function shaft(start, end) {
      var outline = `M${start} -10 H${end} a5.5 10 0 0 1 0 20 H${start} Z`;
      return `
        <g stroke="currentColor" stroke-width="1.5">
          <path d="${outline}" fill="var(--fig-fill)"/>
          <path d="${outline}" fill="currentColor" fill-opacity=".4"/>
          <path d="M${start} -5 H${end}" stroke="var(--fine-paper)"/>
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
        <g fill="var(--fig-ink)" text-anchor="middle" font-size="19" font-weight="600">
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
      <g fill="currentColor" fill-opacity=".46" stroke="var(--fine-ink)" stroke-width="1.45" stroke-linejoin="round">
        <path d="${shell}"/>
        <path d="${innerRing}"/>
        <path d="${innerRing}" transform="${acrossCentre}"/>
      </g>`;
    var loop = 'M210 33 C238 33 256 45 256 60 C256 75 235 87 210 87 ' +
      'C185 87 164 75 164 60 C164 45 182 33 210 33 Z';
    // Follow the tangent at all four quadrants. Reflect heads and dashes
    // together below the shaft and again when the cover drives the right wheel.
    var arrows = 'M205 28L217 33L205 38Z M215 82L203 87L215 92Z ' +
      'M160 65L164 53L168 65Z M252 55L256 67L260 55Z';
    // These blade edges frame the return channel. The oil crosses between them.
    var statorBlades = 'M197 73 C205 76 214 73 223 71 L222 78 C213 81 204 83 197 80 Z ' +
      'M197 95 C205 96 214 92 223 93 L220 99 C212 98 206 103 197 102 Z';
    var mirror = 'translate(420 0) scale(-1 1)';
    var leftWheel = showLockup ? 'blue' : 'orange';
    var rightWheel = showLockup ? 'orange' : 'blue';
    var height = showLockup ? 291 : 268;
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
        <div><div class="coupling-force-help">Longitudinal section (green planes)</div>` : `<div class="coupling-section-help">${showLockup ? 'Cover drives the right wheel' : 'Return near the shaft'}</div>`}
      <svg viewBox="${split ? '64 0 292' : compareStator ? '32 0 356' : '0 0 420'} ${height}" role="img" aria-label="${drawing}">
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
          <g fill="var(--fig-ink)" font-size="17" text-anchor="middle">
            <text x="40" y="35">Cover</text>
            <path d="M69 33 L86 41" fill="none" stroke="var(--fig-muted)"/>
            <text x="40" y="70">Lock-up</text>
            <text x="40" y="88">clutch</text>
            <path data-lockup-leader d="M66 80 H106" fill="none" stroke="var(--fig-muted)" stroke-dasharray="2 2"/>
            <text x="44" y="153">Engine</text>
            <text x="357" y="153">Gearbox</text>
            <text x="143" y="251">Turbine</text>
            <text x="278" y="251">Impeller</text>
          </g>` : `<g fill="var(--fig-ink)" font-size="16" text-anchor="middle">
          <text x="${split ? 100 : 83}" y="${split ? 124 : 154}">Impeller</text>
          <text x="${split ? 320 : 336}" y="${split ? 124 : 154}">Turbine</text>
        </g>`}
        <g data-flow-key transform="translate(${compareStator ? 112 : 162} ${showLockup ? 274 : 246})" aria-hidden="true">
          <g ${showLockup ? 'transform="translate(26 0) scale(-1 1)"' : ''}>
            <path d="M0 0 H19" stroke="var(--fig-blue)" stroke-width="2"/>
            <path d="M17 -4 L26 0 L17 4 Z" fill="var(--fig-blue)"/>
          </g>
          <text x="33" y="5" font-size="17" fill="var(--fig-ink)">Oil flow</text>
        </g>
        ${compareStator ? `
          <g data-stator-key style="display:none" aria-hidden="true">
            <path d="M234 241 H247 V251 H234 Z" fill="var(--fig-green)"/>
            <text x="254" y="251" font-size="17" fill="var(--fig-ink)">Stator</text>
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
    var turbineBlade = 'M348 57 Q366 50 381 54 V61 Q364 57 348 64 Z';
    return `
      <svg viewBox="0 0 420 202" role="img" aria-label="Close-up of the boxed passage. Oil returns from the turbine on the right toward the rising orange impeller blades on the left.">
        <defs>
          <clipPath id="${id}-impeller-window"><rect x="50" y="46" width="49" height="94"/></clipPath>
          <clipPath id="${id}-turbine-window"><rect x="345" y="46" width="40" height="94"/></clipPath>
          <marker id="${id}-passage-arrow" viewBox="0 0 9 9" markerWidth="10" markerHeight="10"
                  markerUnits="userSpaceOnUse" refX="0" refY="4.5" orient="auto">
            <path d="M0 0 L9 4.5 L0 9 Z" fill="var(--fig-blue)"/>
          </marker>
        </defs>
        <rect x="0" y="4" width="420" height="194" rx="10" fill="var(--fig-fill)"/>
        <g font-size="17" fill="var(--fig-ink)" text-anchor="middle">
          <text x="210" y="27" font-weight="600">Close-up of the return passage</text>
          <text x="74" y="52">Impeller</text>
          <text x="360" y="52">Turbine</text>
        </g>
        <g transform="translate(0 19)">
        <g clip-path="url(#${id}-impeller-window)">
          <g data-impeller-travel fill="#ed9c58" stroke="var(--fine-ink)" stroke-width="1.2">
            ${[-1, 0, 1, 2, 3].map(function (i) {
              return `<path d="${impellerBlade}" transform="translate(0 ${i * PASSAGE_BLADE_PITCH})"/>`;
            }).join('')}
          </g>
        </g>
        <g clip-path="url(#${id}-turbine-window)">
          <g data-turbine-travel fill="#88bad3" stroke="var(--fine-ink)" stroke-width="1.2">
            ${[0, 1, 2, 3, 4].map(function (i) {
              return `<path d="${turbineBlade}" transform="translate(0 ${i * PASSAGE_BLADE_PITCH})"/>`;
            }).join('')}
          </g>
        </g>
        <g data-passage-stator style="display:none">
          <g fill="var(--fig-green)">
            <path d="${statorBlade}"/>
            <path d="${statorBlade}" transform="translate(0 29)"/>
          </g>
          <text x="207" y="33" fill="var(--fig-green)" font-size="17" text-anchor="middle">Fixed stator</text>
        </g>
        <path data-return-path fill="none" stroke="var(--fig-blue)" stroke-width="1.8"
              marker-end="url(#${id}-passage-arrow)"/>
        <path data-return-motion fill="none" stroke="var(--fig-blue)" stroke-width="3.5" stroke-dasharray="6 18"/>
        </g>
        <g data-oil-force font-size="17" font-weight="600">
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
    var paused = false;
    if (root.querySelector('.coupling-views, .coupling-section-help')) {
      var pause = document.createElement('button');
      pause.type = 'button';
      pause.className = 'coupling-pause';
      pause.textContent = 'Pause motion';
      root.insertBefore(pause, root.querySelector('.w-controls, .coupling-controls'));
      pause.addEventListener('click', function () {
        paused = !paused;
        pause.textContent = paused ? 'Resume motion' : 'Pause motion';
        if (!paused && poweredRpm > 0 && frame === null) {
          previousTime = null;
          frame = requestAnimationFrame(animate);
        }
      });
    }
    var impellerTravel = root.querySelector('[data-impeller-travel]');
    var flowMotion = root.querySelector('[data-flow-motion]');
    var returnMotion = root.querySelector('[data-return-motion]');
    var poweredRpm = 0;
    var drivenRpm = 0;
    var poweredAngle = 0;
    var drivenAngle = 24;
    var impellerOffset = 0;
    var turbineOffset = 0;
    var turbineTravel = root.querySelector('[data-turbine-travel]');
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
      if (paused || !root.isConnected || poweredRpm === 0) return;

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
        impellerOffset = (impellerOffset + elapsed * poweredRpm * 0.035) % PASSAGE_BLADE_PITCH;
        turbineOffset = (turbineOffset + elapsed * drivenRpm * 0.035) % PASSAGE_BLADE_PITCH;
        turbineTravel.setAttribute('transform', `translate(0 ${-turbineOffset})`);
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
    var statorText = 'The stator turns the oil upward so it pushes the impeller blades in the direction they move.';
    root.innerHTML = `
      ${couplingCutaway(id, { compareStator: true })}
      <div class="coupling-controls coupling-stator-choice" role="group" aria-label="Compare the return flow">
        <button type="button" data-no-stator>Without stator</button>
        <button type="button" data-with-stator>With stator</button>
      </div>
      ${returnPassage(id)}
      <div class="w-readout" aria-live="polite">
        <div class="coupling-result"><div data-return-status></div>
          <div aria-hidden="true">${statorText}</div></div>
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
      status.textContent = installed ? statorText :
        'The returning oil pushes down against the rising impeller blades.';
    }

    without.addEventListener('click', function () { update(false); });
    withStator.addEventListener('click', function () { update(true); });
    update(false);
    var setSpeeds = animateMotion(root);
    setSpeeds(PULL_AWAY_INPUT_RPM, PULL_AWAY_OUTPUT_RPM);
  }

  function makeLockupComparison(root, id) {
    var lockedText = 'The clutch drives the gearbox shaft directly. The impeller and turbine now turn at the same speed, so the oil spins with them and very little circulates between them.';
    root.innerHTML = `
      ${couplingCutaway(id, { showLockup: true })}
      <div class="coupling-controls" role="group" aria-label="Compare lock-up clutch positions">
        <button type="button" data-lockup-open>Clutch open</button>
        <button type="button" data-lockup-closed>Clutch locked</button>
      </div>
      <div class="w-readout" aria-live="polite">
        <div class="coupling-result"><div data-lockup-status></div>
          <div aria-hidden="true">${lockedText}</div></div>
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
      flow.style.display = root.querySelector('[data-flow-key]').style.display = locked ? 'none' : '';
      status.textContent = locked ? lockedText :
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
    root.classList.add('fan-demo');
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
        <div class="fan-power"><div aria-hidden="true">${inOil ? 'Impeller needs 999.9 W to hold this speed.' : 'Fan draws less than 0.1 W from the socket.'}</div>
        <div><span data-power-label></span> <strong data-fan-watts></strong> <span data-power-context></span></div></div>
        <div class="fan-status">
          <div data-fan-status></div>
          <div aria-hidden="true">${inOil ? 'The moving oil still pushes on the stationary turbine.' : 'The fan keeps blowing while you hold the pinwheel still.'}</div>
        </div>
        <div class="fan-energy">
          <strong data-energy-title></strong>
          <div class="fan-energy-bar" aria-hidden="true">
            <span data-fan-turning></span><span data-fan-air-heat></span>
          </div>
          <div class="fan-shares">
          ${compareHousing ? '<div class="fan-energy-labels" aria-hidden="true"><span></span><span><strong>100%</strong> oil motion and heat</span></div>' : ''}
          <div class="fan-energy-labels" data-fan-energy-labels>
            <span><strong data-fan-turning-share></strong> <span data-turning-label></span></span>
            <span><strong data-fan-air-heat-share></strong> <span data-heat-label></span></span>
          </div>
          <div data-fan-no-airflow hidden>The fluid is still.</div></div>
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
      energyLabels.style.visibility = blowing ? '' : 'hidden';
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
    root.classList.add('coupling-machine');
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
