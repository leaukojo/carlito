// Fixed-angle 3D extension of the GPS clock error example.
(function install(document,window){
  'use strict';
  var NS='http://www.w3.org/2000/svg';
  var sats=[[-1.1,0,0],[1.1,0,0],[0,1.3,0],[0,-1.25,1.6]];
  var receiver=[0,.35,.8],bias=.3;
  var colors=['var(--fig-blue)','var(--fig-orange)','var(--fig-green)','var(--fig-muted)'];
  function add(a,b){return a.map(function(x,i){return x+b[i];});}
  function sub(a,b){return a.map(function(x,i){return x-b[i];});}
  function mul(a,k){return a.map(function(x){return x*k;});}
  function norm(a){return Math.hypot.apply(null,a);}
  function dist(a,b){return norm(sub(a,b));}
  var trueR=sats.map(function(s){return dist(s,receiver);});
  // The first three satellite centres lie in z=0. Subtracting the squared
  // sphere equations gives x and y; the positive z solution is the candidate
  // consistent with prior knowledge of the receiver's approximate position.
  function solve(offset){
    var r=trueR.map(function(x){return x+offset;});
    var x=(r[0]*r[0]-r[1]*r[1])/(4*1.1);
    var y=(r[0]*r[0]-r[2]*r[2]-2*1.1*x-1.1*1.1+1.3*1.3)/(2*1.3);
    var z=Math.sqrt(r[0]*r[0]-(x+1.1)*(x+1.1)-y*y);
    return {r:r,p:[x,y,z],other:[x,y,-z]};
  }
  function el(tag,attrs,parent){
    var n=document.createElementNS(NS,tag);
    Object.keys(attrs).forEach(function(k){n.setAttribute(k,attrs[k]);});
    parent.appendChild(n);return n;
  }
  var yaw=-42*Math.PI/180,pitch=20*Math.PI/180,scale=67;
  function project(p){
    var x=Math.cos(yaw)*p[0]+Math.sin(yaw)*p[2],z=-Math.sin(yaw)*p[0]+Math.cos(yaw)*p[2];
    return [290+scale*x,220-scale*(Math.cos(pitch)*p[1]-Math.sin(pitch)*z),Math.sin(pitch)*p[1]+Math.cos(pitch)*z];
  }
  function ring(c,r,u,v){
    var points=[];
    for(var i=0;i<=80;i++){
      var a=2*Math.PI*i/80;
      points.push(add(c,add(mul(u,r*Math.cos(a)),mul(v,r*Math.sin(a)))));
    }
    return points;
  }
  function path(points){return points.map(function(p,i){var q=project(p);return (i?'L':'M')+q[0].toFixed(2)+' '+q[1].toFixed(2);}).join(' ');}
  function text(svg,x,y,value,attrs){
    var n=el('text',Object.assign({x:x,y:y,'font-size':15,'font-weight':600,fill:'var(--fig-ink)','text-anchor':'middle','paint-order':'stroke',stroke:'var(--bg)','stroke-width':4,'stroke-linejoin':'round'},attrs||{}),svg);
    n.textContent=value;return n;
  }
  function line(svg,a,b,attrs){
    return el('line',Object.assign({x1:a[0],y1:a[1],x2:b[0],y2:b[1],stroke:'var(--fig-ink)','stroke-width':1.5},attrs||{}),svg);
  }
  function make(root){
    root.innerHTML='';
    var style=document.createElement('style');
    style.textContent='.widget[data-widget="gps-clock-3d"] .gps3-steps{display:flex;gap:.35rem;flex-wrap:wrap;justify-content:center;margin-bottom:.5rem}.widget[data-widget="gps-clock-3d"] .gps3-steps button{font:inherit;color:var(--muted);background:var(--bg);border:1px solid var(--rule);border-radius:5px;padding:.35rem .6rem;cursor:pointer}.widget[data-widget="gps-clock-3d"] .gps3-steps button[aria-pressed="true"]{background:var(--accent-soft);border-color:var(--accent);color:var(--accent);font-weight:650}.widget[data-widget="gps-clock-3d"] .gps3-steps button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}';
    root.appendChild(style);
    var group=document.createElement('div');group.className='gps3-steps';group.setAttribute('role','group');group.setAttribute('aria-label','Clock correction steps');root.appendChild(group);
    var step=0;
    var buttons=['3 satellites','4 satellites','Correct clock'].map(function(name,i){
      var b=document.createElement('button');b.type='button';b.textContent=name;group.appendChild(b);
      b.addEventListener('click',function(){step=i;draw();});return b;
    });
    var svg=el('svg',{viewBox:'0 0 580 510',role:'img'},root);
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');root.appendChild(readout);
    var messages=[
      'The three measured distances agree at an incorrect position.',
      'The fourth satellite disagrees: no single point lies on all four spheres.',
      'After correcting the common clock error, all four spheres meet at the receiver.'
    ];
    function draw(){
      buttons.forEach(function(b,i){b.setAttribute('aria-pressed',String(i===step));});
      svg.innerHTML='';svg.setAttribute('aria-label',messages[step]);
      var q=solve(step===2?0:bias),count=step===0?3:4;
      var order=sats.map(function(s,i){return i;}).slice(0,count).sort(function(i,j){return project(sats[i])[2]-project(sats[j])[2];});
      order.forEach(function(i){
        var s=sats[i],p=project(s),r=q.r[i],color=colors[i];
        el('circle',{cx:p[0],cy:p[1],r:r*scale,fill:color,'fill-opacity':.035,stroke:color,'stroke-opacity':.75,'stroke-width':1.7,'data-shell':i+1},svg);
        // Three great circles make the curved surface legible without a dense mesh.
        [[[1,0,0],[0,1,0]],[[1,0,0],[0,0,1]],[[0,1,0],[0,0,1]]].forEach(function(basis){
          el('path',{d:path(ring(s,r,basis[0],basis[1])),fill:'none',stroke:color,'stroke-width':1,'stroke-opacity':.37},svg);
        });
      });
      order.forEach(function(i){
        var p=project(sats[i]);
        el('circle',{cx:p[0],cy:p[1],r:10,fill:'var(--bg)',stroke:colors[i],'stroke-width':2},svg);
        text(svg,p[0],p[1]+5,String(i+1),{fill:colors[i],'font-size':13,stroke:'none'});
      });
      var p=project(q.p),actual=project(receiver);
      if(step===0){
        line(svg,p,actual,{stroke:'var(--fig-red)','stroke-width':2,'stroke-dasharray':'4 3'});
        el('circle',{cx:actual[0],cy:actual[1],r:5,fill:'var(--bg)',stroke:'var(--fig-ink)','stroke-width':2,'data-point':'actual'},svg);
        line(svg,actual,[370,345]);
        text(svg,377,350,'Actual position',{'text-anchor':'start','font-size':14});
      }
      if(step===1){
        var s=sats[3],edge=project(add(s,mul(sub(q.p,s),q.r[3]/dist(q.p,s))));
        line(svg,p,edge,{stroke:'var(--fig-red)','stroke-width':3,'stroke-dasharray':'5 3'});
        el('circle',{cx:edge[0],cy:edge[1],r:4,fill:'var(--bg)',stroke:'var(--fig-red)','stroke-width':2,'data-point':'fourth-surface'},svg);
        var mid=[(p[0]+edge[0])/2,(p[1]+edge[1])/2];
        line(svg,mid,[142,345],{stroke:'var(--fig-red)'});
        text(svg,25,350,'Disagreement',{'text-anchor':'start',fill:'var(--fig-red)','font-size':14});
      }
      el('circle',{cx:p[0],cy:p[1],r:6,fill:step===2?'var(--fig-ink)':'var(--fig-red)',stroke:'var(--bg)','stroke-width':1.5,'data-point':'calculated'},svg);
      line(svg,p,[340,95],{stroke:step===2?'var(--fig-ink)':'var(--fig-red)'});
      text(svg,347,90,step===2?'Correct position':'Calculated position',{'text-anchor':'start',fill:step===2?'var(--fig-ink)':'var(--fig-red)'});
      if(step!==2)text(svg,347,109,'from satellites 1–3',{'text-anchor':'start',fill:'var(--fig-red)','font-size':14});
      readout.textContent=messages[step];
    }
    draw();
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets['gps-clock-3d']=make;
})(document,window);
