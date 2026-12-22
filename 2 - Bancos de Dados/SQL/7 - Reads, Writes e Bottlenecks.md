2026-12-13 15:56
Status: #draft 
Tags: [[Banco de Dados]]

----
# ***Conceito Geral***

![[Reads, Writes e Bottlenecks.png]]

Uma **leitura** consulta dados, como listar comentários de um post. Uma **escrita** muda o estado, como publicar ou editar um comentário. No exemplo da aula, há 100 leituras para cada escrita. A proporção ajuda a descrever a carga. Para encontrar o gargalo, meça o custo de cada operação e onde ela passa tempo esperando.

## Por que leituras e escritas escalam de formas diferentes

- **Leituras.** Um índice sobre `(post_id, criado_em, id)` pode reduzir o trabalho de listar os comentários mais recentes. Se muitos usuários consultam os mesmos posts, o cache pode absorver parte do tráfego. Réplicas de leitura também distribuem a carga. Com replicação assíncrona, uma leitura na réplica logo após um `POST` pode ainda omitir o novo comentário. [PostgreSQL · Replicação](https://www.postgresql.org/docs/current/warm-standby.html)
- **Escritas.** Gravar um comentário pode envolver validar restrições, manter índices e registrar alterações no **WAL** (*write-ahead log*) para recuperação. Se cada comentário também incrementa `posts.total_comentarios`, as escritas sobre um post popular passam a disputar a mesma linha. Inserções em lote reduzem idas ao banco quando o fluxo permite agrupar operações. Uma fila pode absorver picos quando a API aceita processamento posterior. [PostgreSQL · WAL](https://www.postgresql.org/docs/current/wal-intro.html)

## Como encontrar o gargalo

Um **gargalo** é a etapa que limita a vazão do sistema. Quando a carga ultrapassa a capacidade dessa etapa, as operações começam a se acumular. Compare **operações por segundo**, **latência p95** (tempo até o qual 95% das requisições terminaram) e **erros ou timeouts** na mesma janela. Separe por endpoint e considere a espera para obter conexão com o banco.

| Sinal observado | O que verificar |
| --- | --- |
| Listagem lenta com CPU ou I/O altos | Identifique consultas frequentes ou caras com `pg_stat_statements`, se habilitado. Use `EXPLAIN (ANALYZE, BUFFERS)` em uma leitura representativa para observar o plano, as linhas processadas e o uso de buffers. |
| Muitas escritas lentas sobre o mesmo post | Procure sessões aguardando um lock e descubra qual transação o segura. Verifique se todas atualizam o mesmo contador ou se existe uma transação longa segurando o lock. |
| Latência de commit alta em vários endpoints | Verifique a latência do disco e a atividade do WAL. Em uma configuração com replicação síncrona, verifique também a espera pela confirmação da réplica. |
| API esperando por uma conexão | Meça a fila no pool e o tempo pelo qual cada requisição segura uma conexão. Consultas lentas e transações ociosas podem esgotar o pool. |

O `pg_stat_statements` acumula estatísticas por consulta. `total_exec_time` ajuda a encontrar quem mais consumiu tempo de execução no período observado. Para diagnosticar um pico, compare os valores coletados no início e no fim da janela. [PostgreSQL · pg_stat_statements](https://www.postgresql.org/docs/current/pgstatstatements.html) · [Interpretando EXPLAIN](https://www.postgresql.org/docs/current/using-explain.html)

Para uma observação instantânea, a consulta abaixo lista sessões do banco atual esperando por locks e os PIDs das sessões bloqueadoras. [PostgreSQL · pg_stat_activity](https://www.postgresql.org/docs/current/monitoring-stats.html#MONITORING-PG-STAT-ACTIVITY-VIEW) · [pg_blocking_pids](https://www.postgresql.org/docs/current/functions-info.html)

```sql
SELECT pid, wait_event, pg_blocking_pids(pid) AS pids_bloqueadores
FROM pg_stat_activity
WHERE datname = current_database()
  AND wait_event_type = 'Lock';
```

## Leituras confirmadas, MVCC e locks

- **Read Uncommitted** é o nível de isolamento que, no padrão SQL, permite uma **leitura suja** (*dirty read*), ou seja, ler uma mudança de outra transação que ainda pode ser desfeita. PostgreSQL trata esse nível como `READ COMMITTED` e impede leituras sujas. [PostgreSQL · Isolamento de transações](https://www.postgresql.org/docs/current/transaction-iso.html)
- **Read Committed** é o padrão do PostgreSQL. Graças ao **MVCC** (*Multiversion Concurrency Control*), um `SELECT` comum enxerga as versões que já estavam confirmadas no início do comando, além das alterações da própria transação. Se A estiver editando um comentário, B normalmente consegue ler o texto anterior enquanto A mantém o lock. Se A confirmar a edição, um novo `SELECT` em B poderá ver o texto atualizado. [PostgreSQL · MVCC](https://www.postgresql.org/docs/current/mvcc-intro.html) · [Read Committed](https://www.postgresql.org/docs/current/transaction-iso.html#XACT-READ-COMMITTED)
- **Escritas concorrentes.** Se B também tentar editar o mesmo comentário, pode precisar esperar a transação A liberar o lock da linha. Duas edições em linhas diferentes normalmente avançam em paralelo quando não há outro recurso compartilhado em disputa. [PostgreSQL · Locks de linha](https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS)

---
# ***Referências***

- [[6 - Otimização de Banco de Dados]]
- [[8 - Locks Pessimistas e Otimistas]]
