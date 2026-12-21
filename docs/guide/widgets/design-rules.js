// Quick access reference for guide writers. Reuse the working synchroniser.
(function () {
  'use strict';
  const sheet = document.createElement('link');
  sheet.rel = 'stylesheet';
  sheet.href = 'widgets/design-rules.css';
  document.head.append(sheet);

  function example(root) {
    root.innerHTML = `
      <div class="widget syn dr-demo"></div>
      <div class="dr-result">
        <button type="button" class="dr-copy" aria-live="polite">Copy rules</button>
        <textarea hidden readonly aria-label="Select and copy these rules"></textarea>
      </div>`;
    const demo = root.querySelector('.dr-demo');
    window.GuideWidgets.synchroniser(demo, controls => quickAccess(demo, controls));

    const copy = root.querySelector('.dr-copy');
    const manual = root.querySelector('textarea');
    let timer;
    copy.onclick = async () => {
      const rules = Array.from(document.querySelectorAll('#dr-rules li'), item => '- ' + item.textContent);
      manual.value = 'Carlito widget rules · Quick access (A)\n\n' + rules.join('\n');
      try {
        await navigator.clipboard.writeText(manual.value);
        manual.hidden = true;
        clearTimeout(timer);
        copy.textContent = 'Copied!';
        timer = setTimeout(() => { copy.textContent = 'Copy rules'; }, 2400);
      } catch (_) {
        manual.hidden = false;
        manual.focus();
        manual.select();
      }
    };
  }

  function quickAccess(root, {direction, camera, jump, follow, section, zoom, slider}) {
    const scene = root.querySelector('.syn-scene');
    const tools = root.querySelector('.syn-tools');
    const readout = root.querySelector('.syn-speed');
    const note = root.querySelector('.syn-note');
    const cutaway = section.parentElement;
    scene.id = 'dr-scene';
    scene.setAttribute('role','tabpanel');

    // The model keeps its original controls and change handlers off the page.
    function buttons(select, title, className) {
      const views = select === camera;
      const group = document.createElement('div');
      group.className = className;
      group.setAttribute('role', views ? 'tablist' : 'group');
      group.setAttribute('aria-label', title);
      for (const [i, option] of Array.from(select.options).entries()) {
        const button = document.createElement('button');
        button.type = 'button';
        button.textContent = option.text.replace(/^\d+\. /, '');
        if (views) {
          button.id = 'dr-camera-' + i;
          button.setAttribute('role', 'tab');
          button.setAttribute('aria-controls', scene.id);
        }
        button.onclick = () => {
          if (select !== jump && select.selectedIndex === i) return;
          select.selectedIndex = i;
          select.dispatchEvent(new Event('change'));
        };
        group.append(button);
      }
      group.onkeydown = event => {
        const n = group.children.length;
        const i = select.selectedIndex;
        const to = {ArrowLeft:(i+n-1)%n, ArrowRight:(i+1)%n, Home:0, End:n-1}[event.key];
        if (to === undefined) return;
        event.preventDefault();
        group.children[to].click();
        group.children[to].focus();
      };
      return group;
    }

    const tabs = buttons(camera, 'Camera view', 'dr-tabs');
    const shifts = buttons(direction, 'Shift direction', 'dr-buttons dr-direction');
    const stages = buttons(jump, 'Jump to stage', 'dr-buttons dr-stages');
    const meta = document.createElement('div');
    meta.className = 'dr-meta';
    meta.append(shifts, follow.parentElement, cutaway, readout);

    function track(row, title, input, output) {
      row.className = 'dr-track';
      const label = document.createElement('label');
      label.textContent = title;
      input.id = input === zoom ? 'dr-zoom' : 'dr-progress';
      label.htmlFor = input.id;
      output.htmlFor.add(input.id);
      output.setAttribute('aria-live', 'off');
      row.replaceChildren(label, input, output);
    }
    const progress = document.createElement('output');
    const timeline = document.createElement('div');
    track(timeline, 'Progress', slider, progress);
    track(tools, 'Zoom', zoom, tools.querySelector('output'));
    root.replaceChildren(tabs, scene, meta, timeline, tools, stages, note);

    function mark(group, select, attr) {
      Array.from(group.children).forEach((button, i) => {
        const selected = select.selectedIndex === i;
        button.setAttribute(attr, selected);
        button.tabIndex = selected ? 0 : -1;
      });
    }
    return function sync() {
      mark(tabs, camera, 'aria-selected');
      scene.setAttribute('aria-labelledby', tabs.children[camera.selectedIndex].id);
      mark(shifts, direction, 'aria-pressed');
      mark(stages, jump, 'aria-pressed');
      cutaway.hidden = tools.hidden;
      progress.value = Math.round(slider.valueAsNumber / Number(slider.max) * 100) + '%';
    };
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['design-rules'] = async root => {
    try {
      if (!window.GuideWidgets.synchroniser) await import('./synchroniser.js');
      if (root.isConnected) example(root);
    } catch (error) {
      root.textContent = 'The synchroniser could not load. ' + error.message;
    }
  };
})();
