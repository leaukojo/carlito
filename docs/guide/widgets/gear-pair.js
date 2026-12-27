// Ideal gears and an illustrative spring load on two equal-length output arms.
(function () {
  'use strict';

  var INPUT_RPM = 30;
  var INPUT_TORQUE = 10;
  var TAB_TORQUE = 20;
  var INPUT_TEETH = 10;
  var RADIUS_PER_TOOTH = 1.5;
  var OUTPUT_X = 120;
  var ARM_START_ANGLE = 54;
  var TAB_STALL_ANGLE = 12;
  var ARM_LENGTH = 54;
  var TAB_PIVOT = 91;
  var TAB_LENGTH = 41;
  var PLAY_VISIBILITY = 0.4;

  function gear(teeth) {
    var radius = teeth * RADIUS_PER_TOOTH;
    var points = [];
    for (var tooth = 0; tooth < teeth; tooth++) {
      [-0.5, -0.22, -0.11, 0.11, 0.22].forEach(function (offset, edge) {
        var angle = (tooth + offset) * 2 * Math.PI / teeth;
        var tip = edge === 2 || edge === 3;
        var r = radius + (tip ? 2.6 : -3.2);
        points.push((r * Math.cos(angle)).toFixed(2) + ',' + (r * Math.sin(angle)).toFixed(2));
      });
    }
    return `<polygon points="${points.join(' ')}"/>
      <circle r="${radius - 6}" fill="var(--fine-edge)" stroke-width=".75"/>
      <path d="M0 0V${6 - radius}" stroke-width="2.5"/>
      <circle r="4" fill="var(--fine-ink)"/>`;
  }

  function diagram(ratio, gearName) {
    var inputX = OUTPUT_X - RADIUS_PER_TOOTH * INPUT_TEETH * (1 + ratio);
    return `<div class="gear-pair-panel" data-ratio="${ratio}">
      <strong>${gearName} · ${ratio}:1</strong>
      <svg viewBox="0 0 230 145" aria-hidden="true" focusable="false" stroke="var(--fine-ink)"
           stroke-linejoin="round" stroke-linecap="round" stroke-width="1.25" fill="var(--fine-face)">
        <g fill="var(--fine-ink)" stroke="none" font-size="13" font-weight="600">
          <text x="5" y="16">Input shaft</text><text x="116" y="16">Output shaft</text>
        </g>
        <path d="M38 21V38L${inputX} 80M147 21L120 30V80" stroke-width=".8" fill="none"/>
        <g transform="translate(${inputX} 80)"><g data-input-gear>${gear(INPUT_TEETH)}</g></g>
        <g transform="translate(${OUTPUT_X} 80)">
          <g data-output-gear>${gear(INPUT_TEETH * ratio)}</g>
          <g data-arm>
            <path fill="#f8d8bc" d="M0 -6L${ARM_LENGTH} -3V3L0 6Z"/>
            <circle cx="${ARM_LENGTH}" r="4" fill="var(--fine-accent)"/>
          </g>
          <circle r="7" fill="var(--fine-edge)"/><circle r="3" fill="var(--fine-ink)"/>
          <g data-tab>
            <path data-spring d="M${TAB_PIVOT} 0h-${TAB_LENGTH}" fill="none" stroke-width="3"/>
            <rect x="${TAB_PIVOT}" y="-12" width="11" height="24" rx="2" fill="var(--fine-edge)"/>
            <path d="M94 -6L99 -9M94 0L99 -3M94 6L99 3" stroke-width=".8"/>
          </g>
        </g>
      </svg>
      <span data-result></span>
    </div>`;
  }

  function make(root) {
    root.innerHTML = `
      <div class="gear-pair-board">
        <p>Starting input <span>30&nbsp;rpm · 10&nbsp;N·m</span></p>
        <div class="gear-pair-panels" aria-live="polite">
          ${diagram(3, 'Low gear')}
          ${diagram(1, 'High gear')}
        </div>
        <div class="coupling-controls gear-pair-controls">
          <button type="button" data-play></button>
          <button type="button" data-obstacle>Add an obstacle</button>
        </div>
      </div>`;

    var play = root.querySelector('[data-play]');
    var playing = !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var obstacle = root.querySelector('[data-obstacle]');
    var panels = Array.from(root.querySelectorAll('[data-ratio]'), function (panel) {
      return {
        result: panel.querySelector('[data-result]'),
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
        // Rotate the sprung tab tangent to the roller until the roller clears its end.
        if (underLoad) {
          var radians = armAngle * Math.PI / 180;
          var dx = TAB_PIVOT - ARM_LENGTH * Math.cos(radians);
          var dy = ARM_LENGTH * Math.sin(radians);
          var distance = Math.hypot(dx, dy);
          var clearance = 4 + 1.5; // roller radius plus half the tab thickness
          var angle = 0;
          if (distance < TAB_LENGTH + clearance) {
            var offset = distance * distance - clearance * clearance <= TAB_LENGTH * TAB_LENGTH
              ? Math.asin(clearance / distance)
              : Math.acos((distance * distance + TAB_LENGTH * TAB_LENGTH - clearance * clearance) /
                (2 * distance * TAB_LENGTH));
            angle = Math.max(0, offset - Math.atan2(dy, dx));
          }
          panel.spring.setAttribute('transform', `rotate(${angle * 180 / Math.PI} ${TAB_PIVOT} 0)`);
        }
        var stalled = underLoad && !canPassTab && outputTravel >= ARM_START_ANGLE + TAB_STALL_ANGLE;
        var rpm = INPUT_RPM / panel.ratio;
        var result = stalled ? 'Stalled · 0 rpm' : underLoad && canPassTab ? 'Pushes through · ' + rpm + ' rpm' :
          rpm + ' rpm · ' + INPUT_TORQUE * panel.ratio + ' N·m';
        if (panel.result.textContent !== result) panel.result.textContent = result;
        var toothPhase = 180 / (INPUT_TEETH * panel.ratio);
        panel.input.setAttribute('transform', `rotate(${outputTravel * panel.ratio % 360})`);
        panel.output.setAttribute('transform', `rotate(${toothPhase - outputTravel % 360})`);
        panel.arm.setAttribute('transform', `rotate(${armAngle})`);
      });
    }

    function step(now) {
      frame = null;
      if (!root.isConnected || !playing || !visible) return;
      if (lastFrame !== null) elapsed += Math.min((now - lastFrame) / 1000, 0.05);
      lastFrame = now;
      draw();
      frame = requestAnimationFrame(step);
    }

    function restart() {
      elapsed = !playing && underLoad ? 1.6 : 0;
      lastFrame = null;
      draw();
      if (playing && visible && frame === null) frame = requestAnimationFrame(step);
    }

    function updatePlay() {
      play.textContent = playing ? 'Pause' : 'Play';
    }
    play.addEventListener('click', function () {
      playing = !playing;
      updatePlay();
      lastFrame = null;
      if (playing && visible && frame === null) frame = requestAnimationFrame(step);
    });
    updatePlay();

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
        lastFrame = null;
        if (playing && frame === null) frame = requestAnimationFrame(step);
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
