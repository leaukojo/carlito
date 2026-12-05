// Teaching model with illustrative values. Excess torque spins the engine up, while
// a deficit slows it down.
(function () {
  'use strict';

  var IDLE_RPM = 900;
  var MAX_IDLE_TORQUE = 55;
  var IDLE_RESPONSE = 2.5;
  var STALL_RPM = 550;
  var SCALE_RPM = 4000;
  var SCALE_TORQUE = 200;
  var BAR_WIDTH = 388;
  var RPM_PER_TORQUE_SECOND = 36;
  var TORQUE_TOLERANCE = 0.025;
  var widgetCount = 0;

  function dragTorque(rpm) {
    return 12 + 0.024 * rpm;
  }

  function make(root) {
    var uid = 'engine-speed-' + ++widgetCount;
    var stallWidth = BAR_WIDTH * STALL_RPM / SCALE_RPM;
    var idleMark = 16 + BAR_WIDTH * IDLE_RPM / SCALE_RPM;
    root.innerHTML = `
      <div class="engine-speed-demo">
        <button type="button" class="engine-key">Start engine</button>
        <div class="w-controls">
          <label for="${uid}-pedal">Accelerator</label>
          <input id="${uid}-pedal" data-pedal type="range" min="0" max="100" value="0">
          <output for="${uid}-pedal" data-pedal-value></output>
          <label for="${uid}-load">Extra load</label>
          <input id="${uid}-load" data-load type="range" min="0" max="100" value="0">
          <output for="${uid}-load" data-load-value></output>
        </div>
        <svg viewBox="0 0 420 152" role="img">
          <rect width="420" height="152" rx="10" fill="var(--fig-fill)"/>
          <g fill="var(--fig-grid)">
            <rect x="16" y="30" width="${BAR_WIDTH}" height="12" rx="3"/>
            <rect x="16" y="86" width="${BAR_WIDTH}" height="12" rx="3"/>
            <rect x="16" y="126" width="${BAR_WIDTH}" height="12" rx="3"/>
          </g>
          <rect x="16" y="30" data-rpm-bar height="12" rx="3" fill="var(--fig-blue)"/>
          <rect x="16" y="30" width="${stallWidth}" height="12" rx="3" fill="var(--fig-red)" opacity=".25"/>
          <path d="M${16 + stallWidth} 28v17" stroke="var(--fig-red)" stroke-width="2"/>
          <path d="M${idleMark} 28v17" stroke="var(--fig-muted)" stroke-dasharray="3 2" stroke-width="2"/>
          <rect x="16" y="86" data-torque-bar height="12" rx="3" fill="var(--fig-blue)"/>
          <rect x="16" y="126" data-needed-bar height="12" rx="3" fill="var(--fig-orange)"/>
          <g fill="var(--fig-ink)" font-size="16" font-weight="600">
            <text x="16" y="22">Engine speed</text>
            <text x="16" y="79">Engine torque</text>
            <text x="16" y="119">Torque needed</text>
            <g text-anchor="end">
              <text x="404" y="22" data-rpm-number></text>
              <text x="404" y="79" data-torque-number></text>
              <text x="404" y="119" data-needed-number></text>
            </g>
          </g>
          <g font-size="13" fill="var(--fig-muted)">
            <text x="16" y="57" fill="var(--fig-red)">Stall zone</text>
            <text x="${idleMark + 4}" y="57">Idle target</text>
            <text x="404" y="57" text-anchor="end">4,000 rpm</text>
          </g>
        </svg>
        <div class="w-readout" role="status" data-engine-status></div>
      </div>`;

    var key = root.querySelector('.engine-key');
    var pedal = root.querySelector('[data-pedal]');
    var load = root.querySelector('[data-load]');
    var pedalValue = root.querySelector('[data-pedal-value]');
    var loadValue = root.querySelector('[data-load-value]');
    var chart = root.querySelector('svg');
    var rpmBar = root.querySelector('[data-rpm-bar]');
    var torqueBar = root.querySelector('[data-torque-bar]');
    var neededBar = root.querySelector('[data-needed-bar]');
    var rpmNumber = root.querySelector('[data-rpm-number]');
    var torqueNumber = root.querySelector('[data-torque-number]');
    var neededNumber = root.querySelector('[data-needed-number]');
    var status = root.querySelector('[data-engine-status]');
    var state = 'off';
    var rpm = 0;
    var idleSupport = dragTorque(IDLE_RPM);
    var frame = null;
    var lastFrame;

    function engineTorque() {
      if (state !== 'running') return 0;
      var throttle = pedal.valueAsNumber / 100;
      var idleTorque = Math.max(0, Math.min(MAX_IDLE_TORQUE, idleSupport + (IDLE_RPM - rpm) * 0.12));
      return throttle * 100 + (1 - throttle) * idleTorque;
    }

    function extraLoadTorque() {
      return load.valueAsNumber * 0.7;
    }

    function idleTargetTorque() {
      return Math.min(MAX_IDLE_TORQUE, dragTorque(IDLE_RPM) + extraLoadTorque());
    }

    function neededTorque() {
      var external = state === 'starting' ? 0 : extraLoadTorque();
      return external + (rpm > 0 ? dragTorque(rpm) : 0);
    }

    function readout(difference) {
      if (state === 'off') return 'Start the engine, then try 20% extra load with the accelerator at zero.';
      if (state === 'starting') return 'Starting. The starter motor turns the crankshaft.';
      if (state === 'stopping') return 'Stopping. Fuel is cut and friction slows the engine.';
      if (state === 'stalled') return 'Stalled. The load pulled the RPM too low. Ease the load and restart.';
      if (difference > 0.4) return 'Speeding up. The engine makes more torque than it needs to keep turning.';
      if (difference < -0.4) return 'Slowing down. The engine needs more torque to keep turning at this speed.';
      if (!pedal.valueAsNumber && Math.abs(rpm - IDLE_RPM) < 10) {
        return 'Idling. Engine torque covers its own resistance and any extra load.';
      }
      return 'Holding speed. The engine makes as much torque as it needs to keep turning.';
    }

    function draw() {
      var torque = engineTorque();
      var needed = neededTorque();
      rpmBar.setAttribute('width', BAR_WIDTH * rpm / SCALE_RPM);
      torqueBar.setAttribute('width', BAR_WIDTH * torque / SCALE_TORQUE);
      neededBar.setAttribute('width', BAR_WIDTH * needed / SCALE_TORQUE);
      rpmNumber.textContent = Math.round(rpm).toLocaleString() + ' rpm';
      torqueNumber.textContent = Math.round(torque) + ' N·m';
      neededNumber.textContent = Math.round(needed) + ' N·m';
      chart.setAttribute('aria-label', 'Engine speed ' + rpmNumber.textContent + '. Engine torque ' +
        torqueNumber.textContent + '. Torque needed ' + neededNumber.textContent + '.');
      var message = readout(torque - needed);
      if (status.textContent !== message) status.textContent = message;
      var action = state === 'off' ? 'Start engine' : state === 'stalled' ? 'Restart engine' : 'Stop engine';
      if (key.textContent !== action) key.textContent = action;
      key.disabled = state === 'stopping';
    }

    function step(now) {
      frame = null;
      if (!root.isConnected) return;

      var dt = Math.min((now - lastFrame) / 1000, 0.05);
      lastFrame = now;
      if (state === 'running') {
        // Idle control adds sustained torque gradually, so a sudden load can first pull the RPM down.
        idleSupport += (idleTargetTorque() - idleSupport) * IDLE_RESPONSE * dt;
      }
      if (state === 'starting') {
        rpm = Math.min(IDLE_RPM, rpm + 1200 * dt);
        if (rpm === IDLE_RPM) state = 'running';
      } else {
        rpm = Math.max(0, rpm + (engineTorque() - neededTorque()) * RPM_PER_TORQUE_SECOND * dt);
        if (state === 'running' && rpm < STALL_RPM) {
          state = 'stalled';
          rpm = 0;
        } else if (state === 'stopping' && rpm === 0) {
          state = 'off';
        }
      }

      draw();
      if (state === 'starting' || state === 'stopping' ||
          (state === 'running' && (Math.abs(engineTorque() - neededTorque()) > TORQUE_TOLERANCE ||
            Math.abs(idleTargetTorque() - idleSupport) > TORQUE_TOLERANCE))) {
        frame = requestAnimationFrame(step);
      }
    }

    function wake() {
      draw();
      if (frame === null && state !== 'off' && state !== 'stalled') {
        lastFrame = performance.now();
        frame = requestAnimationFrame(step);
      }
    }

    function updateControls() {
      pedalValue.textContent = pedal.value + '%';
      loadValue.textContent = load.value + '%';
      wake();
    }

    key.addEventListener('click', function () {
      if (state === 'off' || state === 'stalled') idleSupport = dragTorque(IDLE_RPM);
      state = state === 'off' || state === 'stalled' ? 'starting' : 'stopping';
      wake();
    });
    pedal.addEventListener('input', updateControls);
    load.addEventListener('input', updateControls);
    updateControls();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['engine-speed'] = make;
})();
