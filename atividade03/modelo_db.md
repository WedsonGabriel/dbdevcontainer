# Atividade 3 — Modelo de Dados Revisado (ELEVA)

## 1. Identificação da Equipe

- **Instituição:** Instituto Federal do Rio Grande do Norte (IFRN) — Campus Natal-Central (CNAT)
- **Curso:** Tecnologia em Análise e Desenvolvimento de Sistemas (TADS)
- **Aplicação Analisada:** **ELEVA** — Plataforma web de orçamento doméstico e educação financeira progressiva ([tads-cnat/eleva](https://github.com/tads-cnat/eleva))
- **Integrantes (máximo 3 alunos):**

| Integrante | GitHub |
| :--- | :--- |
| Gustavo Jácome | [@gustavofjacome](https://github.com/gustavofjacome) |
| Maxwell Dantas | [@maxwell-dantas](https://github.com/maxwell-dantas) |
| Wedson Gabriel | [@WedsonGabriel](https://github.com/WedsonGabriel) |

---

## 2. Revisão da Modelagem Relacional (Atividade 2 → Atividade 3)

Com base na análise do código mais recente da aplicação **ELEVA** (Django 5.2, apps `usuarios`, `banco`, `dashboard`, `economias` e `educacao`, além do `django.contrib.auth`), a modelagem relacional concebida na Atividade 2 (`doc/bd/bd.md`) foi revisada para refletir fielmente o banco de dados efetivamente implementado na aplicação:

1. **Remoção das tabelas de escopo futuro não implementadas:** As tabelas `PLANO`, `ASSINATURA` e `PAGAMENTO`, bem como a coluna `CLIENTE.id_plano`, constavam na modelagem inicial como escopo futuro e não existem nos *models* da versão atual do código. Elas foram removidas do modelo revisado.
2. **Correção do relacionamento 1:1 entre `USUARIO` e `CLIENTE`:** No diagrama anterior, a chave estrangeira `id_cliente` estava alocada em `USER`. No código real (`usuarios/models.py`), `Cliente` define `user = models.OneToOneField(User, on_delete=models.CASCADE)`. Assim, a chave estrangeira `id_usuario` (`UNIQUE NOT NULL`) foi posicionada corretamente na tabela `cliente`. Além disso, a tabela foi nomeada `usuario` (equivalente a `auth_user` do Django) para evitar conflito com a palavra reservada `USER` no PostgreSQL.
3. **Correção do auto-relacionamento em `lancamento`:** A coluna de referência ao lançamento original em casos de recorrência/parcelamento foi nomeada explicitamente como `id_lancamento_origem` (substituindo a notação ambígua `id_lancamento (FK)` do diagrama anterior), com restrição `CHECK (id_lancamento_origem <> id_lancamento)` e unicidade composta `UNIQUE (id_lancamento_origem, id_periodo)`.
4. **Padronização para PostgreSQL (`snake_case` e schema `eleva`):** Todas as 18 tabelas e suas colunas foram padronizadas em `snake_case` dentro do schema `eleva`, mantendo correspondência explícita com as tabelas associativas do diagrama anterior (`POSSUI` → `aula_material_apoio`; `SELECIONA` → `cliente_alternativa`).
5. **Explicitação das regras de integridade do código:** Foram incorporadas ao DDL e ao dicionário as restrições `CHECK`, `UNIQUE`, `DEFAULT` e políticas referenciais (`ON DELETE CASCADE`, `ON DELETE SET NULL`, `ON DELETE RESTRICT`) implementadas nos *models* e métodos `clean()` da aplicação (como validação de formato hexadecimal `#RRGGBB`, faixa de `preferencia_periodo_financeiro` entre 1 e 28, consistência entre `status` e `valor_depositado` em `objetivo_financeiro`, e `ON DELETE RESTRICT` para `periodo` em `lancamento`, equivalente ao `models.PROTECT` do Django).

---

## 3. Diagrama Relacional

```mermaid
erDiagram
    USUARIO {
        int id_usuario PK
        varchar username UK
        varchar first_name
        varchar last_name
        varchar email
        varchar password
        boolean is_active
    }

    CLIENTE {
        int id_cliente PK
        int id_usuario FK "UNIQUE"
        varchar foto
        boolean is_excluido
        varchar email_recuperacao
        varchar preferencia_moeda
        varchar preferencia_idioma
        varchar preferencia_tema
        smallint preferencia_periodo_financeiro
        decimal preferencia_meta_poupanca
        boolean preferencia_alerta
    }

    BANCO {
        int id_banco PK
        varchar nome
        varchar codigo_hexa
        int id_cliente FK "NULLABLE"
    }

    CATEGORIA {
        int id_categoria PK
        varchar nome
        varchar codigo_hexa
        int id_cliente FK "NULLABLE"
    }

    PERIODO {
        int id_periodo PK
        date data_inicio
        date data_fim
    }

    OBJETIVO_FINANCEIRO {
        int id_objetivo_financeiro PK
        varchar nome
        varchar icone
        decimal valor_meta
        decimal valor_depositado
        varchar status
        int id_cliente FK
        int id_banco FK "NULLABLE"
    }

    LANCAMENTO {
        int id_lancamento PK
        text descricao
        decimal valor
        date data
        time hora
        int tipo
        boolean is_autocadastro
        boolean is_excluido
        int id_cliente FK
        int id_categoria FK
        int id_periodo FK
        int id_banco FK "NULLABLE"
        int id_objetivo_financeiro FK "NULLABLE"
        int id_lancamento_origem FK "NULLABLE"
    }

    PARCELA {
        int id_parcela PK
        int parcela_atual
        int qtd_parcelas
        decimal valor
        date data_vencimento
        int id_lancamento FK "UNIQUE"
    }

    MODULO {
        int id_modulo PK
        varchar nome
        boolean is_excluido
    }

    MATERIAL_APOIO {
        int id_material_apoio PK
        text descricao
        varchar link
        boolean is_excluido
    }

    AULA {
        int id_aula PK
        varchar titulo
        date data_publicacao
        boolean is_excluido
        int id_modulo FK
    }

    AULA_TEXTO {
        int id_aula_texto PK
        text texto
        int id_aula FK "UNIQUE"
    }

    AULA_VIDEO {
        int id_aula_video PK
        varchar url_video
        int id_aula FK "UNIQUE"
    }

    AULA_MATERIAL_APOIO {
        int id_aula PK, FK
        int id_material_apoio PK, FK
    }

    QUESTAO {
        int id_questao PK
        text enunciado
        boolean is_excluido
        int id_modulo FK
    }

    ALTERNATIVA {
        int id_alternativa PK
        text texto
        boolean correta
        int id_questao FK
    }

    CLIENTE_ALTERNATIVA {
        int id_cliente PK, FK
        int id_alternativa PK, FK
    }

    PROGRESSO_AULA {
        int id_progresso_aula PK
        varchar status
        int id_cliente FK
        int id_aula FK
    }

    USUARIO ||--|| CLIENTE : "possui perfil"
    CLIENTE ||--o{ BANCO : "cadastra"
    CLIENTE ||--o{ CATEGORIA : "cria"
    CLIENTE ||--o{ OBJETIVO_FINANCEIRO : "define"
    BANCO ||--o{ OBJETIVO_FINANCEIRO : "vincula"
    CLIENTE ||--o{ LANCAMENTO : "registra"
    CATEGORIA ||--o{ LANCAMENTO : "classifica"
    PERIODO ||--o{ LANCAMENTO : "agrupa"
    BANCO ||--o{ LANCAMENTO : "movimenta"
    OBJETIVO_FINANCEIRO ||--o{ LANCAMENTO : "associa"
    LANCAMENTO ||--o{ LANCAMENTO : "origina ocorrencia"
    LANCAMENTO ||--o| PARCELA : "detalha parcela"
    MODULO ||--o{ AULA : "contem"
    AULA ||--o| AULA_TEXTO : "formato texto"
    AULA ||--o| AULA_VIDEO : "formato video"
    AULA ||--o{ AULA_MATERIAL_APOIO : "possui"
    MATERIAL_APOIO ||--o{ AULA_MATERIAL_APOIO : "vinculado a"
    MODULO ||--o{ QUESTAO : "agrupa"
    QUESTAO ||--o{ ALTERNATIVA : "possui"
    CLIENTE ||--o{ CLIENTE_ALTERNATIVA : "seleciona"
    ALTERNATIVA ||--o{ CLIENTE_ALTERNATIVA : "marcada por"
    CLIENTE ||--o{ PROGRESSO_AULA : "acompanha"
    AULA ||--o{ PROGRESSO_AULA : "registrada em"
```

### Esquema Relacional (Notação Textual)

- **usuario** (<u>id_usuario</u>, username, first_name, last_name, email, password, is_active)
- **cliente** (<u>id_cliente</u>, *id_usuario* UNIQUE, foto, is_excluido, email_recuperacao, preferencia_moeda, preferencia_idioma, preferencia_tema, preferencia_periodo_financeiro, preferencia_meta_poupanca, preferencia_alerta)
- **banco** (<u>id_banco</u>, nome, codigo_hexa, *id_cliente*)
- **categoria** (<u>id_categoria</u>, nome, codigo_hexa, *id_cliente*)
- **periodo** (<u>id_periodo</u>, data_inicio, data_fim)
- **objetivo_financeiro** (<u>id_objetivo_financeiro</u>, nome, icone, valor_meta, valor_depositado, status, *id_cliente*, *id_banco*)
- **lancamento** (<u>id_lancamento</u>, descricao, valor, data, hora, tipo, is_autocadastro, is_excluido, *id_cliente*, *id_categoria*, *id_periodo*, *id_banco*, *id_objetivo_financeiro*, *id_lancamento_origem*)
- **parcela** (<u>id_parcela</u>, parcela_atual, qtd_parcelas, valor, data_vencimento, *id_lancamento* UNIQUE)
- **modulo** (<u>id_modulo</u>, nome, is_excluido)
- **material_apoio** (<u>id_material_apoio</u>, descricao, link, is_excluido)
- **aula** (<u>id_aula</u>, titulo, data_publicacao, is_excluido, *id_modulo*)
- **aula_texto** (<u>id_aula_texto</u>, texto, *id_aula* UNIQUE)
- **aula_video** (<u>id_aula_video</u>, url_video, *id_aula* UNIQUE)
- **aula_material_apoio** (<u>*id_aula*, *id_material_apoio*</u>)
- **questao** (<u>id_questao</u>, enunciado, is_excluido, *id_modulo*)
- **alternativa** (<u>id_alternativa</u>, texto, correta, *id_questao*)
- **cliente_alternativa** (<u>*id_cliente*, *id_alternativa*</u>)
- **progresso_aula** (<u>id_progresso_aula</u>, status, *id_cliente*, *id_aula*)

---

## 4. Dicionário de Dados

---
**Tabela:** `eleva.usuario`

*Descrição:* Armazena os dados de autenticação e identificação dos usuários da plataforma (equivalente ao model padrão `django.contrib.auth.models.User`).

*Observações:* Relacionamento 1:1 com `cliente`, cuja chave estrangeira `id_usuario` (`UNIQUE`) reside na tabela `cliente`.

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_usuario` | Identificador único do usuário | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `username` | Nome de usuário único para autenticação | VARCHAR | 150 | &#9744; | &#9744; | &#9744; | &#9745; | &#9744; | - | Não vazio |
| `first_name` | Primeiro nome do usuário | VARCHAR | 150 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `''` | - |
| `last_name` | Sobrenome do usuário | VARCHAR | 150 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `''` | - |
| `email` | Endereço de e-mail principal do usuário | VARCHAR | 254 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `''` | - |
| `password` | Senha criptografada (hash) do usuário | VARCHAR | 128 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `is_active` | Indica se a conta do usuário está ativa | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `TRUE` | - |

---
**Tabela:** `eleva.cliente`

*Descrição:* Armazena os dados de perfil e as preferências pessoais de cada cliente cadastrado na plataforma ELEVA (`usuarios.Cliente`).

*Observações:* Possui `ON DELETE CASCADE` para `id_usuario`. Por regra de negócio (`Cliente.clean`), `email_recuperacao` deve ser diferente de `usuario.email`.

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_cliente` | Identificador único do cliente | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `id_usuario` | Usuário de autenticação vinculado (1:1) | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9745; | &#9744; | - | `FK -> usuario(id_usuario) ON DELETE CASCADE` |
| `foto` | Caminho ou URL da foto de perfil | VARCHAR | 255 | &#9745; | &#9744; | &#9744; | &#9744; | &#9744; | `NULL` | - |
| `is_excluido` | Indica exclusão lógica da conta | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | - |
| `email_recuperacao` | E-mail secundário para recuperação | VARCHAR | 255 | &#9745; | &#9744; | &#9744; | &#9744; | &#9744; | `NULL` | Diferente de `usuario.email` (regra de negócio) |
| `preferencia_moeda` | Código ISO da moeda preferida | VARCHAR | 3 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `'BRL'` | `IN ('BRL','USD','EUR','GBP','JPY','CNY','INR','AUD','CAD','CHF')` |
| `preferencia_idioma` | Código do idioma preferido | VARCHAR | 5 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `'pt-BR'` | `IN ('pt-BR','en-US','es-ES','fr-FR','de-DE','it-IT','ja-JP','zh-CN','ru-RU')` |
| `preferencia_tema` | Tema visual escolhido pelo cliente | VARCHAR | 10 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `'sistema'` | `IN ('claro','escuro','sistema')` |
| `preferencia_periodo_financeiro` | Dia do mês de início do período financeiro | SMALLINT | - | &#9745; | &#9744; | &#9744; | &#9744; | &#9744; | `5` | `BETWEEN 1 AND 28` |
| `preferencia_meta_poupanca` | Percentual de meta de poupança mensal | DECIMAL | 5,2 | &#9745; | &#9744; | &#9744; | &#9744; | &#9744; | `NULL` | `>= 0 AND <= 100` |
| `preferencia_alerta` | Indica se o cliente recebe alertas de gastos | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `TRUE` | - |

---
**Tabela:** `eleva.banco`

*Descrição:* Armazena instituições financeiras padrão do sistema ou cadastradas pelos clientes (`banco.Banco`).

*Observações:* Possui restrição de unicidade composta `unique_banco_cliente` sobre `(id_cliente, nome)`. Quando `id_cliente` é `NULL`, trata-se de um banco padrão do sistema.

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_banco` | Identificador único do banco | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `nome` | Nome da instituição financeira | VARCHAR | 45 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio; `UNIQUE (id_cliente, nome)` |
| `codigo_hexa` | Cor de identificação em hexadecimal | VARCHAR | 7 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `'#E7E7E7'` | `codigo_hexa ~ '^#[0-9A-Fa-f]{6}$'` |
| `id_cliente` | Cliente proprietário (`NULL` para padrão) | INTEGER | - | &#9745; | &#9744; | &#9745; | &#9744; | &#9744; | `NULL` | `FK -> cliente(id_cliente) ON DELETE CASCADE` |

---
**Tabela:** `eleva.categoria`

*Descrição:* Armazena categorias padrão do sistema ou personalizadas pelo cliente para classificação dos lançamentos (`dashboard.Categoria`).

*Observações:* Possui restrição de unicidade composta `unique_categoria_cliente` sobre `(id_cliente, nome)`. Quando `id_cliente` é `NULL`, trata-se de uma categoria padrão (ex.: Moradia, Alimentação, Transporte, Saúde, Lazer, Salário).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_categoria` | Identificador único da categoria | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `nome` | Nome da categoria | VARCHAR | 45 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio; `UNIQUE (id_cliente, nome)` |
| `codigo_hexa` | Cor da categoria em hexadecimal | VARCHAR | 7 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `'#E7E7E7'` | `codigo_hexa ~ '^#[0-9A-Fa-f]{6}$'` |
| `id_cliente` | Cliente proprietário (`NULL` para padrão) | INTEGER | - | &#9745; | &#9744; | &#9745; | &#9744; | &#9744; | `NULL` | `FK -> cliente(id_cliente) ON DELETE CASCADE` |

---
**Tabela:** `eleva.periodo`

*Descrição:* Define os intervalos mensais de contabilização nos quais os lançamentos financeiros são agrupados (`dashboard.Periodo`).

*Observações:* Possui restrição de unicidade composta `unique_periodo_datas` sobre `(data_inicio, data_fim)`.

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_periodo` | Identificador único do período | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `data_inicio` | Data de início do período | DATE | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | `UNIQUE (data_inicio, data_fim)` |
| `data_fim` | Data final do período | DATE | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | `data_fim >= data_inicio` |

---
**Tabela:** `eleva.objetivo_financeiro`

*Descrição:* Armazena os cofrinhos / metas de economia dos clientes, acompanhando o valor depositado e o status de conclusão (`economias.ObjetivoFinanceiro`).

*Observações:* Possui restrição de unicidade composta `unique_objetivo_cliente` sobre `(id_cliente, nome)`. Quando o banco vinculado é removido, `id_banco` recebe `NULL` (`ON DELETE SET NULL`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_objetivo_financeiro` | Identificador único do objetivo | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `nome` | Nome do objetivo financeiro | VARCHAR | 50 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio; `UNIQUE (id_cliente, nome)` |
| `icone` | Caminho ou URL da imagem/ícone | VARCHAR | 255 | &#9745; | &#9744; | &#9744; | &#9744; | &#9744; | `NULL` | - |
| `valor_meta` | Valor total da meta a alcançar | DECIMAL | 10,2 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | `valor_meta > 0` |
| `valor_depositado` | Valor já acumulado no objetivo | DECIMAL | 10,2 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `0.00` | `valor_depositado >= 0 AND valor_depositado <= valor_meta` |
| `status` | Situação atual do objetivo | VARCHAR | 20 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `'ANDAMENTO'` | `IN ('ANDAMENTO','CONCLUIDO')` + coerência com `valor_depositado` |
| `id_cliente` | Cliente proprietário do objetivo | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> cliente(id_cliente) ON DELETE CASCADE` |
| `id_banco` | Banco opcionalmente vinculado | INTEGER | - | &#9745; | &#9744; | &#9745; | &#9744; | &#9744; | `NULL` | `FK -> banco(id_banco) ON DELETE SET NULL` |

---
**Tabela:** `eleva.lancamento`

*Descrição:* Registra todas as movimentações financeiras do cliente: receitas (`1`), despesas (`2`), depósitos em objetivos (`3`) e retiradas de objetivos (`4`) (`dashboard.Lancamento`).

*Observações:* Possui auto-relacionamento opcional (`id_lancamento_origem`) para recorrências e parcelamentos, com restrição `unique_ocorrencia_por_periodo` sobre `(id_lancamento_origem, id_periodo)`. A exclusão de `periodo` é bloqueada enquanto houver lançamentos (`ON DELETE RESTRICT`, equivalente ao `models.PROTECT`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_lancamento` | Identificador único do lançamento | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `descricao` | Descrição detalhada da movimentação | TEXT | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `valor` | Valor monetário do lançamento | DECIMAL | 10,2 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | `valor > 0` |
| `data` | Data em que ocorreu a movimentação | DATE | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | - |
| `hora` | Hora de registro do lançamento | TIME | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `CURRENT_TIME` | - |
| `tipo` | Tipo (`1`=Receita, `2`=Despesa, `3`=Depósito, `4`=Retirada) | INTEGER | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | `IN (1, 2, 3, 4)` |
| `is_autocadastro` | Indica repetição automática mensal | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | - |
| `is_excluido` | Indica exclusão lógica do lançamento | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | - |
| `id_cliente` | Cliente que registrou o lançamento | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> cliente(id_cliente) ON DELETE CASCADE` |
| `id_categoria` | Categoria atribuída ao lançamento | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> categoria(id_categoria) ON DELETE CASCADE` |
| `id_periodo` | Período financeiro de contabilização | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> periodo(id_periodo) ON DELETE RESTRICT` |
| `id_banco` | Banco opcionalmente vinculado | INTEGER | - | &#9745; | &#9744; | &#9745; | &#9744; | &#9744; | `NULL` | `FK -> banco(id_banco) ON DELETE SET NULL` |
| `id_objetivo_financeiro` | Objetivo associado em depósito/retirada | INTEGER | - | &#9745; | &#9744; | &#9745; | &#9744; | &#9744; | `NULL` | `FK -> objetivo_financeiro(id_objetivo_financeiro) ON DELETE SET NULL` |
| `id_lancamento_origem` | Lançamento original de recorrência | INTEGER | - | &#9745; | &#9744; | &#9745; | &#9744; | &#9744; | `NULL` | `FK -> lancamento(id_lancamento) ON DELETE SET NULL`; `<> id_lancamento`; `UNIQUE (id_lancamento_origem, id_periodo)` |

---
**Tabela:** `eleva.parcela`

*Descrição:* Armazena os dados de parcelamento associados em relação 1:0..1 a um lançamento (`dashboard.Parcela`).

*Observações:* A coluna `id_lancamento` é `UNIQUE NOT NULL` (correspondente a `OneToOneField` no Django).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_parcela` | Identificador único da parcela | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `parcela_atual` | Número sequencial da parcela atual | INTEGER | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `1` | `parcela_atual >= 1 AND parcela_atual <= qtd_parcelas` |
| `qtd_parcelas` | Quantidade total de parcelas | INTEGER | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `1` | `qtd_parcelas >= 1` |
| `valor` | Valor monetário da parcela | DECIMAL | 10,2 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | `valor > 0` |
| `data_vencimento` | Data de vencimento da parcela | DATE | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | - |
| `id_lancamento` | Lançamento ao qual a parcela pertence | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9745; | &#9744; | - | `FK -> lancamento(id_lancamento) ON DELETE CASCADE` |

---
**Tabela:** `eleva.modulo`

*Descrição:* Agrupa aulas e questões do módulo de educação financeira (`educacao.Modulo`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_modulo` | Identificador único do módulo | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `nome` | Nome do módulo educacional | VARCHAR | 45 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `is_excluido` | Indica exclusão lógica do módulo | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | - |

---
**Tabela:** `eleva.material_apoio`

*Descrição:* Armazena recursos complementares (descrição e link) que podem ser associados a uma ou mais aulas (`educacao.MaterialApoio`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_material_apoio` | Identificador único do material | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `descricao` | Descrição do recurso complementar | TEXT | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `link` | URL de acesso ao material | VARCHAR | 500 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `is_excluido` | Indica exclusão lógica do material | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | - |

---
**Tabela:** `eleva.aula`

*Descrição:* Armazena os metadados de cada aula pertencente a um módulo educacional (`educacao.Aula`).

*Observações:* Cada aula possui conteúdo em `aula_texto` **ou** `aula_video` (mutuamente exclusivos por regra de negócio da aplicação).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_aula` | Identificador único da aula | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `titulo` | Título da aula | VARCHAR | 120 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `data_publicacao` | Data de publicação da aula | DATE | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `CURRENT_DATE` | - |
| `is_excluido` | Indica exclusão lógica da aula | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | - |
| `id_modulo` | Módulo ao qual a aula pertence | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> modulo(id_modulo) ON DELETE CASCADE` |

---
**Tabela:** `eleva.aula_texto`

*Descrição:* Armazena o conteúdo em texto/Markdown de aulas no formato leitura (`educacao.AulaTexto`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_aula_texto` | Identificador único da aula em texto | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `texto` | Conteúdo completo da aula (Markdown) | TEXT | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `id_aula` | Aula vinculada (1:1) | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9745; | &#9744; | - | `FK -> aula(id_aula) ON DELETE CASCADE` |

---
**Tabela:** `eleva.aula_video`

*Descrição:* Armazena a URL do vídeo de aulas no formato audiovisual (`educacao.AulaVideo`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_aula_video` | Identificador único da aula em vídeo | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `url_video` | URL do vídeo da aula | VARCHAR | 500 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `id_aula` | Aula vinculada (1:1) | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9745; | &#9744; | - | `FK -> aula(id_aula) ON DELETE CASCADE` |

---
**Tabela:** `eleva.aula_material_apoio`

*Descrição:* Tabela associativa N:N entre `aula` e `material_apoio` (correspondente a `POSSUI` no diagrama inicial e ao `ManyToManyField` `Aula.materiais_apoio`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_aula` | Identificador da aula vinculada | INTEGER | - | &#9744; | &#9745; | &#9745; | &#9744; | &#9744; | - | `FK -> aula(id_aula) ON DELETE CASCADE` |
| `id_material_apoio` | Identificador do material vinculado | INTEGER | - | &#9744; | &#9745; | &#9745; | &#9744; | &#9744; | - | `FK -> material_apoio(id_material_apoio) ON DELETE CASCADE` |

---
**Tabela:** `eleva.questao`

*Descrição:* Armazena as perguntas pertencentes ao banco de questões de cada módulo educacional (`educacao.Questao`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_questao` | Identificador único da questão | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `enunciado` | Texto do enunciado da questão | TEXT | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `is_excluido` | Indica exclusão lógica da questão | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | - |
| `id_modulo` | Módulo ao qual a questão pertence | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> modulo(id_modulo) ON DELETE CASCADE` |

---
**Tabela:** `eleva.alternativa`

*Descrição:* Armazena as opções de resposta de uma questão de quiz (`educacao.Alternativa`).

*Observações:* Regras de negócio da aplicação limitam cada questão a no máximo 4 alternativas, sendo apenas 1 com `correta = TRUE`.

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_alternativa` | Identificador único da alternativa | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `texto` | Texto da alternativa | TEXT | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | - | Não vazio |
| `correta` | Indica se é a resposta correta | BOOLEAN | - | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `FALSE` | Máximo 1 `TRUE` por `id_questao` (regra de negócio) |
| `id_questao` | Questão à qual a alternativa pertence | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> questao(id_questao) ON DELETE CASCADE` |

---
**Tabela:** `eleva.cliente_alternativa`

*Descrição:* Tabela associativa N:N que registra quais alternativas foram selecionadas por cada cliente nos quizzes (correspondente a `SELECIONA` no diagrama inicial e ao `ManyToManyField` `Alternativa.clientes`).

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_cliente` | Cliente que respondeu ao quiz | INTEGER | - | &#9744; | &#9745; | &#9745; | &#9744; | &#9744; | - | `FK -> cliente(id_cliente) ON DELETE CASCADE` |
| `id_alternativa` | Alternativa marcada pelo cliente | INTEGER | - | &#9744; | &#9745; | &#9745; | &#9744; | &#9744; | - | `FK -> alternativa(id_alternativa) ON DELETE CASCADE` |

---
**Tabela:** `eleva.progresso_aula`

*Descrição:* Registra o acompanhamento do progresso de cada cliente em cada aula (`educacao.ProgressoAula`).

*Observações:* Possui restrição de unicidade composta `unique_progresso_cliente_aula` sobre `(id_cliente, id_aula)`.

| Colunas | Descrição | Tipo de Dado | Tamanho | Null | PK | FK | Unique | Identity | Default | Check / Restrição |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `id_progresso_aula` | Identificador único do registro de progresso | INTEGER | - | &#9744; | &#9745; | &#9744; | &#9745; | &#9745; | - | - |
| `status` | Situação do cliente na aula | VARCHAR | 20 | &#9744; | &#9744; | &#9744; | &#9744; | &#9744; | `'NAO_INICIADO'` | `IN ('NAO_INICIADO','EM_ANDAMENTO','CONCLUIDA')` |
| `id_cliente` | Cliente que está cursando a aula | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> cliente(id_cliente) ON DELETE CASCADE` |
| `id_aula` | Aula acompanhada | INTEGER | - | &#9744; | &#9744; | &#9745; | &#9744; | &#9744; | - | `FK -> aula(id_aula) ON DELETE CASCADE`; `UNIQUE (id_cliente, id_aula)` |
