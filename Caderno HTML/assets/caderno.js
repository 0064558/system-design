const search = document.querySelector('#note-search');

if (search) {
  const normalize = (text) => text.toLocaleLowerCase('pt-BR').normalize('NFD').replace(/\p{Diacritic}/gu, '');
  const groups = Array.from(document.querySelectorAll('[data-note-group]'), (group) => ({
    group,
    notes: Array.from(group.querySelectorAll('.topic'), (note) => ({ note, text: normalize(note.textContent) })),
  }));
  const empty = document.querySelector('#no-notes');

  search.addEventListener('input', () => {
    const words = normalize(search.value.trim()).split(/\s+/);
    for (const { group, notes } of groups) {
      for (const { note, text } of notes) {
        note.hidden = !words.every((word) => text.includes(word));
      }
      group.hidden = notes.every(({ note }) => note.hidden);
    }
    empty.hidden = groups.some(({ group }) => !group.hidden);
  });

  function showTarget() {
    const id = window.location.hash.slice(1);
    const target = document.getElementById(id);
    if (!(target instanceof HTMLDetailsElement)) return;

    if (target.hidden) {
      search.value = '';
      search.dispatchEvent(new Event('input'));
    }
    target.open = true;
    target.scrollIntoView();
    for (const link of document.querySelectorAll('.side a')) {
      if (link.hash === `#${id}`) link.setAttribute('aria-current', 'location');
      else link.removeAttribute('aria-current');
    }
  }

  window.addEventListener('hashchange', showTarget);
  if (window.location.hash) showTarget();
}

for (const form of document.querySelectorAll('.exercise-form')) {
  const output = form.querySelector('.feedback');
  form.addEventListener('submit', (event) => {
    event.preventDefault();
    const selected = form.querySelector('input:checked');
    if (!selected) return;
    const correct = selected.value === form.dataset.correct;
    output.dataset.result = correct ? 'correct' : 'retry';
    output.textContent = `${correct ? 'Correto.' : 'Tente novamente.'} ${selected.dataset.feedback}`;
  });
  form.addEventListener('change', () => {
    output.textContent = '';
    delete output.dataset.result;
  });
}

const dialog = document.querySelector('.diagram-view');
if (dialog) {
  const largeImage = dialog.querySelector('img');
  for (const button of document.querySelectorAll('.diagram-open')) {
    button.addEventListener('click', () => {
      const image = button.querySelector('img');
      largeImage.src = image.src;
      largeImage.alt = image.alt;
      dialog.showModal();
    });
  }
}
