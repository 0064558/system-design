2026-12-03 20:56

Status: #draft 

Tags:

----
# ***Conceito Geral***

* Bancos de Dados servem para armazenar, administrar e recuperar dados, de forma que esses dados sejam persistentes, ou seja, não fiquem salvos somente na memória RAM (temporária).


---
## ***SQL***

* O modelo de dados SQL é eficiente, robusto e escalável.
* SQL segue o conceitos de tabelas, com linhas e colunas.
* É **estruturado** (SCHEMA-ON-WRITE). Primeiro precisamos de uma tabela, para depois ter um dado.
* **ACID** (ATOMICITY). Tudo ou nada.
* **CONSISTENCY**. Regras.
* **ISOLATION**
* **DURABILITY**

### Bom para:
* Aplicações financeiras.
* Marketplaces
* CRMs/ERPs
* Consistencia
* Queries complexas
* Lógica de negocios core

### Dificuldades
* Escala vertical
* Writes distribuídos

---
# **NoSQL**
* A principal diferença do NoSQL para SQL, é que o NoSQL possui schema flexível.
* **Througput Alto**. Mais velocidade para dados massivos, que não são necessários ter consistência.
* **K/V STORES** (Caching, Redis, Sessões, Feature flags, rate limits, chaves de indempotências)
* **Document DB** (Mongo DB)
* **GraphDB** (neo4j)
* **Vector** (IA, RAG, pgVector)

### Bom para:
* Cache
* Escalabilidade
* Logs
* Esquema flexível
* User settings

### Dificuldades
* Difícil de fazer joins
* Mais fácil quebrar lógica de negócios


---

# ***VectorDB***
* RAG
* Cálculo matemático de documentos em matrizez para a LLM buscar o valor correspondente e retornar respostas melhores.

---
# ***Referências***
