2026-12-03 20:53

Status: #draft 

Tags: 

----
# ***Conceito Geral***

**System Design** é o processo de definir como os componentes de um sistema se organizam e se comunicam para atender às necessidades de quem o usa. Em um aplicativo web, isso inclui decidir como o cliente envia requisições, onde os dados ficam e como o sistema lida com picos de tráfego e falhas.

## Requisitos

- **Funcionais** descrevem o que o sistema precisa fazer. Um encurtador de links precisa gerar um código para cada URL cadastrada e redirecionar quem acessa esse código.
- **Não funcionais** descrevem como o sistema precisa operar. O redirecionamento pode ter uma meta de latência e precisar continuar disponível mesmo quando uma instância da aplicação falha.

## Conceitos básicos

| Conceito | O que significa |
| --- | --- |
| **Latência** | Tempo que uma operação leva para responder, normalmente medido em milissegundos. |
| **Vazão (throughput)** | Quantidade de operações processadas por unidade de tempo, como requisições por segundo. |
| **Escalabilidade** | Capacidade de lidar com mais carga ao adicionar recursos. Escalar verticalmente é aumentar os recursos de uma máquina. Escalar horizontalmente é adicionar mais máquinas ou instâncias. |
| **Disponibilidade** | Proporção do tempo em que o sistema está acessível e consegue atender aos usuários. |
| **Consistência dos dados** | Garantias sobre quais valores uma leitura pode retornar após uma escrita. Em um sistema com réplicas, uma leitura pode acessar uma cópia que ainda não recebeu a última atualização. |

## Componentes comuns

- **API** define como o cliente solicita operações ao sistema.
- **Banco de dados** armazena informações que precisam persistir, como a associação entre um código curto e a URL original.
- **Cache** guarda cópias de dados acessados com frequência para reduzir a latência e as consultas ao banco.
- **Balanceador de carga** distribui as requisições entre instâncias da aplicação.
- **Fila de mensagens** permite processar tarefas de forma assíncrona, como registrar cliques para gerar estatísticas.

## Exemplo de arquitetura

Em uma primeira versão do encurtador, a aplicação cria o código e salva a URL no banco. Quando alguém acessa o link curto, a aplicação consulta o código e responde com um redirecionamento.

```mermaid
flowchart LR
    A[Cliente] --> B[API do encurtador]
    B --> C[(Banco de dados)]
```

Se muitas requisições consultarem os mesmos links, um cache pode reduzir a carga no banco. O custo dessa escolha é gerenciar as cópias. Se o destino de um link mudar, o cache pode continuar servindo a URL antiga até que a entrada seja atualizada ou expire. Esse compromisso entre benefícios e custos é um **trade-off**.

## Como começar um desenho

1. Identifique as operações essenciais e as metas de latência e disponibilidade.
2. Estime o volume de requisições e de dados para entender a carga esperada.
3. Desenhe o caminho de uma requisição e identifique onde os dados são lidos e gravados.
4. Analise o que acontece em picos de tráfego ou quando um componente falha. Use esses cenários para decidir quais componentes adicionais fazem sentido.

---
# ***Referências***

- [[6 - Full Notes/System Design/2 - Bancos de Dados/SQL/1 - Introdução|Banco de dados]]
