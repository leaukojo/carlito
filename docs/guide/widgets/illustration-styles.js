// A comparison page and a single shared sample chapter, both loaded on demand.
// #braking-study/<style> opens a particular edition. Keep the reader, live
// widgets and the vehicle models independent of the archived comparisons.
(function () {
  'use strict';
  const sheet = document.createElement('link');
  sheet.rel = 'stylesheet';
  sheet.href = 'widgets/illustration-styles.css';
  document.head.append(sheet);

  const art = import('./braking-art.mjs');
  const defaults = { disc: 100, angle: 36, curve: 12, photo: 'Caliper' };

  function swatches(s) {
    return `<span class="is-inks" aria-hidden="true">${[s.bg,s.ink,s.edge,s.hot].map(c =>
      `<i style="background:${c}"></i>`).join('')}</span>`;
  }

  function photo(s, target, locator) {
    return `<div class="is-photo" style="background:${s.bg}">
      <div style="border-color:${s.edge}"><img src="img/brake-disc-caliper.jpg" width="1200" height="900"
      alt="The disc sits on the hub. The caliper wraps around its left edge.">
      ${locator(s, target)}</div></div>`;
  }

  let comparison = 'disc';
  function gallery(root, { styles, views, drawing, locator }) {
    root.innerHTML = `<label class="is-bar">Compare
      <select>${Object.entries(views).map(([key,[label]]) => `<option value="${key}">${label}</option>`).join('')}</select>
      <span>10 styles</span></label>
      <small hidden>Photo by Riley, <a href="https://creativecommons.org/licenses/by/2.0/">CC BY 2.0</a>, <a href="https://commons.wikimedia.org/wiki/File:Alarm_bells!_(25681917701).jpg">Wikimedia Commons</a>. SVG locator added.</small>
      <div class="is-grid"></div>`;
    const select = root.querySelector('select');
    select.value = comparison;
    function compare() {
      const key = select.value;
      comparison = key;
      root.querySelector('small').hidden = key !== 'photo';
      root.querySelector('.is-grid').innerHTML = styles.map(s => {
        const image = key === 'photo' ? photo(s, defaults.photo, locator) :
          drawing(s, key, defaults[key], 'is-'+s.id);
        return `<a class="is-card" href="#braking-study/${s.id}">
          ${image}<div><strong><span>${s.number}</span> ${s.name}</strong>${swatches(s)}</div>
          <small>${s.idea}</small></a>`;
      }).join('');
    }
    select.addEventListener('change', compare);
    compare();
  }

  function save(svg, name) {
    const file = new Blob([new XMLSerializer().serializeToString(svg)], { type: 'image/svg+xml' });
    const a = document.createElement('a');
    a.download = name + '.svg';
    a.href = URL.createObjectURL(file);
    a.click();
    setTimeout(() => URL.revokeObjectURL(a.href), 1000);
  }

  // Use the same drawing, controls and SVG export in the reference and the study.
  function mountPanels(panels, current, { views, drawing, locator, force }) {
    const values = { ...defaults };
    const captions = {
      car: 'The longer arrow shows the larger load on the front axle.',
      pipes: 'For clarity, this drawing combines the two safety circuits.',
      disc: 'The coloured linings face the disc. The caliper is hidden.',
      section: 'Left, released with the gaps exaggerated. Right, both pads press against the disc.',
      curve: 'Read braking slip along the bottom and force as a share of its peak up the side.',
      turn: 'The dashed line follows the intended bend. With the front wheels locked, the car runs straight on.'
    };
    function draw(panel) {
      const key = panel.dataset.study, s = current();
      const canvas = panel.querySelector('.is-art');
      const output = panel.querySelector(`output[for=is-${key}]`);
      if (key === 'photo') {
        canvas.innerHTML = photo(s, values.photo, locator);
        panel.querySelectorAll('button').forEach(b => b.setAttribute('aria-pressed', b.textContent === values.photo));
        return;
      }
      canvas.innerHTML = drawing(s, key, values[key], 'is-'+key, values.angle);
      if (key === 'curve') output.value = `${values.curve}% slip · ${Math.round(force(values.curve))}% force`;
      if (key === 'disc') {
        output.value = values.disc + '%';
        panel.querySelector('output[for=is-angle]').value = values.angle + '°';
      }
    }

    for (const panel of panels) {
      const key = panel.dataset.study;
      let controls = '';
      if (key === 'photo') {
        controls = `<div class="is-control" role="group" aria-label="Locate a part">
          Find the ${['Caliper','Disc'].map(part => `<button type="button">${part}</button>`).join('')}</div>`;
      } else if (key in values) {
        controls = `<div class="is-control"><label for="is-${key}">${key === 'disc' ? 'Spread' : 'Slip'}</label>
          <output for="is-${key}"></output>
          <input type="range" min="0" max="100" id="is-${key}" value="${values[key]}"></div>`;
        if (key === 'disc') controls += `<div class="is-control"><label for="is-angle">Viewing angle</label>
          <output for="is-angle"></output>
          <input type="range" min="18" max="50" id="is-angle" value="${values.angle}"></div>`;
      }
      panel.innerHTML = `<div class="is-plate"><div class="is-art"></div>${controls}</div>` +
        (key === 'photo' ? '' : `<div class="is-caption">${captions[key]}
          <button type="button" aria-label="Save SVG · ${views[key][0]}">Save SVG</button></div>`);
      panel.addEventListener('input', e => {
        values[e.target.id.slice(3)] = e.target.valueAsNumber;
        draw(panel);
      });
      panel.querySelectorAll('button').forEach(b => b.addEventListener('click', () => {
        if (key === 'photo') {
          values.photo = b.textContent;
          draw(panel);
        } else save(panel.querySelector('svg'), current().id + '-' + key);
      }));
    }

    return () => panels.forEach(draw);
  }

  function reference(root, art) {
    const style = art.styles.find(s => s.id === 'line');
    root.className = 'is-reference';
    root.innerHTML = '<div data-study="disc"></div>';
    const render = mountPanels([root.firstElementChild], () => style, art);
    render();
  }

  function sample(root, art) {
    const { styles } = art;
    const article = root.closest('article');
    root.className = 'is-bar';
    root.innerHTML = `<a href="#illustration-styles">Styles</a>
      <button type="button" aria-label="Previous style">‹</button>
      <select aria-label="Illustration style">${styles.map(s =>
        `<option value="${s.id}">${s.number} · ${s.name}</option>`).join('')}</select>
      <button type="button" aria-label="Next style">›</button>`;
    const rules = document.createElement('details');
    rules.className = 'is-rules';
    root.after(rules);
    const select = root.querySelector('select');
    const [prev, next] = root.querySelectorAll('button');
    const panels = Array.from(article.querySelectorAll('[data-study]'));
    const current = () => styles[select.selectedIndex];

    const render = mountPanels(panels, current, art);

    // The guide scrolls to the top on a new, unknown anchor. A toolbar change
    // should keep the drawing under inspection and its controls in place.
    let restoreY;
    function switchTo(i) {
      restoreY = window.scrollY;
      location.hash = 'braking-study/' + styles[(i + styles.length) % styles.length].id;
    }
    prev.onclick = () => switchTo(select.selectedIndex - 1);
    next.onclick = () => switchTo(select.selectedIndex + 1);
    select.onchange = () => switchTo(select.selectedIndex);

    function show() {
      if (!root.isConnected || !/^#braking-study(\/|$)/.test(location.hash)) {
        window.removeEventListener('hashchange', show);
        return;
      }
      const route = location.hash.split('/')[1];
      const s = styles.find(style => style.id === route) || current();
      select.value = s.id;
      document.title = s.name + ' · A stop in slow motion | Carlito Mechanics Guide';
      article.style.setProperty('--is-paper', s.bg);
      article.style.setProperty('--is-ink', s.ink);
      article.style.setProperty('--is-hot', s.hot);
      article.style.setProperty('--is-radius', ['signal','blueprint','print'].includes(s.id) ? '0' : '10px');
      rules.innerHTML = `<summary>Design rules · ${s.name} ${swatches(s)}</summary>
        <p>${s.rule}</p><p>${s.cost}</p>
        <small>${s.weight ? `${s.weight} unit outline at 640 units wide` : 'Solid shapes without outlines'} · paper, ink, face, side, accent</small>
        <div>${[s.bg,s.ink,s.face,s.edge,s.hot].map(c => `<code>${c}</code>`).join(' ')}</div>`;
      render();
      if (restoreY !== undefined) {
        window.scrollTo(0, restoreY);
        restoreY = undefined;
      }
    }
    window.addEventListener('hashchange', show);
    show();
  }

  window.GuideWidgets = window.GuideWidgets || {};
  window.GuideWidgets['illustration-styles'] = root => {
    art.then(module => {
      if (!root.isConnected) return;
      if (root.hasAttribute('data-reference')) reference(root, module);
      else if (root.hasAttribute('data-gallery')) gallery(root, module);
      else sample(root, module);
    }).catch(error => {
      root.textContent = 'The illustration samples could not load. ' + error.message;
    });
  };
})();
