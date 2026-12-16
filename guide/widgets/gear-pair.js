// Ideal gears and an illustrative spring load on two equal-length output arms.
(function () {
  'use strict';

  var INPUT_RPM = 30;
  var INPUT_TORQUE = 10;
  var TAB_TORQUE = 20;
  var INPUT_TEETH = 10;
  var RADIUS_PER_TOOTH = 1.24;
  var OUTPUT_X = 105;
  var ARM_X = 185;
  var AXLE_Y = 43;
  var ARM_START_ANGLE = 54;
  var TAB_STALL_ANGLE = 12;
  var TAB_RELEASE_ANGLE = 56;
  var PLAY_VISIBILITY = 0.4;

  function gear(teeth) {
    var radius = teeth * RADIUS_PER_TOOTH;
    var points = [];
    for (var tooth = 0; tooth < teeth; tooth++) {
      [-0.5, -0.22, -0.11, 0.11, 0.22].forEach(function (offset, edge) {
        var angle = (tooth + offset) * 2 * Math.PI / teeth;
        var tip = edge === 2 || edge === 3;
        var r = radius + (tip ? 2.2 : -2.2);
        points.push((r * Math.cos(angle)).toFixed(2) + ',' + (r * Math.sin(angle)).toFixed(2));
      });
    }
    return `<polygon points="${points.join(' ')}" fill="var(--bg)" stroke="var(--fig-blue)" stroke-width="1.5" stroke-linejoin="round"/>
      <path d="M0 0V${-0.7 * radius}" stroke="var(--fig-muted)" stroke-width="1.5" stroke-linecap="round"/>
      <circle r="4" fill="var(--fig-ink)"/>`;
  }

  function diagram(ratio, gearName, label) {
    var inputX = OUTPUT_X - RADIUS_PER_TOOTH * INPUT_TEETH * (1 + ratio);
    return `<div class="gear-pair-panel" data-ratio="${ratio}">
      <svg viewBox="0 0 244 86" aria-hidden="true" focusable="false">
        <path d="M${OUTPUT_X} ${AXLE_Y}H${ARM_X}" fill="none" stroke="var(--fig-muted)" stroke-width="1.5" stroke-dasharray="3 4"/>
        <g transform="translate(${inputX} ${AXLE_Y})"><g data-input-gear>${gear(INPUT_TEETH)}</g></g>
        <g transform="translate(${OUTPUT_X} ${AXLE_Y})"><g data-output-gear>${gear(INPUT_TEETH * ratio)}</g></g>
        <g transform="translate(${ARM_X} ${AXLE_Y})">
          <g data-arm stroke="var(--fig-blue)" fill="var(--fig-blue)">
            <path d="M0 0H19" stroke-width="4" stroke-linecap="round"/>
            <circle cx="19" r="3"/>
          </g>
          <circle r="5" fill="var(--fig-ink)"/>
          <g data-tab>
            <rect x="37" y="-8" width="8" height="16" rx="2" fill="var(--fig-muted)"/>
            <path data-spring fill="none" stroke="var(--fig-orange)" stroke-width="3.5" stroke-linecap="round"/>
          </g>
        </g>
      </svg>
      <div class="gear-pair-label"><strong>${gearName} · ${ratio}:1</strong><br>${label}</div>
    </div>`;
  }

  function make(root) {
    root.innerHTML = `
      <div class="gear-pair-board">
        <div class="gear-pair-panels">
          ${diagram(1, 'High gear', 'Fast, easily stopped')}
          ${diagram(3, 'Low gear', 'Slow, pushes through')}
        </div>
        <div class="coupling-controls gear-pair-controls">
          <button type="button" data-obstacle>Add an obstacle</button>
        </div>
      </div>`;

    var obstacle = root.querySelector('[data-obstacle]');
    var panels = Array.from(root.querySelectorAll('[data-ratio]'), function (panel) {
      return {
        ratio: Number(panel.dataset.ratio),
        input: panel.querySelector('[data-input-gear]'),
        output: panel.querySelector('[data-output-gear]'),
        arm: panel.querySelector('[data-arm]'),
        tab: panel.querySelector('[data-tab]'),
        spring: panel.querySelector('[data-spring]')
      };
    });
    var underLoad = false;
    var visible = false;
    var frame = null;
    var elapsed = 0;
    var lastFrame = null;

    function draw() {
      panels.forEach(function (panel) {
        var canPassTab = INPUT_TORQUE * panel.ratio >= TAB_TORQUE;
        var outputTravel = elapsed * INPUT_RPM * 6 / panel.ratio;
        if (underLoad && !canPassTab) {
          outputTravel = Math.min(outputTravel, ARM_START_ANGLE + TAB_STALL_ANGLE);
        }

        var armAngle = (ARM_START_ANGLE - outputTravel) % 360;
        if (armAngle <= -180) armAngle += 360;
        var halfRelease = TAB_RELEASE_ANGLE / 2;
        var deflection = 12 * Math.max(0, 1 - Math.abs(armAngle + halfRelease) / halfRelease);
        var toothPhase = 180 / (INPUT_TEETH * panel.ratio);
        panel.input.setAttribute('transform', `rotate(${outputTravel * panel.ratio % 360})`);
        panel.output.setAttribute('transform', `rotate(${toothPhase - outputTravel % 360})`);
        panel.arm.setAttribute('transform', `rotate(${armAngle})`);
        if (underLoad) panel.spring.setAttribute('d', `M37 0Q27 0 18 ${-deflection}`);
      });
    }

    function step(now) {
      frame = null;
      if (!root.isConnected) return;
      if (lastFrame !== null) elapsed += Math.min((now - lastFrame) / 1000, 0.05);
      lastFrame = now;
      draw();
      frame = requestAnimationFrame(step);
    }

    function restart() {
      elapsed = 0;
      lastFrame = null;
      draw();
      if (visible && frame === null) frame = requestAnimationFrame(step);
    }

    function updateObstacle() {
      obstacle.textContent = underLoad ? 'Remove obstacle' : 'Add an obstacle';
      panels.forEach(function (panel) { panel.tab.style.display = underLoad ? '' : 'none'; });
      restart();
    }

    obstacle.addEventListener('click', function () {
      underLoad = !underLoad;
      updateObstacle();
    });
    updateObstacle();
    var observer = new IntersectionObserver(function (entries) {
      if (!root.isConnected) {
        observer.disconnect();
        return;
      }
      visible = entries[entries.length - 1].intersectionRatio >= PLAY_VISIBILITY;
      if (visible) {
        restart();
      } else if (frame !== null) {
        cancelAnimationFrame(frame);
        frame = null;
      }
    }, { threshold: PLAY_VISIBILITY });
    observer.observe(root.querySelector('.gear-pair-panels'));
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['gear-pair'] = make;
})();
