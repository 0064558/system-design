# Quiz de Bancos de Dados

Tente responder de memória. Nas questões 1 a 5, escolha uma alternativa. Nas questões 6 a 15, descreva o que faria e justifique em poucas frases. Você pode enviar as respostas numeradas no chat para receber a correção.

## Múltipla escolha · 5 pontos

### 1. Modelo de dados

Um marketplace precisa garantir que cada item de pedido referencie um produto existente e consultar pedidos com itens, clientes e lojas. Qual opção atende mais diretamente a esses requisitos?

- A. Um banco chave-valor acessado pelo ID do pedido.
- B. Um banco relacional com chaves estrangeiras e consultas com `JOIN`.
- C. Um banco de documentos com cópias dos dados de produto em cada pedido.
- D. Um banco vetorial que consulta pedidos por similaridade.

### 2. Propriedades de uma transação

Uma alteração foi confirmada por um commit bem-sucedido. O processo do banco caiu e, quando voltou, a alteração continuava lá. Qual propriedade descreve essa garantia?

- A. Isolamento.
- B. Consistência.
- C. Atomicidade.
- D. Durabilidade.

### 3. Plano de execução

Uma listagem está lenta. Você quer comparar o número estimado de linhas com o número processado de fato e observar o uso de buffers no PostgreSQL. Qual comando fornece essas informações?

- A. `EXPLAIN (ANALYZE, BUFFERS)` aplicado à consulta.
- B. `EXPLAIN` aplicado à consulta.
- C. `ANALYZE` aplicado à tabela.
- D. `EXPLAIN (COSTS OFF)` aplicado à consulta.

### 4. Partições

Um banco agrupa registros pela chave `cliente_id`. Cada servidor hospeda os grupos de milhares de clientes. Ao adicionar servidores, o banco move alguns grupos inteiros. O que cada grupo representa?

- A. Uma réplica do servidor original.
- B. Um índice composto.
- C. Uma partição lógica.
- D. Uma partição física dedicada ao cliente.

### 5. Processamento assíncrono

Um worker recebe a mesma mensagem de importação duas vezes. Qual estratégia evita aplicar a mesma alteração duas vezes e permite recuperar uma falha antes do commit?

- A. Confirmar a mensagem antes de iniciar a transação e guardar seu ID em memória.
- B. Registrar a chave de idempotência na mesma transação da alteração e confirmar a mensagem após o commit.
- C. Confirmar a mensagem após o commit e executar a alteração em toda reentrega.
- D. Aumentar o intervalo antes da reentrega e executar a alteração sempre que a mensagem chegar.

## Questões práticas · 20 pontos

### 6. Transferência interrompida

A aplicação debita R$ 200 da conta A e uma falha ocorre antes do crédito na conta B. Onde você colocaria os limites da transação? Qual propriedade protege contra o débito isolado? Qual propriedade garante que os saldos respeitem uma restrição de não negatividade definida no banco?

### 7. Catálogo durante uma falha de rede

Duas regiões têm cópias do catálogo e perdem a comunicação entre si. A região A aceita e confirma uma atualização de preço. A região B ainda tem o preço antigo e recebe uma leitura depois dessa confirmação. Para cada opção, servir o preço antigo ou recusar temporariamente a leitura, explique qual garantia do CAP a região B compromete. Com replicação assíncrona e sem novas escritas, o que você esperaria das cópias depois que a comunicação voltasse e a atualização fosse propagada?

### 8. Sharding de marketplace

A consulta mais frequente lista vendas de uma loja por período. Há também um relatório global, e uma única loja responde por 40% das escritas. Proponha uma chave de sharding para a consulta frequente. Explique o efeito da sua escolha sobre a loja mais ativa e sobre o relatório global.

### 9. Feed de posts

Um feed filtra por `user_id`, ordena por `criado_em DESC, id DESC`, usa `OFFSET` alto e faz uma consulta de autor para cada post. Que índice você criaria e quais valores colocaria no cursor da próxima página? Como reduziria as consultas de autores?

### 10. Relatório repetido

Um painel calcula o total de vendas por loja e dia a cada abertura. Centenas de usuários consultam o mesmo painel, que tolera até cinco minutos de atraso. Como você reduziria o custo das leituras e como manteria o resultado dentro da tolerância? Cite um custo que sua solução acrescenta.

### 11. Gargalo em escritas de comentários

Há 100 leituras para cada escrita. O p95 das leituras continua estável, mas o p95 das escritas cresce em posts populares. Cada escrita insere um comentário e incrementa `posts.total_comentarios`. Qual é sua hipótese principal e que evidência buscaria no banco para confirmá-la?

### 12. Leitura e escrita concorrentes

No PostgreSQL com `READ COMMITTED`, a transação A mudou o texto de um comentário de “antes” para “depois” e ainda não fez commit. A transação B, que não alterou essa linha, executa um `SELECT` comum e depois tenta atualizar o mesmo comentário enquanto A continua aberta. O que B lê? O que pode acontecer com a atualização de B e por quê?

### 13. Duas compras, uma unidade em estoque

Dois clientes leem `estoque = 1` e `versao = 3` e tentam comprar a última unidade. Descreva a condição e as mudanças do `UPDATE` otimista. Como o segundo comprador deve ser tratado se o primeiro confirmar a compra? O que mudaria se você usasse controle pessimista?

### 14. Perfil atualizado e Redis

Uma aplicação usa Redis com *cache-aside* e uma réplica assíncrona. A pessoa altera o nome, a escrita é confirmada no primário, mas a tela seguinte precisa exibir a mudança imediatamente. O que fazer com a chave no cache após o commit? De onde ler nesse fluxo e por que invalidar a chave por si só pode ser insuficiente?

### 15. Federação em várias regiões

Uma requisição entra em `china-1`, mas a *home region* do usuário é `us-east-1`. A aplicação precisa gravar uma preferência e, em outro fluxo, calcular o total global de pedidos. Cada região tem um conjunto distinto de pedidos sob sua responsabilidade. Para onde vai a escrita da preferência? Como a federação calcula o total global sem contar réplicas como novos pedidos?

## Correção da tentativa enviada

Sua pontuação foi de **15,5 de 25 pontos (62%)**. Você fez **5 de 5** nas questões de múltipla escolha e **10,5 de 20** nas práticas, com crédito parcial pelos pontos corretos de cada resposta.

Você acertou todas as objetivas. **1-B, 2-D, 3-A, 4-C e 5-B.**

### 6. Transferência interrompida · 1,5/2

Você acertou **atomicidade** e **consistência**. “Limites da transação” quer dizer onde ela começa e termina. Abra a transação **antes do débito**, execute o débito e o crédito dentro dela e só faça `COMMIT` depois dos dois. Se houver uma falha no meio, a atomicidade garante que o débito seja desfeito. A consistência preserva a regra `saldo >= 0` definida no banco.

### 7. Catálogo durante uma falha de rede · 0,5/2

Você identificou a **disponibilidade**, que é a garantia comprometida se B **recusar a leitura**. Se B **servir o preço antigo**, ela mantém a disponibilidade e compromete a **consistência do CAP**, porque A já confirmou o novo preço. Quando a comunicação voltar e a atualização for propagada, as cópias convergem para o preço novo, desde que não haja outras escritas.

### 8. Sharding de marketplace · 1/2

`loja_id` é uma boa chave para a consulta mais frequente, porque as vendas de uma loja ficam em um único shard. Isso também concentra **40% das escritas no shard da loja mais ativa**, que pode virar um gargalo. Para o relatório global, a aplicação consulta os shards relevantes e combina os resultados parciais.

### 9. Feed de posts · 0,5/2

Você acertou o B-tree. Faltou especificar o **índice composto** em `(user_id, criado_em DESC, id DESC)`. O **cursor** guarda o par `(criado_em, id)` do último post que apareceu na página. A próxima página busca os posts depois desse ponto na ordenação. O `id` desempata posts com o mesmo horário. Para buscar os autores, use um `JOIN` ou carregue todos os autores da página em uma única consulta. [PostgreSQL · Índices e ordenação](https://www.postgresql.org/docs/current/indexes-ordering.html)

### 10. Relatório repetido · 2/2

Redis com **TTL de cinco minutos** atende ao cenário. Guarde o total calculado por loja e dia. Quando a chave expirar, a próxima leitura recalcula o total no banco. Você acertou o custo de RAM, que depende da quantidade e do tamanho das chaves armazenadas.

### 11. Gargalo em escritas de comentários · 0,5/2

Você localizou o problema nas escritas de posts populares. A hipótese mais específica é **contenção na linha do post**. Cada comentário é inserido em sua própria linha, mas todos os comentários daquele post tentam incrementar o mesmo `posts.total_comentarios`. Para confirmar, procure sessões esperando por lock durante o `UPDATE`, usando `pg_stat_activity` e `pg_locks`. [PostgreSQL · Monitoramento de atividade](https://www.postgresql.org/docs/current/monitoring-stats.html) · [PostgreSQL · Locks](https://www.postgresql.org/docs/current/explicit-locking.html)

### 12. Leitura e escrita concorrentes · 1/2

B lê **“antes”**, como você respondeu. O `UPDATE` de A já mantém um lock na linha, então o `UPDATE` de B aguarda A fazer `COMMIT` ou `ROLLBACK`. Se A confirmar, o PostgreSQL reavalia o `WHERE` de B sobre a versão atualizada. Se a linha ainda atender à condição, B pode sobrescrever o texto. [PostgreSQL · Read Committed](https://www.postgresql.org/docs/current/transaction-iso.html#XACT-READ-COMMITTED)

### 13. Duas compras, uma unidade em estoque · 1,5/2

Você acertou o resultado para o primeiro comprador e a espera no controle pessimista. No otimista, coloque no próprio `UPDATE` a condição `WHERE id = ... AND versao = 3 AND estoque > 0`. O comando decrementa o estoque e incrementa a versão. Para o segundo comprador, o `UPDATE` afeta **zero linhas**, e a aplicação interpreta isso como compra não realizada. Com `SELECT ... FOR UPDATE`, o segundo comprador espera pelo fim da primeira transação e então verifica o estoque. [PostgreSQL · Locks de linha](https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS)

### 14. Perfil atualizado e Redis · 1/2

Você acertou a invalidação da chave, que deve ocorrer **após o commit**. A leitura imediata deve ir ao **primário**, pois a réplica assíncrona ainda pode ter o nome antigo. Se o cache for preenchido a partir dessa réplica, ele pode voltar a guardar o dado desatualizado.

### 15. Federação em várias regiões · 1/2

Você identificou que a preferência deve ir para o banco de escrita. O destino específico é o **primário de `us-east-1`**, a *home region* do usuário. Para o total global, a federação soma **um subtotal por conjunto de pedidos**, consultando uma única fonte para cada conjunto. Assim, uma réplica pode servir à consulta sem que suas cópias entrem na soma como pedidos adicionais.
