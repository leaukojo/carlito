// Writer-only control study. Keep one synchroniser mounted while its controls change.
(function () {
  'use strict';
  const sheet = document.createElement('link');
  sheet.rel = 'stylesheet';
  sheet.href = 'widgets/design-rules.css';
  document.head.append(sheet);

  function editor(root) {
    root.innerHTML = `
      <div class="dr-toolbar">
        <div class="dr-presets" role="group" aria-label="Preview a layout">
          <button type="button" value="A">A · Quick access</button>
          <button type="button" value="B">B · Step by step</button>
        </div>
      </div>
      <div class="widget syn dr-demo"></div>
      <div class="dr-result">
        <span>When you’ve decided, tell the next agent <strong></strong> or paste the copied rules.</span>
        <button type="button" class="dr-copy" aria-live="polite"></button>
        <textarea hidden readonly aria-label="Select and copy these rules"></textarea>
      </div>`;

    const demo = root.querySelector('.dr-demo');
    const presets = root.querySelectorAll('.dr-presets button');
    const copy = root.querySelector('.dr-copy');
    const manual = root.querySelector('textarea');
    const answer = root.querySelector('.dr-result strong');
    let feedbackTimer;
    let panel;
    window.GuideWidgets.synchroniser(demo, controls => {
      panel = comparison(demo, controls);
      return panel.sync;
    });

    function preview(id) {
      clearTimeout(feedbackTimer);
      manual.hidden = true;
      for (const b of presets) b.setAttribute('aria-pressed', b.value === id);
      panel.apply(id);
      answer.textContent = '“I choose widget layout ' + id + '”';
      copy.textContent = 'Copy ' + id + ' rules';
    }
    for (const b of presets) b.onclick = () => preview(b.value);
    preview('A');

    // The checked-in lists also let a future writer resolve a one-letter reply.
    copy.onclick = async () => {
      const id = demo.dataset.layout;
      const rules = ['dr-rules-' + id, 'dr-rules-shared'].flatMap(key =>
        Array.from(document.getElementById(key).children, item => '- ' + item.textContent));
      manual.value = 'I choose Carlito widget layout ' + id + ' (synchroniser v1).\n\n' + rules.join('\n');
      try {
        await navigator.clipboard.writeText(manual.value);
        if (id !== demo.dataset.layout) return;
        manual.hidden = true;
        clearTimeout(feedbackTimer);
        copy.textContent = 'Copied ' + id + '!';
        feedbackTimer = setTimeout(() => { copy.textContent = 'Copy ' + id + ' rules'; }, 2400);
      } catch (_) {
        if (id !== demo.dataset.layout) return;
        manual.hidden = false;
        manual.focus();
        manual.select();
      }
    };
  }

  function comparison(root, controls) {
    const {direction, camera, speed, jump, follow, zoom, slider, play} = controls;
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
      const field = group('dr-field dr-' + id);
      const caption = document.createElement('span');
      caption.textContent = title;
      select.hidden = true;
      field.append(caption, select);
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
    const stepName = document.createElement('strong');
    const prev = button('Previous stage','‹',() => choose(jump,jump.selectedIndex-1));
    const next = button('Next stage','›',() => choose(jump,jump.selectedIndex+1));
    stages.append(prev, stepName, next);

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

    function apply(id) {
      root.dataset.layout = id;
      const direct = id === 'A';
      tabs.hidden = !direct;
      cameraBox.firstElementChild.hidden = camera.hidden = direct;
      if (direct) scene.setAttribute('role','tabpanel');
      else {
        scene.removeAttribute('role');
        scene.removeAttribute('aria-labelledby');
      }
      for (const b of root.querySelectorAll('.dr-track button')) b.hidden = direct;
      jump.hidden = stages.firstElementChild.hidden = !direct;
      prev.hidden = next.hidden = stepName.hidden = direct;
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
      }
      if (play.dataset.state !== play.textContent) play.dataset.state = play.textContent;
      const percent = slider.valueAsNumber / Number(slider.max) * 100;
      const value = percent.toFixed(root.dataset.layout === 'B' ? 1 : 0) + '%';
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
