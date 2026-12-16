// Educational close-up: schematic single pivoting lock jaw and sliding locking bar.
// Not a service drawing. The release linkage, springs and interlock are omitted.
(function () {
  'use strict';
  function make(root) {
    root.innerHTML = `<style>
      .widget[data-widget="fifth-wheel"] .fw-buttons {display:flex;flex-wrap:wrap;gap:.35rem;margin:.35rem 0;align-items:center}
      .widget[data-widget="fifth-wheel"] button {font:inherit;color:var(--fig-ink);background:var(--fig-fill);border:1px solid var(--rule,#888);border-radius:5px;padding:.35rem .65rem;cursor:pointer}
      .widget[data-widget="fifth-wheel"] button[aria-pressed="true"] {border-color:var(--fig-blue);color:var(--fig-blue);font-weight:700}
      .widget[data-widget="fifth-wheel"] .fw-controls {display:flex;gap:.7rem;align-items:center;margin:.35rem 0}
      .widget[data-widget="fifth-wheel"] input {flex:1;min-width:0}
      .widget[data-widget="fifth-wheel"] .fw-status {font-weight:600;text-align:center;min-height:1.5em}
    </style>
    <div class="fw-buttons" role="group" aria-label="Mechanism"><button type="button" data-mode="lock">Locking</button><button type="button" data-mode="yaw">Yaw</button><button type="button" data-mode="pitch">Pitch</button><button type="button" data-mode="roll">Roll</button></div>
    <svg viewBox="0 0 420 300" role="img" aria-label="Close-up of the fifth wheel locking mechanism and rotation axes" fill="var(--fig-ink)" font-size="13" font-weight="600">
      <rect width="420" height="300" rx="10" fill="var(--fig-fill)"/>
      <g class="fw-top" stroke="var(--fig-ink)" stroke-width="1.6" stroke-linejoin="round">
        <path d="M84 208V115Q84 35 210 35Q336 35 336 115V208L304 247H266L238 150V132A28 28 0 1 0 182 132V150L154 247H116Z" fill="var(--fig-grid)"/>
        <path d="M105 186V115Q105 55 210 55Q315 55 315 115V186" stroke="var(--fig-muted)" fill="none" opacity=".65"/>
        <g class="fw-trailer" display="none"><rect x="113" y="87" width="194" height="175" rx="5" fill="var(--fig-blue)" fill-opacity=".09" stroke="var(--fig-blue)" stroke-width="2" stroke-dasharray="6 4"/><path d="M210 95V254" stroke="var(--fig-blue)" stroke-dasharray="5 4"/></g>
        <path d="M168 132A42 42 0 0 1 252 132H236A26 26 0 0 0 184 132Z" fill="var(--fig-muted)" fill-opacity=".45"/>
        <g class="fw-jaw"><path d="M166 123L184 132A26 26 0 0 0 236 132H252A42 42 0 0 1 168 132L166 141Q157 141 157 132Q157 123 166 123Z" fill="var(--fig-blue)" fill-opacity=".65" stroke="var(--fig-blue)" stroke-width="2"/></g>
        <circle cx="166" cy="132" r="6" fill="var(--fig-grid)"/><circle cx="166" cy="132" r="2.5"/>
        <g class="fw-pin"><circle cx="210" cy="132" r="26" fill="var(--fig-orange)" fill-opacity=".17" stroke="var(--fig-orange)" stroke-dasharray="3 3"/><circle cx="210" cy="132" r="24" fill="var(--fig-orange)" stroke="var(--fig-orange)"/><path class="fw-pin-mark" d="M210 132V112" stroke="var(--fig-fill)" stroke-width="3" stroke-linecap="round"/></g>
        <g class="fw-lockbar"><rect x="107" y="175" width="166" height="15" rx="2" fill="var(--fig-green,#397852)" stroke="var(--fig-ink)"/><path d="M119 182H261" stroke="var(--fig-fill)" stroke-opacity=".65"/></g>
        <path d="M101 172H115V193H101ZM266 172H280V193H266Z" fill="var(--fig-grid)"/>
        <g fill="none" stroke-width="1.1"><path d="M132 71L179 103"/><path d="M101 153L159 137" stroke="var(--fig-blue)"/><path class="fw-bar-leader" d="M303 212L260 189" stroke="var(--fig-green,#397852)"/><path d="M288 87L234 119" class="fw-pin-leader" stroke="var(--fig-orange)"/></g>
        <g stroke="none"><text x="19" y="68">Fixed seat</text><text x="15" y="149" fill="var(--fig-blue)">Jaw</text><text x="302" y="226" fill="var(--fig-green,#397852)">Locking bar</text><text x="291" y="84" fill="var(--fig-orange)">Kingpin</text><text x="210" y="281" text-anchor="middle">Rear entry slot</text></g>
      </g>
      <g class="fw-side" display="none" stroke="var(--fig-ink)" stroke-width="1.6" stroke-linejoin="round">
        <path d="M60 225H360V241H60Z" fill="var(--fig-grid)"/>
        <path d="M158 225L176 192Q179 164 210 164Q241 164 244 192L262 225Z" fill="var(--fig-grid)"/>
        <g class="fw-rocker">
          <path d="M90 99H330V111H90Z" fill="var(--fig-grid)"/>
          <path d="M192 111H228V128H222V148H228V157H192V148H198V128H192Z" fill="var(--fig-orange)" stroke="var(--fig-orange)"/>
          <path d="M102 111H190V123H102ZM230 111H318V123H230Z" fill="var(--fig-blue)" fill-opacity=".30" stroke="var(--fig-blue)"/>
          <path d="M118 123H190V131H198V145H118ZM302 123H230V131H222V145H302Z" fill="var(--fig-blue)" fill-opacity=".65" stroke="var(--fig-blue)"/>
          <path d="M153 145H182L194 164H226L238 145H267L239 199H181Z" fill="var(--fig-blue)" fill-opacity=".25" stroke="var(--fig-blue)"/>
          <circle cx="210" cy="187" r="22" fill="var(--fig-blue)" fill-opacity=".30" stroke="var(--fig-blue)" stroke-width="2"/>
          <path d="M210 167V176" stroke="var(--fig-blue)" stroke-width="3"/>
        </g>
        <circle cx="210" cy="187" r="13" fill="var(--fig-grid)" stroke="var(--fig-ink)" stroke-width="2"/>
        <path d="M201 187H219M210 178V196" stroke="var(--fig-ink)"/>
        <g fill="none" stroke-width="1.2"><path class="fw-side-plate" d="M36 65H82L116 99"/><path class="fw-side-jaw" d="M335 74H312L255 137" stroke="var(--fig-blue)"/><path d="M230 187L283 207H316"/><path d="M210 225L162 264H112"/><path class="fw-side-pin" d="M76 157L192 140" stroke="var(--fig-orange)"/></g>
        <g stroke="none"><text x="20" y="60">Trailer plate</text><text x="318" y="69" fill="var(--fig-blue)">Jaw</text><text x="321" y="212">Bearing</text><text x="20" y="279">Fixed chassis</text><text x="20" y="153" fill="var(--fig-orange)">Kingpin</text></g>
      </g>
      <g class="fw-rear" display="none" stroke="var(--fig-ink)" stroke-width="1.6" stroke-linejoin="round">
        <path d="M28 250H392" stroke="var(--fig-muted)" stroke-dasharray="5 5"/>
        <g class="fw-roll-assembly">
          <rect x="60" y="83" width="300" height="12" rx="2" fill="var(--fig-grid)"/>
          <path d="M192 95H228V112H222V132H228V141H192V132H198V112H192Z" fill="var(--fig-orange)" stroke="var(--fig-orange)"/>
          <path d="M72 95H190V107H72ZM230 95H348V107H230Z" fill="var(--fig-blue)" fill-opacity=".3" stroke="var(--fig-blue)"/>
          <path d="M95 107H190V115H198V129H95ZM325 107H230V115H222V129H325Z" fill="var(--fig-blue)" fill-opacity=".65" stroke="var(--fig-blue)"/>
          <path d="M102 129H318V146H102Z" fill="var(--fig-blue)" fill-opacity=".25" stroke="var(--fig-blue)"/>
          <path d="M113 146H145V203H113ZM275 146H307V203H275Z" fill="var(--fig-grid)"/>
          <path d="M129 156H291" stroke="var(--fig-blue)" stroke-width="7"/>
          <rect x="113" y="145" width="32" height="23" rx="4" fill="var(--fig-blue)" fill-opacity=".3" stroke="var(--fig-blue)"/>
          <rect x="275" y="145" width="32" height="23" rx="4" fill="var(--fig-blue)" fill-opacity=".3" stroke="var(--fig-blue)"/>
          <rect x="95" y="203" width="230" height="16" rx="2" fill="var(--fig-grid)"/>
        </g>
        <g fill="none" stroke-width="1.1"><path class="fw-roll-plate" d="M20 43H77L100 83"/><path class="fw-roll-bearing" d="M313 57H348L291 156"/><path class="fw-roll-chassis" d="M320 272H340L300 211"/></g>
        <g stroke="none"><text x="20" y="39">Trailer plate</text><text x="312" y="38">Pivot</text><text x="312" y="53">bearings</text><text x="318" y="286" text-anchor="middle">Chassis</text></g>
      </g>
    </svg>
    <div class="fw-status"></div>
    <div class="fw-controls"><button type="button" class="fw-play">Play</button><label class="fw-angle-label" hidden></label><input type="range" min="0" max="1000" value="0" aria-label="Locking sequence"><output class="fw-angle" hidden></output></div>`;
    const $ = s => root.querySelector(s);
    const modes = root.querySelectorAll('[data-mode]');
    const input = $('input'), play = $('.fw-play');
    let mode = 'lock', position = 0, angle = 0, running = false, frame = 0, start = null;
    const clamp = x => Math.max(0, Math.min(1, x));
    function render() {
      const p = position;
      $('.fw-top').setAttribute('display', mode === 'lock' || mode === 'yaw' ? 'inline' : 'none');
      $('.fw-side').setAttribute('display', mode === 'pitch' ? 'inline' : 'none');
      $('.fw-rear').setAttribute('display', mode === 'roll' ? 'inline' : 'none');
      $('.fw-trailer').setAttribute('display', mode === 'yaw' ? 'inline' : 'none');
      const yaw = mode === 'yaw' ? angle : 0, pitch = mode === 'pitch' ? angle : 0;
      const stage = p;
      const travel = mode === 'lock' ? 104 * (1-clamp((stage-.06)/.38)) : 0;
      const jaw = mode === 'lock' ? 90 * (1-clamp((stage-.44)/.22)) : 0;
      const bar = mode === 'lock' ? 143 * (1-clamp((stage-.66)/.18)) : 0;
      $('.fw-jaw').setAttribute('transform', 'rotate('+jaw+' 166 132)');
      $('.fw-pin').setAttribute('transform', 'translate(0 '+travel+') rotate('+(mode==='yaw'?yaw:0)+' 210 132)');
      $('.fw-pin-leader').setAttribute('d','M288 87L234 '+(119+travel));
      $('.fw-lockbar').setAttribute('transform','translate('+bar+' 0)');
      $('.fw-bar-leader').setAttribute('d','M303 212L'+(240+bar*.6)+' 190');
      $('.fw-trailer').setAttribute('transform','rotate('+yaw+' 210 132)');
      $('.fw-rocker').setAttribute('transform','rotate('+pitch+' 210 187)');
      function rotated(x,y) { const a=pitch*Math.PI/180;return [210+(x-210)*Math.cos(a)-(y-187)*Math.sin(a),187+(x-210)*Math.sin(a)+(y-187)*Math.cos(a)].join(' '); }
      $('.fw-side-plate').setAttribute('d','M36 65H82L'+rotated(116,99));
      $('.fw-side-jaw').setAttribute('d','M335 74H312L'+rotated(255,137));
      $('.fw-side-pin').setAttribute('d','M76 157L'+rotated(198,140));
      const roll = mode === 'roll' ? angle : 0;
      $('.fw-roll-assembly').setAttribute('transform', 'rotate('+roll+' 210 203)');
      function rolled(x,y) { const a=roll*Math.PI/180;return [210+(x-210)*Math.cos(a)-(y-203)*Math.sin(a),203+(x-210)*Math.sin(a)+(y-203)*Math.cos(a)].join(' '); }
      $('.fw-roll-plate').setAttribute('d','M20 43H77L'+rolled(100,83));
      $('.fw-roll-bearing').setAttribute('d','M313 57H348L'+rolled(291,156));
      $('.fw-roll-chassis').setAttribute('d','M320 272H340L'+rolled(300,211));
      $('.fw-status').textContent = mode==='yaw' ? 'Kingpin turns inside the closed jaw' : mode==='pitch' ? 'Fifth wheel and trailer tilt together' : mode==='roll' ? 'Both bearings restrict independent roll' : stage<.44 ? 'Kingpin enters the slot' : stage<.66 ? 'Jaw closes around the kingpin' : stage<.84 ? 'Locking bar slides behind the jaw' : 'Locked';
      input.value = mode === 'lock' ? Math.round(p*1000) : angle;
      $('.fw-angle').textContent = angle+'°';
    }
    function stop() { running=false; cancelAnimationFrame(frame); play.textContent=position>=1?'Replay':'Play'; }
    function tick(now) {
      if (!running || !root.isConnected) { stop(); return; }
      if (start===null) start=now-position*6000;
      position=clamp((now-start)/6000);render();
      if(position>=1) stop(); else frame=requestAnimationFrame(tick);
    }
    function run() { if(running || mode!=='lock')return;if(position>=1){position=0;render();}running=true;start=null;play.textContent='Pause';frame=requestAnimationFrame(tick); }
    function select(next) {
      stop(); mode=next;position=0;angle=0;start=null;
      modes.forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.mode===mode)));
      const locking=mode==='lock', limit=mode==='yaw'?35:mode==='pitch'?15:12;
      play.hidden=!locking;play.textContent='Play';
      $('.fw-angle-label').hidden=locking;$('.fw-angle').hidden=locking;
      const label=locking?'Locking sequence':mode==='roll'?'Chassis roll':mode==='yaw'?'Yaw angle':'Pitch angle';
      $('.fw-angle-label').textContent=label;
      input.setAttribute('aria-label',label);input.min=locking?0:-limit;input.max=locking?1000:limit;input.step=1;
      render();
      if(locking && !window.matchMedia('(prefers-reduced-motion: reduce)').matches) run();
    }
    modes.forEach(b=>b.addEventListener('click',()=>select(b.dataset.mode)));
    play.addEventListener('click',()=>running?stop():run());
    input.addEventListener('input',()=>{stop();if(mode==='lock')position=Number(input.value)/1000;else angle=Number(input.value);render();});
    select('lock');
  }
  (window.GuideWidgets = window.GuideWidgets || {})['fifth-wheel'] = make;
})();
