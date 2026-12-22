2026-12-07 21:35

Status: #draft 

Tags:

----
# ***Sharding***

* ***Sharding*** em banco de dados ==é a técnica de dividir um banco de dados grande em partes menores e independentes, chamadas **shards** (ou fragmentos), distribuídas entre vários servidores para escalar horizontalmente==. Cada shard guarda apenas um subconjunto dos dados, mas mantém a mesma estrutura lógica do banco original. 
* Em **System Design**, ele entra em cena quando uma única máquina atinge o limite de armazenamento, CPU, memória ou tráfego de leitura e escrita. 

## Sinônimos e termos relacionados

- **Particionamento horizontal** (ou _horizontal partitioning_): o termo mais direto para descrever a divisão das linhas de uma tabela entre diferentes nós.
- **Fragmentação de banco de dados**: tradução comum de _database sharding_ em português.
- **Escalonamento horizontal** (_scale-out_): a estratégia de adicionar mais máquinas ao sistema em vez de turbinar um único servidor. 

## Como funciona na prática

- **Chave de sharding (_shard key_)**: define qual coluna decide em qual servidor cada registro vai parar (como `user_id` ou região).
- **Estratégia de distribuição**: regras como faixa de valores, hash ou _consistent hashing_ espalham os dados entre os nós e facilitam rebalanceamentos.
- **Roteamento de consultas**: a aplicação ou um roteador identifica qual shard tem o dado pedido e manda a consulta direto para lá. 

## Exemplos de uso comuns

- **Redes sociais**: separar posts, mensagens ou perfis por `user_id` para que um shard não carregue a base inteira de usuários.
- **E-commerce e marketplaces**: dividir pedidos ou catálogos por região geográfica, faixa de ID de cliente ou loja.
- **Sistemas multi-tenant (SaaS)**: isolar ou agrupar dados de diferentes clientes empresariais em shards distintos para evitar que um cliente pesado derrube os outros. 

## Pontos de atenção

- **Hotspots**: uma chave mal escolhida pode concentrar tráfego demais em um único shard.
- **Consultas entre shards (_cross-shard queries_)**: buscar ou cruzar dados espalhados por vários servidores aumenta a latência e a complexidade.
- **Consistência e manutenção**: lidar com transações distribuídas, backups e rebalanceamento exige mais cuidado operacional.

---

# ***Partições Lógicas***

* ***Partições lógicas*** são ==subdivisões virtuais dos dados criadas a partir da chave de particionamento, antes mesmo de definir em qual servidor físico cada dado vai morar==. Elas agrupam registros que compartilham a mesma chave lógica, enquanto **partições físicas** (os _shards_ ou nós) são as máquinas reais que armazenam uma ou mais dessas partições lógicas.

## Diferença entre partição lógica e física

- **Partição lógica**: é a unidade conceitual de organização dos dados definida pela sua regra de negócio ou _partition key_ (por exemplo, todos os pedidos de um mesmo `user_id` ou de um mesmo mês).
- **Partição física**: é a infraestrutura real (instância de banco, disco ou servidor) onde os dados ficam gravados.
- **Relação de muitos para um**: um sistema costuma ter milhares ou milhões de partições lógicas distribuídas entre apenas dezenas de partições físicas.

## Shard key e partition key no marketplace

A **shard key** determina para qual shard o dado é gravado e para qual shard uma consulta pode ser encaminhada. A **partition key** determina como os registros são agrupados em partições.

Imagine um marketplace que distribui as vendas entre vários servidores e, dentro de cada shard, divide a tabela de vendas por mês.

- **Shard key (`loja_id`).** O ID da loja determina em qual shard ficam as vendas daquela loja.
- **Partition key (`criado_em`).** Dentro de cada shard, a data da venda determina sua partição mensal.

Para buscar as vendas de março da loja 42, o roteador usa `loja_id = 42` para encontrar o shard. Nesse shard, o banco usa o filtro de março em `criado_em` para ler apenas a partição daquele mês.

A mesma chave também pode cumprir as duas funções. Se o banco agrupar os pedidos por `cliente_id` e usar esse mesmo valor para encaminhar as consultas ao shard correspondente, `cliente_id` serve como partition key e shard key.

## Por que essa separação importa em System Design

- **Facilidade para escalar e rebalancear**: quando um servidor físico fica cheio, o banco não precisa recalcular a chave de cada linha; ele apenas move partições lógicas inteiras de uma máquina para outra.
- **Desacoplamento da arquitetura**: o código da aplicação trabalha pensando na chave lógica, sem precisar saber quantos servidores físicos existem por trás.
- **Isolamento e desempenho**: consultas filtradas pela chave da partição lógica vão direto ao ponto, reduzindo a varredura de dados.

## Exemplo prático (como no DynamoDB ou Cassandra)

- Imagine uma tabela de transações onde a chave de partição é `cliente_id`.
- Todos os registros do `cliente_123` formam **uma partição lógica**.
- Se você tiver 1 milhão de clientes, terá **1 milhão de partições lógicas**, que o banco espalha automaticamente entre, por exemplo, **10 servidores físicos**.
- Se o tráfego dobrar e você adicionar mais 10 servidores, o banco simplesmente realoca blocos dessas partições lógicas para os novos nós.

## Ponto de atenção

- **Partição quente (_hot partition_)**: se uma única partição lógica crescer demais ou receber tráfego extremo (como um usuário celebridade em uma rede social), ela pode sobrecarregar o servidor físico onde está hospedada, mesmo que o restante do cluster esteja ocioso.


---
# ***Referências***
