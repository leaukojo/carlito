// Study plates only. Every drawing has its own paint servers and explicit SVG
// attributes, so it can be saved at any slider position without the reader CSS.
// Colours, in order: paper, ink, face, edge, accent. Weights at 640 units wide.
const fine = GuideKit.fineLine();
export const styles = [
  {
    id: 'line', name: 'Fine Line', weight: fine.outline,
    bg: fine.paper, ink: fine.ink, face: fine.face, edge: fine.edge, hot: fine.accent,
    seam: fine.seam, cap: fine.cap, join: fine.join,
    idea: 'Quiet contours, one vermilion gesture.',
    rule: 'Round the ends of thin lines. Leave broad faces almost bare and put a pale wash on the narrow returns. Mark centres with a fine ring. On a model, draw only the silhouette and changes of plane.',
    cost: 'The guide standard. Keep outer edges stronger than interior lines and check contact gaps on a phone.'
  },
  {
    id: 'signal', name: 'Signal', colours: 'f6f3e9 18191b 202124 a6a79f e63814', weight: 0,
    idea: 'Black silhouettes with red cut-ins.',
    rule: 'Build with filled shapes. Cut holes out in the paper colour, remove seams and end arrows in solid wedges. Use a single grey side face on 3D parts. Use square controls and a solid cursor.',
    cost: 'Reads quickly at small sizes. Touching parts need a light gap or their silhouettes merge.'
  },
  {
    id: 'blueprint', name: 'Blueprint', colours: '133981 effaff 194691 3460ab 69f4ff', weight: 2,
    idea: 'White construction lines on squared cobalt.',
    rule: 'Use a 32-unit grid and extend the axes past the object. Keep centre marks lighter than outlines. Hatch the exposed thickness of solids. Reserve cyan for the working surface and the moving cursor.',
    cost: 'Useful for alignment. Drop the background grid on charts so it cannot be mistaken for data.'
  },
  {
    id: 'paper', name: 'Paper model', colours: 'fbf3df 203f3c 87b6a4 477c70 d84b25', weight: 0,
    idea: 'Layers of cut paper with a low, hard shadow.',
    rule: 'Stack mint, pine and terracotta shapes. Round the corners of broad parts. Offset the shadow of each raised piece down and right by a few units. Use flat face colours and a single fixed light on moving models.',
    cost: 'Depth is easy to see without shiny metal. Keep shadows off measurement lines and contact gaps.'
  },
  {
    id: 'etch', name: 'Engraving', colours: 'fbf6e7 352c23 fbf6e7 b4a287 9b351a', weight: 2.6,
    idea: 'Warm paper, ruled shadows and red oxide.',
    rule: 'Keep a strong outer keyline. Add closely spaced parallel cuts on the side facing away from the light and wider cuts on front faces. Follow cylinders with concentric tool marks. Set the working part in solid red oxide.',
    cost: 'Good for sections and metalwork. Reduce the number of hatch lines on small or moving parts to avoid shimmer.'
  },
  {
    id: 'studio', name: 'Porcelain', colours: 'eef1f6 364662 f9fdff 9aaac0 c93959', weight: 1.1,
    idea: 'Soft white solids with a raspberry insert.',
    rule: 'Light every part from the top left. Use a white highlight, a cool midtone and one slate shadow. Give cylinders a narrow rim. Keep the accent matte and the plot flat. Use a soft contact shadow only under the assembly.',
    cost: 'Carries well from 3D to cutaways. Flat diagrams need a visible edge on every white shape.'
  },
  {
    id: 'scan', name: 'X-ray', colours: '0b2025 9edbd7 1c474b 337579 d4fc52', weight: 1.8,
    idea: 'Translucent shells over a lime core.',
    rule: 'Dim the outside shell and show a thin internal structure through it. Draw the part in focus at full strength. Use nested rings around the live value. Keep back edges below half the brightness of front edges.',
    cost: 'Reveals hidden connections. Limit transparency to one shell or the depth order gets hard to read.'
  },
  {
    id: 'print', name: 'Two inks', colours: 'fff4e4 2c36a0 9ba7e2 5054ae e22b59', weight: 2.8,
    idea: 'Blue halftones and a pink overprint.',
    rule: 'Use coarse dots to tint front faces and solid blue for the sides. Let the pink print extend a few units past its keyline. Apply that offset to the decorative layer only. Keep axis lines and pointer tips exact.',
    cost: 'Distinctive in large comparisons. Keep dots out of small controls and away from essential text.'
  },
  {
    id: 'notes', name: 'Field notes', colours: 'fffbec 3a3c46 fffdf5 d1cdbd 157653', weight: 2.7,
    idea: 'Pencil outlines with an emerald marker.',
    rule: 'Trace the contour twice with a slight shift. Leave faint construction strokes at the ends. Shade side faces with loose diagonals. Draw the working path in green with open arrowheads. Keep the same strokes as parts move.',
    cost: 'Has the informality of a sketch on a bench. Use a single precise stroke for measured curves.'
  },
  {
    id: 'cel', name: 'Pit lane', colours: 'e3effa 171a35 ffffff 7194d6 ffb51b', weight: 5,
    idea: 'Bold comic outlines and hard-edged light.',
    rule: 'Put a heavy navy edge around each object and a thinner one inside. Break curved surfaces into three flat bands of light. Use solid yellow with a navy keyline for the action. Give arrows short, broad heads.',
    cost: 'Holds up during motion. Open up small gaps before using the heavy outlines on a detailed gear train.'
  }
].map((s, i) => {
  const number = String(i + 1).padStart(2, '0');
  if (!s.colours) return { ...s, number };
  const [bg, ink, face, edge, hot] = s.colours.split(' ').map(v => '#' + v);
  return { ...s, bg, ink, face, edge, hot, number };
});

export const views = {
  disc: ['Exploded 3D', 'Brake pads on either side of a drilled disc, separated along the axle.'],
  car: ['2D forces', 'A car facing right. The upward road force at the front axle is larger than at the rear.'],
  pipes: ['Circuit', 'The pedal drives a piston. The pressure path branches to all four wheel brakes.'],
  section: ['Section', 'Two edge views. First the pads clear the disc, then they press against it.'],
  photo: ['Photograph', 'A locator on the front disc brake.'],
  curve: ['Live plot', 'Braking force rises to its peak at 12% slip, then falls to 80% of that peak at lock.'],
  turn: ['Paths', 'A car with locked front wheels goes straight on instead of following a bend to the left.']
};

const repeat = (n, make) => Array.from({ length: n }, (_, i) => make(i)).join('');
const group = (transform, body, attrs = '') => `<g transform="${transform}" ${attrs}>${body}</g>`;
const move = (x, y, body, attrs) => group(`translate(${x} ${y})`, body, attrs);
const radial = (n, part) => repeat(n, i => group(`rotate(${360 * i / n})`, part));

// Shared drawing tools. Patterns and gradients are in the SVG, including on export.
function pens(s, uid) {
  const { id, bg, ink, edge, hot, weight: w } = s;
  const scan = id === 'scan', blueprint = id === 'blueprint';
  const simple = id === 'signal' || id === 'paper';
  let defs = '';
  function paint(name, tag, attrs, body) {
    defs += `<${tag} id="${uid}-${name}" ${attrs}>${body}</${tag}>`;
    return `url(#${uid}-${name})`;
  }
  function tile(name, size, body) {
    return paint(name, 'pattern', `patternUnits="userSpaceOnUse" width="${size}" height="${size}"`, body);
  }
  function gradient(name, stops) {
    return paint(name, 'linearGradient', 'x2="0" y2="1"', stops.map(([at, colour]) =>
      `<stop offset="${at}%" stop-color="${colour}"/>`).join(''));
  }
  const stroke = (colour, width) => `stroke="${colour}" stroke-width="${width}"`;
  function path(d, fill = 'none', line = ink, width = w, attrs = '') {
    return `<path d="${d}" fill="${fill}" ${stroke(line, width)} ${attrs}/>`;
  }
  const line = (d, colour = ink, width = w || 3, attrs) => path(d, 'none', colour, width, attrs);
  const circle = (x, y, r, fill, colour = ink, width = w, attrs = '') =>
    `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${stroke(colour, width)} ${attrs}/>`;
  const rect = (x, y, width, height, r, fill, colour = ink, widthLine = w) =>
    `<rect x="${x}" y="${y}" width="${width}" height="${height}" rx="${r}" fill="${fill}" ${stroke(colour, widthLine)}/>`;
  let face = s.face, side = edge, ground = bg, shade = ink;
  if (blueprint) {
    ground = tile('grid', 32, rect(0, 0, 32, 32, 0, bg, edge, 1) + line('M16 0V32M0 16H32', edge, .5));
  }
  if (id === 'etch' || id === 'notes' || blueprint) {
    const hatch = (name, step, fill, width) => tile(name, step,
      rect(0, 0, step, step, 0, fill, ink, 0) +
      line(`M0 ${step}L${step} 0M-1 1L1 -1M${step-1} ${step+1}l2 -2`, ink, width));
    side = hatch('cut', id === 'notes' ? 9 : 6, blueprint ? edge : bg, blueprint ? .9 : 1.8);
    if (id === 'etch') face = hatch('tone', 9, bg, .65);
  }
  if (id === 'print') {
    face = tile('screen', 10, rect(0, 0, 10, 10, 0, bg, ink, 0) +
      circle(2.5, 2.5, 1.8, ink, ink, 0) + circle(7.5, 7.5, 1.8, ink, ink, 0));
    side = ink;
  }
  if (id === 'studio') {
    face = gradient('china', [[0,'#ffffff'],[44,'#f6f9ff'],[87,'#cfdae8'],[100,'#a2b2c8']]);
    side = gradient('return', [[0,edge],[24,'#e9f1f8'],[55,edge],[93,'#5b6b82'],[100,ink]]);
    shade = paint('contact','radialGradient','',`<stop stop-color="${ink}"/><stop offset="100%" stop-color="${ink}" stop-opacity="0"/>`);
  }
  if (id === 'cel') {
    face = gradient('cel', [[0,'white'],[45,'white'],[45,'#bdd8f3'],[80,'#bdd8f3'],[80,edge]]);
  }
  const detail = (d, colour = ink) => line(d, colour, s.seam ?? Math.max(1.3, w * .53));
  const axis = d => line(d, ink, blueprint ? 1.7 : 1.4, 'opacity=".55" stroke-dasharray="12 6 2 6"');
  function layer(body) {
    if (id === 'paper') return move(6, 7, body, 'opacity=".23" style="filter:brightness(.3)"') + body;
    if (id === 'notes') return group('translate(-2 3) skewX(-.7)', body, 'opacity=".43"') + body;
    if (id === 'print') return move(5, -3, body, 'opacity=".42"') + body;
    return body;
  }
  const marked = id === 'cel' || id === 'print' || id === 'notes';
  const accent = (d) => path(d, hot, ink, marked ? w : 0);
  const shadow = (x, y, rx) => id === 'studio' || id === 'paper' || id === 'cel' ?
    `<ellipse cx="${x}" cy="${y}" rx="${rx}" ry="${id === 'studio' ? 13 : 5}" fill="${shade}" opacity=".23"/>` : '';
  function arrow(x, y, length, angle = 0) {
    const bold = simple || id === 'cel';
    const h = bold ? 19 : 14;
    const shaft = bold ? 6 : 3;
    const d = `M0 -${shaft}H${length-h}V-12L${length} 0L${length-h} 12V${shaft}H0Z`;
    return group(`translate(${x} ${y}) rotate(${angle})`, id === 'notes' || blueprint ?
      line(`M0 0H${length}m-15 -10l15 10 -16 10`, hot, 5) : accent(d));
  }
  function point(x, y, r = 10) {
    const halo = scan || blueprint || id === 'line' ? circle(x,y,r+6,'none',hot,1.8) : '';
    return halo + (id === 'signal' ? rect(x-r,y-r,2*r,2*r,0,hot,bg,3) :
      circle(x,y,r,hot,marked ? ink : bg,3));
  }
  return { ...s, w, simple, scan, blueprint, face, side, ground, path, line, circle, rect, detail,
    axis, layer, accent, arrow, point, shadow, definitions: () => defs };
}

// Orthographic view along the axle. The pads stay concentric with the friction
// track as the spread changes. The angle is measured from an edge-on view.
function disc(p, spread, angle) {
  const { id, ink, bg, face, side, edge, hot, w, simple, scan, blueprint,
    line, path, circle, axis, layer, shadow } = p;
  const metal = id === 'signal' ? ink : face;
  const rim = (r, c = ink, width = 1.4) => circle(0,0,r,'none',c,width);
  // Project an axle unit and a unit across the disc onto the horizontal.
  const yaw = angle * Math.PI / 180;
  const axial = Math.cos(yaw), radialScale = Math.sin(yaw);
  const end = (x, body) => group(`translate(${x * axial} 0) scale(${radialScale} 1)`, body);
  const cylinder = (x1, x2, r, fill) => end(x1, circle(0,0,r,fill)) +
    path(`M${x1*axial} ${-r}H${x2*axial}V${r}H${x1*axial}`,fill,'none',0) +
    line(`M${x1*axial} ${-r}H${x2*axial}M${x1*axial} ${r}H${x2*axial}`,ink,w);
  const hole = (x,y,r) => circle(x,y,r,id === 'signal' ? bg : ink, bg, 1) +
    circle(x + 2,y,r * .66,bg,ink,0);
  const projection = axis('M-253 0H253') + (blueprint || id === 'notes' ?
    axis('M0 -159V159M-246 -116H247M-246 -64H247') : '');
  const drill = simple ? '' : radial(16, hole(0,-107,3.3) + hole(7,-94,3.3) + hole(11,-81,3.3));
  const rotor = cylinder(-14,14,119,side) +
    end(14,circle(0,0,119,metal) +
      (simple ? '' : rim(113) + rim(72) + drill) +
      (id === 'etch' || id === 'studio' ? repeat(7,i => rim(76+i*5,ink,.55)) : '') +
      circle(0,0,63,simple ? bg : side)) +
    cylinder(14,39,58,simple ? bg : side) +
    end(39,circle(0,0,58,simple ? edge : face) +
      (simple ? '' : rim(53)) +
      radial(5,hole(0,-40,6.6)) + circle(0,0,24,ink) + circle(5,0,18,bg,ink,0));
  function pad(sign) {
    const x = sign * (14 + spread * 2.05);
    const lining = 'M-80 -82Q0 -147 80 -82L48 -49Q0 -88 -48 -49Z';
    const plate = 'M-91 -87Q0 -158 91 -87V-71H79L54 -42Q0 -80 -54 -42L-79 -71H-91Z';
    const back = x + sign * 17;
    const backX = back + Math.min(0, sign * 8);
    const thickness = 8 * axial / radialScale;
    const backing = end(backX,path(plate, simple ? ink : side)) +
      end(backX, path(`M-91 -87h${thickness}v16h-12l25 29h${-thickness}l-25 -29h-12Z`, simple ? ink : side)) +
      end(backX + 8,path(plate, simple ? ink : face) +
        (simple ? '' : hole(-80,-80,4) + hole(80,-80,4)));
    // The lining is a curved extrusion. Join the two end faces along
    // their upper and lower edges, especially visible almost edge-on.
    const lip = (offset, y) => `M${x*axial + offset*radialScale} ${y}h${sign*17*axial}`;
    const liningSide = path(`${lip(-80,-82)}l${32*radialScale} 33h${-sign*17*axial}Z
      ${lip(48,-49)}l${32*radialScale} -33h${-sign*17*axial}Z`, hot, ink, w*.6);
    const middle = end(x + sign*8.5,path(lining,hot,ink,0));
    const padFace = end(x,path(lining,hot,ink,w*.65) + line('M0 -114V-70',bg,4));
    const hiddenFace = scan ? end(x,path(lining,hot,hot,2,'opacity=".35"')) : '';
    return layer(sign < 0 ? backing + middle + liningSide + padFace :
      padFace + middle + liningSide + backing + hiddenFace);
  }
  const hidden = scan ? end(-14,rim(114,hot,1) + rim(65,hot,1) + axis('M0 -142V142')) : '';
  const length = axial * (14 + spread * 2.05);
  const leaders = spread > 44 ? line(`M${-length} -96H${length}`, ink, 1.7,
    'stroke-dasharray="5 6" opacity=".55"') : '';
  return shadow(310,309,160) + group('translate(308 180) rotate(10)',
    projection + leaders + pad(-1) + layer(rotor) + move(0,0,hidden,'opacity=".45"') + pad(1));
}

function car(p) {
  const { id, ink, bg, face, side, w, simple, scan, blueprint,
    line, path, circle, detail, axis, layer, arrow, shadow } = p;
  function wheel(x) {
    const spokes = simple ? '' : radial(5, path('M-4 -7L-2 -24H5L3 -7Z', ink, ink, 0));
    return move(x,164, circle(0,0,37,scan ? face : ink) +
      circle(0,0,26,simple ? bg : side,bg,1.6) + circle(0,0,22,bg,ink,w*.6) +
      spokes + circle(0,0,simple ? 11 : 9,ink) + (simple ? '' : circle(0,0,4,bg,ink,0)));
  }
  const body = 'M92 159L80 150V128L87 123L92 101L145 94L207 59Q221 51 245 51H311Q341 51 366 66L427 100Q519 110 538 130L546 144V164L515 174H494C498 109 401 107 405 174H219C224 109 126 109 130 170Z';
  const glass = 'M172 99L220 68Q228 63 249 63H270V99ZM282 63H313Q336 63 363 79L399 100L282 99Z';
  const glassFill = id === 'signal' ? bg : simple || id === 'cel' ? ink : side;
  const trim = simple ? '' : detail('M222 163H398M276 101V158M197 102L202 126M393 102L401 124M92 112H480') +
    line('M218 121H236M291 121H309',ink,3) + path('M385 103L380 90Q402 87 403 99L399 103Z', face);
  const geometry = scan || blueprint || id === 'notes' ?
    axis('M50 165H582M175 41V211M450 58V211M179 51H361') : '';
  const frame = scan ? line('M175 164L247 137H377L450 164M175 164H450M206 137H422',ink,2,'opacity=".65"') : '';
  const panels = path(body,face) + path(glass,glassFill) + trim +
    path('M87 122H115L109 135H81V128Z',simple ? bg : ink) +
    path('M494 123L530 126L538 134H514Z',bg,ink,w*.6);
  return shadow(312,202,242) + geometry + layer(panels) + frame + wheel(175) + wheel(450) +
    line('M51 202H588',ink,2) + arrow(175,260,55,-90) + arrow(450,297,92,-90);
}

// A schematic of pressure transmission, following the non-ABS view in
// abs-hydraulic-layout.svg. The split into two safety circuits is omitted.
function pipes(p) {
  const { id, ink, bg, face, side, hot, w, simple, scan, blueprint, layer, line, path, rect, circle, point, axis } = p;
  const branch = 'M277 148H498M360 68V228M498 68V228';
  const pedal = path('M49 71L65 63L123 192L108 200Z',side) + circle(57,67,13,face) +
    circle(57,67,4,ink) + group('translate(116 196) rotate(-25)',rect(-37,-10,74,21,5,ink) +
    repeat(5,i => line(`M${i*12-24} -6v12`,bg,2)));
  const cylinder = rect(151,112,127,72,8,face) + rect(190,121,81,54,2,hot,ink,w*.6) +
    rect(92,142,92,12,2,simple ? ink : side) + rect(174,119,16,58,3,ink) +
    rect(210,96,18,16,0,face) + path('M180 57H253L241 96H192Z',face) + rect(175,49,83,9,2,ink);
  function tyre(x,y,sign) {
    return group(`translate(${x} ${y}) scale(1 ${sign})`, rect(-48,-27,96,49,10,scan ? face : ink) +
      (simple ? '' : line('M-41 -14H41M-41 -3H41M-41 9H41',bg,2)) + rect(-20,15,40,18,4,hot,ink,w*.7));
  }
  return (scan || blueprint ? axis('M72 148H580M360 15V281M498 15V281') : '') +
    layer(pedal + cylinder) + (id === 'cel' ? line(branch,ink,12) : '') +
    line(branch,hot,simple ? 10 : 6) + point(360,148,7) +
    [360,498].map(x => layer(tyre(x,46,1) + tyre(x,250,-1))).join('');
}

function section(p) {
  const { ink, bg, face, side, hot, w, simple, layer, path, rect, line, arrow, axis, blueprint, scan } = p;
  function pair(x, applied) {
    const gap = applied ? 0 : 23;
    const carrier = path('M-101 174V64L-73 36H73L101 64V174H67V80H-67V174Z',side);
    const jaw = rect(50+gap,102,45-gap,55,3,simple ? bg : face) +
      rect(33+gap,87,17,85,3,ink) + rect(13+gap,93,20,73,1,hot,ink,w*.55);
    const disc = rect(-13,75,26,150,1,simple ? ink : face);
    return move(x,0,(blueprint || scan ? axis('M0 15V244') : '') + layer(carrier) +
      layer(disc) + jaw + group('scale(-1 1)',jaw) +
      (applied ? arrow(-131,130,71,0) + arrow(131,130,71,180) : ''));
  }
  return pair(162,false) + line('M320 36V225',ink,1.4,'opacity=".35"') + pair(478,true);
}

// Same piecewise linear landmarks as slip-grip.js, expressed as percentages.
const curvePoints = [[0,0],[12,100],[40,90],[100,80]];
export function force(slip) {
  const i = curvePoints.findIndex(([x]) => x >= slip);
  if (i <= 0) return 0;
  const [x0,y0] = curvePoints[i-1], [x1,y1] = curvePoints[i];
  return y0 + (slip-x0) / (x1-x0) * (y1-y0);
}

function curve(p, slip) {
  const { ink, hot, w, side, simple, line, path, point } = p;
  const X = x => 93 + 5 * x, Y = y => 220 - 1.72 * y;
  const series = curvePoints.map(([x,y]) => `${X(x)} ${Y(y)}`).join('L');
  const label = (x,y,text,align) => `<text x="${x}" y="${y}" fill="${ink}" text-anchor="${align}" font-family="system-ui,sans-serif" font-size="26">${text}</text>`;
  return line('M93 48H593M93 134H593',ink,1.5,'opacity=".3"') +
    line('M93 39V220H600',ink,2) +
    path(`M${series}V220H93Z`,side,'none',0,'opacity=".19"') +
    line('M'+series,ink,simple ? 8 : Math.max(4,w*1.5)) +
    line(`M${X(slip)} 220V${Y(force(slip))}`,hot,4,'stroke-dasharray="6 8"') +
    point(X(slip),Y(force(slip)),11) + label(82,57,'100%','end') + label(82,229,'0','end') +
    label(X(0),258,'0','middle') + label(X(12),258,'12%','middle') + label(X(100),258,'100%','end');
}

function turn(p) {
  const { id, ink, bg, face, edge, hot, simple, layer, line, path, rect, arrow } = p;
  const bend = 'M49 227H252Q392 227 470 57';
  const car = rect(-57,-28,114,56,12,face) + path('M14 -23L32 -18V18L14 23ZM-23 -23L-36 -17V17L-23 23Z',simple ? bg : edge);
  const lock = rect(21,-34,28,13,3,hot) + line('M29 -32L40 -23M40 -32L29 -23',id === 'cel' ? ink : bg,3);
  return line(bend,ink,76,'opacity=".08"') + line(bend,ink,3,'stroke-dasharray="12 11"') +
    line('M49 227H441',hot,simple ? 9 : 5) + arrow(509,227,84) +
    move(450,227,layer(car) + lock + group('scale(1 -1)',lock));
}

const plates = { car, disc, pipes, section, curve, turn };
const heights = { car: 320, disc: 334, pipes: 296, section: 260, curve: 292, turn: 305 };

export function drawing(s, key, value, uid, angle = 36) {
  const p = pens(s, uid);
  const body = plates[key](p, value, angle);
  const h = heights[key];
  const paper = key === 'curve' ? s.bg : p.ground;
  const { cap = s.id === 'signal' ? 'butt' : 'round', join = 'round' } = s;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 ${h}" role="img"
    aria-label="${views[key][1]}" stroke-linecap="${cap}" stroke-linejoin="${join}">
    <title>${views[key][1]}</title><defs>${p.definitions()}</defs>
    <rect width="640" height="${h}" fill="${paper}"/>${body}</svg>`;
}

export function locator(s, target) {
  const p = pens(s, 'locator');
  const [x,y] = target === 'Caliper' ? [290,491] : [723,211];
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 900" aria-hidden="true">
    ${p.circle(x,y,57,'none',s.ink,15)}${p.circle(x,y,57,'none',s.bg,8)}
    ${p.point(x,y,26)}</svg>`;
}
