#Requires -Version 7.0
$ErrorActionPreference = 'Stop'

$site = $PSScriptRoot
$workspace = Split-Path $site -Parent
$vault = (Get-Item -LiteralPath $workspace).Parent.Parent.FullName
$sqlNotesFolder = '2 - Bancos de Dados/SQL'
$queueNotesFolder = 'Queues (Filas)'
$lessons = Get-Content -LiteralPath (Join-Path $site 'lessons.json') -Raw -Encoding utf8 | ConvertFrom-Json
$utf8 = [System.Text.UTF8Encoding]::new($false)

function Escape-Html([string]$Value) {
    return [System.Net.WebUtility]::HtmlEncode($Value)
}

function Convert-Markdown([string]$Markdown) {
    return (ConvertFrom-Markdown -InputObject $Markdown).Html -replace '(?<=<h[1-6]) id="[^"]*"', ''
}

function Save-Html([string]$Name, [string]$Content) {
    $path = Join-Path $site $Name
    [void][System.IO.Directory]::CreateDirectory((Split-Path $path -Parent))
    [System.IO.File]::WriteAllText($path, $Content, $utf8)
}

$notes = @'
folder,file,id,title
1 - Introducao,1 - Introdução,introducao,Introdução ao System Design
2 - Bancos de Dados/SQL,1 - Introdução,modelos,SQL e NoSQL
2 - Bancos de Dados/SQL,2 - ACID,acid,ACID
2 - Bancos de Dados/SQL,3 - BASE,base,BASE
2 - Bancos de Dados/SQL,4 - Sharding e Partições Lógicas,sharding,Sharding e partições lógicas
2 - Bancos de Dados/SQL,5 - Teorema de CAPS,cap,Teorema CAP
2 - Bancos de Dados/SQL,6 - Otimização de Banco de Dados,otimizacao,Otimização de banco de dados
2 - Bancos de Dados/SQL,"7 - Reads, Writes e Bottlenecks",gargalos,Leituras e gargalos de escrita
2 - Bancos de Dados/SQL,8 - Locks Pessimistas e Otimistas,locks,Locks pessimistas e otimistas
2 - Bancos de Dados/SQL,9 - Federation,federacao,Federação e home region
2 - Bancos de Dados/NoSQL,1 - SQL vs NoSQL,nosql,SQL vs NoSQL e padrões de acesso
Queues (Filas),1 - Message Queue,fila-de-mensagens,Fila de mensagens
'@ | ConvertFrom-Csv

$reviewNotes = @'
folder,file,id
Queues (Filas),Flashcards - Filas de Mensagens,flashcards-filas
Queues (Filas),Quiz - Filas de Mensagens,quiz-filas
'@ | ConvertFrom-Csv
$noteLinks = $notes + $reviewNotes

function Read-Note([string]$Folder, [string]$Name) {
    return [System.IO.File]::ReadAllText((Join-Path $workspace "$Folder/$Name.md")).Replace("`r`n", "`n")
}

function Convert-NoteLink([string]$Folder, [string]$Target, [string]$Label) {
    $targetName = ($Target -replace '\.md$', '') -replace '^\./', ''
    $match = $noteLinks.Where({ "$($_.folder)/$($_.file)" -eq $targetName -or $targetName.EndsWith("/$($_.folder)/$($_.file)") }, 'First')
    if (-not $match) {
        $match = $noteLinks.Where({ $_.folder -eq $Folder -and $_.file -eq $targetName }, 'First')
    }
    if (-not $match) {
        $match = $noteLinks.Where({ $_.file -eq $targetName })
    }
    if ([string]::IsNullOrEmpty($Label)) {
        $Label = ($targetName -split '/')[-1]
    }
    $labelHtml = Escape-Html $Label
    if ($match.Count -eq 1) {
        return "<a href=`"#$($match[0].id)`">$labelHtml</a>"
    }
    Write-Warning "Nota fora do índice: $Target"
    return $labelHtml
}

function Convert-Diagram([string]$Name) {
    $path = Join-Path $vault $Name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Diagrama não encontrado: $Name" }
    $caption = Escape-Html ([System.IO.Path]::GetFileNameWithoutExtension($Name))
    $encoded = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($path))
    return @"
<figure class="diagram">
<button class="diagram-open" type="button" aria-label="Ampliar diagrama de $caption">
<img src="data:image/png;base64,$encoded" alt="$caption" loading="lazy">
</button>
<figcaption>$caption</figcaption>
</figure>
"@
}

$flow = @'
<div class="flow" role="img" aria-label="O cliente envia a requisição à API, que consulta o banco de dados.">
  <span class="origin" aria-hidden="true">Cliente</span><span class="arrow" aria-hidden="true">→</span>
  <span class="service" aria-hidden="true">API</span><span class="arrow" aria-hidden="true">→</span>
  <span class="store" aria-hidden="true">Banco</span>
</div>
'@

function Convert-Note([object]$Note) {
    $markdown = Read-Note $Note.folder $Note.file
    $markdown = $markdown -replace '(?m)\A\d{4}-\d\d-\d\d[^\n]*\n[\s\S]*?^---+[^\S\n]*\n', ''
    $markdown = $markdown -replace '(?m)^(#{1,4}) +\*+([^\n]+?)\*+[ \t]*$', '$1 $2'
    $markdown = $markdown -replace '(?m)^(?:---+[ \t]*\n\s*)?# Referências\s*\z', ''
    $markdown = $markdown -replace '(?m)^(#{1,5})(?= )', '$1##' -replace '(?m)^#{7}(?= )', '######'
    $markdown = $markdown -replace '==([^=\n]+)==', '<mark>$1</mark>'
    if ($Note.id -eq 'introducao') {
        $markdown = $markdown -replace '(?ms)^```mermaid\n.*?^```[ \t]*$', "<div class=`"note-flow`">`n$flow`n</div>"
    }
    $markdown = [regex]::Replace($markdown, '!\[\[([^\]\n]+\.png)\]\]', {
        param($item)
        Convert-Diagram $item.Groups[1].Value
    })
    $markdown = [regex]::Replace($markdown, '\[\[([^\]|\n]+)(?:\|([^\]\n]+))?\]\]', {
        param($item)
        Convert-NoteLink $Note.folder $item.Groups[1].Value $item.Groups[2].Value
    })
    $title = Escape-Html $Note.title
    return @"
<details class="topic" id="$($Note.id)">
  <summary>$title</summary>
  <div class="note-body">$(Convert-Markdown $markdown)</div>
</details>
"@
}

function Convert-Flashcards([string]$Folder, [string]$Name, [string]$StorageKey) {
    $markdown = Read-Note $Folder $Name
    $groups = foreach ($group in [regex]::Matches($markdown, '(?ms)^## ([^\n]+)\n(.*?)(?=^## |\z)')) {
        $topic = Escape-Html $group.Groups[1].Value
        $cards = foreach ($card in [regex]::Matches($group.Groups[2].Value, '(?m)^> \[!question\]- (.+)\n((?:>[^\n]*(?:\n|\z))+)')) {
            $prompt = (Convert-Markdown $card.Groups[1].Value).Trim() -replace '^<p>|</p>$', ''
            $answer = Convert-Markdown ($card.Groups[2].Value -replace '(?m)^> ?', '')
            $key = Escape-Html $card.Groups[1].Value
            @"
<details class="flashcard" data-key="$key">
  <summary><span class="card-prompt">$prompt</span><span class="card-reveal" aria-hidden="true"></span></summary>
  <div class="card-answer">$answer</div>
</details>
"@
        }
        $sources = foreach ($source in [regex]::Matches($group.Groups[2].Value, '\[\[([^\]|\n]+)(?:\|([^\]\n]+))?\]\]')) {
            Convert-NoteLink $Folder $source.Groups[1].Value $source.Groups[2].Value
        }
        "<section class=`"card-group`" data-topic=`"$topic`"><h3 class=`"card-topic`">$topic</h3>$($cards -join "`n")<p class=`"card-sources`">$($sources -join ' · ')</p></section>"
    }

    return @"
<div class="deck" data-deck="$StorageKey">
  <div class="study-bar" data-deck-controls hidden>
    <div class="study-meter"><output data-deck-count aria-live="polite"></output><progress data-deck-progress aria-label="Cartões lembrados" value="0" max="1"></progress></div>
    <div class="study-filters">
      <label>Assunto <select data-deck-topic><option value="">Todos</option></select></label>
      <label>Mostrar <select data-deck-status><option value="all">Todos os cartões</option><option value="review">Para rever</option><option value="new">Ainda sem marcação</option><option value="known">Lembrados</option></select></label>
    </div>
  </div>
  <div class="deck-stage">
    <p class="deck-empty" data-deck-empty hidden></p>
    $($groups -join "`n")
  </div>
  <div class="deck-actions" data-deck-actions hidden>
    <div class="study-actions">
      <button class="study-button" data-deck-prev type="button">← Anterior</button>
      <button class="study-button" data-deck-next type="button">Próximo →</button>
    </div>
    <div class="study-actions" aria-label="Como foi sua resposta?">
      <button class="study-button" data-mark="review" type="button" aria-pressed="false">Rever</button>
      <button class="study-button primary" data-mark="known" type="button" aria-pressed="false">Lembrei</button>
    </div>
  </div>
  <p class="study-status" data-deck-message role="status"></p>
</div>
"@
}

function Convert-Quiz([string]$Folder, [string]$Name, [string]$StorageKey, [hashtable]$Answers = @{}) {
    $quiz, $appendixTitle, $appendix = (Read-Note $Folder $Name) -split '(?m)^## (Correção da tentativa enviada|Gabarito)[ \t]*\n', 2
    $answerKey = @{}
    if ($appendixTitle -eq 'Gabarito') {
        foreach ($entry in [regex]::Matches($appendix, '(?m)^> - \*\*(\d+)-([A-D])\.\*\* (.+)$')) {
            $answerKey[$entry.Groups[1].Value] = @($entry.Groups[2].Value, $entry.Groups[3].Value)
        }
    }
    $questionBlocks = [regex]::Matches($quiz, '(?ms)^### (\d+)\. ([^\n]+)\n+(.*?)(?=^#{2,3} |\z)')
    $objectiveCount = 0
    $questions = foreach ($match in $questionBlocks) {
        $number = $match.Groups[1].Value
        $title = $match.Groups[2].Value
        $titleHtml = Escape-Html $title
        $body = $match.Groups[3].Value
        $options = [regex]::Matches($body, '(?m)^- ([A-D])\. (.+)$')
        $prompt = Convert-Markdown ($body -replace '(?m)^- [A-D]\. .+\n?', '')
        $key = Escape-Html "$number. $title"
        $type = 'Questão prática · 2 pontos'
        $fields = "<label class=`"quiz-writing`">Sua resposta<textarea name=`"question-$number`" rows=`"5`"></textarea></label>"
        $scoring = ''
        if ($options.Count) {
            $objectiveCount++
            $type = 'Múltipla escolha · 1 ponto'
            $rubric = $answerKey[$number] ?? $Answers[$title]
            $letters = foreach ($option in $options) { $option.Groups[1].Value }
            if (-not $rubric -or $rubric[0] -notin $letters) {
                throw "Questão objetiva sem gabarito válido: $title"
            }
            $explanation = Escape-Html $rubric[1]
            $scoring = " data-correct=`"$($rubric[0])`" data-explanation=`"$explanation`""
            $choices = foreach ($option in $options) {
                $letter = $option.Groups[1].Value
                $text = (Convert-Markdown $option.Groups[2].Value).Trim() -replace '^<p>|</p>$', ''
                "<label class=`"quiz-choice`"><input name=`"question-$number`" type=`"radio`" value=`"$letter`"><span class=`"choice-letter`">$letter</span><span>$text</span></label>"
            }
            $fields = '<div class="quiz-choices">' + ($choices -join "`n") + '</div>'
        }

        @"
<fieldset class="quiz-question" data-number="$number" data-key="$key"$scoring>
  <legend tabindex="-1"><span class="quiz-kind">$type</span><span>$number. $titleHtml</span></legend>
  <div class="quiz-prompt">$prompt</div>
  $fields
  <p class="quiz-feedback" hidden></p>
</fieldset>
"@
    }
    $steps = foreach ($match in $questionBlocks) {
        $number = $match.Groups[1].Value
        "<button class=`"quiz-step`" type=`"button`" aria-label=`"Questão $number`">$number</button>"
    }
    $correctionHtml = if ($appendixTitle -eq 'Correção da tentativa enviada') {
        @"
<details class="topic">
  <summary>Correção da tentativa enviada</summary>
  <div class="note-body">$(Convert-Markdown $appendix)</div>
</details>
"@
    }
    $practicalPoints = ($questionBlocks.Count - $objectiveCount) * 2
    $intro = if ($practicalPoints) {
        "Responda no seu ritmo. As objetivas valem $objectiveCount pontos e as práticas, $practicalPoints."
    } else {
        'Escolha uma alternativa por questão. Cada acerto vale 1 ponto.'
    }
    return @"
$correctionHtml
<form class="review-quiz" data-review-quiz="$StorageKey">
  <p class="quiz-intro">$intro</p>
  <div class="study-bar" data-quiz-controls hidden>
    <div class="study-meter"><output data-quiz-count aria-live="polite"></output><progress data-quiz-progress aria-label="Questões respondidas" value="0" max="$($questionBlocks.Count)"></progress></div>
    <nav class="quiz-steps" aria-label="Questões do quiz">$($steps -join "`n")</nav>
  </div>
  <p class="quiz-result" data-quiz-result role="status" tabindex="-1" hidden></p>
  $($questions -join "`n")
  <div class="quiz-actions" data-quiz-actions hidden>
    <div class="study-actions">
      <button type="button" class="study-button" data-quiz-prev>← Anterior</button>
      <button type="button" class="study-button" data-quiz-next>Próxima →</button>
    </div>
    <div class="study-actions">
      <button type="button" class="study-button" data-quiz-copy>Copiar para correção</button>
      <button type="submit" class="study-button primary" data-quiz-submit>Entregar quiz</button>
      <button type="button" class="study-button primary" data-quiz-edit hidden>Editar respostas</button>
    </div>
  </div>
  <p class="study-status" data-quiz-message role="status"></p>
  <label class="quiz-writing" data-quiz-export hidden>Respostas para copiar<textarea rows="8" readonly></textarea></label>
</form>
"@
}

function Convert-Lesson([object]$Lesson, [string]$IndexLink) {
    $question = Escape-Html $Lesson.question
    $concept = Escape-Html $Lesson.concept
    $title = Escape-Html $Lesson.sourceTitle
    $source = Escape-Html $Lesson.source
    $choices = foreach ($index in 0..($Lesson.answers.Count - 1)) {
        $option = Escape-Html $Lesson.answers[$index][0]
        $feedback = Escape-Html $Lesson.answers[$index][1]
        "<label class=`"choice`"><input name=`"answer`" type=`"radio`" value=`"$index`" data-feedback=`"$feedback`" required> $option</label>"
    }
    return @"
<div class="lesson-content">
  <p>$concept</p>
  <form class="exercise-form" data-correct="$($Lesson.correct)">
    <fieldset class="exercise">
      <legend>$question</legend>
      $($choices -join "`n")
      <button type="submit" class="button">Conferir resposta</button>
      <p class="feedback" role="status"></p>
    </fieldset>
  </form>
  <p class="lesson-links"><a href="$IndexLink#$($Lesson.note)">Abrir anotação</a><a href="$IndexLink#referencia">Referência rápida</a><a href="$source">$title</a></p>
  <p>Se quiser explorar outra resposta, leve a situação e sua justificativa ao chat.</p>
</div>
"@
}

function Page-Header([string]$IndexLink) {
    return @"
<a class="skip" href="#conteudo">Ir para o conteúdo</a>
<header class="masthead"><div class="frame">
  <a class="brand" href="$IndexLink#inicio"><strong aria-hidden="true">SD</strong>Caderno</a>
  <nav class="nav" aria-label="Navegação principal">
    <a href="$IndexLink#anotacoes">Notas</a>
    <a href="$IndexLink#licoes">Lições</a>
    <a href="$IndexLink#revisao">Revisão</a>
  </nav>
</div></header>
"@
}

function New-Page([string]$Title, [string]$Header, [string]$Main, [string]$Style, [string]$Script) {
    return @"
<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="light">
  <title>$(Escape-Html $Title)</title>
  $Style
</head>
<body id="inicio">
$Header
$Main
$Script
</body>
</html>
"@
}

$sidebar = foreach ($note in $notes) {
    "<li><a href=`"#$($note.id)`">$(Escape-Html $note.title)</a></li>"
}
$noteGroups = foreach ($folder in ($notes.folder | Select-Object -Unique)) {
    $title = Escape-Html ($folder -replace '^1 - Introducao$', '1 - Introdução' -replace '^\d+ - ', '' -replace '/', ' · ')
    $items = $notes | Where-Object folder -EQ $folder | ForEach-Object { Convert-Note $_ }
    "<div data-note-group><h3 class=`"note-group`">$title</h3>$($items -join "`n")</div>"
}

$reference = Get-Content -LiteralPath (Join-Path $site 'reference/bancos-de-dados.md') -Raw -Encoding utf8
$referenceInner = $reference -replace '\A# [^\r\n]+\s*', '' -replace '(?m)^## ', '### '
$referenceHtml = Convert-Markdown $referenceInner
$databaseAnswers = @{
    'Modelo de dados' = @('B', 'Chaves estrangeiras protegem a integridade referencial e o JOIN reúne pedidos, itens, clientes e lojas.')
    'Propriedades de uma transação' = @('D', 'Durabilidade é a garantia de que uma alteração confirmada sobrevive a falhas cobertas pelo banco.')
    'Plano de execução' = @('A', 'EXPLAIN estima o plano. ANALYZE executa a consulta, e BUFFERS acrescenta as métricas de buffers.')
    'Partições' = @('C', 'O grupo de um cliente é uma partição lógica. Uma unidade física pode hospedar vários desses grupos.')
    'Processamento assíncrono' = @('B', 'Gravar a chave junto à alteração evita duplicidade. Confirmar a mensagem após o commit permite uma reentrega se houver falha antes da gravação.')
}
$quizHtml = Convert-Quiz $sqlNotesFolder 'Quiz - Bancos de Dados' 'system-design:quiz:v1' $databaseAnswers
$flashcardsHtml = Convert-Flashcards $sqlNotesFolder 'Flashcards - Bancos de Dados' 'system-design:flashcards:v1'
$queueQuizHtml = Convert-Quiz $queueNotesFolder 'Quiz - Filas de Mensagens' 'system-design:quiz:filas:v1'
$queueFlashcardsHtml = Convert-Flashcards $queueNotesFolder 'Flashcards - Filas de Mensagens' 'system-design:flashcards:filas:v1'
$cardCount = [regex]::Matches($flashcardsHtml, 'class="flashcard"').Count
$questionCount = [regex]::Matches($quizHtml, 'class="quiz-question"').Count
$queueCardCount = [regex]::Matches($queueFlashcardsHtml, 'class="flashcard"').Count
$queueQuestionCount = [regex]::Matches($queueQuizHtml, 'class="quiz-question"').Count
$lessonCards = foreach ($lesson in $lessons) {
    "<a class=`"lesson-card`" href=`"#$($lesson.id)`"><span>$(Escape-Html $lesson.title)</span><p>$(Escape-Html $lesson.summary)</p></a>"
}
$embeddedLessons = foreach ($lesson in $lessons) {
    "<details class=`"topic`" id=`"$($lesson.id)`"><summary>$(Escape-Html $lesson.title)</summary>$(Convert-Lesson $lesson '')</details>"
}

$main = @"
<main class="frame" id="conteudo">
  <section class="hero" aria-labelledby="titulo">
    <div>
      <span class="eyebrow">Anotações do curso de Augusto Galego</span>
      <h1 id="titulo">System Design</h1>
      <p>Anotações sobre requisições, bancos de dados e filas de mensagens.</p>
      <a class="button" href="#anotacoes">Explorar anotações</a>
    </div>
    <figure class="hero-figure">
      <figcaption>O caminho de uma requisição</figcaption>
      $flow
    </figure>
  </section>

  <div class="columns">
    <aside class="side" aria-label="Sumário das notas">
      <p class="eyebrow">Sumário</p>
      <ul>$($sidebar -join "`n")</ul>
      <p class="side-section">Estudo</p>
      <ul><li><a href="#licoes">Lições interativas</a></li><li><a href="#referencia">Referência rápida</a></li><li><a href="#revisao">Flashcards e quiz</a></li></ul>
    </aside>

    <div>
      <section id="anotacoes" class="panel" aria-labelledby="titulo-notas">
        <div class="section-head">
          <h2 id="titulo-notas">Anotações</h2>
          <label class="search" for="note-search">Buscar nas notas<input id="note-search" type="search" placeholder="Ex. isolamento, índices" autocomplete="off"></label>
        </div>
        <p id="no-notes" class="search-empty" role="status" hidden>Nenhuma nota corresponde à busca.</p>
        $($noteGroups -join "`n")
      </section>

      <section id="licoes" class="panel" aria-labelledby="titulo-licoes">
        <h2 id="titulo-licoes">Lições interativas</h2>
        <div class="study-grid">$($lessonCards -join "`n")</div>
        <div class="note-body">$($embeddedLessons -join "`n")</div>
      </section>

      <section id="referencia" class="panel" aria-labelledby="titulo-referencia">
        <h2 id="titulo-referencia">Referência rápida</h2>
        $referenceHtml
      </section>

      <section id="revisao" class="panel" aria-labelledby="titulo-revisao">
        <h2 id="titulo-revisao">Revisão</h2>
        <h3 class="note-group">Bancos de dados</h3>
        <details class="topic" id="flashcards"><summary>Flashcards · $cardCount cartões</summary><div class="note-body">$flashcardsHtml</div></details>
        <details class="topic" id="quiz"><summary>Quiz · $questionCount questões</summary><div class="note-body">$quizHtml</div></details>
        <h3 class="note-group">Filas de mensagens</h3>
        <details class="topic" id="flashcards-filas"><summary>Flashcards · $queueCardCount cartões</summary><div class="note-body">$queueFlashcardsHtml</div></details>
        <details class="topic" id="quiz-filas"><summary>Quiz · $queueQuestionCount questões</summary><div class="note-body">$queueQuizHtml</div></details>
      </section>
    </div>
  </div>
</main>
<footer class="site-footer"><div class="frame"><a href="#inicio">Voltar ao início</a></div></footer>
<dialog class="diagram-view" aria-label="Diagrama ampliado">
  <form method="dialog"><button type="submit" class="button">Fechar diagrama</button></form>
  <div class="diagram-scroll"><img alt=""></div>
</dialog>
"@

$style = Get-Content -LiteralPath (Join-Path $site 'assets/caderno.css') -Raw -Encoding utf8
$script = Get-Content -LiteralPath (Join-Path $site 'assets/caderno.js') -Raw -Encoding utf8
$reviewStyle = Get-Content -LiteralPath (Join-Path $site 'assets/revisao.css') -Raw -Encoding utf8
$reviewScript = Get-Content -LiteralPath (Join-Path $site 'assets/revisao.js') -Raw -Encoding utf8
Save-Html 'index.html' (New-Page 'Caderno de System Design' (Page-Header '') $main "<style>`n$style`n$reviewStyle</style>" "<script>`n$script`n$reviewScript</script>")

$stylesheet = '<link rel="stylesheet" href="../assets/caderno.css">'
$javascript = '<script src="../assets/caderno.js"></script>'
foreach ($index in 0..($lessons.Count - 1)) {
    $lesson = $lessons[$index]
    $title = Escape-Html $lesson.title
    $nextLessonLink = if ($index + 1 -lt $lessons.Count) {
        "<a href=`"$($lessons[$index + 1].id).html`">Próxima lição</a>"
    } else {
        '<a href="../index.html#revisao">Revisar com flashcards e quiz</a>'
    }
    $lessonMain = @"
<main id="conteudo" class="frame prose standalone">
  <h1>$title</h1>
  $(Convert-Lesson $lesson '../index.html')
  <p class="lesson-links"><a href="../index.html#licoes">Todas as lições</a><a href="../reference/bancos-de-dados.html">Referência para imprimir</a>$nextLessonLink</p>
</main>
"@
    Save-Html "lessons/$($lesson.id).html" (New-Page $lesson.title (Page-Header '../index.html') $lessonMain $stylesheet $javascript)
}

$referenceMain = '<main id="conteudo" class="frame prose standalone">' + (Convert-Markdown $reference) + '</main>'
Save-Html 'reference/bancos-de-dados.html' (New-Page 'Referência rápida de bancos de dados' (Page-Header '../index.html') $referenceMain $stylesheet '')
Write-Output "Caderno gerado em $site"
