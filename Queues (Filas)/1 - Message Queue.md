2026-12-23 21:21
Status: #draft 
Tags: [[Banco de Dados]]

----
# ***Conceito Geral***

Uma **fila de mensagens** guarda mensagens até que um consumidor possa processá-las. Isso permite que o produtor envie trabalho e siga em frente enquanto o consumidor processa no seu ritmo.

![[Fila de Mensagens.png]]

## Como ler o desenho

1. **Produtor** publica uma mensagem com os dados necessários para executar o trabalho, como o ID de um pedido ou de um relatório.
2. **Fila** recebe a mensagem e a mantém disponível para entrega. A confirmação de publicação indica que a fila aceitou a mensagem.
3. **Consumidor** (ou *worker*) recebe a mensagem, executa o trabalho e confirma o processamento (**ACK**) após o sucesso. Em filas como o SQS, essa confirmação é feita removendo a mensagem.

No lado esquerdo do desenho, a fila pode rodar **dentro do próprio processo**, em memória. As mensagens pendentes se perdem se o processo parar. No lado direito, produtor e consumidor usam uma **fila compartilhada**. Para sobreviver a reinícios, a fila precisa persistir as mensagens. A tolerância a outras falhas depende da configuração, como a replicação.

## Por que usar uma fila?

- **Desacoplamento.** O produtor pode continuar publicando enquanto o consumidor está indisponível, desde que a fila aceite novas mensagens.
- **Buffer para picos.** Se chegam 100 mensagens por segundo e os consumidores processam 60, acumulam-se 40 por segundo enquanto essas taxas durarem. A fila absorve o pico. Para esvaziá-la, a vazão de processamento precisa superar a de entrada.
- **Latência.** A API pode responder cedo com um status de tarefa aceita. O resultado ainda depende do tempo de espera na fila e do processamento. Monitore a quantidade de mensagens pendentes e a idade da mais antiga.

## O que acontece quando dá erro?

- **Reentrega e duplicidade.** Se o consumidor termina o trabalho e cai antes do ACK, a mesma mensagem pode ser entregue de novo. Isso é esperado em filas com entrega **pelo menos uma vez**.
- **Idempotência.** Processar a mesma mensagem de novo deve produzir o mesmo efeito. Para um relatório, use um ID fixo para a tarefa e grave o resultado com esse ID, que deve ser único no banco.
- **Retry e DLQ.** Para falhas temporárias, tente de novo com um intervalo e um limite de tentativas. Uma **DLQ** (*dead-letter queue*) pode receber as mensagens que atingiram o limite para análise e eventual reprocessamento.
- **Ordem.** A garantia depende da fila e da configuração. Mesmo quando a entrega segue a ordem de envio, consumidores em paralelo podem concluir as tarefas em outra ordem.

## Distribuir trabalho ou avisar vários serviços

- **Vários consumidores da mesma fila** dividem as tarefas. Por exemplo, três workers geram relatórios em paralelo.
- **Fan-out** distribui o mesmo evento a destinos independentes. Por exemplo, `PedidoCriado` chega à fila de notificações e à fila de separação de estoque. Cada serviço recebe sua cópia e processa no próprio ritmo.

## Exemplo rápido

Ao solicitar um relatório, a API publica `GerarRelatorio` com o ID da tarefa e responde `202 Accepted`. Um worker gera e salva o relatório, confirma a mensagem e o usuário consulta o status pelo mesmo ID.

## Ferramentas do desenho

- **Amazon SQS.** Serviço gerenciado de filas. A fila Standard pode entregar duplicatas e mensagens fora de ordem. A FIFO preserva a ordem por grupo de mensagens.
- **RabbitMQ.** Intermediário (*broker*) de mensagens. Um *exchange* encaminha as mensagens às filas e permite fazer fan-out.
- **Apache Kafka.** Plataforma de eventos que mantém registros em tópicos conforme a política de retenção. Consumidores podem reler eventos retidos e a ordem é garantida dentro de cada partição.

## Revisão

[[Flashcards - Filas de Mensagens|Flashcards]] · [[Quiz - Filas de Mensagens|Quiz de 5 perguntas]]

---
# ***Referências***

- [Microsoft Learn · Fila como buffer para picos de carga](https://learn.microsoft.com/en-us/azure/architecture/patterns/queue-based-load-leveling)
- [Amazon SQS · Tipos de fila](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-queue-types.html)
- [Amazon SQS · Dead-letter queues](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-dead-letter-queues.html)
- [RabbitMQ · Confirmações de publicação e consumo](https://www.rabbitmq.com/docs/confirms)
- [RabbitMQ · Exchanges e fan-out](https://www.rabbitmq.com/docs/exchanges)
- [Apache Kafka · Introdução a eventos e tópicos](https://kafka.apache.org/intro/)
