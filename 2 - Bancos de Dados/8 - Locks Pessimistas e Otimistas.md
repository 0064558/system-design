2026-12-17 21:57
Status: #draft 
Tags: [[Banco de Dados]] 

----
# ***Conceito Geral***

![[Locks Pessismistas e Otimistas.png]]

O exemplo da aula começa com um saldo de **R$ 100** e dois débitos concorrentes de **R$ 50** e **R$ 10**. Se ambos leem R$ 100 e gravam um novo saldo calculado na aplicação, a última escrita pode sobrescrever a anterior. O saldo final fica em R$ 50 ou R$ 90. Isso é uma **atualização perdida** (*lost update*). Se os dois débitos forem aplicados, o saldo final é **R$ 40**.

| Estratégia | Como lida com o conflito | Quando faz sentido |
| --- | --- | --- |
| **Pessimista** | Trava a linha antes de tomar a decisão. Uma operação concorrente que precisa de um lock incompatível normalmente espera. | A decisão exige ler e alterar o estado numa transação curta, com chance relevante de disputa. |
| **Otimista** | Valida a versão na escrita. Se a versão já mudou, a aplicação trata o conflito e decide se tenta novamente. | Conflitos são raros ou há um intervalo longo entre a leitura e a escrita, como num formulário de edição. |

## Controle pessimista com `SELECT FOR UPDATE`

O `SELECT ... FOR UPDATE` lê e trava a linha até o fim da transação. Com `READ COMMITTED`, se outro débito já estiver alterando a linha, o comando espera e, após o commit concorrente, lê a versão atualizada caso a linha ainda corresponda ao filtro. Uma leitura comum continua podendo consultar uma versão visível pelo MVCC. [PostgreSQL · Locks de linha](https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS) · [Read Committed](https://www.postgresql.org/docs/current/transaction-iso.html#XACT-READ-COMMITTED)

Nos exemplos, `contas.id` é a chave primária e `saldo_centavos` e `versao` são colunas de inteiros não nulos. No fluxo abaixo, a aplicação pode consultar o saldo para tomar uma decisão antes de gravar, mantendo a mesma transação e conexão.

```sql
BEGIN;

SELECT saldo_centavos
FROM contas
WHERE id = 42
FOR UPDATE;

UPDATE contas
SET saldo_centavos = saldo_centavos - 5000,
    versao = versao + 1
WHERE id = 42 AND saldo_centavos >= 5000
RETURNING saldo_centavos;

COMMIT;
```

O `UPDATE` retorna o saldo se o débito foi aplicado. Se retornar zero linhas, a conta está ausente ou o saldo é insuficiente. Encerre a transação com `ROLLBACK` se o débito fizer parte de um fluxo maior que precisa ser desfeito. [PostgreSQL · UPDATE](https://www.postgresql.org/docs/current/sql-update.html)

Em fluxos com várias linhas, um **deadlock** pode ocorrer se A travar a conta 42 e esperar pela 84, enquanto B faz o inverso. Adquira os locks em ordem consistente, por exemplo pelo ID da conta, e mantenha as transações curtas. O PostgreSQL aborta uma das transações envolvidas no deadlock. Se for seguro repetir a operação, recomece a transação inteira. [PostgreSQL · Deadlocks](https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-DEADLOCKS) · [Tratamento de falhas de serialização](https://www.postgresql.org/docs/current/mvcc-serialization-failure-handling.html)

### System Design - Lock Pessimista

![[Lock Pessimista.png]]

---
## Controle otimista com coluna de versão

A aplicação lê o saldo com a versão atual. Se leu `versao = 7`, pode tentar o débito de R$ 10 com essa condição. A comparação e a atualização acontecem no mesmo `UPDATE`. Todo caminho que altera o estado protegido deve incrementar a versão.

```sql
UPDATE contas
SET saldo_centavos = saldo_centavos - 1000,
    versao = versao + 1
WHERE id = 42 AND versao = 7 AND saldo_centavos >= 1000
RETURNING saldo_centavos, versao;
```

- **Uma linha retornada.** A versão correspondia e o débito foi aplicado. O resultado se torna definitivo no commit.
- **Zero linhas retornadas.** O débito não foi aplicado. Releia o estado para decidir como tratar a versão alterada, a conta ausente ou o saldo insuficiente. Se a lógica permitir uma nova tentativa, recalcule e valide de novo com a versão recém-lida. Em um formulário, pode fazer sentido mostrar o conflito e deixar a pessoa revisar a edição.

A estratégia dispensa um lock explícito durante o intervalo entre leitura e escrita. O `UPDATE` ainda usa locks internamente e pode esperar por uma escrita em andamento. Em `READ COMMITTED`, depois da espera o PostgreSQL reavalia o `WHERE` sobre a versão atual da linha. [PostgreSQL · Atualizações concorrentes](https://www.postgresql.org/docs/current/transaction-iso.html#XACT-READ-COMMITTED)

## Quando um `UPDATE` basta

Se a única regra for debitar uma conta com saldo suficiente, a própria instrução pode validar e aplicar a mudança de forma atômica. O `UPDATE` abaixo calcula o saldo no banco e verifica a condição na mesma operação.

```sql
UPDATE contas
SET saldo_centavos = saldo_centavos - 1000,
    versao = versao + 1
WHERE id = 42 AND saldo_centavos >= 1000
RETURNING saldo_centavos;
```

Com `READ COMMITTED`, dois débitos concorrentes sobre essa conta são aplicados sobre o saldo que estiver vigente no momento de cada atualização. Se o saldo ficar insuficiente após o primeiro, o segundo retorna zero linhas. Uma regra que envolve várias linhas, como registrar as duas pontas de uma transferência, precisa de uma transação que cubra toda a operação e de controle de concorrência adequado à regra. [PostgreSQL · Isolamento de transações](https://www.postgresql.org/docs/current/transaction-iso.html)

### System Design - Lock Otimista

![[Lock Otimista.png]]


---
# ***Referências***

- [[2 - ACID]]
- [[7 - Reads, Writes e Bottlenecks]]
