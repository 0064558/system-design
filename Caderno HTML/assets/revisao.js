function readReviewState(key) {
  try {
    return JSON.parse(localStorage.getItem(key)) ?? {};
  } catch {
    return {};
  }
}

function saveReviewState(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value));
    return true;
  } catch {
    return false;
  }
}

function startDeck(deck) {
  const storageKey = deck.dataset.deck;
  const marks = new Map(Object.entries(readReviewState(storageKey)));
  const groups = [...deck.querySelectorAll('.card-group')];
  const cards = groups.flatMap((group) => [...group.querySelectorAll('.flashcard')]);
  const topic = deck.querySelector('[data-deck-topic]');
  const status = deck.querySelector('[data-deck-status]');
  const counter = deck.querySelector('[data-deck-count]');
  const progress = deck.querySelector('[data-deck-progress]');
  const empty = deck.querySelector('[data-deck-empty]');
  const message = deck.querySelector('[data-deck-message]');
  const previous = deck.querySelector('[data-deck-prev]');
  const next = deck.querySelector('[data-deck-next]');
  const markButtons = [...deck.querySelectorAll('[data-mark]')];
  let index = 0;
  let active;
  let visible = [];

  for (const group of groups) topic.add(new Option(group.dataset.topic, group.dataset.topic));
  deck.classList.add('is-interactive');
  deck.querySelector('[data-deck-controls]').hidden = false;
  deck.querySelector('[data-deck-actions]').hidden = false;

  function updateMarkButtons() {
    const mark = active && marks.get(active.dataset.key);
    for (const button of markButtons) {
      button.disabled = !active?.open;
      button.setAttribute('aria-pressed', String(mark === button.dataset.mark));
    }
  }

  function render() {
    const inTopic = cards.filter((card) => !topic.value || card.parentElement.dataset.topic === topic.value);
    visible = inTopic.filter((card) => {
      const mark = marks.get(card.dataset.key);
      return status.value === 'all' || status.value === (mark ?? 'new');
    });

    index = Math.max(0, Math.min(index, visible.length - 1));
    const current = visible[index];
    if (active && active !== current) active.open = false;
    active = current;
    for (const card of cards) card.hidden = card !== active;
    for (const group of groups) group.hidden = group !== active?.parentElement;

    const known = inTopic.filter((card) => marks.get(card.dataset.key) === 'known').length;
    progress.max = inTopic.length || 1;
    progress.value = known;
    const position = active ? `Cartão ${index + 1} de ${visible.length}` : '0 cartões neste filtro';
    counter.textContent = `${position} · ${known}/${inTopic.length} lembrados no assunto`;
    empty.hidden = Boolean(active);
    empty.textContent = 'Nenhum cartão neste filtro. Escolha outro assunto ou status.';
    previous.disabled = index === 0;
    next.disabled = index >= visible.length - 1;
    updateMarkButtons();
  }

  function move(offset) {
    if (!visible[index + offset]) return;
    index += offset;
    message.textContent = '';
    render();
    active.querySelector('summary').focus();
  }

  previous.addEventListener('click', () => move(-1));
  next.addEventListener('click', () => move(1));
  deck.addEventListener('keydown', (event) => {
    if (event.target !== active?.querySelector('summary') || event.altKey || event.ctrlKey || event.metaKey) return;
    if (event.key === 'ArrowLeft' || event.key === 'ArrowRight') {
      event.preventDefault();
      move(event.key === 'ArrowLeft' ? -1 : 1);
    }
  });
  for (const filter of [topic, status]) {
    filter.addEventListener('change', () => {
      index = 0;
      if (active) active.open = false;
      message.textContent = '';
      render();
    });
  }
  for (const card of cards) card.addEventListener('toggle', updateMarkButtons);
  for (const button of markButtons) {
    button.addEventListener('click', () => {
      if (!active?.open) return;
      const marked = active;
      const mark = button.dataset.mark;
      marks.set(active.dataset.key, mark);
      const saved = saveReviewState(storageKey, Object.fromEntries(marks));
      message.textContent = `${mark === 'known' ? 'Cartão marcado como lembrado.' : 'Cartão separado para rever.'}${saved ? '' : ' Marcação disponível nesta sessão.'}`;
      render();
      if (active !== marked) (active?.querySelector('summary') ?? status).focus({ preventScroll: true });
    });
  }
  render();
}

function startReviewQuiz(form) {
  const storageKey = form.dataset.reviewQuiz;
  const restored = readReviewState(storageKey);
  const steps = [...form.querySelectorAll('.quiz-step')];
  const questions = [...form.querySelectorAll('.quiz-question')];
  const objective = questions.filter((question) => question.dataset.correct);
  const hasPracticalQuestions = objective.length < questions.length;
  const count = form.querySelector('[data-quiz-count]');
  const progress = form.querySelector('[data-quiz-progress]');
  const result = form.querySelector('[data-quiz-result]');
  const message = form.querySelector('[data-quiz-message]');
  const previous = form.querySelector('[data-quiz-prev]');
  const next = form.querySelector('[data-quiz-next]');
  const submit = form.querySelector('[data-quiz-submit]');
  const edit = form.querySelector('[data-quiz-edit]');
  const copy = form.querySelector('[data-quiz-copy]');
  const exportBox = form.querySelector('[data-quiz-export]');
  const exportText = exportBox.querySelector('textarea');
  let current = questions.findIndex((question) => question.dataset.key === restored.current);
  if (current < 0) current = 0;

  function getAnswer(question) {
    return question.querySelector('input:checked')?.value ?? question.querySelector('textarea')?.value ?? '';
  }

  for (const question of questions) {
    const value = restored.answers?.[question.dataset.key];
    if (typeof value !== 'string') continue;
    const writing = question.querySelector('textarea');
    if (writing) writing.value = value;
    else for (const option of question.querySelectorAll('input')) option.checked = option.value === value;
  }

  const isAnswered = (question) => Boolean(getAnswer(question).trim());
  let submitted = Boolean(restored.submitted) && questions.every(isAnswered);
  copy.hidden = !hasPracticalQuestions;
  form.querySelector('[data-quiz-controls]').hidden = false;
  form.querySelector('[data-quiz-actions]').hidden = false;

  function saveQuiz() {
    const answers = Object.fromEntries(questions.map((question) => [question.dataset.key, getAnswer(question)]));
    return saveReviewState(storageKey, { submitted, current: questions[current].dataset.key, answers });
  }

  function refresh() {
    progress.value = questions.filter(isAnswered).length;
    count.textContent = `${progress.value} de ${questions.length} respondidas`;
    copy.disabled = progress.value === 0;
    questions.forEach((question, index) => {
      const step = steps[index];
      question.hidden = index !== current;
      question.disabled = submitted;
      step.toggleAttribute('data-answered', isAnswered(question));
      step.setAttribute('aria-label', `Questão ${question.dataset.number}${isAnswered(question) ? ', respondida' : ''}`);
      if (index === current) step.setAttribute('aria-current', 'step');
      else step.removeAttribute('aria-current');
    });
    previous.disabled = current === 0;
    next.disabled = current === questions.length - 1;
    submit.hidden = submitted;
    edit.hidden = !submitted;
    result.hidden = !submitted;
  }

  function grade() {
    let points = 0;
    for (const question of objective) {
      const answer = getAnswer(question);
      const correct = question.dataset.correct;
      const feedback = question.querySelector('.quiz-feedback');
      if (answer === correct) points += 1;
      feedback.hidden = !submitted;
      feedback.textContent = submitted
        ? `${answer === correct ? 'Correto.' : `Resposta correta: ${correct}.`} ${question.dataset.explanation}`
        : '';
      feedback.dataset.result = answer === correct ? 'correct' : 'retry';
      for (const option of question.querySelectorAll('input')) {
        const choice = option.closest('label');
        delete choice.dataset.evaluation;
        if (submitted && option.value === correct) choice.dataset.evaluation = 'correct';
        else if (submitted && option.value === answer) choice.dataset.evaluation = 'incorrect';
      }
    }
    const scoreSuffix = hasPracticalQuestions
      ? ' nas objetivas. Copie suas respostas para corrigir as questões práticas no chat.'
      : '.';
    result.textContent = submitted ? `${points} de ${objective.length} pontos${scoreSuffix}` : '';
  }

  function goTo(index, scroll = false) {
    current = index;
    message.textContent = '';
    refresh();
    saveQuiz();
    questions[index].querySelector('legend').focus({ preventScroll: !scroll });
  }

  previous.addEventListener('click', () => goTo(current - 1, true));
  next.addEventListener('click', () => goTo(current + 1, true));
  steps.forEach((step, index) => step.addEventListener('click', () => goTo(index)));
  form.addEventListener('input', (event) => {
    if (!event.target.closest('.quiz-question')) return;
    exportBox.hidden = true;
    refresh();
    message.textContent = saveQuiz() ? '' : 'Respostas disponíveis nesta sessão.';
  });

  form.addEventListener('submit', (event) => {
    event.preventDefault();
    if (submitted) return;
    const missing = questions.findIndex((question) => !isAnswered(question));
    if (missing >= 0) {
      goTo(missing, true);
      message.textContent = `Responda à questão ${questions[missing].dataset.number} para continuar a entrega.`;
      return;
    }

    submitted = true;
    goTo(0);
    grade();
    result.focus();
  });

  edit.addEventListener('click', () => {
    submitted = false;
    goTo(current);
    grade();
  });

  copy.addEventListener('click', async () => {
    const answers = questions.filter(isAnswered).map((question) => `${question.dataset.number}. ${getAnswer(question).trim()}`);
    const text = `Minhas respostas — Quiz de Bancos de Dados\n\n${answers.join('\n\n')}`;
    try {
      await navigator.clipboard.writeText(text);
      exportBox.hidden = true;
      message.textContent = 'Respostas copiadas. Cole no chat para receber a correção.';
    } catch {
      exportText.value = text;
      exportBox.hidden = false;
      exportText.select();
      message.textContent = 'O texto está selecionado. Use a opção de copiar do seu dispositivo.';
    }
  });

  refresh();
  grade();
}

for (const deck of document.querySelectorAll('[data-deck]')) startDeck(deck);
for (const quiz of document.querySelectorAll('[data-review-quiz]')) startReviewQuiz(quiz);
