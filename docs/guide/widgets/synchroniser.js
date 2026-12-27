// Single-cone synchroniser. Distances and time are illustrative. The shaft is the x axis.
// Angles are in degrees. One tooth pitch is 20 degrees, with 8 degrees of tooth and 12 of gap.
(function () {
  'use strict';

  const sheet = document.createElement('link');
  sheet.rel = 'stylesheet';
  sheet.href = 'widgets/design-rules.css';
  document.head.append(sheet);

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

  // All views use the same angular positions and axial travel from motion().
  function renderer(svg) {
    const {ink, edge, face, accent, paper, outline, seam} = GuideKit.fineLine();
    const blue = '#80c3e2', brass = '#f4c66c', green = '#77c8a9';
    const path = (d, fill = 'none', stroke = ink, width = outline) =>
      `<path d="${d}" fill="${fill}" stroke="${stroke}" stroke-width="${width}"/>`;
    const rect = (x,y,w,h,fill) => path(`M${x} ${y}h${w}v${h}h${-w}Z`,fill);
    const label = (x,y,text) => `<text x="${x}" y="${y}" text-anchor="middle" style="font:600 29px system-ui;fill:${ink};stroke:none">${text}</text>`;
    const group = (transform, body) => `<g transform="${transform}">${body}</g>`;
    const repeat = (n,fn) => Array.from({length:n},(_,i)=>fn(i)).join('');

    // Unwrap the pitch circle. One 20° pitch spans 200 units. A 4° bevel
    // occupies 40 units in both directions, so the two slopes meet exactly.
    function teeth(m) {
      const x = n => 250 + n * 40 / .14;
      const row = (phase,start,end,fill) => {
        const dir = Math.sign(end-start);
        return repeat(4,i => {
          const y = ((phase%20 + 20)%20)*10 + (i-2)*200;
          return group(`translate(${x(start)} ${y}) scale(${dir} 1)`,
            path(`M0 0L40 -40H${Math.abs(end-start)*40/.14}V40H40Z`,fill) +
            path('M0 0H40V-40M40 0V40','none',ink,seam));
        });
      };
      const arrow = (x,dir,len) => group(`translate(${x} 45) scale(1 ${dir})`,
        path(`M0 ${-len}V${len}m-10 -12l10 12l10 -12`,'none',accent,5));
      const blocking = m.stage >= 2 && m.unlock < 2/3;
      return `<svg y="94" width="640" height="266" viewBox="0 -175 640 350" preserveAspectRatio="none" overflow="hidden">
        ${row(m.ring-m.hub+10,m.shift,m.shift+.25,brass)}
        ${row(m.gear-m.hub+10,.49,1.5,edge)}
        ${row(0,m.tip,-1,blue)}
        ${m.stage && m.tip < .88 ? path(`M${x(m.tip)-135} 0h85m-18 -14l18 14l-18 14`,'none',ink,6) : ''}
      </svg>` + (blocking ? arrow(45,-m.sign,21)+label(165,55,'Bevel push')+
        (m.stage<4 ? arrow(363,m.sign,34)+label(489,55,'Cone drag') : label(472,55,'No sliding')) :
        label(110,55,'Sleeve')+label(290,55,'Ring')+label(490,55,'Gear dogs'));
    }

    function endView(m) {
      const angle = m.ring-m.hub;
      const circle = (r,c) => `<circle r="${r}" fill="${c}" stroke="${ink}"/>`;
      const sleeve = circle(168,blue)+circle(143,paper)+repeat(18,i =>
        group(`rotate(${20*i})`,path('M-10 -144L-8 -116H8L10 -144',blue)));
      const ring = circle(110,brass)+circle(87,paper)+repeat(18,i =>
        group(`rotate(${10+20*i})`,path('M-8 -110L-9 -137H9L8 -110',brass)));
      const stops = repeat(3,i => group(`rotate(${120*i-90})`,
        rect(-5,-133,10,44,green)+group(`rotate(${angle})`,repeat(2,j =>
          group(`rotate(${j ? 11 : -11})`,rect(-4,-108,8,22,brass))))));
      return group('translate(320 180)',sleeve+group(`rotate(${angle})`,ring)+stops+
        path('M0 -161V-132','none','white',6)+group(`rotate(${angle-10})`,path('M0 -99V-130','none','#111',6)))+
        label(76,190,'Strut')+path('M118 180H193')+label(560,108,'Sleeve')+path('M508 100H460');
    }

    function section(m) {
      const x = n => 334 + 144*n;
      const t = x(m.tip), s = x(m.shift);
      const half = rect(125,-101,161,72,edge)+rect(125,-119,161,18,face)+
        path('M328 -29V-65L400 -85V-29Z',face)+rect(400,-104,62,75,edge)+
        path('M405 -104L425 -126H462V-104Z',face)+rect(462,-150,108,121,face)+
        rect(462,-167,108,17,edge)+
        path(`M${s} -66.67l60 -16.67V-99H${s}Z`,brass)+
        path(`M${s} -99l20 -27h16v27Z`,brass)+
        rect(s-147,-119,147,18,green)+
        path(`M${t} -127l-20 8h-216v-34h126v14h45v-14h65Z`,blue)+
        path(`M${t-236} -127H${t}`,'none',ink,seam);
      return group('translate(0 180)',rect(14,-29,612,58,edge)+
        path('M14 0H626','none',ink,seam)+half+group('scale(1 -1)',half));
    }

    // Project hollow bodies of revolution. Draw the far rim, outside,
    // then near annulus. Reverse the order when looking along the other end.
    function assembly(m, orbit, follow, view) {
      const parts = view === 'Parts', cone = view === 'Cone';
      const yaw = (orbit + 29) * rad;
      const c = Math.cos(yaw), s = Math.sin(yaw);
      const rot = follow ? 0 : m.hub;
      const scale = parts ? 62 : 102;
      const bodies = [];
      // Keep the shaft behind the annuli except where it emerges at each end.
      const shaft = (a,b,depth) => {
        drum(a,b,33,33,0,edge);
        bodies[bodies.length-1].depth = depth;
      };
      function drum(a,b,r,R,bore,fill,teeth=0,phase=0,opacity=1,inner=bore) {
        const left = s>0;
        const A = (left ? a : b)*c, B = (left ? b : a)*c;
        const u = left ? r : R, v = left ? R : r;
        const hole = left ? bore : inner;
        const arc = (x,y) => `M${x} ${-y}a${Math.abs(s*y)} ${y} 0 1 1 0 ${2*y}a${Math.abs(s*y)} ${y} 0 1 1 0 ${-2*y}Z`;
        const rim = (x,y,h) => `<g fill-rule="evenodd">${path(arc(x,y)+arc(x,h),fill)}</g>`;
        let body = rim(B,v,left ? inner : bore);
        const sweep = c*s>0 ? 1 : 0;
        body += path(`M${A} ${-u}L${B} ${-v}A${Math.abs(s*v)} ${v} 0 0 ${sweep} ${B} ${v}L${A} ${u}A${Math.abs(s*u)} ${u} 0 0 ${1-sweep} ${A} ${-u}`,fill);
        if (teeth) body += repeat(teeth,i => {
          const angle = (phase+rot+360*i/teeth)*rad;
          if (Math.sin(angle)*c<0) return '';
          const pos = (x,r) => `${x+r*s*Math.sin(angle)} ${-r*Math.cos(angle)}`;
          return path(`M${pos(A,u)}L${pos(B,v)}`,'none',i===0 ? accent : ink,i===0 ? 5 : seam);
        });
        body += rim(A,u,hole);
        // Continue the pitch marks over the exposed face, including when
        // the axis points straight at the reader and the flanks disappear.
        if (teeth && Math.abs(s) > .08) body += repeat(teeth,i => {
          const angle = (phase+rot+360*i/teeth)*rad;
          const position = r => `${A+r*s*Math.sin(angle)} ${-r*Math.cos(angle)}`;
          const innerRadius = fill === blue ? hole : u-12;
          return path(`M${position(innerRadius)}L${position(u)}`, 'none',
            i === 0 ? accent : ink, i === 0 ? 4 : seam);
        });
        bodies.push({depth:(a+b)*s,body:`<g opacity="${opacity}">${body}</g>`});
      }
      if (cone) {
        drum(-235,-120,136,136,72,brass,0,0,1,118);
        drum(104,246,65,122,44,edge);
      } else {
        const g = parts ? 182 : 0, h = parts ? -52 : 0;
        const t = parts ? -188 : m.tip*scale;
        const ring = m.shift*scale+(parts ? 74 : 0);
        const phase = m.gear-m.hub;
        if (!parts) {
          shaft(-149,155,1000);
          shaft(-241,-149,-390*s);
          shaft(155,241,396*s);
        }
        drum(h-1.46*scale,h-.33*scale,scale,scale,scale*.33,edge,18,10);
        // Three struts sit 120° apart. In Parts they move out of the hub slots.
        for (let i=0; i<3; i++) {
          const angle = (rot+90+i*120)*rad;
          const z = Math.sin(angle)*scale;
          const y = -Math.cos(angle)*scale;
          const nose = parts ? 32 : m.shift*scale;
          const length = parts ? 64 : 105;
          const x = nose*c+z*s;
          bodies.push({ depth: (2*nose-length)*s-2*z*c,
            body: path(`M${x} ${y-7}h${-length*c}v14H${x}Z`,green) });
        }
        drum(g-.04*scale,g+.46*scale,.56*scale,.7*scale,.33*scale,face);
        drum(g+.49*scale,g+.89*scale,scale,scale,.33*scale,edge,18,phase+10);
        drum(g+.89*scale,g+1.52*scale,1.48*scale,1.48*scale,.33*scale,face,36,phase);
        drum(ring,ring+.42*scale,scale,scale,.57*scale,brass,18,m.ring-m.hub+10,1,.69*scale);
        const ghost = parts ? 1 : .33;
        drum(t-1.64*scale,t,1.18*scale,1.18*scale,scale,blue,18,0,ghost);
        drum(t-.47*scale,t,1.28*scale,1.28*scale,scale,blue,18,0,ghost);
        drum(t-1.64*scale,t-.8*scale,1.28*scale,1.28*scale,scale,blue,0,0,ghost);
      }
      return group('translate(320 180)',bodies.sort((a,b)=>b.depth-a.depth).map(b=>b.body).join(''));
    }

    function cutCone(m, zoom) {
      const shift = m.shift*420;
      const half = path('M0 -44V-65L200 -145V-44Z',edge)+
        group(`translate(${shift} 0)`,path('M20 -73V-164H180V-137Z',brass)+
          path('M20 -75L180 -139','none','#8e5707',3))+
        path('M0 -63L200 -143','none','#216481',3);
      return group(`translate(320 ${180+105*(zoom-1)}) scale(${zoom}) translate(-100 0)`,
        half+group('scale(1 -1)',half));
    }
    return (m,view,follow,orbit,cut,zoom) => {
      const body = view==='Teeth' ? teeth(m) : view==='End' ? endView(m) :
        view==='Section' ? section(m) : view==='Cone' && cut ? cutCone(m,zoom) : assembly(m,orbit,follow,view);
      svg.innerHTML = `<g stroke-width="${outline}" stroke-linejoin="round" stroke-linecap="round">${body}</g>`;
    };
  }
  function quickAccess(root, turn, {direction, camera, jump, follow, section, zoom, slider, play, speed}) {
    const scene = root.querySelector('.syn-scene');
    const tools = root.querySelector('.syn-tools');
    const readout = root.querySelector('.syn-speed');
    const note = root.querySelector('.syn-note');
    const cutaway = section.parentElement;
    scene.id = 'dr-scene';
    scene.setAttribute('role','tabpanel');

    // The model keeps its original controls and change handlers off the page.
    function buttons(select, title, className) {
      const views = select === camera;
      const group = document.createElement('div');
      group.className = className;
      group.setAttribute('role', views ? 'tablist' : 'group');
      group.setAttribute('aria-label', title);
      for (const [i, option] of Array.from(select.options).entries()) {
        const button = document.createElement('button');
        button.type = 'button';
        button.textContent = option.text.replace(/^\d+\. /, '');
        if (views) {
          button.id = 'dr-camera-' + i;
          button.setAttribute('role', 'tab');
          button.setAttribute('aria-controls', scene.id);
        }
        button.onclick = () => {
          if (select !== jump && select.selectedIndex === i) return;
          select.selectedIndex = i;
          select.dispatchEvent(new Event('change'));
        };
        group.append(button);
      }
      group.onkeydown = event => {
        const n = group.children.length;
        const i = select.selectedIndex;
        const to = {ArrowLeft:(i+n-1)%n, ArrowRight:(i+1)%n, Home:0, End:n-1}[event.key];
        if (to === undefined) return;
        event.preventDefault();
        group.children[to].click();
        group.children[to].focus();
      };
      return group;
    }

    const tabs = buttons(camera, 'Camera view', 'dr-tabs');
    const shifts = buttons(direction, 'Shift direction', 'dr-buttons dr-direction');
    const sheet = document.createElement('link');
  sheet.rel = 'stylesheet';
  sheet.href = 'widgets/design-rules.css';
  document.head.append(sheet);

  const stages = buttons(jump, 'Jump to stage', 'dr-buttons dr-stages');
    const meta = document.createElement('div');
    meta.className = 'dr-meta';
    meta.append(shifts, follow.parentElement, cutaway, readout);

    function track(row, title, input, output) {
      row.className = 'dr-track';
      const label = document.createElement('label');
      label.textContent = title;
      input.id = input === zoom ? 'dr-zoom' : 'dr-progress';
      label.htmlFor = input.id;
      output.htmlFor.add(input.id);
      output.setAttribute('aria-live', 'off');
      row.replaceChildren(label, input, output);
    }
    const progress = document.createElement('output');
    const timeline = document.createElement('div');
    track(timeline, 'Progress', slider, progress);
    track(tools, 'Zoom', zoom, tools.querySelector('output'));
    const rates = buttons(speed, 'Playback speed', 'dr-buttons');
    const playback = document.createElement('div');
    playback.className = 'syn-play';
    playback.append(play, rates);
    speed.onchange = () => mark(rates, speed, 'aria-pressed');
    const orbit = document.createElement('div');
    orbit.className = 'dr-buttons syn-orbit';
    for (const step of [-15,15]) {
      const button = document.createElement('button');
      button.type = 'button';
      button.textContent = step < 0 ? 'Turn left' : 'Turn right';
      button.onclick = () => turn(step);
      orbit.append(button);
    }
    root.replaceChildren(tabs, scene, orbit, meta, timeline, tools, stages);
    if (root.dataset.widget === 'synchroniser') root.append(playback);
    root.append(note);

    function mark(group, select, attr) {
      Array.from(group.children).forEach((button, i) => {
        const selected = select.selectedIndex === i;
        button.setAttribute(attr, selected);
        button.tabIndex = selected ? 0 : -1;
      });
    }
    return function sync() {
      orbit.hidden = follow.disabled && tools.hidden;
      for (const button of orbit.children) button.disabled = follow.disabled;
      mark(rates, speed, 'aria-pressed');
      mark(tabs, camera, 'aria-selected');
      scene.setAttribute('aria-labelledby', tabs.children[camera.selectedIndex].id);
      mark(shifts, direction, 'aria-pressed');
      mark(stages, jump, 'aria-pressed');
      cutaway.hidden = tools.hidden;
      progress.value = Math.round(slider.valueAsNumber / Number(slider.max) * 100) + '%';
    };
  }

  function make(root) {
    const views = ['Transparent', 'Parts', 'Section', 'End', 'Teeth', 'Cone'];
    root.classList.add('syn', 'dr-demo');
    root.innerHTML = `
      <div class="syn-bar">
        <select aria-label="Shift direction"><option>Upshift</option><option>Downshift</option></select>
        <label>View <select aria-label="Camera view">${views.map(v => '<option>'+v+'</option>').join('')}</select></label>
        <label><input type="checkbox" checked> Follow hub</label>
      </div>
      <div class="syn-scene">
        <svg viewBox="0 0 640 360" role="img"></svg>
        <div class="syn-key"><span>Sleeve</span><span>Struts</span><span>Ring</span><span>Gear</span></div>
        <div class="syn-surfaces" hidden><span>Brass ring</span><span>Steel cone</span></div>
      </div>
      <div class="syn-tools" hidden>
        <label><input type="checkbox" checked> Cutaway</label>
        <label>Zoom <input type="range" min="1" max="4" step=".1" value="1"> <output>1×</output></label>
      </div>
      <div class="syn-speed"><span>Sleeve 1,200 rpm</span> <span></span></div>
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
    const svg = root.querySelector('svg'), play = root.querySelector('button');
    const note = root.querySelector('.syn-note');
    const gearSpeed = root.querySelector('.syn-speed span:last-child');
    const draw = renderer(svg);
    let t = 0, orbit = 0, running = false, previous, frame, drag, trackHub = true;
    function render() {
      const sign = direction.selectedIndex ? -1 : 1;
      const m = motion(t, sign);
      const cone = camera.value === 'Cone';
      const fixed = cone ? section.checked : camera.selectedIndex >= 2;
      tools.hidden = surfaces.hidden = !cone;
      key.hidden = follow.parentElement.hidden = cone;
      key.children[1].hidden = camera.value === 'Teeth';
      key.children[3].hidden = camera.value === 'End';
      factor.textContent = zoom.value + '×';
      surfaces.firstElementChild.textContent = section.checked ? 'Ring inside' : 'Brass ring';
      surfaces.lastElementChild.textContent = section.checked ? 'Cone outside' : 'Steel cone';
      follow.disabled = fixed;
      follow.checked = fixed || trackHub;
      svg.style.cursor = fixed ? 'default' : 'ew-resize';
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
      svg.setAttribute('aria-label', cone ? (section.checked ?
        'Axial cutaway of the ring and cone. ' + (m.shift < 0 ? 'The surfaces are apart.' : 'The surfaces touch.') :
        'Brass ring on the left. The hollow steel cone on the right widens towards the gear.') : camera.value + ' view. ' + message);
      gearSpeed.textContent = 'Gear ' + Math.round(m.rpm).toLocaleString('en') + ' rpm';
      jump.selectedIndex = m.stage;
      slider.value = Math.round(t * 100);
      slider.setAttribute('aria-valuetext', stages[m.stage] + ', ' + Math.round(t/end*100) + '%');
      play.textContent = running ? 'Pause' : t === end ? 'Replay' : 'Play';
      syncControls();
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
      if (camera.value === 'Cone') pause();
      render();
    };
    section.onchange = () => {
      if (!section.checked) { pause(); zoom.value = 1; }
      render();
    };
    zoom.oninput = () => { section.checked = true; render(); };
    follow.onchange = () => { trackHub = follow.checked; render(); };
    direction.onchange = render;
    svg.onpointerdown = e => {
      if (follow.disabled) return;
      svg.setPointerCapture(e.pointerId);
      drag = e.clientX;
    };
    svg.onpointermove = e => {
      if (drag === undefined || !svg.hasPointerCapture(e.pointerId)) return;
      orbit += (e.clientX - drag) * 230 / svg.clientWidth;
      drag = e.clientX;
      render();
    };
    svg.onlostpointercapture = () => { drag = undefined; };
    // The guide writers’ comparison can present the same controls in different layouts.
    const syncControls = quickAccess(root, step => { orbit += step; render(); }, { direction, camera, speed, jump, follow, section, zoom, slider, play });
    render();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets.synchroniser = make;
})();
