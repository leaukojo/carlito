// Straight bevel gears. The axle runs along X and the prop shaft along Z.
(function () {
  'use strict';
  var tau = 2 * Math.PI;
  var ratio = 4;
  var pinionTeeth = 10;

  function model() {
    var vertices = [];
    var steel = [.53, .65, .76], blue = [.18, .54, .84];
    var gold = [.98, .61, .19], teal = [.19, .73, .66];

    function face(a, b, c, d, color, input) {
      var u = b.map((v, i) => v - a[i]);
      var v = d.map((v, i) => v - a[i]);
      var n = [u[1]*v[2] - u[2]*v[1], u[2]*v[0] - u[0]*v[2], u[0]*v[1] - u[1]*v[0]];
      var length = Math.hypot(...n);
      for (var p of [a, b, c, a, c, d]) {
        vertices.push(...p, ...n.map(x => x / length), ...color, +input);
      }
    }

    // Both positive angles lift the point of contact towards +Y.
    function point(input, axis, radius, angle) {
      var y = radius * Math.sin(angle), r = radius * Math.cos(angle);
      return input ? [-r, y, axis] : [axis, y, r];
    }

    // Sweep a closed axial profile around the selected shaft.
    function sweep(input, profile, color, count = 64, offset = 0) {
      function section(i) {
        return profile.map(([x, r]) => point(input, x, r, offset + tau * i / count));
      }
      var a = section(0);
      for (var i = 0; i < count; i++) {
        var b = section(i + 1);
        for (var j = 0; j < a.length; j++) {
          var k = (j + 1) % a.length;
          face(a[j], b[j], b[k], a[k], color, input);
        }
        a = b;
      }
    }

    // The pitch cones share an apex at the origin. At their outer ends
    // the pitch radii are 1 and 1/4. Taper each tooth towards the apex.
    function gear(input, count, color) {
      var pitch = tau / count;
      var offset = input ? pitch / 2 : 0;
      function edge(scale, height) {
        return input ? [scale * (1 - height / ratio), scale * (1 / ratio + height)]
          : [scale * (-1 / ratio + height), scale * (1 + height / ratio)];
      }
      var root = edge(1, -.041), tip = edge(1, .036);
      var inner = edge(.74, -.041), innerTip = edge(.74, .036);
      sweep(input, input ? [root, inner, [.74, .075], [1.02, .075], [1.02, .19]]
        : [root, inner, [-.225, .55], [-.39, .55], [-.39, .97]], color, count * 2);
      for (var i = 0; i < count; i++) {
        function row(base, top) {
          function at(p, fraction) {
            return point(input, p[0], p[1], offset + (i + fraction) * pitch);
          }
          return [at(base, -.31), at(top, -.15), at(top, .15), at(base, .31)];
        }
        var a = row(root, tip), b = row(inner, innerTip);
        var paint = i === Math.floor(count / 4) ? [1, .96, .82] : color;
        face(...a, paint, input);
        face(...b, paint, input);
        for (var j = 0; j < 3; j++) face(a[j], a[j+1], b[j+1], b[j], paint, input);
      }
    }
    gear(false, pinionTeeth * ratio, gold);
    gear(true, pinionTeeth, teal);
    sweep(true, [[.74,.001],[.74,.10],[1.08,.10],[1.08,.13],[1.15,.13],
      [1.15,.09],[2.45,.09],[2.45,.001]], steel);
    sweep(false, [[-.64,.08],[-.64,.18],[-.50,.18],[-.39,.59],[-.22,.59],
      [-.22,.44],[.28,.44],[.52,.27],[.56,.18],[.72,.18],[.72,.08]], steel);
    for (var side of [-1, 1]) {
      sweep(false, [[side*.62,.001],[side*.62,.096],[side*2.25,.096],[side*2.25,.001]], blue);
    }
    return new Float32Array(vertices);
  }

  function renderer(gl) {
    var program = gl.createProgram();
    function shader(type, source) {
      var s = gl.createShader(type);
      gl.shaderSource(s, source);
      gl.compileShader(s);
      gl.attachShader(program, s);
    }
    shader(gl.VERTEX_SHADER, `
      attribute vec3 position, normal, paint;
      attribute float pinion;
      uniform float angle;
      uniform bool overhead;
      varying vec3 color;
      void main() {
        float t = angle * mix(1.0 / ${ratio}.0, 1.0, pinion);
        float c = cos(t), s = sin(t);
        mat3 rotation = pinion > 0.5 ? mat3(c,-s,0, s,c,0, 0,0,1)
                                    : mat3(1,0,0, 0,c,-s, 0,s,c);
        vec3 p = rotation * position;
        vec3 eye = overhead ? vec3(0,1,0) : normalize(vec3(.48,.72,.68));
        vec3 right = overhead ? vec3(1,0,0) : normalize(cross(vec3(0,1,0), eye));
        vec3 up = cross(eye, right);
        vec2 view = vec2(dot(right,p), dot(up,p));
        vec2 xy = overhead ? view * 96.0 + vec2(0,70) : view * 126.0 + vec2(26,35);
        gl_Position = vec4(xy / vec2(320,180), -dot(eye,p) / 4.0, 1);
        vec3 n = rotation * normal;
        if (dot(n, eye) < 0.0) n = -n;
        vec3 light = normalize(vec3(.3,1,.55));
        float shine = pow(max(0.0, dot(n, normalize(eye + light))), 24.0);
        color = paint * (.48 + .59 * max(0.0, dot(n,light))) + .22 * shine;
      }`);
    shader(gl.FRAGMENT_SHADER, `
      precision mediump float;
      varying vec3 color;
      void main() { gl_FragColor = vec4(color, 1); }`);
    gl.linkProgram(program);
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(program));
    gl.useProgram(program);
    gl.enable(gl.DEPTH_TEST);
    var mesh = model();
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, mesh, gl.STATIC_DRAW);
    ['position', 'normal', 'paint', 'pinion'].forEach(function (name, i) {
      var loc = gl.getAttribLocation(program, name);
      gl.enableVertexAttribArray(loc);
      gl.vertexAttribPointer(loc, i === 3 ? 1 : 3, gl.FLOAT, false, 40, i * 12);
    });
    var angle = gl.getUniformLocation(program, 'angle');
    var overhead = gl.getUniformLocation(program, 'overhead');
    return function (turns, fromAbove) {
      gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      gl.uniform1i(overhead, fromAbove);
      gl.uniform1f(angle, turns * tau);
      gl.drawArrays(gl.TRIANGLES, 0, mesh.length / 10);
    };
  }

  function make(root) {
    root.innerHTML = `
      <div class="hst-controls">
        <div role="group" aria-label="Final drive view">
          <button type="button" aria-pressed="true">Angled</button>
          <button type="button" aria-pressed="false">From above</button>
        </div>
      </div>
      <div class="axle-view">
        <canvas width="1280" height="720" style="width:100%;display:block" role="img"
          aria-label="The drive shaft ends at the green pinion. Its ten teeth mesh with the forty teeth of the orange ring gear on the differential. Blue half-shafts extend to either side."></canvas>
        <svg viewBox="0 0 640 360" style="position:absolute;inset:0" aria-hidden="true">
          <g data-view="angled">
            <path stroke="currentColor" stroke-width="1.6" fill="none"
              d="M136 144H182L253 208 M113 312H137L188 292
                 M427 32H401L365 60 M468 109H438L391 150"/>
            <g fill="currentColor" font-size="28" font-weight="600">
              <text x="38" y="151">Pinion</text>
              <text x="29" y="340">Drive shaft</text>
              <text x="436" y="39">Ring gear</text>
              <text x="469" y="116">Differential</text>
            </g>
          </g>
          <g data-view="above" style="display:none">
            <path stroke="currentColor" stroke-width="1.6" fill="none"
              d="M160 52V110 M480 52V110 M204 163H240L289 136
                 M404 163H383L338 133 M242 231H273L307 199 M387 289H320"/>
            <g fill="currentColor" font-size="28" font-weight="600">
              <text x="160" y="41" text-anchor="middle">Half-shaft</text>
              <text x="480" y="41" text-anchor="middle">Half-shaft</text>
              <text x="196" y="170" text-anchor="end">Ring gear</text>
              <text x="412" y="170">Differential</text>
              <text x="234" y="238" text-anchor="end">Pinion</text>
              <text x="395" y="296">Drive shaft</text>
            </g>
          </g>
        </svg>
      </div>
      <div class="w-controls">
        <span>Pinion turns <strong></strong></span>
        <input type="range" aria-label="Pinion turns" min="0" max="${ratio}" step="0.01" value="0">
        <span>Ring turns <strong></strong></span>
      </div>`;
    var canvas = root.querySelector('canvas');
    var gl = canvas.getContext('webgl', { antialias: true });
    if (!gl) {
      root.textContent = 'The 3D view needs WebGL. The pinion has 10 teeth and the ring gear has 40.';
      return;
    }
    var draw = renderer(gl);
    GuideKit.viewKeys(root.querySelector('.hst-controls'));
    var buttons = root.querySelectorAll('button');
    var labels = root.querySelectorAll('[data-view]');
    var fromAbove = false;
    buttons.forEach(function (button, i) {
      button.addEventListener('click', function () {
        fromAbove = i === 1;
        buttons.forEach(function (item, j) {
          item.setAttribute('aria-pressed', i === j);
          labels[j].style.display = i === j ? '' : 'none';
        });
        update();
      });
    });
    var slider = root.querySelector('input');
    var values = root.querySelectorAll('strong');
    function update() {
      var turns = slider.valueAsNumber;
      draw(turns, fromAbove);
      values[0].textContent = turns.toFixed(2);
      values[1].textContent = (turns / ratio).toFixed(2);
      slider.setAttribute('aria-valuetext', turns + ' pinion turns, ' + turns / ratio + ' ring gear turns');
    }
    slider.addEventListener('input', update);
    canvas.addEventListener('webglcontextrestored', function () { draw = renderer(gl); update(); });
    update();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['final-drive'] = make;
})();
