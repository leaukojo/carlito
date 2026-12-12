// Torque limits for a spinning left wheel with ample input torque. The clutch example
// uses a fixed torque difference from preload. The ideal Torsen has no preload.
(function () {
  'use strict';

  const rightGrip = 250;
  const brakeTorque = 30;
  const preloadDifference = 40;
  const bias = 2.5;
  const barWidth = 160;
  let nextId = 0;

  function wheel(x) {
    return `<g transform="translate(${x} 70)">
      <rect x="-12" y="-25" width="24" height="50" rx="6" fill="var(--fig-ink)"/>
      <path d="M-7-15H7M-7-7H7M-7 1H7M-7 9H7M-7 17H7" stroke="var(--surface)" stroke-width="1.5"/>
    </g>`;
  }

  function torqueBar(x, label) {
    return `<g transform="translate(${x} 0)">
      <text y="148" fill="var(--fig-ink)">${label}</text>
      <rect y="158" width="${barWidth}" height="10" rx="2" fill="var(--fig-grid)"/>
      <rect data-tyre y="158" height="10" rx="2" fill="var(--fig-blue)"/>
    </g>`;
  }

  function make(root) {
    const id = 'diff-bias-' + ++nextId;
    root.innerHTML = `
      <svg viewBox="0 0 420 187" aria-hidden="true" focusable="false">
        <rect width="420" height="187" rx="12" fill="var(--fig-fill)"/>
        <text x="210" y="23" text-anchor="middle" fill="var(--fig-muted)" font-size="15">Drive in</text>
        <path d="M210 29v20m-5-5 5 5 5-5M57 70h306" fill="none" stroke="var(--fig-ink)" stroke-width="3"/>
        <rect x="152" y="49" width="116" height="42" rx="9" fill="var(--surface)" stroke="var(--fig-ink)" stroke-width="2"/>
        <g data-mechanism="open" fill="none" stroke="var(--fig-blue)" stroke-width="2">
          <path d="M178 58l22 9v6l-22 9zM242 58l-22 9v6l22 9zM204 58h12l-4 8h-4zM204 82h12l-4-8h-4z"/>
        </g>
        <g data-mechanism="clutch" fill="none" stroke="var(--fig-blue)" stroke-width="2" visibility="hidden">
          <path d="M166 57v26m6-22v18m6-22v26m6-22v18m6-22v26M230 57v26m6-22v18m6-22v26m6-22v18m6-22v26"/>
          <path d="M197 70h3l3-8 5 16 5-16 5 16 3-8h3" stroke="var(--fig-muted)"/>
        </g>
        <g data-mechanism="torsen" stroke="var(--fig-blue)" stroke-width="2" visibility="hidden">
          <rect x="177" y="56" width="66" height="12" rx="3" fill="var(--fig-fill)"/>
          <rect x="177" y="72" width="66" height="12" rx="3" fill="var(--fig-fill)"/>
          <path d="M179 68l8-12m5 12 8-12m5 12 8-12m5 12 8-12m5 12 8-12
                   M179 72l8 12m5-12 8 12m5-12 8 12m5-12 8 12m5-12 8 12"/>
        </g>
        <rect data-brake-pad x="37" y="52" width="19" height="36" rx="5" fill="var(--fig-orange)" visibility="hidden"/>
        ${wheel(57)}
        ${wheel(363)}
        <text data-caption x="210" y="113" text-anchor="middle" fill="var(--fig-muted)" font-size="15"></text>
        <g font-size="16">
          ${torqueBar(20, 'Left shaft')}
          ${torqueBar(240, 'Right shaft')}
        </g>
        <rect data-brake-bar y="158" height="10" rx="2" fill="var(--fig-orange)"/>
      </svg>
      <div class="w-controls">
        <label for="${id}-kind">Differential</label>
        <select id="${id}-kind">
          <option value="open">Open</option>
          <option value="clutch">Preloaded clutch LSD</option>
          <option value="torsen">Torsen-type LSD</option>
        </select><span></span>
        <label for="${id}-grip">Left tyre grip</label>
        <input id="${id}-grip" type="range" min="0" max="100" step="5" value="25">
        <output for="${id}-grip"></output>
        <label for="${id}-brake">Brake left wheel</label>
        <input id="${id}-brake" type="checkbox"><span></span>
      </div>
      <div class="w-readout" role="status" aria-atomic="true"></div>`;

    const kind = root.querySelector('select');
    const grip = root.querySelector('input[type="range"]');
    const brake = root.querySelector('input[type="checkbox"]');
    const output = root.querySelector('output');
    const caption = root.querySelector('[data-caption]');
    const mechanisms = root.querySelectorAll('[data-mechanism]');
    const [leftBar, rightBar] = root.querySelectorAll('[data-tyre]');
    const brakePad = root.querySelector('[data-brake-pad]');
    const brakeBar = root.querySelector('[data-brake-bar]');
    const status = root.querySelector('.w-readout');

    function update() {
      const leftGrip = grip.valueAsNumber;
      const braking = brake.checked ? brakeTorque : 0;
      const leftTorque = leftGrip + braking;
      let rightLimit = leftTorque;
      let description = 'Equal torque';
      if (kind.value === 'clutch') {
        rightLimit = leftTorque + preloadDifference;
        description = 'Spring preload · ' + preloadDifference + ' N·m difference';
      }
      if (kind.value === 'torsen') {
        rightLimit = bias * leftTorque;
        description = 'Helical gears · ' + bias + ':1 torque bias limit';
      }
      const rightTorque = Math.min(rightGrip, rightLimit);
      const width = torque => barWidth * torque / rightGrip;
      leftBar.setAttribute('width', width(leftGrip));
      rightBar.setAttribute('width', width(rightTorque));
      brakeBar.setAttribute('x', 20 + width(leftGrip));
      brakeBar.setAttribute('width', width(braking));
      brakePad.setAttribute('visibility', brake.checked ? 'visible' : 'hidden');
      mechanisms.forEach(part => part.setAttribute('visibility',
        part.getAttribute('data-mechanism') === kind.value ? 'visible' : 'hidden'));
      output.textContent = leftGrip + ' N·m';
      grip.setAttribute('aria-valuetext', output.textContent);
      caption.textContent = description;
      status.textContent = 'Left shaft ' + leftTorque + ' N·m. Right shaft ' + rightTorque +
        ' N·m.' + (braking ? ' The brake absorbs ' + braking + ' N·m of the left shaft torque.' : '');
    }

    kind.addEventListener('change', update);
    grip.addEventListener('input', update);
    brake.addEventListener('change', update);
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-bias'] = make;
})();
