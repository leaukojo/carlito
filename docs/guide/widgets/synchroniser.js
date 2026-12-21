// Single-cone synchroniser. Distances and time are illustrative. The shaft is the x axis.
// Angles are in degrees. One tooth pitch is 20 degrees, with 8 degrees of tooth and 12 of gap.
(function () {
  'use strict';

  const stages = ['Neutral', 'Contact', 'Blocked', 'Matching speeds', 'Unlocking', 'Engagement'];
  const stops = [0, 1, 1.5, 2.6, 3.7, 4.7];
  const end = 6;
  const rad = Math.PI / 180;
  const clamp = x => Math.max(0, Math.min(1, x));

  function motion(t, sign) {
    const ramp = (a, b) => clamp((t - a) / (b - a));
    const stage = stops.filter(start => t >= start).length - 1;
    const contact = ramp(.35, 1);
    const slip = 1 - ramp(1.2, 3.7);
    const v = ramp(3.7, 4.5);
    const unlock = v * v * (3 - 2 * v);
    const returnSpeed = 6 * 6 * v * (1 - v) / .8;
    const u = ramp(5, 5.4);
    const align = u * u * (3 - 2 * u);
    const nudge = 4 * 6 * u * (1 - u) / .4;
    // The integral of the slip speed gives the angle left before synchronism.
    // Static friction carries the gear through the ring's 6 degree return.
    // After unloading the cone, the dog bevel corrects the remaining 4 degrees.
    const remaining = Math.max(0, 1.2 - t) + 1.25 * slip * slip;
    const hub = 90 * t;
    const gear = hub + sign * (2 - 30 * remaining - 6 * unlock + 4 * align);
    const ring = hub + sign * 6 * (ramp(1, 1.2) - unlock);
    // Each bevel runs .14 along the shaft for 4 degrees around it.
    // At a 4 degree centre separation the tips overlap by .14, at 8 by .28.
    const tip = -.32 + .12 * contact + .34 * ramp(1.2, 1.5)
      + .21 * unlock + .35 * ramp(4.5, 5) + .14 * align + .04 * ramp(5.4, 5.8);
    return {stage, hub, gear, ring, tip, sign, unlock, shift: .12 * (contact - 1),
      rpm: 1200 + sign * (400 * slip + (nudge - returnSpeed) * 1200 / 90)};
  }

  // Orthographic projection with a depth buffer so the same surfaces can be
  // inspected from either end, through a section or through the sleeve.
  function renderer(canvas) {
    const ctx = canvas.getContext('2d');
    const w = canvas.width, h = canvas.height;
    const frame = ctx.createImageData(w, h);
    const pixels = new Uint32Array(frame.data.buffer);
    const depth = new Float32Array(w * h);
    const under = new Uint32Array(w * h);
    let scale, centre, yaw, elevation, rotation, height, offset;

    function point(x, r, angle) {
      const a = (angle + rotation) * rad;
      const y = r * Math.cos(a), z = r * Math.sin(a);
      const d = x * Math.sin(yaw) + z * Math.cos(yaw);
      return [w / 2 + offset + scale * ((x - centre) * Math.cos(yaw) - z * Math.sin(yaw)),
        h / 2 - scale * (y * Math.cos(elevation) - d * Math.sin(elevation) - height),
        y * Math.sin(elevation) + d * Math.cos(elevation)];
    }

    // Scan-convert a convex face. Shared edges use the same half-open pixel rule.
    function face(points, colour, light) {
      let top = h, bottom = 0;
      for (const p of points) {
        top = Math.min(top, p[1]);
        bottom = Math.max(bottom, p[1]);
      }
      const rgb = 0xff000000 | Math.round((colour >> 16) * light)
        | Math.round(((colour >> 8) & 255) * light) << 8 | Math.round((colour & 255) * light) << 16;
      for (let y = Math.max(0, Math.ceil(top)); y < Math.min(h, bottom); y++) {
        let left = Infinity, right = -Infinity, near, far;
        for (let i = 0; i < points.length; i++) {
          const a = points[i], b = points[(i + 1) % points.length];
          if ((a[1] > y) === (b[1] > y)) continue;
          const u = (y - a[1]) / (b[1] - a[1]);
          const x = a[0] + (b[0] - a[0]) * u, z = a[2] + (b[2] - a[2]) * u;
          if (x < left) { left = x; near = z; }
          if (x > right) { right = x; far = z; }
        }
        const slope = (far - near) / (right - left);
        for (let x = Math.max(0, Math.ceil(left)); x < Math.min(w, right); x++) {
          const i = y * w + x, z = near + slope * (x - left);
          if (z > depth[i]) { pixels[i] = rgb; depth[i] = z; }
        }
      }
    }

    // A wedge between two axial stations. Vary the radii for cones and
    // the angular width for chamfers. Both use the same projection.
    function wedge(x, X, r, R, a, b, colour, A = a, B = b, taper = 0, inner = taper) {
      const p = point(x,r,a), q = point(x,R,a), s = point(x,R,b), u = point(x,r,b);
      const P = point(X,r+inner,A), Q = point(X,R+taper,A);
      const S = point(X,R+taper,B), U = point(X,r+inner,B);
      const angle = ((a+b)/2 + rotation) * rad;
      const light = .76 + .22 * Math.cos(angle - .55);
      face([p,q,s,u], colour, .86);
      face([P,Q,S,U], colour, .98);
      face([p,q,Q,P], colour, .92);
      face([u,s,S,U], colour, .55);
      face([q,s,S,Q], colour, light);
      face([p,u,U,P], colour, .61);
    }

    function line(from, to, colour, width) {
      ctx.beginPath();
      ctx.moveTo(from[0], from[1]);
      ctx.lineTo(to[0], to[1]);
      ctx.strokeStyle = colour;
      ctx.lineWidth = width;
      ctx.stroke();
    }

    function label(text, x, y, colour) {
      ctx.font = '600 36px system-ui';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      const half = ctx.measureText(text).width / 2 + 16;
      ctx.fillStyle = '#132436';
      ctx.fillRect(x-half,y-28,2*half,56);
      ctx.fillStyle = colour;
      ctx.fillText(text,x,y);
    }

    // The teeth view looks along the radius. Increasing angle points down.
    function torque(x, direction, length, text, colour) {
      const y = 64 + direction * length / 2;
      line([x,64-direction*length/2],[x,y],colour,10);
      line([x-15,y-direction*18],[x,y],colour,9);
      line([x+15,y-direction*18],[x,y],colour,9);
      label(text,x+152,64,colour);
    }

    // Isolate the friction surfaces. The steel bore stays cylindrical while
    // the steel outside and brass inside share the same exaggerated slope.
    function coneView(m, orbit, section, zoom) {
      const brass = 0xffbd49, steel = 0xb4cada;
      const slope = .4, radius = x => .46 + slope*x;
      const left = .1, right = .9;
      centre = .5;
      rotation = elevation = height = 0;
      if (!section) {
        scale = 207;
        yaw = (orbit - 37) * rad;
        for (let a = 0; a < 360; a += 3) {
          offset = -w/4;
          wedge(left,right,radius(left),.98,a,a+3,brass,a,a+3,0,slope*(right-left));
          offset = w/4;
          wedge(0,1,.31,radius(0),a,a+3,steel,a,a+3,slope,0);
        }
        ctx.putImageData(frame,0,0);
        return;
      }

      yaw = 0;
      scale = 210 * zoom;
      const shift = m.shift * 3;
      centre = .4;
      height = radius(centre) * Math.min(1, (zoom-1)/2);
      // A slice through the axis exposes both walls and the empty bore.
      for (const side of [-1,1]) {
        const p = (x,r) => point(x,side*r,0);
        face([p(0,.31),p(0,radius(0)),p(1,radius(1)),p(1,.31)],steel,.74);
        face([p(left+shift,radius(left)),p(left+shift,.98),
          p(right+shift,.98),p(right+shift,radius(right))],brass,.72);
      }
      ctx.putImageData(frame,0,0);
      const width = 3 * Math.sqrt(zoom);
      const inset = width / (2 * scale);
      for (const side of [-1,1]) {
        const p = (x,r) => point(x,side*r,0);
        line(p(left+shift,radius(left)+inset),p(right+shift,radius(right)+inset),'#ffdf7e',width);
        line(p(0,radius(0)-inset),p(1,radius(1)-inset),'#71efff',width);
      }
    }

    return function draw(m, view, follow, orbit, section = false, zoom = 1) {
      pixels.fill(0);
      depth.fill(-Infinity);
      offset = 0;
      if (view === 'Cone') return coneView(m, orbit, section, zoom);
      const exploded = view === 'Parts', cut = view === 'Section', teeth = view === 'Teeth';
      const front = view === 'End', ghost = view === 'Transparent';
      const fixed = teeth || cut || front;
      rotation = (fixed || follow ? -m.hub : 0) + (cut ? -90 : 0);
      yaw = front ? Math.PI / 2 : fixed ? 0 : (orbit - 32) * rad;
      elevation = teeth ? Math.PI / 2 : fixed ? 0 : .24;
      scale = exploded ? w / 9.9 : teeth ? w / 2.05 : front ? h / 2.75 : h / 3.65;
      centre = teeth ? .32 : exploded ? -.48 : 0;
      height = 0;
      const steel = 0xb4cada, dark = 0x7793ad, gold = 0xffbd49, blue = 0x38abff, green = 0x53e2b4;
      const shift = m.shift + (exploded ? 1.02 : 0);
      const gear = exploded ? 2.25 : 0, hub = exploded ? -.57 : 0;
      const tip = m.tip - (exploded ? 3.15 : 0);
      function band(x, X, r, R, colour, taper = 0) {
        for (let a = 0; a < (cut ? 180 : 360); a += 5) {
          wedge(x,X,r,R,a-rotation-180,a-rotation-175,colour,undefined,undefined,taper);
        }
      }
      function tooth(x, X, r, R, a, colour) {
        if (cut && Math.sin((a+rotation)*rad) > .001) return;
        const shoulder = x + Math.sign(X-x) * .14;
        wedge(x,shoulder,r,R,a,a,colour,a-4,a+4);
        wedge(shoulder,X,r,R,a-4,a+4,colour);
      }
      if (!teeth && !front && !exploded) band(-1.98,1.98,0,.32,dark);
      if (!teeth) {
        if (!front) band(hub-1.46,hub-.33,.32,.82,dark);
        for (let i = 0; i < 18; i++) {
          const a = m.hub + 10 + i*20;
          if (cut && Math.sin((a+rotation)*rad) > .001) continue;
          if (i % 6 === 4) {
            const nose = m.shift + (exploded ? .34 : 0);
            wedge(nose-1.03,nose,.83,1.05,a-3,a+3,green);
          } else if (!front) wedge(hub-1.46,hub-.33,.82,1.07,a-4,a+4,steel);
        }
      }
      const coneStart = gear - .04;
      const slope = .14 / .5;
      const bore = .56 + .04 * slope;
      if (!front) band(coneStart,gear+.46,.32,.56,steel,.14);
      if (!front) {
        band(gear+.46,gear+.89,.32,.88,dark);
        band(gear+.89,gear+1.52,.32,1.35,steel);
        for (let i = 0; i < 36; i++) {
          const a = m.gear + i*10;
          if (!cut || Math.sin((a+rotation)*rad) <= .001)
            wedge(gear+.89,gear+1.52,1.34,1.55,a-2.8,a+2.8,i ? dark : 0xffffff);
        }
        for (let i = 0; i < 18; i++)
          tooth(gear+.49,gear+.89,.87,1.08,m.gear+10+i*20,i ? steel : 0xffffff);
      }
      // The ring's tapered bore coincides with the cone only after initial travel.
      if (!front) {
        const base = teeth ? 0x90571e : gold;
        band(shift,shift+.42,bore,.75,base,.42*slope);
        band(shift,shift+.25,.73,.89,base);
      } else {
        // Keep a thin web joining the teeth behind the exposed stops.
        band(shift-.21,shift-.19,.73,.9,0xa9752e);
      }
      for (let i = 0; i < 18; i++) {
        const a = m.ring + 10 + i*20;
        tooth(shift,shift+.25,.88,1.08,a,gold);
        if (i % 6 === 4 && !teeth && (!cut || Math.sin((a+rotation)*rad) <= .001)) {
          for (const side of [-1,1]) {
            const lug = a + side*11;
            wedge(shift-.18,shift,.77,.88,lug-2,lug+2,gold);
          }
        }
      }
      if (ghost) under.set(pixels);
      if (!teeth) {
        band(tip-1.64,tip,1.1,1.19,blue);
        band(tip-1.64,tip-.8,1.18,1.28,blue);
        band(tip-.47,tip,1.18,1.28,blue);
      }
      for (let i = 0; i < 18; i++) {
        if (teeth && i !== 0 && i !== 1 && i !== 17) continue;
        tooth(tip,tip-1.64,.91,1.11,m.hub+i*20,blue);
      }
      if (ghost) {
        for (let i = 0; i < pixels.length; i++) {
          if (under[i] && pixels[i] !== under[i])
            pixels[i] = under[i] - ((under[i] >>> 2) & 0x3f3f3f) + ((pixels[i] >>> 2) & 0x3f3f3f);
        }
      }
      ctx.putImageData(frame,0,0);
      if (cut) {
        line(point(shift,bore+.014,-rotation),point(shift+.42,bore+.42*slope+.014,-rotation),'#ffdf7e',3);
        line(point(coneStart,.546,-rotation),point(gear+.46,.686,-rotation),'#71efff',3);
      }
      if (teeth && m.stage >= 2 && m.unlock < 2/3) {
        ctx.fillStyle = '#132436';
        ctx.fillRect(0,0,w,127);
        torque(94,-m.sign,64,'Bevel push','#81cfff');
        if (m.stage < 4) torque(492,m.sign,100,'Cone drag','#ffdf7e');
        else label('No sliding',648,64,'#ffdf7e');
      }
      if (teeth && m.stage > 0 && m.tip < .88) {
        const x = point(tip,1,0)[0] - 48;
        ctx.fillStyle = 'white';
        ctx.beginPath();
        ctx.moveTo(x,h/2);
        ctx.lineTo(x-30,h/2-16);
        ctx.lineTo(x-30,h/2-5);
        ctx.lineTo(x-113,h/2-5);
        ctx.lineTo(x-113,h/2+5);
        ctx.lineTo(x-30,h/2+5);
        ctx.lineTo(x-30,h/2+16);
        ctx.fill();
      }
    };
  }

  function make(root, configureControls) {
    const views = ['Transparent', 'Parts', 'Section', 'End', 'Teeth', 'Cone'];
    const hints = [
      'The blue sleeve surrounds the hub. Drag sideways to turn the assembly.',
      'From left to right, find the sleeve, hub, green struts, brass ring and gear. Drag to turn.',
      'The front half is open. Look below the brass teeth for the cone, which widens to the right.',
      'The gear and part of the ring are hidden. Look at the green strut between two brass stops at nine o’clock.',
      'The white arrow shows the fork push. The coloured arrows show which way each contact tries to turn the ring.',
      'Drag sideways to see the narrow end, wide end and central hole. The taper is exaggerated for clarity.'
    ];
    root.classList.add('syn');
    root.innerHTML = `
      <div class="syn-bar">
        <select aria-label="Shift direction"><option>Upshift</option><option>Downshift</option></select>
        <label>View <select aria-label="Camera view">${views.map(v => '<option>'+v+'</option>').join('')}</select></label>
        <label><input type="checkbox" checked> Follow hub</label>
      </div>
      <div class="syn-scene">
        <canvas width="900" height="466" role="img"></canvas>
        <div class="syn-key"><span>Sleeve</span><span>Struts</span><span>Ring</span><span>Gear</span></div>
        <div class="syn-surfaces" hidden><span>Brass ring</span><span>Steel cone</span></div>
      </div>
      <div class="syn-tools" hidden>
        <label><input type="checkbox"> Cutaway</label>
        <label>Zoom <input type="range" min="1" max="4" step=".1" value="1"> <output>1×</output></label>
      </div>
      <div class="syn-hint"></div>
      <div class="syn-speed"></div>
      <input type="range" min="0" max="600" value="0" aria-label="Shift progress">
      <div class="syn-bar">
        <button type="button">Play</button>
        <select aria-label="Playback speed"><option value="1">1×</option><option value=".5">½×</option><option value=".25">¼×</option></select>
        <select aria-label="Jump to stage">${stages.map((s,i) => '<option>'+(i+1)+'. '+s+'</option>').join('')}</select>
      </div>
      <div class="syn-note" aria-live="polite"></div>`;
    const [direction, camera, speed, jump] = root.querySelectorAll('select');
    const [follow, section, zoom, slider] = root.querySelectorAll('input');
    const tools = root.querySelector('.syn-tools'), surfaces = root.querySelector('.syn-surfaces');
    const key = root.querySelector('.syn-key'), factor = tools.querySelector('output');
    const canvas = root.querySelector('canvas'), play = root.querySelector('button');
    const note = root.querySelector('.syn-note'), hint = root.querySelector('.syn-hint');
    const readout = root.querySelector('.syn-speed');
    const draw = renderer(canvas);
    let t = 0, orbit = 0, running = false, previous, frame, drag, trackHub = true;
    function render() {
      const sign = direction.selectedIndex ? -1 : 1;
      const m = motion(t, sign);
      const cone = camera.value === 'Cone';
      const fixed = cone ? section.checked : camera.selectedIndex >= 2;
      tools.hidden = surfaces.hidden = !cone;
      key.hidden = follow.parentElement.hidden = cone;
      factor.textContent = zoom.value + '×';
      surfaces.firstElementChild.textContent = section.checked ? 'Ring inside' : 'Brass ring';
      surfaces.lastElementChild.textContent = section.checked ? 'Cone outside' : 'Steel cone';
      follow.disabled = fixed;
      follow.checked = fixed || trackHub;
      canvas.style.cursor = fixed ? 'default' : 'ew-resize';
      hint.textContent = cone && section.checked ?
        'The yellow and cyan edges meet at Contact. Zoom in on the upper wall. The taper and initial gap are exaggerated.' :
        hints[camera.selectedIndex] + (fixed ? ' The camera follows the hub.' : '');
      const message = [
        'The wheels turn the hub and sleeve together. The loose gear turns ' + (sign > 0 ? 'faster.' : 'more slowly.'),
        'The sleeve carries the green struts towards the gear. They press the brass ring onto the cone. Friction turns the ring to its stop.',
        'The sleeve meets the sloping brass teeth. The fork keeps pushing, but friction at the cone holds the ring across the gaps.',
        'The sleeve waits while friction ' + (sign > 0 ? 'slows the gear down.' : 'speeds the gear up.') + ' Watch the two speeds converge.',
        m.unlock < 1 ? 'Sliding stops. The bevels turn the ring and gear together. Both briefly change speed relative to the sleeve.' :
          'The sleeve passes between the brass teeth. The pressure on the cone eases.',
        t < 5 ? 'The speeds match, but the steel teeth are slightly out of line.' :
        t < 5.4 ? 'The bevels nudge the gear into line. Its speed changes briefly as it turns those last few degrees.' :
          'The sleeve overlaps both hub and gear teeth. They now turn together even without friction at the cone.'
      ][m.stage];
      if (note.textContent !== message) note.textContent = message;
      canvas.setAttribute('aria-label', cone ? (section.checked ?
        'Axial cutaway of the ring and cone. ' + (m.shift < 0 ? 'The surfaces are apart.' : 'The surfaces touch.') :
        'Brass ring on the left. The hollow steel cone on the right widens towards the gear.') : camera.value + ' view. ' + message);
      readout.textContent = 'Sleeve 1,200 rpm   ·   Gear ' + Math.round(m.rpm).toLocaleString('en') + ' rpm';
      jump.selectedIndex = m.stage;
      slider.value = Math.round(t * 100);
      slider.setAttribute('aria-valuetext', stages[m.stage] + ', ' + Math.round(t/end*100) + '%');
      play.textContent = running ? 'Pause' : t === end ? 'Replay' : 'Play';
      if (syncControls) syncControls();
      draw(m, camera.value, follow.checked, orbit, section.checked, zoom.valueAsNumber);
    }
    function pause() {
      running = false;
      cancelAnimationFrame(frame);
    }
    function tick(now) {
      if (!root.isConnected) return;
      t = Math.min(end, t + Math.min(100, now - previous) * Number(speed.value) / 3000);
      previous = now;
      if (t === end) pause();
      render();
      if (running) frame = requestAnimationFrame(tick);
    }
    play.onclick = () => {
      if (running) pause();
      else {
        if (t === end) t = 0;
        if (camera.value === 'Cone') section.checked = true;
        running = true;
        previous = performance.now();
        frame = requestAnimationFrame(tick);
      }
      render();
    };
    function seek(time) {
      pause();
      t = time;
      if (camera.value === 'Cone') section.checked = true;
      render();
    }
    slider.oninput = () => seek(slider.valueAsNumber / 100);
    jump.onchange = () => seek(stops[jump.selectedIndex]);
    camera.onchange = () => {
      orbit = 0;
      if (camera.value === 'Cone') {
        pause();
        section.checked = false;
        zoom.value = 1;
      }
      render();
    };
    section.onchange = () => {
      if (!section.checked) { pause(); zoom.value = 1; }
      render();
    };
    zoom.oninput = () => { section.checked = true; render(); };
    follow.onchange = () => { trackHub = follow.checked; render(); };
    direction.onchange = render;
    canvas.onpointerdown = e => {
      if (follow.disabled) return;
      canvas.setPointerCapture(e.pointerId);
      drag = e.clientX;
    };
    canvas.onpointermove = e => {
      if (drag === undefined || !canvas.hasPointerCapture(e.pointerId)) return;
      orbit += (e.clientX - drag) * 230 / canvas.clientWidth;
      drag = e.clientX;
      render();
    };
    canvas.onlostpointercapture = () => { drag = undefined; };
    // The guide writers’ comparison can present the same controls in different layouts.
    const syncControls = configureControls?.({ direction, camera, speed, jump, follow, section, zoom, slider, play });
    render();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.synchroniser = make;
})();
