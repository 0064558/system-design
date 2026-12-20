2026-12-13 11:10
Status: #draft 
Tags: [[Banco de Dados]]

----
# ***Conceito Geral***


![[Otimizacoes DB 1.png]]

Otimizar o banco é ==reduzir o custo de uma carga de trabalho sem perder as garantias que a aplicação precisa==. No cenário do desenho, com cerca de 1.000 leituras para cada escrita, vale medir quais consultas concentram o trabalho e quanto atraso cada leitura pode tolerar.

## Otimização de consultas

- **Comece pela medição.** Observe a frequência das consultas, a latência p95 (tempo em que 95% das chamadas terminam) e o tempo gasto em I/O ou esperando locks. Uma consulta moderadamente lenta que roda milhares de vezes pode consumir mais recursos do que uma consulta lenta e rara.
- **Leia o plano.** `EXPLAIN` mostra o plano estimado. `EXPLAIN (ANALYZE, BUFFERS)` executa a consulta e acrescenta tempos, linhas reais e uso de buffers. Compare linhas estimadas e reais e observe `loops` para identificar trabalho repetido. Um `Seq Scan` pode ser adequado quando a consulta precisa de boa parte da tabela. Em comandos de escrita, `EXPLAIN ANALYZE` também executa a alteração. [PostgreSQL · Using EXPLAIN](https://www.postgresql.org/docs/current/using-explain.html)
- **Filtre antes de agregar.** Use `WHERE` para restringir linhas de entrada e `HAVING` para condições sobre grupos, como `SUM(valor) > 1000`. No exemplo, filtrar diretamente por `criado_em` permite ao planejador considerar um B-tree comum sobre essa coluna. Se a consulta filtra por uma expressão como `lower(email)`, um índice sobre a mesma expressão pode ajudar. [PostgreSQL · Índices sobre expressões](https://www.postgresql.org/docs/current/indexes-expressional.html)

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT loja_id, SUM(valor) AS total
FROM vendas
WHERE criado_em >= TIMESTAMPTZ '2026-01-01 00:00:00+00'
  AND criado_em <  TIMESTAMPTZ '2027-01-01 00:00:00+00'
GROUP BY loja_id;
```

O exemplo pressupõe `criado_em` do tipo `timestamptz` e um relatório em UTC. O limite superior exclusivo inclui todo o último dia de 2026.

## Índices

| Tipo | Quando usar |
| --- | --- |
| **B-tree** | Igualdade, intervalos e ordenação. Serve tanto para `email = $1` quanto para buscas por período. |
| **Hash** | Igualdade (`=`). B-tree também atende esse filtro e pode impor unicidade com `UNIQUE`. |
| **Composto** | Índice com mais de uma coluna. Em `(user_id, criado_em DESC, id DESC)`, o B-tree atende bem o filtro por `user_id` seguido da ordenação dos posts. |
| **GIN / GiST** | A escolha depende do operador e do tipo de dado. Para busca textual com `tsvector`, GIN é a opção preferida no PostgreSQL. GiST dá suporte, por exemplo, a certos operadores geométricos. |

**Custo.** Cada índice ocupa espaço e acrescenta trabalho às escritas que precisam mantê-lo. Escolha as colunas a partir de filtros e ordenações usados de fato e compare o plano antes e depois. [PostgreSQL · Tipos de índice](https://www.postgresql.org/docs/current/indexes-types.html) · [Índices compostos](https://www.postgresql.org/docs/current/indexes-multicolumn.html) · [Busca textual](https://www.postgresql.org/docs/current/textsearch-indexes.html)

## Batching e paginação

- **Batching** agrupa operações para reduzir idas ao banco. Há um problema de **N+1** quando a aplicação busca uma página de 20 posts e faz mais uma consulta de autor para cada post. Ela pode buscar os autores distintos em uma segunda consulta ou trazer os dados com um `JOIN`. Em escritas, um `INSERT` com várias linhas também reduz idas ao banco, com lotes limitados para controlar a duração das transações.
- **Paginação** limita o volume devolvido por requisição. `LIMIT 20 OFFSET ...` facilita ir até um número de página, mas o banco ainda precisa processar as linhas puladas. Para avançar pelo feed, use um **cursor** com a data e o ID do último item. O ID único desempata posts com o mesmo horário. [PostgreSQL · LIMIT e OFFSET](https://www.postgresql.org/docs/current/queries-limit.html) · [Comparação de tuplas](https://www.postgresql.org/docs/current/functions-comparisons.html#ROW-WISE-COMPARISON)

Exemplo de paginação por cursor no feed de um usuário. Na primeira página, use somente o filtro `user_id = $1`. Nas seguintes, passe o `criado_em` e o `id` do último post como `$2` e `$3`. O exemplo pressupõe uma data não nula e um ID único.

```sql
CREATE INDEX posts_user_criado_id_idx
    ON posts (user_id, criado_em DESC, id DESC);

SELECT id, texto, criado_em
FROM posts
WHERE user_id = $1
  AND (criado_em, id) < ($2, $3)
ORDER BY criado_em DESC, id DESC
LIMIT 20;
```

## Views materializadas

Uma **view materializada** guarda o resultado de uma consulta no banco. É útil para um relatório de vendas por loja e dia que muitos usuários consultam e que pode ter alguns minutos de atraso. As leituras evitam refazer a agregação, ao custo de armazenamento e do trabalho de atualizar o resultado com `REFRESH MATERIALIZED VIEW`. `REFRESH MATERIALIZED VIEW CONCURRENTLY` permite leituras durante a atualização e exige uma view já populada com um índice único que cubra todas as linhas e use somente colunas. [PostgreSQL · Views materializadas](https://www.postgresql.org/docs/current/rules-materializedviews.html) · [REFRESH MATERIALIZED VIEW](https://www.postgresql.org/docs/current/sql-refreshmaterializedview.html)

## Normalização e desnormalização

- **Normalização** representa cada fato no lugar em que pode ser mantido com menos redundância. No exemplo da aula, `contas_bancarias.user_id` referencia `usuarios.id` por chave estrangeira. O nome do usuário fica em `usuarios`, e uma consulta pode fazer o `JOIN` para exibi-lo junto da conta.
- **Desnormalização** duplica ou pré-calcula dados para baratear leituras frequentes. No desenho, `posts` guarda `user_id` e uma cópia de `nome_autor`, diminuindo a necessidade de `JOIN` no feed. Se o nome deve refletir o perfil atual, a aplicação precisa propagar renomeações. Se ele representa o nome na época da publicação, a cópia funciona como registro histórico.

## Cache, réplicas de leitura e fila

- **Redis com cache-aside.** A aplicação procura a chave no Redis. Se encontrar, devolve o valor. Se faltar, lê do banco e popula o cache com TTL. Após confirmar uma escrita, invalide a chave relacionada para que um próximo acesso volte ao banco. Monitore a taxa de acertos e considere que uma réplica atrasada pode repopular o cache com dados antigos. [Redis · Cache-aside](https://redis.io/docs/latest/develop/use-cases/cache-aside/)
- **Réplicas de leitura.** O primário recebe as escritas, e as réplicas atendem leituras que toleram atraso. Com replicação assíncrona, um usuário pode publicar um post e ainda não vê-lo ao consultar uma réplica. Para exibir a própria escrita já confirmada (*read-your-writes*), consulte diretamente o primário nesse fluxo. No [[5 - Teorema de CAPS|teorema CAP]], a classificação «AP» depende do comportamento durante uma partição de rede. Réplicas isoladas podem servir dados antigos, enquanto escritas que precisam chegar ao primário podem ficar indisponíveis. [PostgreSQL · Replicação](https://www.postgresql.org/docs/current/warm-standby.html) · [Princeton · Teorema CAP](https://www.cs.princeton.edu/courses/archive/spr22/cos418/docs/L20-impossibilities.pdf#page=4)
- **Fila.** Absorve picos e permite processar em segundo plano tarefas como importar um arquivo de produtos. A API pode confirmar o recebimento e informar que o processamento está pendente. O worker confirma a mensagem depois do commit e usa uma chave de idempotência para que reentregas não apliquem a mesma mudança duas vezes. Se a taxa de chegada superar continuamente a de processamento, o atraso da fila cresce. [AWS · Processamento assíncrono e idempotência](https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html)

## Particionamento e sharding

- **Particionamento no PostgreSQL.** Uma tabela `vendas` pode ter uma partição por mês. Se o filtro delimita o mês pela chave de partição, o PostgreSQL pode descartar as demais (*partition pruning*). Isso também facilita remover dados antigos por partição. [PostgreSQL · Particionamento de tabelas](https://www.postgresql.org/docs/current/ddl-partitioning.html)
- **Sharding.** Distribui subconjuntos de dados entre instâncias para ampliar a capacidade. No exemplo de lojas, manter `produtos` e `vendas` da mesma loja no mesmo shard ajuda a executar consultas locais. Um relatório de todas as lojas pode precisar consultar vários shards e combinar os resultados. A chave de distribuição também precisa evitar que uma única loja concentre carga demais. Ver [[4 - Sharding e Partições Lógicas]].

----

