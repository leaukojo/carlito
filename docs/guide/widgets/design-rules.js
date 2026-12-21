// Writer-only control study. Keep one synchroniser mounted while its controls change.
(function () {
  'use strict';
  const sheet = document.createElement('link');
  sheet.rel = 'stylesheet';
  sheet.href = 'widgets/design-rules.css';
  document.head.append(sheet);

  const key = 'carlito-guide-design-rules-v1';
  // Labels, editor choices and the corresponding hand-off text.
  const options = {
    view: ['Views', {
      line: ['Underlined tabs', 'Use underlined tabs above the drawing. Mark the active view with a thick bottom edge.'],
      raised: ['Raised tabs', 'Join the active tab to the drawing and give it a contrasting top edge.'],
      menu: ['Dropdown', 'Use a labelled View dropdown above the drawing. Keep the current view visible.']
    }],
    one: ['One of 2–4 options', {
      joined: ['Joined buttons', 'Show joined buttons in one row. Use radio inputs and mark the selection with a fill and a tick.'],
      radio: ['Radio buttons', 'Show labelled radio buttons together under one group label.'],
      menu: ['Dropdown', 'Use a labelled dropdown for a single choice, even for two options.']
    }],
    toggle: ['On or off', {
      check: ['Checkbox', 'Give each independent setting a checkbox with a clickable label.'],
      switch: ['Switch', 'Use a labelled switch for each independent setting. Apply changes immediately.']
    }],
    range: ['Quantities', {
      track: ['Slider', 'Use a full-width slider with a visible value and unit.'],
      fine: ['Slider with − / +', 'Flank the slider with decrease and increase buttons for fine adjustments. Show the value and unit.']
    }],
    stage: ['Sequence position', {
      steps: ['Numbered steps', 'Show numbered steps in order and name the current step. Give each number a full accessible label.'],
      menu: ['Dropdown', 'Use a labelled stage dropdown listing every step in order.'],
      arrows: ['Previous / next', 'Put previous and next buttons either side of the current step number and name. Disable them at the ends.']
    }],
    action: ['Actions', {
      symbol: ['Icon and verb', 'Use an icon beside a short verb for actions. Keep the visible label.'],
      text: ['Verb only', 'Label action buttons with a short verb.']
    }]
  };
  const layouts = {
    Direct: {view:'line', one:'joined', toggle:'check', range:'track', stage:'steps', action:'symbol'},
    Compact: {view:'menu', one:'menu', toggle:'check', range:'track', stage:'menu', action:'text'},
    Precision: {view:'raised', one:'radio', toggle:'switch', range:'fine', stage:'arrows', action:'symbol'}
  };

  function editor(root) {
    const fields = Object.keys(options);
    const choices = {...layouts.Direct};
    let mix;
    const valid = config => fields.every(k => Object.hasOwn(options[k][1], config?.[k]));
    try {
      const saved = JSON.parse(localStorage.getItem(key));
      if (valid(saved?.choices)) Object.assign(choices, saved.choices);
      if (valid(saved?.mix)) mix = saved.mix;
    } catch (_) { /* Keep the defaults when storage is unavailable. */ }

    root.innerHTML = `
      <div class="dr-toolbar">
        <div class="dr-presets" role="group" aria-label="Try a layout">
          ${Object.keys(layouts).map(name => `<button type="button">${name}</button>`).join('')}
          <button type="button" disabled>My mix</button>
        </div>
        <button type="button" class="dr-edit" aria-expanded="false" aria-controls="dr-settings">Customise</button>
        <button type="button" class="dr-copy" aria-live="polite">Copy rules</button>
      </div>
      <div id="dr-settings" hidden>
        ${fields.map(k => `<label>${options[k][0]}<select data-choice="${k}">
          ${Object.entries(options[k][1]).map(([id,[label]]) => `<option value="${id}">${label}</option>`).join('')}
        </select></label>`).join('')}
      </div>
      <div class="dr-status" role="status"></div>
      <div class="widget syn dr-demo"></div>
      <div class="dr-result">
        <strong>Your control rules</strong><button type="button" class="dr-copy" aria-live="polite">Copy rules</button>
        <ul></ul>
        <textarea hidden readonly aria-label="Select and copy these rules"></textarea>
      </div>`;

    const demo = root.querySelector('.dr-demo');
    const settings = root.querySelector('#dr-settings');
    const edit = root.querySelector('.dr-edit');
    const status = root.querySelector('.dr-status');
    const list = root.querySelector('.dr-result ul');
    const manual = root.querySelector('textarea');
    const presets = root.querySelectorAll('.dr-presets button');
    const restore = root.querySelector('.dr-presets button:last-child');
    let apply;

    const copyButtons = root.querySelectorAll('.dr-copy');
    let feedbackTimer;
    function resetFeedback() {
      clearTimeout(feedbackTimer);
      for (const b of copyButtons) b.textContent = 'Copy rules';
    }

    function refresh() {
      resetFeedback();
      for (const select of settings.querySelectorAll('select')) select.value = choices[select.dataset.choice];
      const active = Object.keys(layouts).find(name => fields.every(k => layouts[name][k] === choices[k]));
      if (!active) mix = {...choices};
      restore.disabled = !mix;
      for (const b of presets) b.setAttribute('aria-pressed', b.textContent === (active || 'My mix'));
      const rules = fields.map(k => options[k][0] + ' — ' + options[k][1][choices[k]][1]);
      rules.push(
        'Keep the same order across widgets. Put views above the drawing, then playback, labelled settings and results below it. Preserve progress across views.',
        'Use a labelled dropdown for five or more options in a single-choice list, or when option names are long.',
        'Keep Play, Pause and Replay in one fixed position. Reserve room for the widest value and longest routine message so controls and widget height stay steady.',
        'Use buttons for actions and links for navigation. Keep How it works and Model limits in separate labelled disclosures.',
        'Allow a height change only when moving to a substantially different view makes the content easier to use.',
        'Use visible labels, units and keyboard focus. Make selection clear without relying on colour. Check both themes and phone widths. Aim for 44 px touch targets.'
      );
      list.innerHTML = rules.map(rule => `<li>${rule}</li>`).join('');
      manual.value = 'Carlito widget design rules\n\n' + rules.map(rule => '- ' + rule).join('\n');
      manual.hidden = true;
      let saved = 'Saved in this browser';
      try { localStorage.setItem(key, JSON.stringify({choices, mix})); }
      catch (_) { saved = 'Storage unavailable. Copy to keep your choices'; }
      status.textContent = (active || 'My mix') + ' · ' + saved;
      apply();
    }

    edit.onclick = () => {
      settings.hidden = !settings.hidden;
      edit.setAttribute('aria-expanded', !settings.hidden);
      if (!settings.hidden && settings.getBoundingClientRect().top < edit.getBoundingClientRect().bottom) {
        root.scrollIntoView({block:'start'});
      }
    };
    for (const b of presets) b.onclick = () => {
      Object.assign(choices, b === restore ? mix : layouts[b.textContent]);
      refresh();
    };
    settings.onchange = e => {
      choices[e.target.dataset.choice] = e.target.value;
      refresh();
    };
    for (const b of copyButtons) b.onclick = async () => {
      try {
        await navigator.clipboard.writeText(manual.value);
        manual.hidden = true;
        resetFeedback();
        for (const btn of copyButtons) btn.textContent = 'Copied!';
        feedbackTimer = setTimeout(resetFeedback, 2400);
      } catch (_) {
        manual.hidden = false;
        manual.focus();
        manual.select();
        status.textContent = 'Use Copy on the selected text below.';
      }
    };

    window.GuideWidgets.synchroniser(demo, controls => {
      const panel = comparison(demo, controls, choices);
      apply = panel.apply;
      return panel.sync;
    });
    refresh();
  }

  function comparison(root, controls, choices) {
    const {direction, camera, speed, jump, follow, section, zoom, slider, play} = controls;
    const find = selector => root.querySelector(selector);
    const scene = find('.syn-scene');
    const tools = find('.syn-tools');
    const hint = find('.syn-hint');
    const readout = find('.syn-speed');
    const note = find('.syn-note');
    const followLabel = follow.parentElement;

    // Keep the original form elements and handlers as the single source of
    // truth, including programmatic stage changes during playback and seeking.
    function choose(select, i) {
      if (select === camera && select.selectedIndex === i) return;
      select.selectedIndex = i;
      select.dispatchEvent(new Event('change'));
    }
    function group(cls, title) {
      const box = document.createElement('div');
      box.className = cls;
      if (title) {
        box.setAttribute('role','group');
        box.setAttribute('aria-label',title);
      }
      return box;
    }
    function button(label, text, click) {
      const b = document.createElement('button');
      b.type = 'button';
      b.setAttribute('aria-label',label);
      b.textContent = text;
      b.onclick = click;
      return b;
    }
    function alternatives(select, title, type) {
      const box = group('dr-field dr-' + type);
      const label = document.createElement('label');
      label.textContent = title;
      select.id = 'dr-' + type;
      label.htmlFor = select.id;
      box.append(label, select);
      return box;
    }
    const cameraBox = alternatives(camera, 'View', 'view');
    const tabs = group('dr-tabs');
    tabs.setAttribute('role','tablist');
    tabs.setAttribute('aria-label','Camera view');
    cameraBox.append(tabs);
    scene.id = 'dr-scene';
    for (const [i, option] of Array.from(camera.options).entries()) {
      const tab = button(option.text, option.text, () => choose(camera,i));
      tab.id = 'dr-camera-' + i;
      tab.setAttribute('role','tab');
      tab.setAttribute('aria-controls',scene.id);
      tabs.append(tab);
    }
    tabs.onkeydown = e => {
      const n = tabs.children.length;
      const i = camera.selectedIndex;
      const to = {ArrowLeft:(i+n-1)%n, ArrowRight:(i+1)%n, Home:0, End:n-1}[e.key];
      if (to === undefined) return;
      e.preventDefault();
      choose(camera,to);
      tabs.children[to].focus();
    };

    function single(select, title, id) {
      const field = alternatives(select,title,id);
      const radios = group('dr-radios',title);
      for (const [i,option] of Array.from(select.options).entries()) {
        const lab = document.createElement('label');
        const input = document.createElement('input');
        input.type = 'radio';
        input.name = 'dr-' + id;
        input.checked = i === select.selectedIndex;
        input.onchange = () => choose(select,i);
        const text = document.createElement('span');
        text.textContent = option.text;
        lab.append(input, text);
        radios.append(lab);
      }
      field.append(radios);
      return field;
    }
    const settings = group('dr-values');
    settings.append(single(direction,'Shift','direction'), single(speed,'Playback speed','rate'));

    const stages = alternatives(jump, 'Stage', 'stage');
    const numbered = group('dr-steps','Jump to stage');
    const stepName = document.createElement('strong');
    for (const [i,option] of Array.from(jump.options).entries()) {
      const b = button(option.text,String(i+1),() => choose(jump,i));
      b.title = option.text;
      numbered.append(b);
    }
    const prev = button('Previous stage','‹',() => choose(jump,jump.selectedIndex-1));
    const next = button('Next stage','›',() => choose(jump,jump.selectedIndex+1));
    stages.append(prev, stepName, next, numbered);

    function track(input) {
      const row = group('dr-track');
      function adjust(up) {
        if (up) input.stepUp();
        else input.stepDown();
        input.dispatchEvent(new Event('input'));
      }
      const name = input === zoom ? 'zoom' : 'shift progress';
      row.append(button('Decrease '+name,'−',() => adjust(false)), input,
        button('Increase '+name,'+',() => adjust(true)));
      return row;
    }
    const playback = group('dr-playback');
    const progress = document.createElement('output');
    slider.id = 'dr-progress';
    progress.htmlFor.add(slider.id);
    progress.setAttribute('aria-live','off');
    playback.append(play,track(slider),progress);
    const zoomLabel = zoom.parentElement;
    zoom.id = 'dr-zoom';
    zoomLabel.htmlFor = zoom.id;
    zoomLabel.after(track(zoom));
    const meta = group('dr-meta');
    meta.append(readout,followLabel,tools);
    root.replaceChildren(cameraBox, scene, meta, playback, stages, settings, note, hint);

    function apply() {
      Object.assign(root.dataset, choices);
      const useTabs = choices.view !== 'menu';
      tabs.hidden = !useTabs;
      cameraBox.firstElementChild.hidden = camera.hidden = useTabs;
      if (useTabs) scene.setAttribute('role','tabpanel');
      else {
        scene.removeAttribute('role');
        scene.removeAttribute('aria-labelledby');
      }
      for (const select of [direction,speed]) {
        select.hidden = choices.one !== 'menu';
        select.nextElementSibling.hidden = !select.hidden;
        select.nextElementSibling.querySelectorAll('input').forEach((radio,i) => {
          radio.checked = i === select.selectedIndex;
        });
        const label = select.previousElementSibling;
        if (select.hidden) label.removeAttribute('for');
        else label.htmlFor = select.id;
      }
      for (const input of [follow,section]) {
        if (choices.toggle === 'switch') input.setAttribute('role','switch');
        else input.removeAttribute('role');
      }
      for (const b of root.querySelectorAll('.dr-track button')) b.hidden = choices.range !== 'fine';
      jump.hidden = stages.firstElementChild.hidden = choices.stage !== 'menu';
      numbered.hidden = choices.stage !== 'steps';
      prev.hidden = next.hidden = choices.stage !== 'arrows';
      stepName.hidden = !jump.hidden;
      sync();
    }
    function sync() {
      if (!tabs.hidden && scene.getAttribute('aria-labelledby') !== tabs.children[camera.selectedIndex].id) {
        for (const [i,tab] of Array.from(tabs.children).entries()) {
          const selected = camera.selectedIndex === i;
          tab.tabIndex = selected ? 0 : -1;
          tab.setAttribute('aria-selected',selected);
          if (selected) scene.setAttribute('aria-labelledby', tab.id);
        }
      }
      const index = jump.selectedIndex;
      const name = jump.options[index].text;
      if (stepName.textContent !== name) {
        stepName.textContent = name;
        prev.disabled = index === 0;
        next.disabled = index === jump.options.length-1;
        for (const [i,b] of Array.from(numbered.children).entries()) {
          if (i === index) b.setAttribute('aria-current','step');
          else b.removeAttribute('aria-current');
        }
      }
      if (play.dataset.state !== play.textContent) play.dataset.state = play.textContent;
      const percent = slider.valueAsNumber / Number(slider.max) * 100;
      const value = percent.toFixed(choices.range === 'fine' ? 1 : 0) + '%';
      if (progress.value !== value) progress.value = value;
    }
    return {apply, sync};
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['design-rules'] = async root => {
    try {
      if (!window.GuideWidgets.synchroniser) await import('./synchroniser.js');
      if (root.isConnected) editor(root);
    } catch (error) {
      root.textContent = 'The control comparison could not load. ' + error.message;
    }
  };
})();
