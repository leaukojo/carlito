// Uses TorqueConverter.COUPLING_POINT (0.9) as the demo's lock-up threshold.
// Turbine response and unlocked cruise speed are illustrative.
(function () {
  'use strict';

  var COUPLING_POINT = 0.9;
  var UNLOCKED_SPEED_RATIO = 0.95;
  var widgetCount = 0;

  function make(root) {
    var id = 'torque-converter-' + ++widgetCount;
    root.innerHTML = `
      <div class="coupling-controls">
        <button type="button" data-brake>Release brake</button>
        <button type="button" data-lock aria-pressed="false">Lock-up clutch</button>
      </div>
      <div class="w-controls">
        <label for="${id}-rpm">Engine speed</label>
        <input id="${id}-rpm" type="range" min="700" max="4000" step="50" value="2000">
        <output for="${id}-rpm" data-engine></output>
      </div>
      <svg viewBox="0 0 420 230" role="img" aria-label="Simplified half-section of a torque converter. The crankshaft drives the case and pump through a flexplate. The turbine drives the gearbox input shaft on the same axis. Oil flows out through the pump, across to the turbine, and back through the stator.">
        <rect x="0" y="8" width="420" height="214" rx="10" fill="var(--fig-fill)"/>
        <!-- The case and pump turn with the crankshaft. The turbine is on the input shaft. -->
        <path d="M16 158 H103 V170 H16 Z M103 121 H113 V184 H103 Z" fill="var(--fig-orange)"/>
        <path d="M113 128 H125 V72 Q125 47 150 47 H286 Q317 47 317 78 V132 Q317 153 297 153 H278
                 M113 177 H125 V128" fill="none" stroke="var(--fig-orange)" stroke-width="3"/>
        <path d="M153 157 H404 V171 H153 Z" fill="var(--fig-blue)"/>
        <path d="M170 70 Q147 93 168 128 L180 149 V158 H157 V153 Q129 105 150 75 Z"
              fill="var(--fig-blue)" fill-opacity=".24" stroke="var(--fig-blue)" stroke-width="1.6"/>
        <path d="M273 66 Q303 85 296 111 Q292 134 272 150 L291 151 Q318 128 311 91 Q307 75 288 62 Z"
              fill="var(--fig-orange)" fill-opacity=".24" stroke="var(--fig-orange)" stroke-width="1.6"/>
        <path d="M172 86 l-16 5 M168 99 l-16 5 M171 113 l-16 5 M179 127 l-15 5"
              stroke="var(--fig-blue)" stroke-width="2"/>
        <path d="M284 80 l15 -7 M290 94 l17 -6 M292 108 l18 -4 M286 124 l18 -1"
              stroke="var(--fig-orange)" stroke-width="2"/>
        <g data-stator fill="var(--fig-green)">
          <path d="M196 148 H248 V154 H196 Z"/>
          <path d="M202 149 Q201 139 209 133 H215 Q209 140 210 149 Z
                   M217 149 Q216 139 224 133 H230 Q224 140 225 149 Z
                   M232 149 Q231 139 239 133 H245 Q239 140 240 149 Z"/>
        </g>
        <!-- The piston connects the case to the turbine when it moves left. -->
        <path d="M125 128 H130 V150 H125 Z" fill="var(--fig-orange)"/>
        <path data-piston d="M137 128 H143 V147 L164 155 L162 162 L137 152 Z" fill="var(--fig-blue)"/>
        <path d="M16 164 H404" fill="none" stroke="var(--fig-muted)" stroke-width="1" stroke-dasharray="3 4"/>

        <!-- End-on markers show rotation without hiding the shared shaft axis. -->
        <g transform="translate(47 164)" stroke="var(--fig-orange)" stroke-width="2">
          <circle r="12" fill="var(--fig-fill)"/>
          <path data-pump-marker d="M0 0 V-8" stroke-linecap="round"/>
        </g>
        <g transform="translate(373 164)" stroke="var(--fig-blue)" stroke-width="2">
          <circle r="12" fill="var(--fig-fill)"/>
          <path data-turbine-marker d="M0 0 V-8" stroke-linecap="round"/>
        </g>

        <g data-oil fill="var(--fig-blue)">
          <path data-flow d="M181 131 C204 150 256 150 278 129 Q306 104 285 76 C266 51 189 52 164 78 Q141 101 181 131 Z"
                fill="none" stroke="var(--fig-blue)" stroke-width="2.5" stroke-linejoin="round" stroke-dasharray="6 6"/>
          <path d="M228 58 l10 -4 v8 Z M287 79 l10 4 l-6 5 Z M161 108 l-7 -9 l8 1 Z M240 145 l-9 4 v-8 Z"/>
        </g>

        <g fill="none" stroke="var(--fig-muted)" stroke-width="1.25">
          <path d="M83 113 L104 124 M147 39 L157 68 M298 40 L295 63 M219 116 V129"/>
          <path data-lock-leader/>
        </g>
        <g fill="var(--fig-ink)" font-size="16" text-anchor="middle">
          <text x="71" y="109">Flexplate</text>
          <text x="146" y="33">Turbine</text>
          <text x="298" y="33">Pump</text>
          <text x="219" y="111">Stator</text>
          <text x="61" y="147">Crankshaft</text>
          <text x="355" y="201">Gearbox input</text>
          <text x="132" y="201">Lock-up clutch</text>
        </g>
      </svg>
      <div class="w-readout">
        <div>Pump <strong data-pump></strong> · Turbine <strong data-turbine></strong></div>
        <div>Speed difference <strong data-slip></strong></div>
        <div role="status" data-status></div>
      </div>`;

    var engine = root.querySelector('input');
    var brake = root.querySelector('[data-brake]');
    var lock = root.querySelector('[data-lock]');
    var engineValue = root.querySelector('[data-engine]');
    var pumpValue = root.querySelector('[data-pump]');
    var turbineValue = root.querySelector('[data-turbine]');
    var slipValue = root.querySelector('[data-slip]');
    var status = root.querySelector('[data-status]');
    var oil = root.querySelector('[data-oil]');
    var flow = root.querySelector('[data-flow]');
    var stator = root.querySelector('[data-stator]');
    var piston = root.querySelector('[data-piston]');
    var lockLeader = root.querySelector('[data-lock-leader]');
    var pumpMarker = root.querySelector('[data-pump-marker]');
    var turbineMarker = root.querySelector('[data-turbine-marker]');
    var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
    var brakeHeld = true;
    var lockRequested = false;
    var locked = false;
    var turbineRpm = 0;
    var pumpAngle = 0;
    var turbineAngle = 0;
    var flowOffset = 0;
    var frame = null;
    var lastFrame;
    var previewUntil;

    function draw() {
      var pumpRpm = engine.valueAsNumber;
      var ratio = turbineRpm / pumpRpm;
      var redirecting = ratio < COUPLING_POINT;
      var message;
      if (brakeHeld) {
        message = lockRequested ? 'Lock-up requested. Release the brake to let the turbine catch up.' :
          'Brake held. The pump circulates oil while the turbine stands still.';
      } else if (locked) {
        message = 'Locked. The clutch joins the case to the turbine, so both turn together.';
      } else if (lockRequested) {
        message = 'Lock-up requested. The clutch will engage when the turbine catches up.';
      } else if (ratio > 1) {
        message = 'The turbine is briefly turning faster than the pump. The stator freewheels.';
      } else if (redirecting) {
        message = 'The returning oil pushes on the stator, which redirects it towards the pump.';
      } else {
        message = 'The speeds are close. The stator freewheels and you can engage lock-up.';
      }
      if (status.textContent !== message) status.textContent = message;

      var brakeLabel = brakeHeld ? 'Release brake' : 'Hold brake';
      if (brake.textContent !== brakeLabel) brake.textContent = brakeLabel;
      lock.setAttribute('aria-pressed', String(lockRequested));
      engineValue.textContent = rpmText(pumpRpm);
      pumpValue.textContent = rpmText(pumpRpm);
      turbineValue.textContent = rpmText(turbineRpm);
      slipValue.textContent = rpmText(Math.abs(pumpRpm - turbineRpm));
      oil.setAttribute('opacity', locked || ratio > 1 ? '0.25' : '1');
      stator.setAttribute('opacity', redirecting ? '1' : '0.35');
      piston.setAttribute('transform', locked ? 'translate(-7 0)' : 'translate(0 0)');
      lockLeader.setAttribute('d', 'M144 184 L' + (locked ? 133 : 140) + ' 151');
    }

    function engageIfReady() {
      var pumpRpm = engine.valueAsNumber;
      if (!brakeHeld && lockRequested && turbineRpm >= pumpRpm * COUPLING_POINT) {
        locked = true;
        turbineRpm = pumpRpm;
      }
    }

    function step(now) {
      frame = null;
      if (!root.isConnected) return;

      var dt = Math.max(0, Math.min((now - lastFrame) / 1000, 0.05));
      lastFrame = now;
      var pumpRpm = engine.valueAsNumber;
      var target = pumpRpm * UNLOCKED_SPEED_RATIO;
      var changing = !brakeHeld && !locked && turbineRpm !== target;
      if (changing) {
        var difference = target - turbineRpm;
        var change = pumpRpm * 0.6 * dt;
        turbineRpm = Math.abs(difference) <= change ? target : turbineRpm + Math.sign(difference) * change;
        engageIfReady();
        draw();
      }

      // Briefly preview motion after each interaction. Static arrows still show the oil path.
      var animate = now < previewUntil && !reducedMotion.matches;
      if (animate) {
        pumpAngle = (pumpAngle + pumpRpm * dt * 0.18) % 360;
        turbineAngle = (turbineAngle + turbineRpm * dt * 0.18) % 360;
        pumpMarker.setAttribute('transform', 'rotate(' + pumpAngle + ')');
        turbineMarker.setAttribute('transform', 'rotate(' + turbineAngle + ')');
        if (!locked && turbineRpm <= pumpRpm) {
          flowOffset = (flowOffset + pumpRpm * dt / 70) % 12;
          flow.setAttribute('stroke-dashoffset', -flowOffset);
        }
      }
      if ((!brakeHeld && !locked && turbineRpm !== target) || animate) frame = requestAnimationFrame(step);
    }

    function update() {
      if (brakeHeld) turbineRpm = 0;
      else if (locked) turbineRpm = engine.valueAsNumber;
      engageIfReady();
      draw();
      previewUntil = performance.now() + 4000;
      if (frame === null) {
        lastFrame = performance.now();
        frame = requestAnimationFrame(step);
      }
    }

    engine.addEventListener('input', update);
    brake.addEventListener('click', function () {
      brakeHeld = !brakeHeld;
      if (brakeHeld) {
        locked = false;
        lockRequested = false;
      }
      update();
    });
    lock.addEventListener('click', function () {
      lockRequested = !lockRequested;
      if (!lockRequested) locked = false;
      update();
    });
    update();
  }

  function rpmText(rpm) {
    return Math.round(rpm).toLocaleString() + ' rpm';
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['torque-converter'] = make;
})();
