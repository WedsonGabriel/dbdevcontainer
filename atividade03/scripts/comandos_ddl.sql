-- ============================================================================
-- Atividade 3 - DDL 
-- Projeto: ELEVA 
-- SGBD: PostgreSQL
-- ============================================================================

-- Comando A0. Criar o schema eleva para organizar todas as tabelas da aplicação.
CREATE SCHEMA IF NOT EXISTS eleva;

-- Comando A1. Criar a tabela USUARIO para armazenar os dados de autenticação dos usuários da plataforma (equivalente a auth_user do Django).
CREATE TABLE eleva.usuario (
    id_usuario INTEGER GENERATED ALWAYS AS IDENTITY,
    username VARCHAR(150) NOT NULL,
    first_name VARCHAR(150) NOT NULL DEFAULT '',
    last_name VARCHAR(150) NOT NULL DEFAULT '',
    email VARCHAR(254) NOT NULL DEFAULT '',
    password VARCHAR(128) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT usuario_pk PRIMARY KEY (id_usuario),
    CONSTRAINT usuario_username_un UNIQUE (username),
    CONSTRAINT usuario_username_chk CHECK (LENGTH(TRIM(username)) > 0),
    CONSTRAINT usuario_password_chk CHECK (LENGTH(TRIM(password)) > 0)
);

-- Comando A2. Criar a tabela CLIENTE para armazenar o perfil e as preferências pessoais de cada cliente (relação 1:1 com USUARIO).
CREATE TABLE eleva.cliente (
    id_cliente INTEGER GENERATED ALWAYS AS IDENTITY,
    id_usuario INTEGER NOT NULL,
    foto VARCHAR(255) NULL,
    is_excluido BOOLEAN NOT NULL DEFAULT FALSE,
    email_recuperacao VARCHAR(255) NULL,
    preferencia_moeda VARCHAR(3) NOT NULL DEFAULT 'BRL',
    preferencia_idioma VARCHAR(5) NOT NULL DEFAULT 'pt-BR',
    preferencia_tema VARCHAR(10) NOT NULL DEFAULT 'sistema',
    preferencia_periodo_financeiro SMALLINT NULL DEFAULT 5,
    preferencia_meta_poupanca DECIMAL(5, 2) NULL,
    preferencia_alerta BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT cliente_pk PRIMARY KEY (id_cliente),
    CONSTRAINT cliente_usuario_un UNIQUE (id_usuario),
    CONSTRAINT cliente_usuario_fk FOREIGN KEY (id_usuario)
        REFERENCES eleva.usuario (id_usuario)
        ON DELETE CASCADE,
    CONSTRAINT cliente_moeda_chk CHECK (
        preferencia_moeda IN ('BRL', 'USD', 'EUR', 'GBP', 'JPY', 'CNY', 'INR', 'AUD', 'CAD', 'CHF')
    ),
    CONSTRAINT cliente_idioma_chk CHECK (
        preferencia_idioma IN ('pt-BR', 'en-US', 'es-ES', 'fr-FR', 'de-DE', 'it-IT', 'ja-JP', 'zh-CN', 'ru-RU')
    ),
    CONSTRAINT cliente_tema_chk CHECK (
        preferencia_tema IN ('claro', 'escuro', 'sistema')
    ),
    CONSTRAINT cliente_periodo_chk CHECK (
        preferencia_periodo_financeiro IS NULL
        OR preferencia_periodo_financeiro BETWEEN 1 AND 28
    ),
    CONSTRAINT cliente_meta_poupanca_chk CHECK (
        preferencia_meta_poupanca IS NULL
        OR (preferencia_meta_poupanca >= 0.00 AND preferencia_meta_poupanca <= 100.00)
    )
);

-- Comando A3. Criar a tabela BANCO para armazenar instituições financeiras padrão do sistema ou personalizadas pelos clientes.
CREATE TABLE eleva.banco (
    id_banco INTEGER GENERATED ALWAYS AS IDENTITY,
    nome VARCHAR(45) NOT NULL,
    codigo_hexa VARCHAR(7) NOT NULL DEFAULT '#E7E7E7',
    id_cliente INTEGER NULL,
    CONSTRAINT banco_pk PRIMARY KEY (id_banco),
    CONSTRAINT unique_banco_cliente UNIQUE (id_cliente, nome),
    CONSTRAINT banco_cliente_fk FOREIGN KEY (id_cliente)
        REFERENCES eleva.cliente (id_cliente)
        ON DELETE CASCADE,
    CONSTRAINT banco_nome_chk CHECK (LENGTH(TRIM(nome)) > 0),
    CONSTRAINT banco_hexa_chk CHECK (codigo_hexa ~ '^#[0-9A-Fa-f]{6}$')
);

-- Comando A4. Criar a tabela CATEGORIA para armazenar categorias padrão do sistema ou criadas pelos clientes para classificação de lançamentos.
CREATE TABLE eleva.categoria (
    id_categoria INTEGER GENERATED ALWAYS AS IDENTITY,
    nome VARCHAR(45) NOT NULL,
    codigo_hexa VARCHAR(7) NOT NULL DEFAULT '#E7E7E7',
    id_cliente INTEGER NULL,
    CONSTRAINT categoria_pk PRIMARY KEY (id_categoria),
    CONSTRAINT unique_categoria_cliente UNIQUE (id_cliente, nome),
    CONSTRAINT categoria_cliente_fk FOREIGN KEY (id_cliente)
        REFERENCES eleva.cliente (id_cliente)
        ON DELETE CASCADE,
    CONSTRAINT categoria_nome_chk CHECK (LENGTH(TRIM(nome)) > 0),
    CONSTRAINT categoria_hexa_chk CHECK (codigo_hexa ~ '^#[0-9A-Fa-f]{6}$')
);

-- Comando A5. Criar a tabela PERIODO para definir os intervalos mensais de contabilização dos lançamentos financeiros.
CREATE TABLE eleva.periodo (
    id_periodo INTEGER GENERATED ALWAYS AS IDENTITY,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    CONSTRAINT periodo_pk PRIMARY KEY (id_periodo),
    CONSTRAINT unique_periodo_datas UNIQUE (data_inicio, data_fim),
    CONSTRAINT periodo_datas_chk CHECK (data_fim >= data_inicio)
);

-- Comando A6. Criar a tabela OBJETIVO_FINANCEIRO para armazenar os cofrinhos e metas de economia dos clientes.
CREATE TABLE eleva.objetivo_financeiro (
    id_objetivo_financeiro INTEGER GENERATED ALWAYS AS IDENTITY,
    nome VARCHAR(50) NOT NULL,
    icone VARCHAR(255) NULL,
    valor_meta DECIMAL(10, 2) NOT NULL,
    valor_depositado DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    status VARCHAR(20) NOT NULL DEFAULT 'ANDAMENTO',
    id_cliente INTEGER NOT NULL,
    id_banco INTEGER NULL,
    CONSTRAINT objetivo_financeiro_pk PRIMARY KEY (id_objetivo_financeiro),
    CONSTRAINT unique_objetivo_cliente UNIQUE (id_cliente, nome),
    CONSTRAINT objetivo_cliente_fk FOREIGN KEY (id_cliente)
        REFERENCES eleva.cliente (id_cliente)
        ON DELETE CASCADE,
    CONSTRAINT objetivo_banco_fk FOREIGN KEY (id_banco)
        REFERENCES eleva.banco (id_banco)
        ON DELETE SET NULL,
    CONSTRAINT objetivo_nome_chk CHECK (LENGTH(TRIM(nome)) > 0),
    CONSTRAINT objetivo_meta_chk CHECK (valor_meta > 0.00),
    CONSTRAINT objetivo_depositado_chk CHECK (valor_depositado >= 0.00 AND valor_depositado <= valor_meta),
    CONSTRAINT objetivo_status_chk CHECK (status IN ('ANDAMENTO', 'CONCLUIDO')),
    CONSTRAINT objetivo_status_coerencia_chk CHECK (
        (status = 'CONCLUIDO' AND valor_depositado = valor_meta)
        OR (status = 'ANDAMENTO' AND valor_depositado < valor_meta)
    )
);

-- Comando A7. Criar a tabela LANCAMENTO para registrar receitas, despesas, depósitos e retiradas dos clientes.
CREATE TABLE eleva.lancamento (
    id_lancamento INTEGER GENERATED ALWAYS AS IDENTITY,
    descricao TEXT NOT NULL,
    valor DECIMAL(10, 2) NOT NULL,
    data DATE NOT NULL,
    hora TIME NOT NULL DEFAULT CURRENT_TIME,
    tipo INTEGER NOT NULL,
    is_autocadastro BOOLEAN NOT NULL DEFAULT FALSE,
    is_excluido BOOLEAN NOT NULL DEFAULT FALSE,
    id_cliente INTEGER NOT NULL,
    id_categoria INTEGER NOT NULL,
    id_periodo INTEGER NOT NULL,
    id_banco INTEGER NULL,
    id_objetivo_financeiro INTEGER NULL,
    id_lancamento_origem INTEGER NULL,
    CONSTRAINT lancamento_pk PRIMARY KEY (id_lancamento),
    CONSTRAINT unique_ocorrencia_por_periodo UNIQUE (id_lancamento_origem, id_periodo),
    CONSTRAINT lancamento_cliente_fk FOREIGN KEY (id_cliente)
        REFERENCES eleva.cliente (id_cliente)
        ON DELETE CASCADE,
    CONSTRAINT lancamento_categoria_fk FOREIGN KEY (id_categoria)
        REFERENCES eleva.categoria (id_categoria)
        ON DELETE CASCADE,
    CONSTRAINT lancamento_periodo_fk FOREIGN KEY (id_periodo)
        REFERENCES eleva.periodo (id_periodo)
        ON DELETE RESTRICT,
    CONSTRAINT lancamento_banco_fk FOREIGN KEY (id_banco)
        REFERENCES eleva.banco (id_banco)
        ON DELETE SET NULL,
    CONSTRAINT lancamento_objetivo_fk FOREIGN KEY (id_objetivo_financeiro)
        REFERENCES eleva.objetivo_financeiro (id_objetivo_financeiro)
        ON DELETE SET NULL,
    CONSTRAINT lancamento_origem_fk FOREIGN KEY (id_lancamento_origem)
        REFERENCES eleva.lancamento (id_lancamento)
        ON DELETE SET NULL,
    CONSTRAINT lancamento_descricao_chk CHECK (LENGTH(TRIM(descricao)) > 0),
    CONSTRAINT lancamento_valor_chk CHECK (valor > 0.00),
    CONSTRAINT lancamento_tipo_chk CHECK (tipo IN (1, 2, 3, 4)),
    CONSTRAINT lancamento_origem_diferente_chk CHECK (
        id_lancamento_origem IS NULL OR id_lancamento_origem <> id_lancamento
    )
);

-- Comando A8. Criar a tabela PARCELA para armazenar os detalhes de parcelamento vinculados a um lançamento (relação 1:0..1).
CREATE TABLE eleva.parcela (
    id_parcela INTEGER GENERATED ALWAYS AS IDENTITY,
    parcela_atual INTEGER NOT NULL DEFAULT 1,
    qtd_parcelas INTEGER NOT NULL DEFAULT 1,
    valor DECIMAL(10, 2) NOT NULL,
    data_vencimento DATE NOT NULL,
    id_lancamento INTEGER NOT NULL,
    CONSTRAINT parcela_pk PRIMARY KEY (id_parcela),
    CONSTRAINT parcela_lancamento_un UNIQUE (id_lancamento),
    CONSTRAINT parcela_lancamento_fk FOREIGN KEY (id_lancamento)
        REFERENCES eleva.lancamento (id_lancamento)
        ON DELETE CASCADE,
    CONSTRAINT parcela_qtd_chk CHECK (qtd_parcelas >= 1),
    CONSTRAINT parcela_atual_chk CHECK (parcela_atual >= 1 AND parcela_atual <= qtd_parcelas),
    CONSTRAINT parcela_valor_chk CHECK (valor > 0.00)
);

-- Comando A9. Criar a tabela MODULO para agrupar aulas e questões da trilha de educação financeira.
CREATE TABLE eleva.modulo (
    id_modulo INTEGER GENERATED ALWAYS AS IDENTITY,
    nome VARCHAR(45) NOT NULL,
    is_excluido BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT modulo_pk PRIMARY KEY (id_modulo),
    CONSTRAINT modulo_nome_chk CHECK (LENGTH(TRIM(nome)) > 0)
);

-- Comando A10. Criar a tabela MATERIAL_APOIO para armazenar recursos e links complementares de estudo.
CREATE TABLE eleva.material_apoio (
    id_material_apoio INTEGER GENERATED ALWAYS AS IDENTITY,
    descricao TEXT NOT NULL,
    link VARCHAR(500) NOT NULL,
    is_excluido BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT material_apoio_pk PRIMARY KEY (id_material_apoio),
    CONSTRAINT material_apoio_descricao_chk CHECK (LENGTH(TRIM(descricao)) > 0),
    CONSTRAINT material_apoio_link_chk CHECK (LENGTH(TRIM(link)) > 0)
);

-- Comando A11. Criar a tabela AULA para registrar as aulas publicadas em cada módulo educacional.
CREATE TABLE eleva.aula (
    id_aula INTEGER GENERATED ALWAYS AS IDENTITY,
    titulo VARCHAR(120) NOT NULL,
    data_publicacao DATE NOT NULL DEFAULT CURRENT_DATE,
    is_excluido BOOLEAN NOT NULL DEFAULT FALSE,
    id_modulo INTEGER NOT NULL,
    CONSTRAINT aula_pk PRIMARY KEY (id_aula),
    CONSTRAINT aula_modulo_fk FOREIGN KEY (id_modulo)
        REFERENCES eleva.modulo (id_modulo)
        ON DELETE CASCADE,
    CONSTRAINT aula_titulo_chk CHECK (LENGTH(TRIM(titulo)) > 0)
);

-- Comando A12. Criar a tabela AULA_TEXTO para armazenar o conteúdo em texto/Markdown das aulas de leitura (relação 1:1 com AULA).
CREATE TABLE eleva.aula_texto (
    id_aula_texto INTEGER GENERATED ALWAYS AS IDENTITY,
    texto TEXT NOT NULL,
    id_aula INTEGER NOT NULL,
    CONSTRAINT aula_texto_pk PRIMARY KEY (id_aula_texto),
    CONSTRAINT aula_texto_aula_un UNIQUE (id_aula),
    CONSTRAINT aula_texto_aula_fk FOREIGN KEY (id_aula)
        REFERENCES eleva.aula (id_aula)
        ON DELETE CASCADE,
    CONSTRAINT aula_texto_conteudo_chk CHECK (LENGTH(TRIM(texto)) > 0)
);

-- Comando A13. Criar a tabela AULA_VIDEO para armazenar o endereço do vídeo das aulas audiovisuais (relação 1:1 com AULA).
CREATE TABLE eleva.aula_video (
    id_aula_video INTEGER GENERATED ALWAYS AS IDENTITY,
    url_video VARCHAR(500) NOT NULL,
    id_aula INTEGER NOT NULL,
    CONSTRAINT aula_video_pk PRIMARY KEY (id_aula_video),
    CONSTRAINT aula_video_aula_un UNIQUE (id_aula),
    CONSTRAINT aula_video_aula_fk FOREIGN KEY (id_aula)
        REFERENCES eleva.aula (id_aula)
        ON DELETE CASCADE,
    CONSTRAINT aula_video_url_chk CHECK (LENGTH(TRIM(url_video)) > 0)
);

-- Comando A14. Criar a tabela associativa AULA_MATERIAL_APOIO (N:N entre AULA e MATERIAL_APOIO).
CREATE TABLE eleva.aula_material_apoio (
    id_aula INTEGER NOT NULL,
    id_material_apoio INTEGER NOT NULL,
    CONSTRAINT aula_material_apoio_pk PRIMARY KEY (id_aula, id_material_apoio),
    CONSTRAINT aula_material_aula_fk FOREIGN KEY (id_aula)
        REFERENCES eleva.aula (id_aula)
        ON DELETE CASCADE,
    CONSTRAINT aula_material_apoio_fk FOREIGN KEY (id_material_apoio)
        REFERENCES eleva.material_apoio (id_material_apoio)
        ON DELETE CASCADE
);

-- Comando A15. Criar a tabela QUESTAO para armazenar as perguntas do quiz de cada módulo educacional.
CREATE TABLE eleva.questao (
    id_questao INTEGER GENERATED ALWAYS AS IDENTITY,
    enunciado TEXT NOT NULL,
    is_excluido BOOLEAN NOT NULL DEFAULT FALSE,
    id_modulo INTEGER NOT NULL,
    CONSTRAINT questao_pk PRIMARY KEY (id_questao),
    CONSTRAINT questao_modulo_fk FOREIGN KEY (id_modulo)
        REFERENCES eleva.modulo (id_modulo)
        ON DELETE CASCADE,
    CONSTRAINT questao_enunciado_chk CHECK (LENGTH(TRIM(enunciado)) > 0)
);

-- Comando A16. Criar a tabela ALTERNATIVA para armazenar as opções de resposta de cada questão do quiz.
CREATE TABLE eleva.alternativa (
    id_alternativa INTEGER GENERATED ALWAYS AS IDENTITY,
    texto TEXT NOT NULL,
    correta BOOLEAN NOT NULL DEFAULT FALSE,
    id_questao INTEGER NOT NULL,
    CONSTRAINT alternativa_pk PRIMARY KEY (id_alternativa),
    CONSTRAINT alternativa_questao_fk FOREIGN KEY (id_questao)
        REFERENCES eleva.questao (id_questao)
        ON DELETE CASCADE,
    CONSTRAINT alternativa_texto_chk CHECK (LENGTH(TRIM(texto)) > 0)
);

-- Comando A17. Criar a tabela associativa CLIENTE_ALTERNATIVA (N:N entre CLIENTE e ALTERNATIVA) para registrar as respostas marcadas nos quizzes.
CREATE TABLE eleva.cliente_alternativa (
    id_cliente INTEGER NOT NULL,
    id_alternativa INTEGER NOT NULL,
    CONSTRAINT cliente_alternativa_pk PRIMARY KEY (id_cliente, id_alternativa),
    CONSTRAINT cliente_alternativa_cliente_fk FOREIGN KEY (id_cliente)
        REFERENCES eleva.cliente (id_cliente)
        ON DELETE CASCADE,
    CONSTRAINT cliente_alternativa_alternativa_fk FOREIGN KEY (id_alternativa)
        REFERENCES eleva.alternativa (id_alternativa)
        ON DELETE CASCADE
);

-- Comando A18. Criar a tabela PROGRESSO_AULA para acompanhar o status de conclusão de cada aula por cliente.
CREATE TABLE eleva.progresso_aula (
    id_progresso_aula INTEGER GENERATED ALWAYS AS IDENTITY,
    status VARCHAR(20) NOT NULL DEFAULT 'NAO_INICIADO',
    id_cliente INTEGER NOT NULL,
    id_aula INTEGER NOT NULL,
    CONSTRAINT progresso_aula_pk PRIMARY KEY (id_progresso_aula),
    CONSTRAINT unique_progresso_cliente_aula UNIQUE (id_cliente, id_aula),
    CONSTRAINT progresso_cliente_fk FOREIGN KEY (id_cliente)
        REFERENCES eleva.cliente (id_cliente)
        ON DELETE CASCADE,
    CONSTRAINT progresso_aula_fk FOREIGN KEY (id_aula)
        REFERENCES eleva.aula (id_aula)
        ON DELETE CASCADE,
    CONSTRAINT progresso_status_chk CHECK (status IN ('NAO_INICIADO', 'EM_ANDAMENTO', 'CONCLUIDA'))
);
