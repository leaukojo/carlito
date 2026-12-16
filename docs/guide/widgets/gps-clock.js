// Two-dimensional pseudorange example. Distances use 10 m per SVG unit, with
// a deliberately exaggerated clock bias and satellite geometry. The first two
// circles give a candidate on their lower intersection; the third tests it.
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var sites = [[80,65],[340,65],[210,285]];
  var receiver = [195,170];
  var bias = 1.2; // microseconds
  var metresPerUnit = 10, c = 300; // metres per microsecond, rounded
  var colors = ['var(--fig-blue)', 'var(--fig-orange)', 'var(--fig-green)'];
  function distance(a,b) { return Math.hypot(a[0]-b[0],a[1]-b[1]); }
  var measured = sites.map(function(s) { return distance(s,receiver)*metresPerUnit + bias*c; });
  function candidate(correction) {
    var r = measured.map(function(m) { return (m-correction*c)/metresPerUnit; });
    var d = sites[1][0]-sites[0][0];
    var x = (r[0]*r[0]-r[1]*r[1]+d*d)/(2*d);
    var y = Math.sqrt(Math.max(0,r[0]*r[0]-x*x));
    var p = [sites[0][0]+x,sites[0][1]+y];
    return {r:r,p:p,residual:(r[2]-distance(sites[2],p))*metresPerUnit};
  }
  function el(tag, attrs, parent) {
    var node = document.createElementNS(NS,tag);
    Object.keys(attrs).forEach(function(k){node.setAttribute(k,attrs[k]);});
    parent.appendChild(node); return node;
  }
  function label(parent,x,y,value,attrs) {
    var t = el('text',Object.assign({x:x,y:y,'font-size':13,fill:'var(--fig-ink)','text-anchor':'middle'},attrs||{}),parent);
    t.textContent=value;return t;
  }
  function make(root) {
    root.innerHTML='';
    var svg=el('svg',{viewBox:'0 0 420 320',role:'img','aria-label':'Three distance circles. Adjust the assumed clock correction until all three meet.'},root);
    var clipId='gps-clip-'+Math.random().toString(36).slice(2,9);
    var defs=el('defs',{},svg),clip=el('clipPath',{id:clipId},defs);
    el('rect',{x:1,y:1,width:418,height:318},clip);
    var layer=el('g',{'clip-path':'url(#'+clipId+')'},svg);
    var rings=sites.map(function(s,i){return el('circle',{cx:s[0],cy:s[1],r:1,fill:'none',stroke:colors[i],'stroke-width':2},layer);});
    var guides=sites.map(function(s,i){return el('line',{x1:s[0],y1:s[1],x2:0,y2:0,stroke:colors[i],'stroke-width':1.1,'stroke-dasharray':'4 4'},layer);});
    sites.forEach(function(s,i){
      el('circle',{cx:s[0],cy:s[1],r:5,fill:colors[i],stroke:'var(--fig-ink)','stroke-width':.6},svg);
      label(svg,s[0],s[1]+(i===2?22:-13),'Satellite '+(i+1),{'font-weight':600,fill:colors[i]});
    });
    var point=el('circle',{r:5,fill:'var(--fig-ink)',stroke:'var(--fig-fill)','stroke-width':1.5},svg);
    var status=label(svg,210,30,'',{'font-weight':600});
    var legend=label(svg,0,0,'',{'font-size':12,'text-anchor':'start','paint-order':'stroke',stroke:'var(--fig-fill)','stroke-width':3,'stroke-linejoin':'round'});
    var controls=document.createElement('div'); controls.className='w-controls';
    var id='gps-correction-'+Math.random().toString(36).slice(2,9);
    controls.innerHTML='<label for="'+id+'">Assumed clock error</label><input id="'+id+'" type="range" min="0" max="2.4" step="0.1" value="0"><output for="'+id+'"></output>';
    root.appendChild(controls);
    var input=controls.querySelector('input'),out=controls.querySelector('output');
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');root.appendChild(readout);
    function update() {
      var correction=Number(input.value), q=candidate(correction);
      var match=Math.abs(q.residual)<0.01;
      q.r.forEach(function(radius,i){
        rings[i].setAttribute('r',radius);
        guides[i].setAttribute('x2',q.p[0]); guides[i].setAttribute('y2',q.p[1]);
      });
      point.setAttribute('cx',q.p[0]);point.setAttribute('cy',q.p[1]);
      legend.setAttribute('x',q.p[0]+9);legend.setAttribute('y',q.p[1]-8);
      legend.textContent=match?'Receiver':'From circles 1 & 2';
      status.textContent=match?'All three distances agree':'The third distance does not agree';
      out.textContent=correction.toFixed(1)+' µs';
      readout.textContent='Subtract '+Math.round(correction*c)+' m from every distance. '+(match?'All three circles meet: position and clock error found.':'Third distance differs by '+Math.round(Math.abs(q.residual))+' m.');
    }
    input.addEventListener('input',update);update();
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets['gps-clock']=make;
})();
