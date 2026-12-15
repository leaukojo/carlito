// Ideal straight-line braking on the guide's existing tyre curve.
(function () {
  'use strict';
  var MU = 1.05, LOCKED = 0.8, WET = 0.75, id = 0;
  function make(root) {
    var key = 'abs-stop-' + (++id);
    root.innerHTML =
      '<div class="w-controls"><label for="'+key+'-road">Road surface</label><select id="'+key+'-road"><option>Dry asphalt</option><option>Wet asphalt</option></select>'+
      '<label for="'+key+'-speed">Initial speed</label><input id="'+key+'-speed" type="range" min="30" max="130" step="10" value="100"><output for="'+key+'-speed"></output></div>'+
      '<svg viewBox="0 0 400 214" role="img" fill="var(--fig-ink)" font-size="15">'+
      '<text x="12" y="18" font-weight="600">With ABS</text><text x="12" y="108" font-weight="600">Without ABS — locked wheels</text>'+
      '<rect x="12" y="28" width="376" height="40" rx="5" fill="var(--fig-grid)" opacity=".6"/><rect x="12" y="118" width="376" height="40" rx="5" fill="var(--fig-grid)" opacity=".6"/>'+
      '<path d="M12 48H388M12 138H388" stroke="var(--fig-muted)" stroke-dasharray="7 5" opacity=".5"/>'+
      '<path class="marker" stroke="var(--fig-blue)" stroke-dasharray="4 4" fill="none"/>'+
      '<path class="abs-distance" stroke="var(--fig-blue)" stroke-width="3"/><path class="lock-distance" stroke="var(--fig-orange)" stroke-width="3"/>'+
      '<g class="abs-car"><rect x="-30" y="-12" width="30" height="24" rx="5" fill="var(--fig-blue)"/><path d="M-19 -8h10l4 4v8l-4 4h-10z" fill="var(--surface)" opacity=".65"/></g>'+
      '<g class="lock-car"><rect x="-30" y="-12" width="30" height="24" rx="5" fill="var(--fig-orange)"/><path d="M-19 -8h10l4 4v8l-4 4h-10z" fill="var(--surface)" opacity=".65"/></g>'+
      '<text class="abs-label" x="12" y="88"/><text class="lock-label" x="12" y="178"/><text x="12" y="205" font-size="13" fill="var(--fig-muted)">Same distance scale for both cars</text></svg>'+
      '<div class="w-readout" aria-live="polite"></div>';
    var road=root.querySelector('select'), speed=root.querySelector('input'), out=root.querySelector('output'), svg=root.querySelector('svg');
    function q(name){return svg.querySelector(name);}
    var maxDist=(130/3.6)**2/(2*MU*9.81*WET*LOCKED);
    function x(d){return 43+337*d/maxDist;}
    function update(){
      var v=Number(speed.value), a=MU*9.81*(road.selectedIndex?WET:1), d=(v/3.6)**2/(2*a), locked=d/LOCKED;
      out.textContent=v+' km/h';speed.setAttribute('aria-valuetext',out.textContent);
      q('.marker').setAttribute('d','M'+x(d)+' 24V160');
      q('.abs-distance').setAttribute('d','M43 69H'+x(d));
      q('.lock-distance').setAttribute('d','M43 159H'+x(locked));
      q('.abs-car').setAttribute('transform','translate('+x(d)+' 48)');
      q('.lock-car').setAttribute('transform','translate('+x(locked)+' 138)');
      q('.abs-label').textContent=d.toFixed(1)+' m';
      q('.lock-label').textContent=locked.toFixed(1)+' m';
      root.querySelector('.w-readout').textContent='Extra stopping distance: '+(locked-d).toFixed(1)+' m. When the ABS car stops, the sliding car is still moving at '+Math.round(v*(1-LOCKED))+' km/h.';
      svg.setAttribute('aria-label','With ABS: '+d.toFixed(1)+' metres. Locked wheels: '+locked.toFixed(1)+' metres.');
    }
    road.addEventListener('change',update);speed.addEventListener('input',update);update();
  }
  window.GuideWidgets=window.GuideWidgets||{};window.GuideWidgets['abs-stop']=make;
})();
