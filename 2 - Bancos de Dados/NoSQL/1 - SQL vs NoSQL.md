2026-12-21 21:17
Status: #draft 
Tags: [[Banco de Dados]]

----

# Como escolher um banco

**Padrão de acesso** é a forma como a aplicação usa os dados. Buscar um produto pelo SKU, filtrar notebooks por memória e somar as vendas por mês são três padrões distintos. Para escolher um banco, anote as consultas e escritas mais importantes, o volume esperado e as garantias que cada operação exige.

- **Modelo relacional (SQL).** Organiza os dados em tabelas. Chaves estrangeiras protegem referências, `JOIN`s combinam dados e transações agrupam mudanças. É um bom ponto de partida para pedidos, pagamentos e estoque, especialmente quando as consultas evoluem. O ecossistema inclui ferramentas de migração, inspeção de consultas e análise.
- **NoSQL.** Reúne modelos como chave-valor, documentos, grafos e *wide-column*. Cada modelo favorece certos acessos. Muitos produtos foram desenhados para distribuir dados entre nós. A vazão depende de como a carga se distribui. Uma chave muito acessada pode criar uma **partição quente**.
- **Garantias são específicas do produto e da operação.** O DynamoDB, por exemplo, oferece transações ACID e permite pedir leituras fortes em tabelas e índices secundários locais. Índices secundários globais oferecem leituras eventualmente consistentes. Defina onde dados desatualizados são aceitáveis e quais escritas precisam ser atômicas.

## Esquema flexível e objetos da aplicação

*Object-relational impedance mismatch* é o atrito de mapear objetos da aplicação, como um produto com atributos aninhados, para linhas e relações. Um documento pode guardar juntos os campos que a tela costuma ler de uma vez. O PostgreSQL também permite combinar colunas relacionais com atributos flexíveis em `jsonb`.

Em um catálogo, categorias diferentes podem ter atributos próprios. O notebook tem `ram_gb`, a mochila tem `tipo_alca` e o tênis tem `material_sola`.

```json
{
  "sku": "NB-17",
  "categoria": "notebook",
  "atributos": { "ram_gb": 16 }
}
```

**Esquema flexível** permite variações entre documentos. Ainda vale definir os campos obrigatórios, como `sku` e `categoria`, e o tipo dos campos usados em filtros, como `ram_gb`. Se dois documentos guardam uma cópia do mesmo dado que muda com frequência, defina como as cópias serão atualizadas. No MongoDB, é possível aplicar validação de esquema e escolher entre incorporar ou referenciar dados relacionados.

# Modelos e casos de uso

| Modelo | Acesso que favorece | Exemplo |
| --- | --- | --- |
| **Chave-valor** | Obter ou gravar um valor por uma chave conhecida. | `user:4266478` → `{"is_premium": true}`. Redis para cache de leituras ou sessões, DynamoDB para itens consultados por chave. |
| **Documentos** | Ler um documento inteiro e filtrar pelos seus campos com índices adequados. | Catálogo com atributos por categoria ou `user_settings` com preferências aninhadas. MongoDB. |
| **Grafos** | Percorrer relações entre entidades representadas como nós e arestas. | Descobrir conexões a dois saltos ou sugerir produtos a partir de relações entre usuários e compras. Neo4j. |
| **Wide-column** | Ler linhas de uma partição conhecida, ordenadas pelas chaves de clustering. | Últimos eventos de um dispositivo em um dia, com partição `(dispositivo_id, dia)` e ordenação por horário. Cassandra. |
| **Busca vetorial** | Encontrar itens próximos no espaço de *embeddings*, que são representações numéricas de textos, imagens ou outros dados. | Buscar produtos parecidos pela descrição ou recuperar trechos para uma aplicação de IA. Pinecone. |

## Cassandra e Redshift atendem a consultas diferentes

- **Cassandra** é um banco NoSQL *wide-column*. No exemplo de telemetria, a consulta informa o dispositivo e o dia para chegar à partição e ler os eventos na ordem em que foram modelados. Uma nova consulta pode pedir outra tabela com cópias dos dados.
- **Amazon Redshift** é um data warehouse SQL com armazenamento colunar. Uma consulta como `SUM(total)` por mês percorre muitas linhas e pode ler apenas as colunas usadas pelo filtro e pelo cálculo. Esse formato favorece agregações analíticas.

# Exemplo de decisão em um e-commerce

| Requisito | Escolha inicial | O que precisa ser verdade |
| --- | --- | --- |
| Confirmar o pedido e baixar estoque juntos | Banco relacional com transação | O isolamento e a atualização de estoque protegem contra compras concorrentes. |
| Exibir produtos com atributos variados | Documentos ou SQL com `jsonb` | Os campos filtrados têm tipos e índices adequados. |
| Exibir uma lista de recomendações já calculada | Cache chave-valor por usuário | O produto tolera a idade da lista e existe uma estratégia de expiração ou invalidação. |
| Encontrar produtos pela semelhança da descrição | Busca vetorial | Os resultados são avaliados com exemplos reais de busca. |
| Somar vendas por mês sobre o histórico | Data warehouse colunar | A equipe definiu quão atualizados os relatórios precisam estar. |

Para um MVP que já usa PostgreSQL, `jsonb` pode ser suficiente para os atributos do catálogo. Se um segundo banco passar a atender um acesso importante, inclua no custo a sincronização, as falhas e a operação desse banco.

> **Para praticar:** escolha um fluxo e complete a frase “Vou usar ___ porque a consulta principal é ___, a garantia exigida é ___ e o custo que aceito é ___”.

Veja também [[2 - Bancos de Dados/SQL/2 - ACID|ACID]], [[2 - Bancos de Dados/SQL/4 - Sharding e Partições Lógicas|sharding e partições]] e [[2 - Bancos de Dados/SQL/5 - Teorema de CAPS|teorema CAP]].

# Referências

- [PostgreSQL · Restrições de integridade](https://www.postgresql.org/docs/current/ddl-constraints.html) e [tipos JSON](https://www.postgresql.org/docs/current/datatype-json.html)
- [MongoDB · Modelagem de dados](https://www.mongodb.com/docs/manual/data-modeling/) e [incorporação ou referência de dados](https://www.mongodb.com/docs/manual/data-modeling/best-practices/)
- [DynamoDB · Visão geral](https://docs.aws.amazon.com/prescriptive-guidance/latest/modernization-rdbms-dynamodb/overview.html), [consistência de leitura](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/HowItWorks.ReadConsistency.html) e [distribuição de carga pela chave de partição](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/bp-partition-key-uniform-load.html)
- [Redis · Cache-aside](https://redis.io/docs/latest/develop/use-cases/cache-aside/) e [Neo4j · Conceitos de grafos](https://neo4j.com/docs/getting-started/appendix/graphdb-concepts/)
- [Cassandra · Modelagem orientada a consultas](https://cassandra.apache.org/doc/4.1/cassandra/data_modeling/intro.html) e [Redshift · Armazenamento colunar](https://docs.aws.amazon.com/redshift/latest/dg/c_columnar_storage_disk_mem_mgmnt.html)
- [Pinecone · Busca semântica](https://docs.pinecone.io/guides/search/semantic-search)
