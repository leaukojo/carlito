// Schematic of the turning moment from one longitudinal braking force.
(function(){
  'use strict';
  var id=0;
  function make(root){
    var key='esc-moment-'+(++id);
    root.innerHTML='<div class="w-controls"><label for="'+key+'">Brake a wheel</label><select id="'+key+'"><option value="0">Left front</option><option value="1" selected>Right front</option><option value="2">Left rear</option><option value="3">Right rear</option></select></div>'+
      '<svg viewBox="0 0 360 244" role="img" font-size="14" fill="var(--fig-ink)">'+
      '<rect x="144" y="42" width="72" height="150" rx="18" fill="var(--fig-fill)" stroke="var(--fig-ink)" stroke-width="2"/>'+
      '<path d="M154 78h52l-5 -21h-42zM154 157h52l-5 20h-42z" fill="var(--fig-muted)" opacity=".4"/>'+
      '<path d="M180 29V8m-6 8l6 -8 6 8" stroke="var(--fig-ink)" stroke-width="2" fill="none"/>'+
      '<rect class="wheel" x="132" y="55" width="14" height="31" rx="4"/><rect class="wheel" x="214" y="55" width="14" height="31" rx="4"/><rect class="wheel" x="132" y="149" width="14" height="31" rx="4"/><rect class="wheel" x="214" y="149" width="14" height="31" rx="4"/>'+
      '<circle cx="180" cy="117" r="4" fill="var(--fig-ink)"/><path class="lever" stroke="var(--fig-muted)" stroke-dasharray="3 3" fill="none"/><path class="force" stroke="var(--fig-blue)" stroke-width="3" fill="none"/><path class="rotation" stroke="var(--fig-red)" stroke-width="3" fill="none"/>'+
      '<text class="force-label" text-anchor="middle" fill="var(--fig-blue)">Braking<tspan class="force-label2" dy="16">force</tspan></text><text class="turn-label" x="180" y="233" text-anchor="middle" fill="var(--fig-red)" font-weight="600"/></svg><div class="w-readout" aria-live="polite"></div>';
    var select=root.querySelector('select'),svg=root.querySelector('svg'),w=svg.querySelectorAll('.wheel');
    function q(name){return svg.querySelector(name);}
    function update(){
      var i=Number(select.value),left=i%2===0,x=left?139:221,y=i<2?70:164,fx=left?113:247,tx=left?61:299;
      Array.prototype.forEach.call(w,function(el,j){el.setAttribute('fill',i===j?'var(--fig-red)':'var(--fig-ink)');});
      q('.lever').setAttribute('d','M180 117H'+x+'V'+y);
      q('.force').setAttribute('d','M'+fx+' '+(y-15)+'v45m-6 -9l6 9 6 -9');
      q('.force-label').setAttribute('x',tx);q('.force-label').setAttribute('y',y-2);q('.force-label2').setAttribute('x',tx);
      q('.rotation').setAttribute('d',left?'M207 91 A38 38 0 0 0 153 143 M152 131l1 12 12 -1':'M153 91 A38 38 0 0 1 207 143 M195 142l12 1 1 -12');
      var side=left?'left':'right';q('.turn-label').textContent='Turning moment towards the '+side;
      root.querySelector('.w-readout').textContent='Braking on the '+side+' produces a '+(left?'counterclockwise':'clockwise')+' turning moment in this top view.';
      svg.setAttribute('aria-label',select.options[select.selectedIndex].text+' brake applied; turning moment towards the '+side+'.');
    }
    select.addEventListener('change',update);update();
  }
  window.GuideWidgets=window.GuideWidgets||{};window.GuideWidgets['esc-moment']=make;
})();
