# Referência rápida de bancos de dados

| Quando você precisa… | Considere | Confira antes de escolher |
| --- | --- | --- |
| Confirmar várias mudanças juntas | Transação ACID | As regras de integridade estão cobertas? Qual isolamento a operação precisa? |
| Responder durante uma partição de rede | Decisão por operação no CAP | O fluxo pode aceitar dados antigos? Pode ficar temporariamente indisponível? |
| Distribuir o volume de dados | Sharding e chave alinhada às consultas | Há chaves quentes? Quais consultas cruzam shards? |
| Descobrir por que uma consulta demora | Vazão, p95 e `EXPLAIN (ANALYZE, BUFFERS)` | Compare linhas planejadas e reais. `ANALYZE` executa o comando. |
| Percorrer um feed em ordem estável | Índice composto e cursor com data e ID | O índice atende ao filtro e à ordenação? Há consultas N+1? |
| Evitar repetir uma agregação | View materializada | Defina o atraso máximo e o custo do refresh. |
| Reduzir a pressão de leitura | Cache-aside e réplicas | Invalide após o commit e confira de onde vêm os dados que repovoam o cache. |
| Mostrar uma alteração recém-confirmada | Leitura no primário naquele fluxo | Evite servir a versão antiga do cache ou da réplica assíncrona. |
| Absorver picos de processamento | Fila e worker idempotente | Confirme a mensagem após o commit e acompanhe o atraso da fila. |
| Atualizar uma linha sob concorrência | `UPDATE` condicional, versão ou `FOR UPDATE` | Verifique o resultado, o custo da espera e quando é seguro tentar de novo. |
| Atender mais de uma região | Roteamento pela *home region* e agregação por região responsável | Pondere latência de rede, atraso de replicação e contagem duplicada. |

## Modelos por padrão de acesso

| Consulta principal | Modelo a considerar | O que conferir |
| --- | --- | --- |
| Buscar um valor pelo ID | Chave-valor | A chave distribui a carga? Se for cache, qual atraso é aceitável? |
| Ler uma ficha e filtrar atributos por categoria | Documentos ou SQL com `jsonb` | Quais campos precisam de validação e índice? |
| Percorrer relações a vários saltos | Grafo | Quais relações e profundidades a consulta precisa percorrer? |
| Listar eventos de um dispositivo em um dia | *Wide-column* | A consulta informa a chave de partição e usa a ordenação prevista? |
| Encontrar descrições parecidas | Busca vetorial | Os *embeddings* e os filtros recuperam resultados relevantes? |
| Agregar poucas colunas de muitas linhas | Armazenamento colunar | Quais blocos podem ser ignorados? Quão recente precisa ser o relatório? |

## Termos para recuperar de memória

- **ACID** reúne atomicidade, consistência, isolamento e durabilidade. **BASE** descreve disponibilidade, estado que pode evoluir em segundo plano e consistência eventual.
- **Partição lógica** agrupa dados pela chave. **Shard** hospeda um subconjunto dos dados e pode reunir várias partições lógicas.
- **Partição quente** concentra tantas operações que limita a vazão, mesmo com capacidade livre em outras partições.
- **Esquema flexível** permite campos diferentes entre registros. Campos usados em regras ou filtros ainda precisam de contratos claros.
- **MVCC** mantém versões das linhas para que as leituras observem os dados visíveis ao comando ou à transação, conforme o isolamento.
- **Atualização perdida** ocorre quando uma escrita sobrescreve outra com base em um estado antigo. **Deadlock** é um ciclo em que transações aguardam recursos umas das outras.
- **Federação**, no desenho da aula, coordena o acesso aos bancos de mais de uma região. O roteador, o coordenador de consultas e o agregador têm funções distintas.
