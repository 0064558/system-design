# Flashcards de Filas de Mensagens

Tente responder de memória antes de abrir cada cartão.

## Fluxo e capacidade

[[1 - Message Queue|Nota de filas de mensagens]]

> [!question]- O que fazem o produtor, a fila e o consumidor?
> O **produtor** publica a mensagem. A **fila** a guarda até a entrega. O **consumidor** recebe a mensagem, executa a tarefa e confirma o processamento depois do sucesso.

> [!question]- O que significa uma API responder `202 Accepted` depois de enfileirar uma tarefa?
> A tarefa foi aceita para processamento assíncrono. O cliente pode usar o ID da tarefa para consultar o status.

> [!question]- Se entram 100 mensagens por segundo e os workers processam 60, o que acontece?
> A fila cresce em **40 mensagens por segundo**. Para reduzir o acúmulo enquanto chegam novas mensagens, a taxa de processamento precisa superar a de entrada.

## Falhas e reentregas

[[1 - Message Queue|Nota de filas de mensagens]]

> [!question]- Quando o consumidor deve enviar o ACK e o que pode acontecer se ele cair antes?
> Depois que o trabalho foi concluído e o resultado necessário foi salvo. Se cair antes do ACK, a mensagem pode ser entregue novamente, mesmo que o trabalho já tenha sido feito.

> [!question]- Como tornar idempotente a gravação de um relatório?
> Use o mesmo ID da tarefa em todas as entregas e uma restrição de unicidade no banco. Se o relatório com esse ID já existe, o worker pode confirmar a mensagem após verificar que a tarefa foi concluída.

> [!question]- Quando tentar de novo e quando usar uma DLQ?
> Faça novas tentativas com intervalo para falhas temporárias. Ao atingir o limite configurado, uma **DLQ** pode receber a mensagem para análise e eventual reprocessamento.

## Distribuição e ordem

[[1 - Message Queue|Nota de filas de mensagens]]

> [!question]- Quando usar vários workers na mesma fila e quando usar fan-out?
> Use vários workers na mesma fila para **dividir tarefas**. Use **fan-out** quando cada serviço interessado precisa receber o mesmo evento, como estoque e notificações recebendo `PedidoCriado`.

> [!question]- Por que a ordem de entrega pode ser diferente da ordem de conclusão?
> Com dois workers, uma tarefa entregue primeiro pode demorar mais que a segunda. Se a ordem de conclusão importa, controle o processamento das tarefas que precisam manter a sequência.

> [!question]- O que acontece com as mensagens de uma fila em memória se o processo reiniciar?
> As mensagens pendentes se perdem. Para recuperá-las após um reinício, a fila precisa persistir as mensagens.
