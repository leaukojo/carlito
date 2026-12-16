// Two-dimensional pseudorange example. Distances use 10 m per SVG unit, with
// a deliberately exaggerated clock bias and satellite geometry. A least-squares
// solution fits all three distances. Separate modes demonstrate clock bias
// and the estimation of an unknown clock correction.
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var sites = [[80,65],[340,65],[210,285]];
  var receiver = [195,170];
  var bias = 1.2; // microseconds
  var metresPerUnit = 10, c = 300; // metres per microsecond, rounded
  var colors = ['var(--fig-blue)', 'var(--fig-orange)', 'var(--fig-green)'];
  function distance(a,b) { return Math.hypot(a[0]-b[0],a[1]-b[1]); }
  function bestFit(sites,radii){
    // Minimise the sum of squared range residuals, holding the assumed clock correction fixed.
    // Start at the satellite centroid, not at the true receiver position.
    var p=sites.reduce(function(a,s){return [a[0]+s[0]/sites.length,a[1]+s[1]/sites.length];},[0,0]);
    for(var iter=0;iter<60;iter++){
      var xx=0,xy=0,yy=0,gx=0,gy=0;
      sites.forEach(function(s,i){
        var dx=p[0]-s[0],dy=p[1]-s[1],d=Math.hypot(dx,dy);
        if(d<1e-10)return;
        var ux=dx/d,uy=dy/d,e=d-radii[i];
        xx+=ux*ux;xy+=ux*uy;yy+=uy*uy;gx+=ux*e;gy+=uy*e;
      });
      var det=xx*yy-xy*xy;
      if(det<1e-12)break;
      var sx=(yy*gx-xy*gy)/det,sy=(xx*gy-xy*gx)/det;
      p[0]-=sx;p[1]-=sy;
      if(Math.hypot(sx,sy)<1e-9)break;
    }
    return p;
  }
  function candidate(actualBias,correction) {
    var r = sites.map(function(s) { return distance(s,receiver)+(actualBias-correction)*c/metresPerUnit; });
    var p = bestFit(sites,r);
    var residual = Math.max.apply(null,r.map(function(radius,i){return Math.abs(radius-distance(sites[i],p))*metresPerUnit;}));
    return {r:r,p:p,residual:residual,error:distance(p,receiver)*metresPerUnit};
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
    var mode=0, values=[1.2,0];
    var prefix='gps-clock-'+Math.random().toString(36).slice(2,9);
    var style=document.createElement('style');
    style.textContent='.widget[data-widget="gps-clock"] .gps-tabs{display:flex;gap:.4rem;flex-wrap:wrap;justify-content:center;margin-bottom:.5rem}.widget[data-widget="gps-clock"] .gps-tabs button{font:inherit;color:var(--muted);background:var(--bg);border:1px solid var(--rule);border-radius:5px;padding:.35rem .65rem;cursor:pointer}.widget[data-widget="gps-clock"] .gps-tabs button[aria-selected="true"]{background:var(--accent-soft);border-color:var(--accent);color:var(--accent);font-weight:650}.widget[data-widget="gps-clock"] .gps-tabs button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}';
    root.appendChild(style);
    var tabs=document.createElement('div');tabs.className='gps-tabs';tabs.setAttribute('role','tablist');tabs.setAttribute('aria-label','Clock error demonstration');root.appendChild(tabs);
    var buttons=['Clock error','Correcting the clock'].map(function(name,i){
      var b=document.createElement('button');b.type='button';b.textContent=name;b.id=prefix+'-tab-'+i;b.setAttribute('role','tab');b.setAttribute('aria-controls',prefix+'-panel');
      tabs.appendChild(b);b.addEventListener('click',function(){select(i);});
      b.addEventListener('keydown',function(e){
        var n=e.key==='ArrowRight'||e.key==='ArrowLeft'?1-i:e.key==='Home'?0:e.key==='End'?1:null;
        if(n!==null){e.preventDefault();select(n);buttons[n].focus();}
      });return b;
    });
    var panel=document.createElement('div');panel.id=prefix+'-panel';panel.setAttribute('role','tabpanel');root.appendChild(panel);
    var svg=el('svg',{viewBox:'0 0 420 320',role:'img','aria-label':'Three distance circles, the actual receiver and a best-fit position. Adjust the assumed clock error to reduce the position error.'},panel);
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
    var errorLine=el('line',{x1:receiver[0],y1:receiver[1],x2:receiver[0],y2:receiver[1],stroke:'var(--fig-red)','stroke-width':2,'stroke-dasharray':'3 2'},svg);
    var actual=el('circle',{cx:receiver[0],cy:receiver[1],r:6,fill:'var(--fig-fill)',stroke:'var(--fig-ink)','stroke-width':2},svg);
    var point=el('circle',{r:4,fill:'var(--fig-red)',stroke:'var(--fig-fill)','stroke-width':1},svg);
    var status=label(svg,210,30,'',{'font-weight':600});
    var halo={'font-size':12,'font-weight':600,'paint-order':'stroke',stroke:'var(--fig-fill)','stroke-width':4,'stroke-linejoin':'round'};
    var actualLabel=label(svg,receiver[0]+12,receiver[1]-10,'Actual position',Object.assign({},halo,{'text-anchor':'start'}));
    var estimatedLabel=label(svg,0,0,'Calculated position',Object.assign({},halo,{'text-anchor':'end',fill:'var(--fig-red)'}));
    var controls=document.createElement('div'); controls.className='w-controls';
    var id='gps-correction-'+Math.random().toString(36).slice(2,9);
    controls.innerHTML='<label for="'+id+'">Assumed clock error</label><input id="'+id+'" type="range" min="0" max="2.4" step="0.1" value="0"><output for="'+id+'"></output>';
    panel.appendChild(controls);
    var input=controls.querySelector('input'),out=controls.querySelector('output'),sliderLabel=controls.querySelector('label');
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');panel.appendChild(readout);
    function select(i){
      mode=i;
      buttons.forEach(function(b,j){b.setAttribute('aria-selected',String(j===mode));b.tabIndex=j===mode?0:-1;});
      panel.setAttribute('aria-labelledby',buttons[mode].id);
      sliderLabel.textContent=mode===0?'Actual clock error':'Assumed clock error';
      input.min=mode===0?-2.4:0;input.max=2.4;input.value=values[mode];
      update();
    }
    function update() {
      var value=Number(input.value);values[mode]=value;
      var showingError=mode===0, q=candidate(showingError?value:bias,showingError?0:value);
      var match=q.residual<0.01;
      function visible(node,on){node.setAttribute('visibility',on?'visible':'hidden');}
      q.r.forEach(function(radius,i){
        rings[i].setAttribute('r',radius);
        // Keep the error tab uncluttered; the correction tab shows the distance geometry.
        visible(rings[i],!showingError);
        visible(guides[i],false);
      });
      point.setAttribute('cx',q.p[0]);point.setAttribute('cy',q.p[1]);
      errorLine.setAttribute('x2',q.p[0]);errorLine.setAttribute('y2',q.p[1]);
      visible(actual,showingError);
      visible(errorLine,showingError&&!match);
      visible(actualLabel,showingError);
      visible(point,showingError||match);
      point.setAttribute('fill',match?'var(--fig-ink)':'var(--fig-red)');
      estimatedLabel.setAttribute('x',q.p[0]-10);estimatedLabel.setAttribute('y',q.p[1]+16);
      visible(estimatedLabel,showingError&&!match);
      actualLabel.textContent=match?'Actual and calculated position':'Actual position';
      status.textContent=showingError?'Clock error left uncorrected':match?'All three distances agree':'The distances disagree';
      out.textContent=value.toFixed(1)+' µs';
      if(showingError){
        svg.setAttribute('aria-label','Actual and calculated receiver positions with an uncorrected clock error.');
        readout.textContent='Position error: '+Math.round(q.error)+' m.';
      }else{
        svg.setAttribute('aria-label','Three distance circles. Adjust the assumed clock error until they meet at a common point.');
        readout.textContent='Subtract '+Math.round(value*c)+' m from every distance. '+(match?'Position and clock error found.':'Distances do not agree.');
      }
    }
    input.addEventListener('input',update);select(0);
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets['gps-clock']=make;
})();
