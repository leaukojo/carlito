// Open and T-2 differential cutaways. All gear speeds are relative to the carrier.
(function () {
  'use strict';
  const TAU = 2 * Math.PI;
  const RPM = 120;
  const blue = [.17, .54, .89], green = [.12, .74, .56];
  const steel = [.55, .65, .77], gold = [1, .64, .19], mark = [1, .96, .81];

  // Build each part along X. The shader orients it on the axle or cross-pin.
  function model(torsen) {
    const data = [];
    const batches = [];
    let orientation = 0, spin = 0, first = 0;
    function batch(y = 0, z = 0, extra = false) {
      const end = data.length / 11;
      batches.push({ first, count: end - first, y, z, extra });
      first = end;
    }
    function quad(a, b, c, d, color) {
      const [x, y, z] = b.map((v, i) => v - a[i]);
      const [u, v, w] = d.map((v, i) => v - a[i]);
      const normal = [y*w - z*v, z*u - x*w, x*v - y*u];
      const length = Math.hypot(...normal);
      const n = normal.map(t => t / length);
      for (const p of [a, b, c, a, c, d]) data.push(...p, ...n, ...color, orientation, spin);
    }

    function point(x, r, a, offset = 0) {
      return [x, offset + r * Math.cos(a), r * Math.sin(a)];
    }

    function lathe(profile, color, offset = 0, paint = null) {
      const row = a => profile.map(([x, r]) => point(x, r, a, offset));
      let prev = row(0);
      for (let i = 1; i <= 64; i++) {
        const next = row(i * TAU / 64);
        for (let j = 0; j < prev.length; j++) {
          const k = (j + 1) % prev.length;
          quad(prev[j], prev[k], next[k], next[j], paint ? paint(i - 1, j) : color);
        }
        prev = next;
      }
    }

    // Matching 45-degree pitch cones. Offset the spiders by half a tooth
    // so each tooth enters a space on both facing gears.
    function bevel(spider) {
      const color = spider ? green : blue;
      const pitch = TAU / 16;
      const markedTooth = 3;
      lathe([[.51,.44],[1.07,.93],[1.13,.86],[1.13,.17],[.51,.17]], color, 0,
        (segment, edge) => {
          // Continue the marked tooth over the rim and across the flat face.
          const tooth = Math.floor((segment + (spider ? 0 : 2)) / 4);
          return (edge === 1 || edge === 2) && tooth === markedTooth ? mark : color;
        });
      for (let i = 0; i < 16; i++) {
        const angle = (i + (spider ? .5 : 0)) * pitch;
        function row(scale) {
          const at = (h, f) => point(scale * (1 - h), scale * (1 + h), angle + f * pitch);
          return [at(-.075,-.32), at(.058,-.15), at(.058,.15), at(-.075,.32)];
        }
        const outer = row(1), inner = row(.48);
        const paint = i === markedTooth ? mark : color;
        quad(...outer, paint);
        quad(...inner, paint);
        for (let j = 0; j < 3; j++) quad(outer[j], inner[j], inner[j+1], outer[j+1], paint);
      }
    }

    if (torsen) {
      parallelGears(lathe, quad, point, batch, rate => { spin = rate; });
      return { vertices: new Float32Array(data), batches };
    }

    // Exaggerate the clearance so the side gears remain distinct from the carrier.
    const plate = 1.72, opening = .67, supportEnd = plate + .06;
    for (const angle of [0, Math.PI]) {
      orientation = angle;
      lathe([[plate,opening],[plate,1.38],[plate+.13,1.38],[plate+.17,1.31],[plate+.17,opening]], steel);
      lathe([[-supportEnd,.001],[-supportEnd,.095],[supportEnd,.095],[supportEnd,.001]], steel, 1.32);
      spin = 1;
      lathe([[.51,.001],[.51,.17],[1.18,.17],[1.18,.23],[1.29,.23],
        [1.29,.16],[3.02,.16],[3.02,.001]], blue, 0, i => i >= 13 && i <= 15 ? mark : blue);
      bevel(false);
      orientation += Math.PI / 2;
      spin = -1;
      bevel(true);
      spin = 0;
    }
    orientation = Math.PI / 2;
    lathe([[-1.43,.001],[-1.43,.165],[1.43,.165],[1.43,.001]], gold);
    batch();
    return { vertices: new Float32Array(data), batches };
  }

  function parallelGears(lathe, quad, point, batch, setSpin) {
    // 24 teeth on a side gear, 12 on a pinion. Opposite helix hands
    // give the same axial pitch at each of the three meshes.
    function gear(start, end, rate, phase, color, marker) {
      setSpin(rate);
      const count = 24 / Math.abs(rate), radius = count * .03;
      const pitch = TAU / count, root = radius - .067;
      lathe([[start,.001],[start,root],[end,root],[end,.001]], color);
      for (let tooth = 0; tooth < count; tooth++) {
        // Mark opposite teeth so a reference stays visible as the gear turns.
        const paint = tooth % (count / 2) === marker ? mark : color;
        function section(x) {
          const angle = phase + tooth * pitch - rate * x * .68;
          const at = (r, f) => point(x, r, angle + f * pitch);
          return [at(root-.006,-.32), at(radius+.048,-.13),
            at(radius+.048,.13), at(root-.006,.32)];
        }
        let prev = section(start);
        quad(...prev, paint);
        for (let i = 1; i <= 18; i++) {
          const next = section(start + (end - start) * i / 18);
          for (let j = 0; j < 3; j++) quad(prev[j], prev[j+1], next[j+1], next[j], paint);
          prev = next;
        }
        quad(...prev, paint);
      }
    }

    // Cut away the carrier wall to expose the overlapping ends of each pair.
    for (const sign of [-1, 1]) {
      const x = sign * 1.48;
      lathe([[x,.27],[x,1.54],[x+sign*.11,1.54],[x+sign*.11,.27]], steel);
    }
    batch();
    for (const sign of [-1, 1]) {
      setSpin(sign);
      lathe([[sign*.08,.001],[sign*.08,.19],[sign*3.04,.19],[sign*3.04,.001]],
        blue, 0, i => i % 16 < 2 ? mark : blue);
    }
    const spread = Math.asin(.36 / 1.08);
    const front = Math.PI / 2;
    // At each pitch contact, centre one tooth opposite a gap. Repeating
    // the pair every 120 degrees preserves the phase of both tooth counts.
    const left = (36 * (front - spread) - Math.PI) / 12;
    const right = (24 * (front + Math.PI / 2) - Math.PI) / 12 - left;
    gear(-1.48, -.38, -1, 0, blue, 5);
    gear(.38, 1.48, 1, (36 * (front + spread) - Math.PI - 12 * right) / 24, blue, 2);
    batch();
    for (let i = 0; i < 3; i++) {
      const mid = front + i * TAU / 3;
      gear(-1.48, .32, 2, left + i * TAU / 3, green, 1);
      batch(1.08 * Math.cos(mid - spread), 1.08 * Math.sin(mid - spread), i > 0);
      gear(-.32, 1.48, -2, right + i * TAU / 3, gold, 3);
      batch(1.08 * Math.cos(mid + spread), 1.08 * Math.sin(mid + spread), i > 0);
    }
  }

  function renderer(gl, torsen) {
    const program = gl.createProgram();
    function shader(type, source) {
      const part = gl.createShader(type);
      gl.shaderSource(part, source);
      gl.compileShader(part);
      gl.attachShader(program, part);
    }
    shader(gl.VERTEX_SHADER, `
      attribute vec3 position, normal, paint;
      attribute vec2 part;
      uniform float orbit, relative;
      uniform vec2 centre;
      varying vec3 color;
      vec3 rotateX(vec3 p, float a) {
        float c = cos(a), s = sin(a);
        return vec3(p.x, c*p.y - s*p.z, s*p.y + c*p.z);
      }
      vec3 transformPart(vec3 p) {
        p = rotateX(p, part.y * relative);
        float c = cos(part.x), s = sin(part.x);
        return rotateX(vec3(c*p.x - s*p.y, s*p.x + c*p.y, p.z), orbit);
      }
      void main() {
        vec3 eye = normalize(vec3(.24,.22,1));
        vec3 right = normalize(cross(vec3(0,1,0), eye));
        vec3 up = cross(eye, right);
        vec3 p = transformPart(position) + rotateX(vec3(0.0, centre), orbit);
        gl_Position = vec4(dot(p,right)/3.35, dot(p,up)/1.78, -dot(p,eye)/4.0, 1);
        vec3 n = transformPart(normal);
        if (dot(n,eye) < 0.0) n = -n;
        vec3 light = normalize(vec3(-.45,.85,.65));
        float shine = pow(max(0.0, dot(n, normalize(eye + light))), 26.0);
        color = paint * (.48 + .58 * max(0.0, dot(n,light))) + .23 * shine;
      }`);
    shader(gl.FRAGMENT_SHADER, `
      precision mediump float;
      varying vec3 color;
      void main() { gl_FragColor = vec4(color, 1); }`);
    gl.linkProgram(program);
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(program));
    gl.useProgram(program);
    gl.enable(gl.DEPTH_TEST);
    const { vertices, batches } = model(torsen);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, vertices, gl.STATIC_DRAW);
    ['position', 'normal', 'paint', 'part'].forEach((name, i) => {
      const loc = gl.getAttribLocation(program, name);
      gl.enableVertexAttribArray(loc);
      gl.vertexAttribPointer(loc, i === 3 ? 2 : 3, gl.FLOAT, false, 44, i * 12);
    });
    const orbit = gl.getUniformLocation(program, 'orbit');
    const relative = gl.getUniformLocation(program, 'relative');
    const centre = gl.getUniformLocation(program, 'centre');
    return (angle, difference, allPairs) => {
      gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      gl.uniform1f(orbit, angle);
      gl.uniform1f(relative, difference);
      for (const part of batches) {
        if (part.extra && !allPairs) continue;
        gl.uniform2f(centre, part.y, part.z);
        gl.drawArrays(gl.TRIANGLES, part.first, part.count);
      }
    };
  }

  function make(root) {
    const torsen = root.hasAttribute('data-torsen');
    root.innerHTML = `
      <div class="hst-controls diff-modes">
        <div role="group" aria-label="Driving condition">
          <button type="button" value="0">Straight ahead</button>
          <button type="button" value="30">Left turn</button>
          <button type="button" value="-30">Right turn</button>
          <button type="button" value="120">Left wheel held</button>
          <button type="button" value="-120">Right wheel held</button>
        </div>
      </div>
      <div class="coupling-controls diff-toolbar">
        <button type="button" data-play>Play</button>
        <button type="button" data-step>Step</button>
        ${torsen ? '<label><input type="checkbox" data-pairs> All pairs</label>' : ''}
        <label><input type="checkbox" data-follow> Follow carrier</label>
      </div>
      <div class="diff-scene">
        <canvas width="1340" height="712" role="img"
          aria-label="Two blue side gears face each other on the half-shafts. Two green spider gears mesh with both of them on a gold pin across the grey carrier."></canvas>
      </div>
      <div class="diff-key">
        <span style="--part:#338ce1">Side gears</span>
        <span style="--part:#22b78c">${torsen ? 'Left pinion' : 'Spider gears'}</span>
        <span style="--part:#f8a332">${torsen ? 'Right pinion' : 'Pin'}</span>
        <span style="--part:#91a6bf">Carrier</span>
      </div>
      <div class="driveline-cutaway-speeds" aria-live="polite">
        <div><span>Left wheel</span><strong></strong></div>
        <div><span>Carrier</span><strong>${RPM} rpm</strong></div>
        <div><span>Right wheel</span><strong></strong></div>
      </div>`;
    const canvas = root.querySelector('canvas');
    const modes = root.querySelectorAll('.diff-modes button');
    const follow = root.querySelector('[data-follow]');
    const pairs = root.querySelector('[data-pairs]');
    if (torsen) {
      follow.checked = true;
      canvas.setAttribute('aria-label', 'Parallel green and gold pinions mesh in the middle. Each drives one blue side gear.');
    }
    const play = root.querySelector('[data-play]');
    const speeds = root.querySelectorAll('strong');
    let angle = 0, relative = 0, offset = 0;
    let playing = false, visible = true, frame = null, previous;
    const gl = canvas.getContext('webgl', { antialias: true });
    if (!gl) {
      root.querySelector('.diff-toolbar').remove();
      root.querySelector('.diff-scene').remove();
      root.querySelector('.diff-key').remove();
    }
    let render = gl && renderer(gl, torsen);
    function draw() {
      if (render) render(follow.checked ? 0 : angle, relative, pairs?.checked);
    }
    function advance(delta) {
      angle = (angle + delta) % TAU;
      relative = (relative + delta * offset / RPM) % TAU;
      draw();
    }
    function tick(now) {
      frame = null;
      if (!root.isConnected) return;
      // Slow motion, one carrier revolution every eight seconds.
      advance(Math.min(now - previous, 50) * TAU / 8000);
      previous = now;
      frame = requestAnimationFrame(tick);
    }
    function sync() {
      if (playing && visible && frame === null) {
        previous = performance.now();
        frame = requestAnimationFrame(tick);
      } else if ((!playing || !visible) && frame !== null) {
        cancelAnimationFrame(frame);
        frame = null;
      }
    }
    function selectMode(button) {
      modes.forEach(item => item.setAttribute('aria-pressed', item === button));
      offset = Number(button.value);
      speeds[0].textContent = RPM - offset + ' rpm';
      speeds[2].textContent = RPM + offset + ' rpm';
      draw();
    }
    play.addEventListener('click', () => {
      playing = !playing;
      play.textContent = playing ? 'Pause' : 'Play';
      sync();
    });
    root.querySelector('[data-step]')?.addEventListener('click', () => {
      if (playing) play.click();
      advance(TAU / 24);
    });
    follow.addEventListener('change', draw);
    pairs?.addEventListener('change', draw);
    modes.forEach(button => button.addEventListener('click', () => selectMode(button)));
    canvas.addEventListener('webglcontextrestored', () => { render = renderer(gl, torsen); draw(); });
    if (gl && 'IntersectionObserver' in window) {
      const observer = new IntersectionObserver(([entry]) => {
        if (!root.isConnected) observer.disconnect();
        visible = entry.isIntersecting;
        sync();
      });
      observer.observe(canvas);
    }
    selectMode(modes[torsen ? 1 : 0]);
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['diff-open'] = make;
})();
