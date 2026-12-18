// Ideal 2D trilateration with a synchronised receiver clock. Each button adds one independent distance measurement.
(function install(document,window) {
  'use strict';
  var NS='http://www.w3.org/2000/svg';
  var sats=[[130,140],[290,140],[210,278]], receiver=[210,215];
  var colors=['var(--fig-blue)','var(--fig-orange)','var(--fig-green)'];
  function dist(a,b){return Math.hypot(a[0]-b[0],a[1]-b[1]);}
  var radii=sats.map(function(s){return dist(s,receiver);});
  function intersections(a,ra,b,rb){
    var d=dist(a,b),ux=(b[0]-a[0])/d,uy=(b[1]-a[1])/d;
    var along=(ra*ra-rb*rb+d*d)/(2*d),h=Math.sqrt(Math.max(0,ra*ra-along*along));
    var x=a[0]+along*ux,y=a[1]+along*uy;
    return [[x-h*uy,y+h*ux],[x+h*uy,y-h*ux]];
  }
  var candidates=intersections(sats[0],radii[0],sats[1],radii[1]);
  function el(tag,attrs,parent){
    var n=document.createElementNS(NS,tag);
    Object.keys(attrs).forEach(function(k){n.setAttribute(k,attrs[k]);});
    parent.appendChild(n);return n;
  }
  function text(parent,x,y,value,attrs){
    var t=el('text',Object.assign({x:x,y:y,'font-size':13,fill:'var(--fig-ink)','text-anchor':'middle','paint-order':'stroke',stroke:'var(--fig-fill)','stroke-width':3,'stroke-linejoin':'round'},attrs||{}),parent);
    t.textContent=value;return t;
  }
  function make(root){
    root.innerHTML='';
    var style=document.createElement('style');
    style.textContent='.widget[data-widget="trilateration"] .tri-steps{display:flex;gap:.35rem;flex-wrap:wrap;justify-content:center;margin-bottom:.5rem}.widget[data-widget="trilateration"] .tri-steps button{font:inherit;color:var(--muted);background:var(--bg);border:1px solid var(--rule);border-radius:5px;padding:.35rem .6rem;cursor:pointer}.widget[data-widget="trilateration"] .tri-steps button[aria-pressed="true"]{background:var(--accent-soft);border-color:var(--accent);color:var(--accent);font-weight:650}.widget[data-widget="trilateration"] .tri-steps button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}';
    root.appendChild(style);
    var controls=document.createElement('div');controls.className='tri-steps';controls.setAttribute('role','group');controls.setAttribute('aria-label','Number of distance measurements');root.appendChild(controls);
    var buttons=[1,2,3].map(function(n){
      var b=document.createElement('button');b.type='button';b.textContent=n+(n===1?' satellite':' satellites');controls.appendChild(b);
      b.addEventListener('click',function(){update(n);});return b;
    });
    var svg=el('svg',{viewBox:'0 0 420 358',role:'img'},root);
    svg.style.cssText='max-width:32rem;margin-inline:auto';
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');root.appendChild(readout);
    var messages=[
      'One measured distance: the receiver could be anywhere on the blue circle.',
      'Two measured distances: only the two intersections satisfy both measurements.',
      'Three measured distances: only one of those points also lies on the third circle.'
    ];
    function update(step){
      buttons.forEach(function(b,i){b.setAttribute('aria-pressed',String(i+1===step));});
      svg.innerHTML='';
      // Keep a constant horizontal scale while removing unused space below the active circles.
      svg.setAttribute('viewBox',step===1?'-80 15 420 250':step===2?'0 15 420 250':'0 15 420 340');
      svg.setAttribute('aria-label','Simplified two-dimensional trilateration with an accurate clock. '+messages[step-1]);
      // Draw full circles before centres and annotations so nothing obscures the candidate markers.
      for(var i=0;i<step;i++){
        var s=sats[i];
        el('circle',{cx:s[0],cy:s[1],r:radii[i],fill:'none',stroke:colors[i],'stroke-width':2.1},svg);
      }
      for(var j=0;j<step;j++){
        var s=sats[j],rad=radii[j],end=j===0?[s[0]-rad,s[1]]:j===1?[s[0]+rad,s[1]]:[s[0],s[1]+rad];
        el('line',{x1:s[0],y1:s[1],x2:end[0],y2:end[1],stroke:colors[j],'stroke-width':1.5,'stroke-dasharray':'4 3'},svg);
        el('circle',{cx:s[0],cy:s[1],r:4.5,fill:colors[j]},svg);
        text(svg,s[0],s[1]+(j===2?19:20),'Satellite '+(j+1),{'font-weight':600,fill:colors[j]});
        if(j<2)text(svg,(s[0]+end[0])/2,s[1]-8,'Distance '+(j+1),{fill:colors[j],'font-size':12});
        else text(svg,s[0]+11,(s[1]+end[1])/2+12,'Distance 3',{fill:colors[j],'font-size':12,'text-anchor':'start'});
      }
      if(step>=2)candidates.forEach(function(p){
        var upper=p[1]<sats[0][1],fits=Math.abs(dist(p,sats[2])-radii[2])<1e-6;
        if(step===3&&!fits){
          el('path',{d:'M'+(p[0]-5)+' '+(p[1]-5)+'l10 10m-10 0l10 -10',stroke:'var(--fig-muted)','stroke-width':2.2,'stroke-linecap':'round'},svg);
          el('line',{x1:p[0],y1:p[1]-8,x2:p[0],y2:p[1]-26,stroke:'var(--fig-muted)','stroke-width':1},svg);
          text(svg,p[0],p[1]-32,'Rejected',{'font-weight':600,fill:'var(--fig-muted)','paint-order':'stroke',stroke:'var(--fig-fill)','stroke-width':4,'stroke-linejoin':'round'});
        }else{
          var final=step===3&&fits;
          el('circle',{cx:p[0],cy:p[1],r:final?6:5,fill:final?'var(--fig-ink)':'var(--fig-fill)',stroke:'var(--fig-ink)','stroke-width':1.6},svg);
          text(svg,p[0]+(final?11:0),p[1]+(upper?-13:final?4:20),final?'Receiver':'Possible position',{'font-weight':600,'text-anchor':final?'start':'middle','paint-order':'stroke',stroke:'var(--fig-fill)','stroke-width':3,'stroke-linejoin':'round'});
        }
      });
      readout.textContent=messages[step-1];
    }
    update(1);
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets.trilateration=make;
})(document,window);
