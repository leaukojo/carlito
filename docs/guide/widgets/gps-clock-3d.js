// Rotatable three-dimensional extension of the GPS clock error example.
(function install(document,window){
  'use strict';
  var NS='http://www.w3.org/2000/svg';
  // Unequal ranges and an asymmetric triangle of satellite centres.
  // The first three lie in z=0; the fourth is outside that plane.
  var sats=[[-1.4,-.25,0],[.65,.2,0],[-.35,1.65,0],[0,-1.25,1.6]];
  var receiver=[.55,.25,.85],bias=1.2,metresPerUnit=1200,c=300;
  var colors=['var(--fig-blue)','var(--fig-orange)','var(--fig-green)','var(--fig-muted)'];
  function add(a,b){return a.map(function(x,i){return x+b[i];});}
  function sub(a,b){return a.map(function(x,i){return x-b[i];});}
  function mul(a,k){return a.map(function(x){return x*k;});}
  function dist(a,b){return Math.hypot.apply(null,sub(a,b));}
  function dot(a,b){return a.reduce(function(sum,x,i){return sum+x*b[i];},0);}
  // A schematic Earth tangent to the receiver. The centre is chosen so all
  // four satellites are above the receiver's local horizon.
  var earthRadius=.9, earthCentre=add(receiver,mul([.75,.6,Math.sqrt(1-.75*.75-.6*.6)],earthRadius));
  var trueR=sats.map(function(s){return dist(s,receiver);});
  function solve(offset){
    var r=trueR.map(function(x){return x+offset*c/metresPerUnit;});
    // Subtract the first squared range equation from the other two.
    // This gives a 2x2 linear system for x and y without assuming symmetry.
    var a=sub(sats[1],sats[0]),b=sub(sats[2],sats[0]);
    var d1=(r[0]*r[0]-r[1]*r[1]+dot(sats[1],sats[1])-dot(sats[0],sats[0]))/2;
    var d2=(r[0]*r[0]-r[2]*r[2]+dot(sats[2],sats[2])-dot(sats[0],sats[0]))/2;
    var det=a[0]*b[1]-a[1]*b[0];
    var x=(d1*b[1]-a[1]*d2)/det,y=(a[0]*d2-d1*b[0])/det;
    var z=Math.sqrt(r[0]*r[0]-(x-sats[0][0])*(x-sats[0][0])-(y-sats[0][1])*(y-sats[0][1]));
    // Prior approximate position knowledge excludes the negative-z intersection.
    var p=[x,y,z];
    return {r:r,p:p,error:dist(p,receiver)*metresPerUnit,mismatch:Math.abs(dist(p,sats[3])-r[3])*metresPerUnit};
  }
  function el(tag,attrs,parent){
    var n=document.createElementNS(NS,tag);
    Object.keys(attrs).forEach(function(k){n.setAttribute(k,attrs[k]);});
    parent.appendChild(n);return n;
  }
  function ring(c,r,u,v){
    var points=[];
    for(var i=0;i<=64;i++){
      var a=2*Math.PI*i/64;
      points.push(add(c,add(mul(u,r*Math.cos(a)),mul(v,r*Math.sin(a)))));
    }
    return points;
  }
  function text(svg,x,y,value,attrs){
    var n=el('text',Object.assign({x:x,y:y,'font-size':17,'font-weight':600,fill:'var(--fig-ink)','text-anchor':'middle','paint-order':'stroke',stroke:'var(--bg)','stroke-width':4,'stroke-linejoin':'round'},attrs||{}),svg);
    n.textContent=value;return n;
  }
  function line(svg,a,b,attrs){
    return el('line',Object.assign({x1:a[0],y1:a[1],x2:b[0],y2:b[1],stroke:'var(--fig-ink)','stroke-width':1.5},attrs||{}),svg);
  }
  function make(root){
    root.innerHTML='';
    var mode=0,values=[1.2,0],yaw=15,pitch=55,drag=null,scale=60;
    var prefix='gps3-'+Math.random().toString(36).slice(2,9);
    var style=document.createElement('style');
    style.textContent='.widget[data-widget="gps-clock-3d"] .gps3-tabs{display:flex;gap:.35rem;flex-wrap:wrap;justify-content:center;margin-bottom:.5rem}.widget[data-widget="gps-clock-3d"] .gps3-tabs button{font:inherit;color:var(--muted);background:var(--bg);border:1px solid var(--rule);border-radius:5px;padding:.35rem .6rem;cursor:pointer}.widget[data-widget="gps-clock-3d"] .gps3-tabs button[aria-selected="true"]{background:var(--accent-soft);border-color:var(--accent);color:var(--accent);font-weight:650}.widget[data-widget="gps-clock-3d"] .gps3-tabs button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}.widget[data-widget="gps-clock-3d"] svg{cursor:grab}.widget[data-widget="gps-clock-3d"] svg:active{cursor:grabbing}.widget[data-widget="gps-clock-3d"] .gps3-key{display:flex;justify-content:center;flex-wrap:wrap;gap:.3rem 1rem;font-size:.85rem;color:var(--muted)}.widget[data-widget="gps-clock-3d"] .gps3-key span{display:inline-flex;gap:.35rem;align-items:center}.widget[data-widget="gps-clock-3d"] .gps3-key i{display:inline-block;width:1.5rem;border-top:2px solid var(--ink)}.widget[data-widget="gps-clock-3d"] .gps3-key i.dashed{border-top-style:dashed}.widget[data-widget="gps-clock-3d"] .gps3-key i.error{border-color:var(--fig-red);border-top-style:dashed}';
    root.appendChild(style);
    var group=document.createElement('div');group.className='gps3-tabs';group.setAttribute('role','tablist');group.setAttribute('aria-label','Clock error demonstration');root.appendChild(group);
    var buttons=['Ignoring the clock error','Correcting the clock'].map(function(name,i){
      var b=document.createElement('button');b.type='button';b.id=prefix+'-tab-'+i;b.textContent=name;b.setAttribute('role','tab');b.setAttribute('aria-controls',prefix+'-panel');group.appendChild(b);
      b.addEventListener('click',function(){select(i);});
      b.addEventListener('keydown',function(e){var n=e.key==='ArrowRight'||e.key==='ArrowLeft'?1-i:e.key==='Home'?0:e.key==='End'?1:null;if(n!==null){e.preventDefault();select(n);buttons[n].focus();}});
      return b;
    });
    var panel=document.createElement('div');panel.id=prefix+'-panel';panel.setAttribute('role','tabpanel');root.appendChild(panel);
    var key=document.createElement('div');key.className='gps3-key';panel.appendChild(key);
    var earthLabel=document.createElement('label');earthLabel.style.cssText='display:flex;justify-content:center;align-items:center;gap:.4rem;margin:.4rem 0;font-size:.85rem;color:var(--muted)';
    var earthInput=document.createElement('input');earthInput.type='checkbox';earthInput.checked=true;earthInput.style.margin='0';earthLabel.appendChild(earthInput);
    var earthText=document.createElement('span');earthText.textContent='Show Earth (not to scale)';earthLabel.appendChild(earthText);panel.appendChild(earthLabel);
    earthInput.addEventListener('change',draw);
    var earthKey=document.createElement('div');
    earthKey.style.cssText='display:flex;align-items:center;justify-content:center;gap:.5rem;font-size:.85rem;color:var(--muted)';
    var earthSymbol=document.createElement('span');earthSymbol.style.cssText='display:inline-block;width:.65rem;height:.65rem;border:2px solid var(--fig-green);transform:rotate(45deg);background:var(--bg)';
    earthKey.appendChild(earthSymbol);
    var earthKeyText=document.createElement('span');earthKeyText.textContent='Intersection with Earth';earthKey.appendChild(earthKeyText);
    panel.appendChild(earthKey);
    var svg=el('svg',{viewBox:'30 0 540 540',role:'img'},panel);
    svg.style.cssText='max-width:34rem;margin-inline:auto';
    var controls=document.createElement('div');controls.className='w-controls';panel.appendChild(controls);
    function slider(name,min,max,step,value,callback){
      var id=prefix+'-'+name.toLowerCase().replace(/ /g,'-');
      var label=document.createElement('label');label.setAttribute('for',id);label.textContent=name;controls.appendChild(label);
      var input=document.createElement('input');input.type='range';input.id=id;input.min=min;input.max=max;input.step=step;input.value=value;controls.appendChild(input);
      var output=document.createElement('output');output.setAttribute('for',id);controls.appendChild(output);
      input.addEventListener('input',function(){callback(Number(input.value));draw();});
      return {label:label,input:input,output:output};
    }
    var error=slider('Actual clock error',-1.2,1.2,.1,values[0],function(v){values[mode]=v;});
    var az=slider('Rotate',-180,180,1,yaw,function(v){yaw=v;});
    var elev=slider('Tilt',-80,80,1,pitch,function(v){pitch=v;});
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');panel.appendChild(readout);
    function select(i){
      mode=i;
      buttons.forEach(function(b,j){b.setAttribute('aria-selected',String(j===i));b.tabIndex=j===i?0:-1;});
      panel.setAttribute('aria-labelledby',buttons[i].id);
      error.label.textContent=i===0?'Actual clock error':'Assumed clock error';
      error.input.min=i===0?-1.2:0;error.input.max=i===0?1.2:2.4;error.input.value=values[i];
      draw();
    }
    function project(p){
      var a=yaw*Math.PI/180,b=pitch*Math.PI/180;
      var x=Math.cos(a)*p[0]+Math.sin(a)*p[2],z=-Math.sin(a)*p[0]+Math.cos(a)*p[2];
      return [300+scale*x,270-scale*(Math.cos(b)*p[1]-Math.sin(b)*z),Math.sin(b)*p[1]+Math.cos(b)*z];
    }
    function path(points){return points.map(function(p,i){var q=project(p);return (i?'L':'M')+q[0].toFixed(2)+' '+q[1].toFixed(2);}).join(' ');}
    function shell(i,r,truth){
      var s=sats[i],p=project(s),color=colors[i];
      el('circle',{cx:p[0],cy:p[1],r:r*scale,fill:truth?'none':color,'fill-opacity':.035,stroke:color,'stroke-opacity':truth?.65:.82,'stroke-width':truth?1.4:1.8,'stroke-dasharray':truth?'5 4':'none','data-shell':i+1,'data-kind':truth?'true':'measured'},svg);
      [[[1,0,0],[0,1,0]],[[1,0,0],[0,0,1]],[[0,1,0],[0,0,1]]].forEach(function(basis){
        el('path',{d:path(ring(s,r,basis[0],basis[1])),fill:'none',stroke:color,'stroke-width':truth?.8:1,'stroke-opacity':truth?.22:.36,'stroke-dasharray':truth?'4 4':'none'},svg);
      });
    }
    function drawEarth(){
      var q=project(earthCentre),r=earthRadius*scale,color='var(--fig-muted)';
      el('circle',{cx:q[0],cy:q[1],r:r,fill:'var(--fig-blue)','fill-opacity':.12,stroke:color,'stroke-width':1.5,'data-earth':'surface'},svg);
      [-.5,0,.5].forEach(function(h){
        el('path',{d:path(ring(add(earthCentre,[0,0,earthRadius*h]),earthRadius*Math.sqrt(1-h*h),[1,0,0],[0,1,0])),fill:'none',stroke:color,'stroke-opacity':.45,'stroke-width':.8,'data-earth':'grid'},svg);
      });
      [0,Math.PI/3,2*Math.PI/3].forEach(function(a){
        el('path',{d:path(ring(earthCentre,earthRadius,[Math.cos(a),Math.sin(a),0],[0,0,1])),fill:'none',stroke:color,'stroke-opacity':.45,'stroke-width':.8,'data-earth':'grid'},svg);
      });

    }
    // The positive-z branch traces the possible positions as the common
    // range error varies across the demonstrated interval.
    var locus=[];
    for(var n=0;n<=120;n++)locus.push(solve(-1.2+2.4*n/120).p);
    // Find true 3D intersections along the displayed possible-position curve.
    var earthHits=[];
    function altitudeAt(t){return dist(solve(t).p,earthCentre)-earthRadius;}
    for(var k=0;k<120;k++){
      var lo=-1.2+2.4*k/120,hi=-1.2+2.4*(k+1)/120,fl=altitudeAt(lo),fh=altitudeAt(hi);
      if(Math.abs(fl)<1e-9)earthHits.push(solve(lo).p);
      else if(fl*fh<0&&Math.abs(fh)>=1e-9){
        for(var j=0;j<45;j++){
          var mid=(lo+hi)/2,fm=altitudeAt(mid);
          if(fl*fm<=0)hi=mid;
          else{lo=mid;fl=fm;}
        }
        earthHits.push(solve((lo+hi)/2).p);
      }
    }
    if(Math.abs(altitudeAt(1.2))<1e-9)earthHits.push(solve(1.2).p);
    function markEarth(p){
      var q=project(p),x=q[0],y=q[1],d=10;
      var shape='M'+x+' '+(y-d)+'L'+(x+d)+' '+y+'L'+x+' '+(y+d)+'L'+(x-d)+' '+y+'Z';
      el('path',{d:shape,fill:'none',stroke:'var(--bg)','stroke-width':4,'stroke-linejoin':'round','data-earth-hit':'halo'},svg);
      el('path',{d:shape,fill:'none',stroke:'var(--fig-green)','stroke-width':2.5,'stroke-linejoin':'round','data-earth-hit':'point'},svg);
    }
    function draw(){
      var first=mode===0;
      // Keep the legend in sync with the Earth toggle.
      key.innerHTML=first?'<span><i class="dashed"></i>True distance</span><span><i></i>Measured distance</span><span><i class="error"></i>Position error</span>'+ (earthInput.checked?'<span><i></i>Possible positions</span>':''):'<span><i></i>Corrected distance</span><span><i class="error"></i>Distance disagreement</span>';
      var q=solve(first?values[0]:bias-values[1]),agree=(first?q.error:q.mismatch)<.01,count=first?3:4;
      key.innerHTML+=agree?'<span>● Position found</span>':(first?'<span>○ Actual position</span>':'')+'<span style="color:var(--fig-red)">● Calculated position</span>';
      var showHits=earthInput.checked&&(first||agree);
      earthKey.style.display=showHits?'flex':'none';
      az.input.value=yaw;elev.input.value=pitch;az.output.textContent=yaw+'°';elev.output.textContent=pitch+'°';error.output.textContent=values[mode].toFixed(1)+' µs';
      svg.innerHTML='';
      // Centre the currently visible range spheres. The frame size covers the
      // largest ranges in this tab, so rotating or changing clock error does not zoom.
      var bodies=sats.slice(0,count).map(function(s,i){return {centre:s,r:Math.max(q.r[i],first?trueR[i]:0),maxR:trueR[i]+1.2*c/metresPerUnit};});
      if(earthInput.checked)bodies.push({centre:earthCentre,r:earthRadius,maxR:earthRadius});
      var diameter=0,left=Infinity,right=-Infinity,top=Infinity,bottom=-Infinity;
      bodies.forEach(function(a){
        bodies.forEach(function(b){diameter=Math.max(diameter,dist(a.centre,b.centre)+a.maxR+b.maxR);});
        var p=project(a.centre),r=a.r*scale;
        left=Math.min(left,p[0]-r);right=Math.max(right,p[0]+r);top=Math.min(top,p[1]-r);bottom=Math.max(bottom,p[1]+r);
      });
      var size=Math.ceil(diameter*scale+44),cx=(left+right)/2,cy=(top+bottom)/2;
      svg.setAttribute('viewBox',[cx-size/2,cy-size/2,size,size].join(' '));
      svg.style.maxWidth=(34*size/540)+'rem';
      if(earthInput.checked)drawEarth();
      var order=sats.map(function(s,i){return i;}).slice(0,count).sort(function(i,j){return project(sats[i])[2]-project(sats[j])[2];});
      if(first&&!agree)order.forEach(function(i){shell(i,trueR[i],true);});
      order.forEach(function(i){shell(i,q.r[i],false);});
      if(first&&earthInput.checked){
        el('path',{d:path(locus),fill:'none',stroke:'var(--bg)','stroke-width':4.5,'stroke-linecap':'round','data-locus':'halo'},svg);
        el('path',{d:path(locus),fill:'none',stroke:'var(--fig-ink)','stroke-width':2,'stroke-linecap':'round','data-locus':'curve'},svg);
      }
      // Keep numbered satellite badges clear of the calculated and actual positions.
      var badgePositions=[project(q.p)];
      if(first&&!agree)badgePositions.push(project(receiver));
      order.forEach(function(i){
        var p=project(sats[i]),q=[p[0],p[1]],r=11;
        if(badgePositions.some(function(v){return Math.hypot(v[0]-q[0],v[1]-q[1])<2*r+3;})){
          var found=false;
          for(var d=2*r+5;d<=4*r+10&&!found;d+=r)for(var k=0;k<8&&!found;k++){
            var a=k*Math.PI/4,c=[p[0]+d*Math.cos(a),p[1]+d*Math.sin(a)];
            if(!badgePositions.some(function(v){return Math.hypot(v[0]-c[0],v[1]-c[1])<2*r+3;})){q=c;found=true;}
          }
          el('circle',{cx:p[0],cy:p[1],r:2.5,fill:colors[i]},svg);
          el('line',{x1:p[0],y1:p[1],x2:q[0],y2:q[1],stroke:colors[i],'stroke-width':1},svg);
        }
        badgePositions.push(q);
        el('circle',{cx:q[0],cy:q[1],r:r,fill:'var(--bg)',stroke:colors[i],'stroke-width':2},svg);
        text(svg,q[0],q[1]+4.5,String(i+1),{'font-size':13,'font-weight':700,fill:colors[i],stroke:'none'});
      });
      var p=project(q.p),actual=project(receiver);
      if(first&&!agree){
        line(svg,p,actual,{stroke:'var(--fig-red)','stroke-width':2.5,'stroke-dasharray':'4 3'});
        el('circle',{cx:actual[0],cy:actual[1],r:5,fill:'var(--bg)',stroke:'var(--fig-ink)','stroke-width':2,'data-point':'actual'},svg);

      }
      if(!first&&!agree){
        var s=sats[3],edge=project(add(s,mul(sub(q.p,s),q.r[3]/dist(q.p,s))));
        line(svg,p,edge,{stroke:'var(--fig-red)','stroke-width':3,'stroke-dasharray':'5 3'});
        el('circle',{cx:edge[0],cy:edge[1],r:4,fill:'var(--bg)',stroke:'var(--fig-red)','stroke-width':2,'data-point':'fourth-surface'},svg);

      }
      var color=agree?'var(--fig-ink)':'var(--fig-red)';
      el('circle',{cx:p[0],cy:p[1],r:6,fill:color,stroke:'var(--bg)','stroke-width':1.5,'data-point':'calculated'},svg);

      var message=first?'All three measured distances agree. Position error: '+Math.round(q.error)+' m.':agree?'All four spheres meet: the position and clock error have been found.':'The satellites disagree: there is no point where all four spheres meet.';
      if(showHits){
        earthHits.forEach(markEarth);
        if(first)message+=' The highlighted point is where the curve meets Earth.';
      }
      if(readout.textContent!==message)readout.textContent=message;
      svg.setAttribute('aria-label',message);
    }
    svg.addEventListener('pointerdown',function(e){
      if(e.pointerType!=='mouse'||e.button!==0)return;
      drag={x:e.clientX,y:e.clientY};svg.setPointerCapture(e.pointerId);e.preventDefault();
    });
    svg.addEventListener('pointermove',function(e){
      if(!drag)return;
      yaw=Math.round(((yaw+(e.clientX-drag.x)*.7+540)%360)-180);
      pitch=Math.round(Math.max(-80,Math.min(80,pitch+(e.clientY-drag.y)*.7)));
      drag={x:e.clientX,y:e.clientY};draw();
    });
    ['pointerup','pointercancel','lostpointercapture'].forEach(function(name){svg.addEventListener(name,function(){drag=null;});});
    select(0);
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets['gps-clock-3d']=make;
})(document,window);
