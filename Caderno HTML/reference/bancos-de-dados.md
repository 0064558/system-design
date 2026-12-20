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

## Termos para recuperar de memória

- **ACID** reúne atomicidade, consistência, isolamento e durabilidade. **BASE** descreve disponibilidade, estado que pode evoluir em segundo plano e consistência eventual.
- **Partição lógica** agrupa dados pela chave. **Shard** hospeda um subconjunto dos dados e pode reunir várias partições lógicas.
- **MVCC** mantém versões das linhas para que as leituras observem os dados visíveis ao comando ou à transação, conforme o isolamento.
- **Atualização perdida** ocorre quando uma escrita sobrescreve outra com base em um estado antigo. **Deadlock** é um ciclo em que transações aguardam recursos umas das outras.
- **Federação**, no desenho da aula, coordena o acesso aos bancos de mais de uma região. O roteador, o coordenador de consultas e o agregador têm funções distintas.
