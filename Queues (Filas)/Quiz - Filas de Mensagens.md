# Quiz de Filas de Mensagens

Escolha uma alternativa por questão. Cada acerto vale 1 ponto. Abra o gabarito depois de responder às cinco.

[[1 - Message Queue|Revisar a nota de filas de mensagens]]

## Múltipla escolha · 5 pontos

### 1. Pico de mensagens

Durante um pico, chegam 120 mensagens por segundo e os workers concluem 80 por segundo. O que acontece enquanto essas taxas se mantêm?

- A. O número de mensagens pendentes fica estável.
- B. A fila cresce em 80 mensagens por segundo.
- C. A fila cresce em 40 mensagens por segundo.
- D. A fila diminui em 40 mensagens por segundo.

### 2. Falha depois de salvar

Um worker salva um relatório no banco e cai antes do ACK. A fila entrega a mesma mensagem de novo. Como evitar criar outro relatório para a mesma tarefa?

- A. Usar o ID original da tarefa como chave única, verificar se o relatório já foi salvo e confirmar a mensagem.
- B. Gerar um ID novo por tentativa e confirmar depois da gravação.
- C. Guardar em memória os IDs recebidos, sem verificar o resultado no banco.
- D. Repetir a gravação e aumentar o intervalo de reentrega.

### 3. Mensagem inválida

Uma mensagem tem um campo obrigatório ausente e atingiu o limite de tentativas. Onde ela pode ser guardada para investigar a falha?

- A. Na fila principal, para tentar imediatamente e sem limite.
- B. Na fila de tarefas concluídas, após confirmar o sucesso.
- C. No cache de status das tarefas em andamento.
- D. Em uma DLQ, para análise e eventual reprocessamento.

### 4. Mesmo evento para dois serviços

O serviço de estoque e o de notificações precisam reagir ao mesmo evento `PedidoCriado`. Qual configuração atende a esse fluxo?

- A. Colocar os dois serviços como consumidores da mesma fila de trabalho.
- B. Usar fan-out para encaminhar uma cópia do evento a cada serviço, em filas independentes.
- C. Configurar uma fila FIFO com um grupo por pedido para os dois serviços consumirem.
- D. Aumentar o número de workers de estoque na fila compartilhada.

### 5. Resposta da API

A API enfileirou a geração de um relatório e respondeu `202 Accepted` com o ID da tarefa. O que o cliente pode concluir?

- A. O worker já concluiu o relatório.
- B. O worker já confirmou a mensagem com ACK.
- C. A tarefa foi aceita e o cliente pode consultar seu status com o ID.
- D. A API vai devolver o relatório pronto na mesma resposta.

## Gabarito

> [!success]- Ver respostas comentadas
> - **1-C.** Entram 120 e saem 80 por segundo. A diferença de 40 fica pendente.
> - **2-A.** O ID único identifica a mesma tarefa em cada entrega e impede um segundo registro para ela.
> - **3-D.** A DLQ guarda a mensagem que atingiu o limite para investigação antes de uma eventual nova tentativa.
> - **4-B.** No fan-out, cada serviço recebe sua própria cópia. Consumidores de uma fila de trabalho dividem as entregas.
> - **5-C.** O código 202 comunica a aceitação da tarefa. O ID permite acompanhar o processamento.
