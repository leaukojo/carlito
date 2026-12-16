// Two-dimensional illustration: two pseudoranges can agree at a wrong position;
// a third measurement reveals the clock error. The other intersection is excluded
// using prior knowledge of the receiver's approximate location.
(function install(document,window){
  'use strict';
  var NS='http://www.w3.org/2000/svg';
  var sites=[[180,180],[420,180],[300,390]],receiver=[290,300];
  var bias=1.2, metresPerUnit=10,c=300;
  var colors=['var(--fig-blue)','var(--fig-orange)','var(--fig-green)'];
  function dist(a,b){return Math.hypot(a[0]-b[0],a[1]-b[1]);}
  var trueR=sites.map(function(s){return dist(s,receiver);});
  // Both circles are satisfied exactly; choose the lower intersection using prior position knowledge.
  function solve(offset){
    var r=trueR.map(function(x){return x+offset*c/metresPerUnit;});
    var d=sites[1][0]-sites[0][0];
    var x=(r[0]*r[0]-r[1]*r[1]+d*d)/(2*d);
    var h=Math.sqrt(Math.max(0,r[0]*r[0]-x*x));
    var p=[sites[0][0]+x,sites[0][1]+h];
    return {r:r,p:p,other:[p[0],sites[0][1]-h],error:dist(p,receiver)*metresPerUnit,mismatch:Math.abs(dist(p,sites[2])-r[2])*metresPerUnit};
  }
  function el(tag,attrs,parent){
    var n=document.createElementNS(NS,tag);
    Object.keys(attrs).forEach(function(k){n.setAttribute(k,attrs[k]);});
    parent.appendChild(n);return n;
  }
  function label(parent,x,y,value,attrs){
    var n=el('text',Object.assign({x:x,y:y,'font-size':18,fill:'var(--fig-ink)','text-anchor':'middle','font-weight':600,'paint-order':'stroke',stroke:'var(--bg)','stroke-width':5,'stroke-linejoin':'round'},attrs||{}),parent);
    n.textContent=value;return n;
  }
  function make(root){
    root.innerHTML='';
    var mode=0,values=[1.2,0],prefix='gps-clock-'+Math.random().toString(36).slice(2,9);
    var style=document.createElement('style');
    style.textContent='.widget[data-widget="gps-clock"] .gps-tabs{display:flex;gap:.4rem;flex-wrap:wrap;justify-content:center;margin-bottom:.5rem}.widget[data-widget="gps-clock"] .gps-tabs button{font:inherit;color:var(--muted);background:var(--bg);border:1px solid var(--rule);border-radius:5px;padding:.35rem .65rem;cursor:pointer}.widget[data-widget="gps-clock"] .gps-tabs button[aria-selected="true"]{background:var(--accent-soft);border-color:var(--accent);color:var(--accent);font-weight:650}.widget[data-widget="gps-clock"] .gps-tabs button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}.widget[data-widget="gps-clock"] .gps-key{display:flex;justify-content:center;flex-wrap:wrap;gap:.3rem 1rem;font-size:.85rem;color:var(--muted)}.widget[data-widget="gps-clock"] .gps-key span{display:inline-flex;gap:.35rem;align-items:center}.widget[data-widget="gps-clock"] .gps-key i{display:inline-block;width:1.5rem;border-top:2px solid var(--ink)}.widget[data-widget="gps-clock"] .gps-key i.dashed{border-top-style:dashed}.widget[data-widget="gps-clock"] .gps-key i.error{border-color:var(--fig-red);border-top-style:dashed}';
    root.appendChild(style);
    var tabs=document.createElement('div');tabs.className='gps-tabs';tabs.setAttribute('role','tablist');tabs.setAttribute('aria-label','Clock error demonstration');root.appendChild(tabs);
    var buttons=['Ignoring the clock error','Correcting the clock'].map(function(name,i){
      var b=document.createElement('button');b.type='button';b.id=prefix+'-tab-'+i;b.textContent=name;b.setAttribute('role','tab');b.setAttribute('aria-controls',prefix+'-panel');tabs.appendChild(b);
      b.addEventListener('click',function(){select(i);});
      b.addEventListener('keydown',function(e){var n=e.key==='ArrowRight'||e.key==='ArrowLeft'?1-i:e.key==='Home'?0:e.key==='End'?1:null;if(n!==null){e.preventDefault();select(n);buttons[n].focus();}});
      return b;
    });
    var panel=document.createElement('div');panel.id=prefix+'-panel';panel.setAttribute('role','tabpanel');root.appendChild(panel);
    var key=document.createElement('div');key.className='gps-key';panel.appendChild(key);
    var svg=el('svg',{viewBox:'-45 -55 710 600',role:'img'},panel);
    var controls=document.createElement('div');controls.className='w-controls';panel.appendChild(controls);
    var sliderLabel=document.createElement('label');sliderLabel.setAttribute('for',prefix+'-slider');controls.appendChild(sliderLabel);
    var input=document.createElement('input');input.type='range';input.id=prefix+'-slider';input.step=.1;controls.appendChild(input);
    var output=document.createElement('output');output.setAttribute('for',input.id);controls.appendChild(output);
    var readout=document.createElement('div');readout.className='w-readout';readout.setAttribute('aria-live','polite');panel.appendChild(readout);
    function select(i){
      mode=i;buttons.forEach(function(b,j){b.setAttribute('aria-selected',String(j===i));b.tabIndex=j===i?0:-1;});
      panel.setAttribute('aria-labelledby',buttons[i].id);
      sliderLabel.textContent=i===0?'Actual clock error':'Assumed clock error';
      input.min=i===0?-1.2:0;input.max=i===0?1.2:2.4;input.value=values[i];
      key.innerHTML=i===0?'<span><i class="dashed"></i>True distance</span><span><i></i>Measured distance</span><span><i class="error"></i>Position error</span>':'<span><i></i>Corrected distance</span><span><i class="error"></i>Distance disagreement</span>';
      draw();
    }
    function dot(p,fill,stroke,kind){
      return el('circle',{cx:p[0],cy:p[1],r:6,fill:fill,stroke:stroke,'stroke-width':2,'data-point':kind},svg);
    }
    function line(a,b,color,dash){
      return el('line',{x1:a[0],y1:a[1],x2:b[0],y2:b[1],stroke:color,'stroke-width':2.5,'stroke-dasharray':dash||'none'},svg);
    }
    function calculatedLabel(p,y){
      label(svg,p[0]-15,y,'Calculated position',{'text-anchor':'end',fill:'var(--fig-red)'});
      label(svg,p[0]-15,y+19,'from satellites 1 and 2',{'text-anchor':'end',fill:'var(--fig-red)','font-size':16});
    }
    function draw(){
      var value=Number(input.value);values[mode]=value;
      var first=mode===0,q=solve(first?value:bias-value),agree=(first?q.error:q.mismatch)<.01;
      svg.innerHTML='';
      svg.setAttribute('aria-label',first?'Two distance circles still intersect when the clock error is ignored, producing an incorrect position.':'Three distance circles. Adjust the assumed clock error until the third circle passes through the calculated position.');
      var count=first?2:3;
      for(var i=0;i<count;i++){
        var s=sites[i];
        if(first&&!agree)el('circle',{cx:s[0],cy:s[1],r:trueR[i],fill:'none',stroke:colors[i],'stroke-width':1.8,'stroke-dasharray':'6 5','stroke-opacity':.72,'data-ring':'true'},svg);
        el('circle',{cx:s[0],cy:s[1],r:q.r[i],fill:'none',stroke:colors[i],'stroke-width':2.5,'data-ring':'measured'},svg);
      }
      for(var j=0;j<count;j++){
        var s=sites[j];el('circle',{cx:s[0],cy:s[1],r:6,fill:colors[j],'data-satellite':j+1},svg);
        label(svg,s[0],s[1]+(j===2?24:-15),'Satellite '+(j+1),{fill:colors[j]});
      }
      // The upper intersection is excluded by the assumed approximate receiver location.
      dot(q.other,'var(--bg)','var(--fig-muted)','other');
      label(svg,q.other[0],q.other[1]-15,'Other intersection',{'font-size':15,'font-weight':400,fill:'var(--fig-muted)'});
      if(first){
        if(!agree){
          line(receiver,q.p,'var(--fig-red)','5 3');
          dot(receiver,'var(--bg)','var(--fig-ink)','actual');
          label(svg,receiver[0]+15,receiver[1]-9,'Actual position',{'text-anchor':'start'});
          dot(q.p,'var(--fig-red)','var(--bg)','calculated');
          calculatedLabel(q.p,q.p[1]+(q.p[1]>receiver[1]?18:-29));
        }else{
          dot(q.p,'var(--fig-ink)','var(--bg)','calculated');
          label(svg,q.p[0]+15,q.p[1]-9,'Actual and calculated position',{'text-anchor':'start','font-size':17});
        }
        readout.textContent='Both measured distances agree. Position error: '+Math.round(q.error)+' m.';
      }else{
        // Show where the third circle should reach the candidate, and the remaining gap.
        if(!agree){
          var s=sites[2],d=dist(s,q.p);
          var edge=[s[0]+(q.p[0]-s[0])*q.r[2]/d,s[1]+(q.p[1]-s[1])*q.r[2]/d];
          line(q.p,edge,'var(--fig-red)','5 3');
          dot(edge,'var(--bg)','var(--fig-red)','third-circle');
        }
        dot(q.p,agree?'var(--fig-ink)':'var(--fig-red)','var(--bg)','calculated');
        if(agree)label(svg,q.p[0]-15,q.p[1]-10,'Position found',{'text-anchor':'end'});
        else calculatedLabel(q.p,q.p[1]-29);
        readout.textContent=agree?'All three circles meet: the position and clock error have been found.':'The satellites disagree: there is no point where all three circles meet.';
      }
      output.textContent=value.toFixed(1)+' µs';
    }
    input.addEventListener('input',draw);select(0);
  }
  window.GuideWidgets=window.GuideWidgets||{};
  window.GuideWidgets['gps-clock']=make;
})(document,window);
