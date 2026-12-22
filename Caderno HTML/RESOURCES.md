# Fontes de System Design

## Conhecimento

- [Microsoft Learn · Arquitetura em camadas](https://learn.microsoft.com/en-us/azure/architecture/guide/architecture-styles/n-tier)
  Para reconhecer a separação entre camadas de aplicação e de dados no caminho de uma requisição.
- [PostgreSQL · Transações](https://www.postgresql.org/docs/current/tutorial-transactions.html)
  Para entender os limites de uma transação, o commit e o rollback.
- [PostgreSQL · Isolamento de transações](https://www.postgresql.org/docs/current/transaction-iso.html)
  Para prever a visibilidade e o resultado de leituras e escritas concorrentes.
- [Gilbert e Lynch · Perspectives on the CAP Theorem](https://groups.csail.mit.edu/tds/papers/Gilbert/Brewer2.pdf)
  Para estudar as garantias de consistência e disponibilidade durante uma falha de comunicação.
- [PostgreSQL · Planos de execução](https://www.postgresql.org/docs/current/using-explain.html)
  Para comparar estimativas, linhas reais, tempo e buffers de uma consulta.
- [PostgreSQL · Particionamento](https://www.postgresql.org/docs/current/ddl-partitioning.html)
  Para entender a organização de tabelas por partição e o descarte de partições no plano.
- [Redis · Cache-aside](https://redis.io/docs/latest/develop/use-cases/cache-aside/)
  Para revisar o fluxo de preenchimento, invalidação e expiração do cache.
- [AWS · Arquitetura multirregião](https://aws.amazon.com/blogs/architecture/disaster-recovery-dr-architecture-on-aws-part-iv-multi-site-active-active/)
  Para examinar o roteamento de requisições e dados pela região principal.
- [MongoDB · Modelagem de dados](https://www.mongodb.com/docs/manual/data-modeling/)
  Para decidir quais dados guardar juntos e quando validar a estrutura dos documentos.
- [PostgreSQL · Tipos JSON](https://www.postgresql.org/docs/current/datatype-json.html)
  Para avaliar o uso de atributos variáveis com `jsonb` em um banco relacional.
- [Amazon DynamoDB · Consistência de leitura](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/HowItWorks.ReadConsistency.html)
  Para verificar as garantias disponíveis por operação e por tipo de índice.
- [Amazon DynamoDB · Chaves de partição](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/bp-partition-key-uniform-load.html)
  Para entender como o padrão de acesso distribui a carga entre as partições.
- [Apache Cassandra · Modelagem orientada a consultas](https://cassandra.apache.org/doc/4.1/cassandra/data_modeling/intro.html)
  Para modelar chaves de partição e de clustering a partir das consultas previstas.
- [Amazon Redshift · Armazenamento colunar](https://docs.aws.amazon.com/redshift/latest/dg/c_columnar_storage_disk_mem_mgmnt.html)
  Para entender quanto uma agregação precisa ler quando acessa poucas colunas de muitas linhas.
- [Neo4j · Conceitos de grafos](https://neo4j.com/docs/getting-started/appendix/graphdb-concepts/)
  Para reconhecer nós, relações e propriedades em consultas de conexão.
- [Pinecone · Busca semântica](https://docs.pinecone.io/guides/search/semantic-search)
  Para entender o papel dos vetores na busca por similaridade de textos.
