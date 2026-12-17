// Orthographic 3D trilateration, with an ideal receiver clock. No external libraries.
(function install(document,window){
  'use strict';
  var NS='http://www.w3.org/2000/svg';
  // Three centres in the XY plane. The fourth is outside that plane.
  var sats=[[-1.1,0,0],[1.1,0,0],[0,1.3,0],[0,-.65,1.1]];
  var receiver=[0,.35,.8];
  var colors=['var(--fig-blue)','var(--fig-orange)','var(--fig-green)','var(--fig-red)'];
  function add(a,b){return a.map(function(x,i){return x+b[i];});}
  function sub(a,b){return a.map(function(x,i){return x-b[i];});}
  function mul(a,k){return a.map(function(x){return x*k;});}
  function dot(a,b){return a.reduce(function(s,x,i){return s+x*b[i];},0);}
  function norm(a){return Math.sqrt(dot(a,a));}
  function unit(a){return mul(a,1/norm(a));}
  function cross(a,b){return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];}
  // A schematic Earth tangent to the receiver. The centre is chosen so all
  // four satellites are above the receiver's local horizon.
  var earthRadius=.9, earthCentre=add(receiver,mul([0,.63,Math.sqrt(1-.63*.63)],earthRadius));
  var radii=sats.map(function(s){return norm(sub(s,receiver));});
  // Exact two-sphere intersection and exact three-sphere solutions.
  var axis=unit(sub(sats[1],sats[0])), d=norm(sub(sats[1],sats[0]));
  var along=(radii[0]*radii[0]-radii[1]*radii[1]+d*d)/(2*d);
  var centre=add(sats[0],mul(axis,along)), radius=Math.sqrt(radii[0]*radii[0]-along*along);
  var u=unit(sub(sub(sats[2],centre),mul(axis,dot(sub(sats[2],centre),axis))));
  var v=cross(axis,u);
  var offset=(radius*radius+dot(sub(sats[2],centre),sub(sats[2],centre))-radii[2]*radii[2])/(2*dot(sub(sats[2],centre),u));
  var height=Math.sqrt(radius*radius-offset*offset);
  var candidates=[add(add(centre,mul(u,offset)),mul(v,height)),add(add(centre,mul(u,offset)),mul(v,-height))];
  function el(tag,attrs,parent){
    var n=document.createElementNS(NS,tag);
    Object.keys(attrs).forEach(function(k){n.setAttribute(k,attrs[k]);});
    parent.appendChild(n);return n;
  }
  function label(parent,x,y,value,attrs){
    var n=el('text',Object.assign({x:x,y:y,'font-size':13,fill:'var(--fig-ink)','text-anchor':'middle','paint-order':'stroke',stroke:'var(--fig-fill)','stroke-width':3,'stroke-linejoin':'round'},attrs||{}),parent);
    n.textContent=value;return n;
  }
  function ring(c,r,u,v){
    var out=[];
    for(var i=0;i<=96;i++){
      var a=2*Math.PI*i/96;
      out.push(add(c,add(mul(u,r*Math.cos(a)),mul(v,r*Math.sin(a)))));
    }
    return out;
  }
  var intersection=ring(centre,radius,u,v);
  // Latitude and longitude wireframes give the shells visible curvature.
  function mesh(c,r){
    var rings=[];
    [-.5,0,.5].forEach(function(h){
      rings.push(ring(add(c,[0,0,r*h]),r*Math.sqrt(1-h*h),[1,0,0],[0,1,0]));
    });
    [0,Math.PI/3,2*Math.PI/3].forEach(function(a){
      rings.push(ring(c,r,[Math.cos(a),Math.sin(a),0],[0,0,1]));
    });
    return rings;
  }
  var meshes=sats.map(function(s,i){return mesh(s,radii[i]);});
  // First range sphere intersected with Earth.
  var eAxis=unit(sub(earthCentre,sats[0])),eD=norm(sub(earthCentre,sats[0]));
  var eAlong=(radii[0]*radii[0]-earthRadius*earthRadius+eD*eD)/(2*eD);
  var eCentre=add(sats[0],mul(eAxis,eAlong)),eRadius=Math.sqrt(radii[0]*radii[0]-eAlong*eAlong);
  var eU=unit(cross(eAxis,[1,0,0])),eV=cross(eAxis,eU);
  var earthRing=ring(eCentre,eRadius,eU,eV);
  // Intersections of the two-range circle with Earth.
  var eDelta=sub(earthCentre,centre),eProjection=sub(eDelta,mul(axis,dot(eDelta,axis)));
  var eDir=unit(eProjection),ePerp=cross(axis,eDir);
  var eOffset=(radius*radius+dot(eDelta,eDelta)-earthRadius*earthRadius)/(2*norm(eProjection));
  var eHeight=Math.sqrt(Math.max(0,radius*radius-eOffset*eOffset));
  var earthPoints=[add(add(centre,mul(eDir,eOffset)),mul(ePerp,eHeight)),add(add(centre,mul(eDir,eOffset)),mul(ePerp,-eHeight))];
  function make(root){
    root.innerHTML='';
    var style=document.createElement('style');
    style.textContent='.widget[data-widget="trilateration-3d"] .tri3-steps{display:flex;gap:.35rem;flex-wrap:wrap;justify-content:center;margin-bottom:.5rem}.widget[data-widget="trilateration-3d"] .tri3-steps button{font:inherit;color:var(--muted);background:var(--bg);border:1px solid var(--rule);border-radius:5px;padding:.35rem .6rem;cursor:pointer}.widget[data-widget="trilateration-3d"] .tri3-steps button[aria-pressed="true"]{background:var(--accent-soft);border-color:var(--accent);color:var(--accent);font-weight:650}.widget[data-widget="trilateration-3d"] .tri3-steps button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}.widget[data-widget="trilateration-3d"] svg{cursor:grab}.widget[data-widget="trilateration-3d"] svg:active{cursor:grabbing}';
    root.appendChild(style);
    var group=document.createElement('div');group.className='tri3-steps';group.setAttribute('role','group');group.setAttribute('aria-label','Number of satellites');root.appendChild(group);
    var step=1,yaw=-30,pitch=25,drag=null;
    var buttons=[1,2,3,4].map(function(n){
      var b=document.createElement('button');b.type='button';b.textContent=n+(n===1?' satellite':' satellites');group.appendChild(b);
      b.addEventListener('click',function(){step=n;draw();});return b;
    });
    var earthLabel=document.createElement('label');earthLabel.style.cssText='display:flex;justify-content:center;align-items:center;gap:.4rem;margin:.4rem 0;font-size:.85rem;color:var(--muted)';
    var earthInput=document.createElement('input');earthInput.type='checkbox';earthInput.checked=true;earthInput.style.margin='0';earthLabel.appendChild(earthInput);
    var earthText=document.createElement('span');earthText.textContent='Show Earth (not to scale)';earthLabel.appendChild(earthText);root.appendChild(earthLabel);
    earthInput.addEventListener('change',draw);
    var earthKey=document.createElement('div');
    earthKey.style.cssText='display:flex;align-items:center;justify-content:center;gap:.5rem;font-size:.85rem;color:var(--muted)';
    var earthSymbol=document.createElement('span');earthSymbol.style.cssText='display:inline-block;width:.65rem;height:.65rem;border:2px solid var(--fig-green);transform:rotate(45deg);background:var(--bg)';
    earthKey.appendChild(earthSymbol);
    var earthKeyText=document.createElement('span');earthKeyText.textContent='Intersection with Earth';earthKey.appendChild(earthKeyText);
    root.appendChild(earthKey);
    var pointKey=document.createElement('div');pointKey.style.cssText='text-align:center;font-size:.85rem;color:var(--muted);margin:.25rem 0';root.appendChild(pointKey);
    var svg=el('svg',{viewBox:'60 0 340 340',role:'img'},root);
    svg.style.cssText='max-width:28rem;margin-inline:auto';
    var controls=document.createElement('div');controls.className='w-controls';root.appendChild(controls);
    function slider(name,min,max,value,callback){
      var id='tri3-'+name.toLowerCase()+'-'+Math.random().toString(36).slice(2,9);
      var l=document.createElement('label');l.setAttribute('for',id);l.textContent=name;controls.appendChild(l);
      var input=document.createElement('input');input.type='range';input.id=id;input.min=min;input.max=max;input.step=1;input.value=value;controls.appendChild(input);
      var output=document.createElement('output');output.setAttribute('for',id);controls.appendChild(output);
      input.addEventListener('input',function(){callback(Number(input.value));draw();});
      return {input:input,output:output};
    }
    var az=slider('Rotate',-180,180,yaw,function(n){yaw=n;});
    var elev=slider('Tilt',-80,80,pitch,function(n){pitch=n;});
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');root.appendChild(readout);
    var messages=[
      'One distance: every point on the sphere is a possible receiver position.',
      'Two distances: only the circle where the two spheres intersect remains possible.',
      'Three distances: the third sphere meets that circle at two possible positions.',
      'Four distances: the fourth sphere contains only one of the two candidates on its surface.'
    ];
    function project(p){
      var a=yaw*Math.PI/180,b=pitch*Math.PI/180;
      var x=Math.cos(a)*p[0]+Math.sin(a)*p[2],z=-Math.sin(a)*p[0]+Math.cos(a)*p[2];
      var y=Math.cos(b)*p[1]-Math.sin(b)*z,depth=Math.sin(b)*p[1]+Math.cos(b)*z;
      return [230+59*x,170-59*y,depth];
    }
    function path(points){return points.map(function(p,i){var q=project(p);return (i?'L':'M')+q[0].toFixed(2)+' '+q[1].toFixed(2);}).join(' ');}
    function drawEarth(){
      var q=project(earthCentre),r=earthRadius*59,color='var(--fig-muted)';
      el('circle',{cx:q[0],cy:q[1],r:r,fill:'var(--fig-blue)','fill-opacity':.12,stroke:color,'stroke-width':1.5,'data-earth':'surface'},svg);
      [-.5,0,.5].forEach(function(h){
        el('path',{d:path(ring(add(earthCentre,[0,0,earthRadius*h]),earthRadius*Math.sqrt(1-h*h),[1,0,0],[0,1,0])),fill:'none',stroke:color,'stroke-opacity':.45,'stroke-width':.8,'data-earth':'grid'},svg);
      });
      [0,Math.PI/3,2*Math.PI/3].forEach(function(a){
        el('path',{d:path(ring(earthCentre,earthRadius,[Math.cos(a),Math.sin(a),0],[0,0,1])),fill:'none',stroke:color,'stroke-opacity':.45,'stroke-width':.8,'data-earth':'grid'},svg);
      });

    }
    function markEarth(p){
      var q=project(p),x=q[0],y=q[1],d=6;
      var shape='M'+x+' '+(y-d)+'L'+(x+d)+' '+y+'L'+x+' '+(y+d)+'L'+(x-d)+' '+y+'Z';
      el('path',{d:shape,fill:'none',stroke:'var(--bg)','stroke-width':4,'stroke-linejoin':'round','data-earth-hit':'halo'},svg);
      el('path',{d:shape,fill:'none',stroke:'var(--fig-green)','stroke-width':2.5,'stroke-linejoin':'round','data-earth-hit':'point'},svg);
    }
    function draw(){
      earthKey.style.display=earthInput.checked?'flex':'none';
      earthSymbol.style.transform=step===1?'none':'rotate(45deg)';
      earthSymbol.style.borderRadius=step===1?'50%':'0';
      buttons.forEach(function(b,i){b.setAttribute('aria-pressed',String(i+1===step));});
      az.input.value=yaw;elev.input.value=pitch;az.output.textContent=yaw+'°';elev.output.textContent=pitch+'°';
      svg.innerHTML='';svg.setAttribute('aria-label','Rotatable three-dimensional trilateration, with a perfectly synchronised clock. '+messages[step-1]);
      // Frame the active spheres, keeping a fixed scale for each step as the view rotates.
      var bodies=sats.slice(0,step).map(function(s,i){return {centre:s,r:radii[i]};});
      if(earthInput.checked)bodies.push({centre:earthCentre,r:earthRadius});
      var diameter=0,left=Infinity,right=-Infinity,top=Infinity,bottom=-Infinity;
      bodies.forEach(function(a){
        bodies.forEach(function(b){diameter=Math.max(diameter,norm(sub(a.centre,b.centre))+a.r+b.r);});
        var q=project(a.centre),r=a.r*59;
        left=Math.min(left,q[0]-r);right=Math.max(right,q[0]+r);top=Math.min(top,q[1]-r);bottom=Math.max(bottom,q[1]+r);
      });
      var size=Math.ceil(diameter*59+28),cx=(left+right)/2,cy=(top+bottom)/2;
      svg.setAttribute('viewBox',[cx-size/2,cy-size/2,size,size].join(' '));
      svg.style.maxWidth=(28*size/340)+'rem';
      var order=sats.map(function(s,i){return i;}).slice(0,step).sort(function(i,j){return project(sats[i])[2]-project(sats[j])[2];});
      if(earthInput.checked)drawEarth();
      // Orthographic projection: a sphere has a circular silhouette at every view angle.
      order.forEach(function(i){
        var q=project(sats[i]);
        el('circle',{cx:q[0],cy:q[1],r:59*radii[i],fill:colors[i],'fill-opacity':step===1?.10:.045,stroke:colors[i],'stroke-width':step===1?1.8:1.25,'stroke-opacity':step===1?.9:.55,'data-shell':i+1},svg);
        meshes[i].forEach(function(points){el('path',{d:path(points),fill:'none',stroke:colors[i],'stroke-width':.85,'stroke-opacity':step===1?.47:.23},svg);});
      });
      if(step>=2){
        el('path',{d:path(intersection),fill:'none',stroke:'var(--fig-ink)','stroke-width':step===2?3:1.5,'stroke-dasharray':step===2?'none':'4 4','stroke-opacity':step===2?1:.48,'data-intersection':'circle'},svg);
      }
      if(step===1){
        var s=sats[0],q=project(s),end=[q[0]-59*radii[0],q[1]];
        el('line',{x1:q[0],y1:q[1],x2:end[0],y2:end[1],stroke:colors[0],'stroke-width':1.8,'stroke-dasharray':'4 3'},svg);
      }
      pointKey.textContent=step===3?'○ Possible positions':step===4?'● Receiver    × Rejected position':'';
      pointKey.style.display=step>=3?'block':'none';
      // Keep numbered satellite badges clear of each other and the candidate positions.
      var badgePositions=step>=3?candidates.map(project):[];
      order.forEach(function(i){
        var p=project(sats[i]),q=[p[0],p[1]],r=9;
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
        el('circle',{cx:q[0],cy:q[1],r:r,fill:'var(--fig-fill)',stroke:colors[i],'stroke-width':2},svg);
        label(svg,q[0],q[1]+4,String(i+1),{'font-size':11,'font-weight':700,fill:colors[i],stroke:'none'});
      });
      if(step>=3){
        var pts=candidates.map(function(p,i){return {p:p,q:project(p),fit:Math.abs(norm(sub(p,sats[3]))-radii[3])<1e-7};});
        pts.forEach(function(o){
          var q=o.q,rejected=step===4&&!o.fit;
          if(rejected){
            el('path',{d:'M'+(q[0]-5)+' '+(q[1]-5)+'l10 10m-10 0l10 -10',stroke:'var(--fig-muted)','stroke-width':2.5,'stroke-linecap':'round','data-candidate':'rejected'},svg);
          }else{
            el('circle',{cx:q[0],cy:q[1],r:6,fill:step===4?'var(--fig-ink)':'var(--fig-fill)',stroke:'var(--fig-ink)','stroke-width':2,'data-candidate':step===4?'receiver':'possible'},svg);
          }
        });

      }
      if(earthInput.checked){
        if(step===1){
          var curve=path(earthRing);
          el('path',{d:curve,fill:'none',stroke:'var(--bg)','stroke-width':5,'data-earth-hit':'halo'},svg);
          el('path',{d:curve,fill:'none',stroke:'var(--fig-green)','stroke-width':2.8,'data-earth-hit':'ring'},svg);
        }else if(step===2){
          earthPoints.forEach(markEarth);
        }else{
          candidates.filter(function(p){
            return Math.abs(norm(sub(p,earthCentre))-earthRadius)<1e-7 &&
              (step===3||Math.abs(norm(sub(p,sats[3]))-radii[3])<1e-7);
          }).forEach(markEarth);
        }
      }
      if(step===1){
        var p=project(sats[0]);
        label(svg,p[0]-59*radii[0]/2,p[1]-10,'Distance',{fill:colors[0],'font-size':12,stroke:'var(--bg)','stroke-width':3});
      }
      var message=messages[step-1];
      if(earthInput.checked)message+=[' On Earth, only the highlighted circle is possible.',' On Earth, only the two highlighted points remain.',' Only one of these positions lies on Earth.',' The remaining position lies on Earth.'][step-1];
      if(readout.textContent!==message)readout.textContent=message;
      svg.setAttribute('aria-label',message);
    }
    // Mouse drag is optional; the two labelled sliders work with touch and keyboard.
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
    draw();
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets['trilateration-3d']=make;
})(document,window);
