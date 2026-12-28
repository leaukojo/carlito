// Each checklist placement owns a decision, even when several share a capture.
// Keep extra views (cone and ring, headwind) with the preceding placement.
function setupGalleryReview(article) {
  const groups = new Map();
  const figures = [];
  const choices = ['Unreviewed', 'Keep', 'Reject'];
  const pending = article.querySelector('#pending-illustrations');
  const markers = document.createTreeWalker(article, NodeFilter.SHOW_COMMENT);
  while (markers.nextNode()) {
    const marker = markers.currentNode;
    const match = marker.data.trim().match(/^Compared: (.+)$/);
    if (!match) continue;
    const heading = marker.previousElementSibling;
    if (!groups.has(heading)) groups.set(heading, []);
    // Chapter, source and variant stay stable across heading edits and reordering.
    const id = match[1].replace('.md ', '/').replaceAll('`', '')
      .replace(/ \(expand\)$/, '').toLowerCase().replace(/[^a-z0-9./]+/g, '-').replace(/-$/, '');
    const figure = {id, key: 'carlito.gallery.v1/' + id, status: choices[0], note: '', correction: ''};
    groups.get(heading).push(figure);
    figures.push(figure);
  }

  const intro = document.createElement('div');
  intro.innerHTML = `<p>Keep or reject each redesign. Record factual or mechanical corrections separately, even if you reject the design. Nothing here changes the repository.</p>
    <p role="status">Saved only in this browser. Copy your feedback to share it.</p>`;
  const bar = document.createElement('div');
  bar.className = 'review-bar';
  bar.innerHTML = `<select aria-label="Filter by decision"></select>
    <a href="#illustration-gallery/feedback">Feedback ↓</a>`;
  const filter = bar.querySelector('select');
  for (const status of ['All', ...choices]) filter.add(new Option(status, status));
  const empty = document.createElement('p');
  empty.className = 'review-empty';
  empty.setAttribute('role', 'status');
  const headings = [...groups.keys()];
  headings[0].before(intro, bar, empty);

  const report = document.createElement('div');
  report.className = 'review-report';
  report.innerHTML = `<h2 id="feedback">Feedback</h2>
    <p>Includes all figures, regardless of the filter. Corrections need a separate review.</p>
    <textarea readonly rows="10" aria-label="All feedback"></textarea>
    <button type="button">Copy feedback</button> <span role="status"></span>`;
  article.append(report);
  const output = report.querySelector('textarea');
  const message = report.querySelector('span');
  report.querySelector('button').onclick = async () => {
    try {
      await navigator.clipboard.writeText(output.value);
      message.textContent = 'Copied';
    } catch {
      output.focus();
      output.select();
      message.textContent = 'Use Copy on the selected text.';
    }
  };

  function storageWarning() {
    intro.querySelector('[role=status]').textContent = 'Browser storage unavailable. Copy feedback before leaving.';
  }

  function makeForm(figure) {
    try {
      const saved = JSON.parse(localStorage.getItem(figure.key));
      if (saved && choices.includes(saved.status)) {
        figure.status = saved.status;
        figure.note = String(saved.note || '');
        figure.correction = String(saved.correction || '');
      }
    } catch { storageWarning(); }
    const form = document.createElement('fieldset');
    figure.form = form;
    form.className = 'review-form';
    form.innerHTML = `<legend></legend><div class="review-choices"></div>
      <label>Design note (optional)<textarea rows="1"></textarea></label>
      <label>Correction for separate review (optional)<textarea rows="2"></textarea></label>`;
    form.querySelector('legend').textContent = figure.id;
    for (const status of choices) {
      const label = document.createElement('label');
      const radio = document.createElement('input');
      radio.type = 'radio';
      radio.name = figure.id;
      radio.value = status;
      radio.checked = status === figure.status;
      label.append(radio, status);
      form.querySelector('.review-choices').append(label);
    }
    const [note, correction] = form.querySelectorAll('textarea');
    note.value = figure.note;
    correction.value = figure.correction;
    form.oninput = () => {
      const status = form.querySelector(':checked').value;
      figure.status = status;
      figure.note = note.value;
      figure.correction = correction.value;
      try {
        localStorage.setItem(figure.key, JSON.stringify({status, note: note.value, correction: correction.value}));
      } catch { storageWarning(); }
      refresh();
    };
    return form;
  }

  headings.forEach((heading, index) => {
    const section = document.createElement('section');
    section.className = 'review-group';
    heading.before(section);
    const end = headings[index + 1] || pending;
    while (section.nextSibling && section.nextSibling !== end) section.append(section.nextSibling);
    for (const figure of groups.get(heading)) {
      figure.section = section;
      section.append(makeForm(figure));
    }
  });

  function refresh() {
    const lines = ['Carlito · Illustration decisions'];
    const corrections = [];
    const counts = {All: figures.length, Unreviewed: 0, Keep: 0, Reject: 0};
    for (const group of groups.values()) {
      for (const figure of group) {
        const {id, status, note, correction} = figure;
        counts[status]++;
        figure.form.hidden = filter.value !== 'All' && status !== filter.value;
        lines.push(id + ' — ' + status + (note.trim() ? ' · ' + note.trim() : ''));
        const evidence = figure.section.querySelector('.review-correction');
        if (evidence) corrections.push(id + ' — ' + evidence.textContent);
        if (correction.trim()) corrections.push(id + ' — ' + correction.trim());
      }
      group[0].section.hidden = group.every(figure => figure.form.hidden);
    }
    for (const option of filter.options) option.textContent = option.value + ' (' + counts[option.value] + ')';
    empty.hidden = counts[filter.value] > 0;
    empty.textContent = empty.hidden ? '' : 'No matching figures. Choose another filter.';
    output.value = [...lines, '', 'Separate factual and mechanical review', ...corrections].join('\n');
    message.textContent = '';
  }
  filter.onchange = () => {
    refresh();
    // A phone reviewer may change the filter from the very end of the gallery.
    const first = article.querySelector('.review-group:not([hidden])');
    (first ? first.firstElementChild : empty).scrollIntoView();
  };
  refresh();
}
