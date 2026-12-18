-- ============================================================================
-- Atividade 3 - Script SELECT
-- Projeto: ELEVA
-- SGBD: PostgreSQL
-- ============================================================================

-- Comando C1. Listar todos os campos de todos os objetivos financeiros (cofrinhos) cadastrados na plataforma.
SELECT *
FROM eleva.objetivo_financeiro;

-- Comando C2. Listar a descrição, o valor e a data de todos os lançamentos do tipo Despesa (tipo = 2) (condição simples).
SELECT descricao, valor, data
FROM eleva.lancamento
WHERE tipo = 2;

-- Comando C3. Listar o nome, valor da meta, valor depositado e status dos objetivos financeiros que estão em andamento e possuem meta maior ou igual a R$ 5.000,00 (condição composta).
SELECT nome, valor_meta, valor_depositado, status
FROM eleva.objetivo_financeiro
WHERE status = 'ANDAMENTO'
  AND valor_meta >= 5000.00;

-- Comando C4. Listar, por tipo de movimentação, a quantidade de lançamentos, o valor total e o valor médio dos lançamentos ativos (não excluídos), agrupados por tipo (GROUP BY com condição).
SELECT
    tipo,
    COUNT(*) AS qtd_lancamentos,
    SUM(valor) AS valor_total,
    ROUND(AVG(valor), 2) AS valor_medio
FROM eleva.lancamento
WHERE is_excluido = FALSE
GROUP BY tipo
ORDER BY tipo;

-- Comando C5. Listar a descrição, o valor e a data das despesas ativas cujo valor está acima da média de todas as despesas ativas cadastradas (SELECT aninhado / subconsulta).
SELECT descricao, valor, data
FROM eleva.lancamento
WHERE tipo = 2
  AND is_excluido = FALSE
  AND valor > (
      SELECT AVG(valor)
      FROM eleva.lancamento
      WHERE tipo = 2
        AND is_excluido = FALSE
  )
ORDER BY valor DESC;
