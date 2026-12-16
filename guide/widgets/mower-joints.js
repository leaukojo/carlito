// Schematic two-hinge mower. Coordinates run along the arm, across the deck and up.
// The roll bearing rides on the pitching arm. No simulator dimensions or travel limits.
(function () {
  'use strict';

  function make(root) {
    const id = 'mower-' + Math.random().toString(36).slice(2);
    function control(name, label, initial) {
      return `<label for="${id}-${name}">${label}</label>
        <input id="${id}-${name}" type="range" min="-16" max="16" value="${initial}">
        <output for="${id}-${name}"></output>`;
    }
    root.innerHTML = `
      <svg viewBox="0 0 420 342" role="img" stroke-linecap="round" stroke-linejoin="round"></svg>
      <div class="w-controls">
        ${control('pitch', 'Pitch', 0)}
        ${control('roll', 'Roll', 10)}
      </div>
      <div class="w-readout" aria-live="polite"></div>`;
    const svg = root.querySelector('svg');
    const [pitch, roll] = root.querySelectorAll('input');
    const colour = name => 'var(--fig-' + name + ')';
    const ink = colour('ink'), steel = colour('muted'), blue = colour('blue');
    const green = colour('green'), paper = colour('fill'), orange = colour('orange');
    const radians = Math.PI / 180;

    function draw() {
      for (const input of [pitch, roll]) {
        input.nextElementSibling.textContent = input.value + '°';
        input.setAttribute('aria-valuetext', input.value + ' degrees');
      }
      const p = pitch.valueAsNumber * radians, r = roll.valueAsNumber * radians;
      const project = (x, y, z) => [148 + 0.82*x - 0.57*y, 140 + 0.30*x + 0.43*y - 0.85*z];
      const arm = (x, y, z) => project(x*Math.cos(p) - z*Math.sin(p), y, x*Math.sin(p) + z*Math.cos(p));
      const deck = (x, y, z) => arm(x, y*Math.cos(r) - z*Math.sin(r), y*Math.sin(r) + z*Math.cos(r));
      let drawing = '';
      function line(a, b, stroke, width) {
        drawing += `<path d="M${a}L${b}" stroke="${stroke}" stroke-width="${width}"/>`;
      }
      function pin([x, y], fill, radius, edge = paper) {
        drawing += `<circle cx="${x}" cy="${y}" r="${radius}" fill="${fill}" stroke="${edge}" stroke-width="2"/>`;
      }
      function face(points, fill, opacity) {
        drawing += `<polygon points="${points.join(' ')}" fill="${paper}"/>
          <polygon points="${points.join(' ')}" fill="${fill}" fill-opacity="${opacity}" stroke="${blue}" stroke-width="2"/>`;
      }
      function label(text, x, y, end, target, colour) {
        line(end, target, colour, 1.4);
        drawing += `<text x="${x}" y="${y}" font-size="15" font-weight="600" fill="${colour}">${text}</text>`;
      }

      // The three tractor links end at the fixed triangular mast.
      const mounts = [[-55,-61,0], [-55,0,95], [-55,61,0]];
      const [far, top, near] = mounts.map(v => project(...v));
      mounts.forEach(([x,y,z]) => line(project(x-64,y,z), project(x,y,z), steel, 6));
      line(far, top, ink, 8);
      line(top, near, ink, 8);
      line(near, far, ink, 8);
      for (const side of [-1, 1]) {
        line(project(-55,side*41,0), project(0,side*30,0), ink, 8);
      }
      [far,top,near].forEach(pt => pin(pt, orange, 7));

      // Deck top and two visible edges. Both support lugs rotate about the same shaft.
      const corners = z => [[80,-87],[205,-87],[205,87],[80,87]].map(([x,y]) => deck(x,y,z));
      const a = corners(-33), b = corners(-48);
      face([a[1],b[1],b[2],a[2]], blue, 0.75);
      face([a[2],b[2],b[3],a[3]], blue, 0.5);
      face(a, blue, 0.18);
      for (const y of [-65,-48,48,65]) line(deck(96,y,-33), deck(189,y,-33), blue, 2);
      for (const x of [118,166]) {
        face([deck(x,-21,-33), deck(x,0,0), deck(x,21,-33)], blue, 0.65);
      }
      line(arm(0,0,0), arm(105,0,0), green, 15);
      line(arm(102,0,0), arm(174,0,0), ink, 7);
      for (const x of [118,166]) pin(arm(x,0,0), paper, 6, blue);
      line(project(0,-33,0), project(0,33,0), ink, 7);
      pin(project(0,0,0), paper, 6, green);
      pin(project(0,33,0), paper, 4, ink);

      label('Fixed frame', 158, 26, [154,30], project(-55,-25,56), ink);
      label('Pitch pin', 39, 220, [105,205], project(0,33,0), ink);
      label('Arm', 207, 85, [218,91], arm(61,0,0), green);
      label('Roll pin', 293, 84, [302,90], arm(142,0,0), ink);
      label('Deck', 346, 294, [341,282], deck(205,5,-40), blue);
      svg.innerHTML = drawing;
      svg.setAttribute('aria-label', `Three fixed orange points hold the frame. Arm pitch ${pitch.value}°, deck roll ${roll.value}°.`);
      root.querySelector('.w-readout').textContent = p && r
        ? 'The arm carries the deck up or down while the deck rocks on the second pin.'
        : p ? 'The arm and deck pivot together. The triangular frame stays still.'
        : r ? 'Only the deck rolls. The arm and all three hitch points stay still.'
        : 'The deck is level. Move one slider at a time to isolate each hinge.';
    }
    root.addEventListener('input', draw);
    draw();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['mower-joints'] = make;
})();
