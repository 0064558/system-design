2026-12-19 15:09
Status: #draft 
Tags: [[Banco de Dados]]

----
# ***Conceito Geral***

![[Federation - Home Region.png]]

* No desenho da aula, **federation** é a ***camada que coordena o acesso a bancos em várias regiões***. A ***aplicação envia a operação***, e essa ***camada decide onde executá-la***.

## Home region

- **Escrita.** O roteador usa o `user_id` para descobrir a região principal (*home region*) do usuário. No exemplo, mesmo com a requisição chegando ao servidor na China, a escrita segue para o banco primário em `us-east-1`.
- **Leitura.** A aplicação pode consultar uma réplica próxima se ela tiver os dados e o fluxo tolerar atraso de replicação. Para exibir uma alteração recém-confirmada, pode consultar o primário. [AWS · Roteamento pela região principal](https://aws.amazon.com/blogs/architecture/disaster-recovery-dr-architecture-on-aws-part-iv-multi-site-active-active/)
- **Consulta em várias regiões.** O coordenador escolhe quais bancos consultar, e o agregador combina os resultados. Em um total global de pedidos, por exemplo, cada banco responsável por uma parte dos pedidos retorna seu subtotal. [Vitess · Planos de execução distribuída](https://vitess.io/docs/25.0/concepts/execution-plans/)

**Trade-off.** Leituras locais podem ser mais rápidas. Escritas encaminhadas à região principal e consultas que atravessam regiões pagam o custo da rede. Com replicação assíncrona, a leitura local também pode trazer dados desatualizados.

O [[4 - Sharding e Partições Lógicas|sharding]] define como os dados são divididos. A federação coordena o acesso aos bancos que guardam esses dados.

---



