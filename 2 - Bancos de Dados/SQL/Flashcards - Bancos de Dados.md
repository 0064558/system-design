# Flashcards de Bancos de Dados

Responda em voz alta antes de expandir cada cartão. Clique na seta para conferir a resposta.

## Fundamentos e modelos de dados

[[6 - Full Notes/System Design/2 - Bancos de Dados/SQL/1 - Introdução|Introdução]]

> [!question]- O que significa persistir dados?
> Guardá-los em um meio que permita recuperá-los após o encerramento ou reinício do processo. Dados mantidos apenas na RAM são voláteis.

> [!question]- Quando faz sentido escolher um banco relacional? E um banco de documentos?
> Um relacional é uma boa escolha quando o domínio precisa de integridade referencial, transações e consultas com `JOIN`. Um banco de documentos pode servir quando os registros têm estruturas variadas e costumam ser lidos como unidades completas.

> [!question]- Para quais operações um banco chave-valor costuma servir bem?
> Acessos diretos por uma chave conhecida, como buscar uma sessão, consultar uma feature flag ou recuperar um valor em cache.

> [!question]- Qual é o papel da busca vetorial em RAG?
> A consulta e os trechos de documentos são representados por vetores (*embeddings*). A busca recupera trechos com vetores semelhantes ao da consulta para que o modelo os use como contexto na resposta.

## ACID

[[2 - ACID]]

> [!question]- Qual propriedade garante que débito e crédito sejam aplicados juntos numa transferência?
> **Atomicidade.** Se a transação falhar antes do commit, nenhuma das duas mudanças fica aplicada.

> [!question]- O que a consistência de ACID significa em uma transação?
> A transação leva o banco de um estado válido a outro, respeitando as regras de integridade definidas, como chaves estrangeiras e restrições `CHECK`. Regras de negócio também precisam ser implementadas pelo sistema.

> [!question]- O que o isolamento controla e por que o nível escolhido importa?
> Controla o que transações concorrentes podem observar e como suas operações podem interagir. Cada nível oferece garantias diferentes sobre as anomalias permitidas.

> [!question]- Qual propriedade protege uma alteração já confirmada após uma falha?
> **Durabilidade.** Depois de um commit durável, a alteração deve sobreviver a falhas cobertas pela garantia do banco, como a queda do processo.

## BASE e teorema CAP

[[3 - BASE]] · [[5 - Teorema de CAPS|Teorema CAP]]

> [!question]- O que significa *Basically Available* no BASE?
> O sistema prioriza continuar atendendo às requisições. Uma resposta pode trazer dados temporariamente desatualizados.

> [!question]- Como o estado de um sistema BASE pode mudar sem uma nova requisição do usuário?
> A replicação assíncrona pode aplicar uma mudança que já estava pendente. Essa evolução do estado é um exemplo de *soft state*.

> [!question]- Quando as réplicas devem convergir sob consistência eventual?
> Se cessarem as novas escritas, as réplicas voltarem a se comunicar e as atualizações pendentes forem propagadas e reconciliadas, as cópias convergem.

> [!question]- O que cada letra de CAP representa?
> **C** é consistência (*linearizabilidade*), em que as operações parecem ocorrer em uma ordem única compatível com o tempo real. **A** é disponibilidade, em que toda requisição a um nó em funcionamento recebe uma resposta válida. **P** é tolerância a partições de rede, quando partes do sistema ficam sem comunicação entre si.

> [!question]- Qual é a escolha descrita pelo CAP quando a rede separa as réplicas?
> A operação pode continuar disponível em ambos os lados, aceitando que uma resposta reflita um estado antigo, ou preservar a consistência e deixar de atender operações no lado que não consegue confirmá-la.

> [!question]- Qual é a diferença entre o C de ACID e o C de CAP?
> Em ACID, **C** se refere às regras que definem um estado válido. Em CAP, **C** se refere à visão dos dados que as operações observam num sistema distribuído.

## Sharding e partições

[[4 - Sharding e Partições Lógicas]] · [[6 - Otimização de Banco de Dados|Otimização]]

> [!question]- O que é sharding e qual limitação ele ajuda a superar?
> Distribui subconjuntos das linhas entre instâncias para ampliar a capacidade de armazenamento ou processamento quando uma única instância se aproxima do limite.

> [!question]- Que duas perguntas fazer antes de escolher uma *shard key*?
> A chave distribui o volume e o tráfego de maneira equilibrada? As consultas mais comuns conseguem localizar o shard pela chave?

> [!question]- Como um único cliente pode concentrar carga mesmo com uma chave distribuída por hash?
> Todas as operações com o mesmo identificador vão para a mesma partição lógica. Se um cliente sozinho concentra tráfego suficiente, o shard que hospeda sua partição pode virar um *hotspot*.

> [!question]- Qual é a diferença entre uma partição lógica e uma física?
> A lógica agrupa dados segundo a chave de particionamento. A física é a unidade de armazenamento que hospeda os dados e pode conter várias partições lógicas.

> [!question]- Como separar partições lógicas de nós físicos ajuda no rebalanceamento?
> O sistema pode mover partições lógicas inteiras para outros nós e atualizar seu mapeamento, preservando a chave com que a aplicação acessa os registros.

> [!question]- Quanto custa uma consulta que precisa alcançar vários shards?
> Ela adiciona chamadas de rede e trabalho de coordenação e agregação. O tempo de resposta pode depender do shard mais lento entre os consultados.

> [!question]- O que é *partition pruning* em uma tabela de vendas particionada por mês?
> É a eliminação de partições que o filtro descarta. Uma consulta cujo intervalo cobre apenas março pode ler apenas a partição de março.

## Otimização de consultas e de carga

[[6 - Otimização de Banco de Dados]]

> [!question]- O que significa p95 de 300 ms para a latência de um endpoint?
> Aproximadamente 95% das requisições medidas terminaram em até 300 ms. O p95 ajuda a acompanhar a latência na parte mais lenta da distribuição.

> [!question]- Qual é a diferença entre `EXPLAIN` e `EXPLAIN (ANALYZE, BUFFERS)`?
> O primeiro mostra o plano estimado. O segundo executa o comando e mostra o trabalho observado, como tempos, linhas reais e uso de buffers. Se o comando for um `UPDATE`, a atualização também é executada.

> [!question]- Onde filtrar vendas de um período e onde filtrar lojas pelo total vendido?
> Use `WHERE` com o intervalo de datas para restringir as linhas antes da agregação. Use `HAVING SUM(valor) > ...` para filtrar os grupos depois de calcular o total.

> [!question]- Quando usar B-tree, Hash e GIN nos exemplos do PostgreSQL?
> **B-tree** atende igualdade, intervalos e ordenação. **Hash** atende igualdade. **GIN** é adequado para busca textual com `tsvector`.

> [!question]- Que índice atende a um feed filtrado por `user_id` e ordenado do post mais recente para o mais antigo?
> Um B-tree composto em `(user_id, criado_em DESC, id DESC)` atende ao filtro e à ordenação. Como qualquer índice, ocupa espaço e precisa ser mantido nas escritas que o afetam.

> [!question]- Como evitar N+1 ao exibir uma página de posts com seus autores?
> Traga os autores com um `JOIN` ou faça uma segunda consulta em lote com os IDs distintos. N+1 acontece quando a aplicação busca a página e depois faz uma consulta adicional por post.

> [!question]- Por que um feed pode paginar com um cursor de data e ID?
> O cursor permite continuar a partir do último registro sem processar um `OFFSET` crescente. O ID único desempata registros com o mesmo horário e mantém a ordem determinada.

> [!question]- Quando vale usar uma view materializada?
> Quando uma consulta cara é repetida e o resultado pode ficar desatualizado entre atualizações. Ela armazena o resultado e poupa trabalho nas leituras, com custo de espaço e de atualização.

> [!question]- O que muda ao guardar o nome do autor também na tabela de posts?
> A cópia pode evitar um `JOIN` no feed. Se o nome exibido deve sempre refletir o perfil atual, renomeações precisam ser propagadas. Se o valor registra o nome na data do post, a cópia tem função histórica.

> [!question]- Como funciona o fluxo de leitura e escrita no *cache-aside*?
> A aplicação consulta o cache. Se o valor estiver ausente, busca no banco e preenche o cache com um TTL. Após confirmar uma escrita no banco, invalida a chave correspondente.

> [!question]- O que uma réplica de leitura melhora e qual é o risco da replicação assíncrona?
> Ela distribui a carga de leitura. Pode servir dados antigos até aplicar as mudanças do primário. Um fluxo que precisa exibir a própria escrita confirmada pode ler diretamente do primário.

> [!question]- Quando uma fila ajuda e como lidar com a reentrega de mensagens?
> A fila absorve picos quando o processamento pode esperar. O worker aplica a mudança de forma idempotente e confirma a mensagem após o commit. Se a chegada supera continuamente o processamento, o atraso cresce.

## Leituras, escritas e gargalos

[[7 - Reads, Writes e Bottlenecks]]

> [!question]- O que medir para identificar o gargalo numa carga com 100 leituras por escrita?
> Compare o custo e as esperas de cada operação. Observe vazão, latência p95 e erros ou timeouts por endpoint na mesma janela. Uma escrita pode envolver restrições, índices, WAL e contenção em uma linha compartilhada.

> [!question]- O que investigar quando vários comentários demoram a ser gravados apenas em posts populares?
> Verifique se as transações disputam o lock da mesma linha, como a do contador de comentários. No PostgreSQL, `pg_stat_activity` mostra a espera, e `pg_blocking_pids` ajuda a identificar quem está bloqueando.

> [!question]- O que um `SELECT` comum pode ver enquanto outra transação edita a mesma linha?
> No PostgreSQL, com `READ COMMITTED`, o MVCC normalmente permite ler a versão visível no início do comando, inclusive a versão confirmada anterior. Um novo `SELECT` pode ver a edição depois do commit.

> [!question]- O que é uma leitura suja? `READ UNCOMMITTED` a permite no PostgreSQL?
> É ler uma alteração ainda pendente de commit em outra transação. No PostgreSQL, `READ UNCOMMITTED` se comporta como `READ COMMITTED` e impede esse tipo de leitura.

## Controle de concorrência

[[8 - Locks Pessimistas e Otimistas]]

> [!question]- Como dois débitos de R$ 50 e R$ 10 sobre R$ 100 podem resultar em R$ 50 ou R$ 90?
> Ambos leem R$ 100 e gravam um saldo absoluto calculado a partir desse valor. A última gravação sobrescreve a anterior, causando uma atualização perdida. Aplicar os dois débitos deixa R$ 40.

> [!question]- Como funciona o controle pessimista com `SELECT ... FOR UPDATE`?
> A transação trava a linha antes de decidir como alterá-la e mantém o lock até terminar. Outra operação que precisa de um lock incompatível normalmente espera. Funciona bem quando a decisão cabe em uma transação curta.

> [!question]- Como uma coluna de versão evita sobrescrever uma edição concorrente?
> O `UPDATE` exige a versão lida no `WHERE` e incrementa a versão junto com a mudança. Se outra escrita já incrementou a versão, a condição falha. Todos os caminhos de escrita do estado protegido precisam incrementar a versão.

> [!question]- O que fazer se um `UPDATE` otimista afetar zero linhas?
> Releia o estado para distinguir conflito de versão, registro ausente ou outra condição que falhou, como saldo insuficiente. Se a operação permitir nova tentativa, recalcule e valide com a versão atual.

> [!question]- Como reduzir o risco de deadlock quando a transação precisa travar duas contas?
> Adquira os locks na mesma ordem em todos os fluxos, por exemplo em ordem crescente de ID, e mantenha as transações curtas. Se o banco abortar uma transação por deadlock, repita a transação inteira quando a operação permitir.

> [!question]- Quando um único `UPDATE` condicional basta para debitar uma conta?
> Quando a regra se limita a uma linha, combine `SET saldo = saldo - valor` e `WHERE saldo >= valor` no mesmo comando. O banco calcula a mudança sobre o saldo da linha e verifica a condição ao atualizar.

## Federação e regiões

[[9 - Federation]]

> [!question]- Qual é a função da federação no desenho da aula? E a do sharding?
> A federação coordena o acesso aos bancos em várias regiões. O roteador encaminha operações, o coordenador seleciona os bancos de uma consulta e o agregador reúne resultados. Sharding define como os dados são divididos entre instâncias.

> [!question]- Como a *home region* influencia a latência e a atualização dos dados lidos?
> A escrita vai ao primário da região principal do usuário, pagando o custo da rede se a requisição entrou longe. Uma réplica próxima pode reduzir a latência da leitura quando o fluxo tolera atraso. Para exibir uma mudança recém-confirmada, o fluxo pode consultar o primário.
