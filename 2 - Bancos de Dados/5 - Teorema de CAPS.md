2026-12-12 10:49

Status: #draft 

Tags: [[Banco de Dados]]

----
# Conceito geral

Durante uma partição de rede, um banco de dados distribuído não consegue garantir ao mesmo tempo **consistência** e **disponibilidade**.

## Consistência

- **C (Consistency).** Uma leitura reflete a última escrita confirmada ou uma mais recente.

---

## Disponibilidade

- **A (Availability).** Toda requisição que chega a um nó em funcionamento recebe uma resposta válida.

---

## Tolerância a partições

- **P (Partition Tolerance).** O sistema lida com partições de rede, que acontecem quando grupos de nós perdem a comunicação entre si mesmo continuando ligados.

## Exemplo com duas réplicas

Imagine um banco replicado em São Paulo e no Rio de Janeiro. O preço de um produto muda de **R$ 100 para R$ 80** em São Paulo, mas a rede entre as regiões cai antes de o Rio receber a atualização. Se alguém consultar o preço no Rio, o sistema pode seguir uma destas estratégias.

- **Priorizar consistência (CP).** Recusar a leitura enquanto não puder confirmar o preço atual.
- **Priorizar disponibilidade (AP).** Responder com o preço que a réplica tem, **R$ 100**, e atualizar a réplica quando a comunicação voltar.

## Pra que serve?

O teorema ajuda a decidir como cada operação deve se comportar quando a rede falha. Num catálogo, mostrar um preço temporariamente desatualizado pode ser aceitável. Na hora de cobrar, pode ser preferível interromper a compra se o sistema não puder confirmar o valor.

---
# ***Referências***
