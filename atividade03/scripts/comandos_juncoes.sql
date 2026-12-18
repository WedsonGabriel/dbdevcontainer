-- ============================================================================
-- Atividade 3 - Script SELECT com Operadores de Junção
-- Projeto: ELEVA 
-- SGBD: PostgreSQL
-- ============================================================================

-- Comando D1. Listar o nome, sobrenome, e-mail, moeda preferida, tema visual e meta de poupança dos clientes ativos da plataforma (junção interna entre DUAS tabelas: USUARIO e CLIENTE).
SELECT
    u.first_name,
    u.last_name,
    u.email,
    c.preferencia_moeda,
    c.preferencia_tema,
    c.preferencia_meta_poupanca
FROM eleva.usuario u
INNER JOIN eleva.cliente c
    ON c.id_usuario = u.id_usuario
WHERE u.is_active = TRUE
  AND c.is_excluido = FALSE
ORDER BY u.first_name;

-- Comando D2. Listar a descrição, valor e data de cada lançamento ativo, juntamente com o nome da sua categoria e o intervalo do período financeiro em que foi contabilizado (junção interna entre TRÊS tabelas: LANCAMENTO, CATEGORIA e PERIODO).
SELECT
    l.descricao,
    l.valor,
    l.data,
    cat.nome AS categoria,
    p.data_inicio AS inicio_periodo,
    p.data_fim AS fim_periodo
FROM eleva.lancamento l
INNER JOIN eleva.categoria cat
    ON l.id_categoria = cat.id_categoria
INNER JOIN eleva.periodo p
    ON l.id_periodo = p.id_periodo
WHERE l.is_excluido = FALSE
ORDER BY l.data;

-- Comando D3. Listar todos os clientes e seus respectivos objetivos financeiros (cofrinhos), exibindo inclusive os clientes que ainda não cadastraram nenhum objetivo (junção externa LEFT OUTER JOIN entre CLIENTE e OBJETIVO_FINANCEIRO).
SELECT
    c.id_cliente,
    c.preferencia_moeda,
    c.preferencia_meta_poupanca,
    obj.nome AS objetivo,
    obj.valor_meta,
    obj.valor_depositado,
    obj.status
FROM eleva.cliente c
LEFT OUTER JOIN eleva.objetivo_financeiro obj
    ON obj.id_cliente = c.id_cliente
ORDER BY c.id_cliente, obj.nome;

-- Comando D4. Listar todos os lançamentos e todas as instituições financeiras cadastradas, exibindo tanto lançamentos sem banco vinculado quanto bancos que ainda não possuem lançamentos associados (junção qualificada FULL OUTER JOIN entre LANCAMENTO e BANCO).
SELECT
    l.id_lancamento,
    l.descricao,
    l.valor,
    b.id_banco,
    b.nome AS banco,
    b.codigo_hexa
FROM eleva.lancamento l
FULL OUTER JOIN eleva.banco b
    ON l.id_banco = b.id_banco
ORDER BY l.id_lancamento NULLS LAST, b.id_banco;
