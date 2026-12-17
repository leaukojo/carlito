// Local flat-earth mapping used by VehicleTelemetry.gps_lat and gps_lon.
// Equal physical distances on the grid; longitude degrees have a different scale.
(function () {
  'use strict';
  var NS='http://www.w3.org/2000/svg', LAT=48.8566,LON=2.3522,M=111320;
  var MLON=M*Math.cos(LAT*Math.PI/180), CX=210,CY=139,S=0.105;
  function el(tag,attrs,parent) {
    var n=document.createElementNS(NS,tag);
    Object.keys(attrs).forEach(function(k){n.setAttribute(k,attrs[k]);});
    parent.appendChild(n);return n;
  }
  function label(parent,x,y,value,attrs) {
    var n=el('text',Object.assign({x:x,y:y,'font-size':13,fill:'var(--fig-muted)','text-anchor':'middle'},attrs||{}),parent);
    n.textContent=value;return n;
  }
  function position(east,north){return [LAT+north/M,LON+east/MLON];}
  function make(root) {
    root.innerHTML='';
    var svg=el('svg',{viewBox:'0 0 420 276',role:'img','aria-label':'Equal-distance local grid centred on the Paris origin, with a movable vehicle and latitude and longitude readouts.'},root);
    for(var i=-1000;i<=1000;i+=500){
      var x=CX+i*S,y=CY-i*S;
      el('line',{x1:x,y1:CY-105,x2:x,y2:CY+105,stroke:'var(--fig-grid)','stroke-width':1},svg);
      el('line',{x1:CX-105,y1:y,x2:CX+105,y2:y,stroke:'var(--fig-grid)','stroke-width':1},svg);
    }
    el('rect',{x:CX-105,y:CY-105,width:210,height:210,fill:'none',stroke:'var(--fig-muted)'},svg);
    el('path',{d:'M105 139H327m-8-5 8 5-8 5M210 244V22m-5 8 5-8 5 8',fill:'none',stroke:'var(--fig-muted)','stroke-width':1.5},svg);
    label(svg,210,15,'North (−Z)',{'font-weight':600});
    label(svg,333,143,'East (+X)',{'text-anchor':'start','font-weight':600});
    label(svg,210,261,'South (+Z)');
    label(svg,99,143,'West (−X)',{'text-anchor':'end'});
    label(svg,105,264,'1 km west');
    label(svg,315,264,'1 km east');
    svg.style.cssText='max-width:31rem;margin-inline:auto';
    var eastLine=el('line',{x1:CX,y1:CY,x2:CX,y2:CY,stroke:'var(--fig-blue)','stroke-width':2.5,'stroke-dasharray':'5 3'},svg);
    var northLine=el('line',{x1:CX,y1:CY,x2:CX,y2:CY,stroke:'var(--fig-orange)','stroke-width':2.5,'stroke-dasharray':'5 3'},svg);
    el('circle',{cx:CX,cy:CY,r:8,fill:'none',stroke:'var(--fig-muted)','stroke-width':1.7},svg);

    var point=el('circle',{cx:CX,cy:CY,r:6,fill:'var(--fig-ink)',stroke:'var(--fig-fill)','stroke-width':1.5},svg);
    var legend=document.createElement('div');legend.style.cssText='text-align:center;font-size:.85rem;color:var(--muted);margin:.2rem 0';legend.textContent='○ Paris origin    ● Vehicle';root.appendChild(legend);
    var controls=document.createElement('div');controls.className='w-controls';
    var id='latlon-'+Math.random().toString(36).slice(2,9);
    controls.innerHTML='<label for="'+id+'-x">East / west</label><input id="'+id+'-x" type="range" min="-1000" max="1000" step="50" value="500"><output for="'+id+'-x"></output>'+
      '<label for="'+id+'-n">North / south</label><input id="'+id+'-n" type="range" min="-1000" max="1000" step="50" value="500"><output for="'+id+'-n"></output>';
    root.appendChild(controls);
    var inputs=controls.querySelectorAll('input'),outs=controls.querySelectorAll('output');
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');root.appendChild(readout);
    function direction(v,pos,neg){return v===0?'0 m':Math.abs(v)+' m '+(v>0?pos:neg);}
    function update(){
      var e=Number(inputs[0].value),n=Number(inputs[1].value),x=CX+e*S,y=CY-n*S,p=position(e,n);
      eastLine.setAttribute('x2',x);
      northLine.setAttribute('x1',x);northLine.setAttribute('x2',x);northLine.setAttribute('y2',y);
      point.setAttribute('cx',x);point.setAttribute('cy',y);
      outs[0].textContent=direction(e,'E','W');outs[1].textContent=direction(n,'N','S');
      readout.innerHTML='<strong>Latitude: '+p[0].toFixed(6)+'° N · Longitude: '+p[1].toFixed(6)+'° E</strong><br>'+
        'World coordinates: X = '+e+' m, Z = '+(-n)+' m. Origin: '+LAT.toFixed(4)+'° N, '+LON.toFixed(4)+'° E.';
    }
    inputs.forEach(function(input){input.addEventListener('input',update);});update();
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets['latlon-map']=make;
})();
