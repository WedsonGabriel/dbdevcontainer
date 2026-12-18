-- ============================================================================
-- Atividade 3 - DML
-- Projeto: ELEVA 
-- SGBD: PostgreSQL
-- ============================================================================

-- ============================================================================
-- B1. Comandos INSERT para inserir pelo menos 5 registros significativos em
--     cada uma das 18 tabelas que compõem o modelo relacional revisado.
-- ============================================================================

-- Comando B1.1. Inserir 5 usuários de autenticação na plataforma ELEVA.
INSERT INTO eleva.usuario (username, first_name, last_name, email, password, is_active)
VALUES
    ('ana.souza', 'Ana Beatriz', 'Souza', 'ana.souza@elevafinancas.com.br', 'pbkdf2_sha256$870000$a1b2c3d4$k9L2mP8qR4tV6xZ1nB5vC3wY7jH0fG2sE4dA9uI8oP=', TRUE),
    ('carlos.lima', 'Carlos Eduardo', 'Lima', 'carlos.lima@elevafinancas.com.br', 'pbkdf2_sha256$870000$e5f6g7h8$m2N4bV6cX8zL0kJ3hG5fD7sA9pO1iU3yT5rE7wQ9mK=', TRUE),
    ('fernanda.oliveira', 'Fernanda', 'Oliveira', 'fernanda.oliveira@elevafinancas.com.br', 'pbkdf2_sha256$870000$i9j0k1l2$q8W6eR4tY2uI0oP9aS7dF5gH3jK1lZ9xC7vB5nM3bV=', TRUE),
    ('lucas.ferreira', 'Lucas Mendes', 'Ferreira', 'lucas.ferreira@elevafinancas.com.br', 'pbkdf2_sha256$870000$m3n4o5p6$z1X3cV5bN7mA9sD2fG4hJ6kL8pO0iU2yT4rE6wQ8nM=', TRUE),
    ('mariana.rocha', 'Mariana Costa', 'Rocha', 'mariana.rocha@elevafinancas.com.br', 'pbkdf2_sha256$870000$q7r8s9t0$p9O7iU5yT3rE1wQ8aS6dF4gH2jK0lZ8xC6vB4nM2qW=', TRUE);

-- Comando B1.2. Inserir 5 perfis de clientes com suas preferências financeiras e visuais.
INSERT INTO eleva.cliente (
    id_usuario, foto, is_excluido, email_recuperacao,
    preferencia_moeda, preferencia_idioma, preferencia_tema,
    preferencia_periodo_financeiro, preferencia_meta_poupanca, preferencia_alerta
)
VALUES
    (1, 'usuarios/fotos/ana_souza.jpg', FALSE, 'ana.backup@gmail.com', 'BRL', 'pt-BR', 'claro', 5, 20.00, TRUE),
    (2, 'usuarios/fotos/carlos_lima.jpg', FALSE, 'carlos.pessoal@outlook.com', 'BRL', 'pt-BR', 'sistema', 10, 15.00, FALSE),
    (3, NULL, FALSE, NULL, 'USD', 'en-US', 'escuro', 1, 25.00, TRUE),
    (4, 'usuarios/fotos/lucas_ferreira.jpg', FALSE, 'lucas.alt@gmail.com', 'BRL', 'pt-BR', 'claro', 15, 10.00, TRUE),
    (5, NULL, FALSE, NULL, 'EUR', 'pt-BR', 'sistema', 5, NULL, FALSE);

-- Comando B1.3. Inserir 5 instituições financeiras (2 bancos padrão do sistema e 3 bancos personalizados de clientes).
INSERT INTO eleva.banco (nome, codigo_hexa, id_cliente)
VALUES
    ('Banco do Brasil', '#FFCC00', NULL),
    ('Caixa Econômica', '#005CA9', NULL),
    ('Nubank', '#7A1FA2', 1),
    ('Banco Inter', '#FF7A00', 2),
    ('C6 Bank', '#1F1F1F', 4);

-- Comando B1.4. Inserir 5 categorias de movimentação (4 padrão do sistema e 1 personalizada pelo cliente 1).
INSERT INTO eleva.categoria (nome, codigo_hexa, id_cliente)
VALUES
    ('Moradia', '#46145F', NULL),
    ('Alimentação', '#7C3AED', NULL),
    ('Transporte', '#B875DB', NULL),
    ('Salário', '#16A34A', NULL),
    ('Educação', '#3BC9DF', 1);

-- Comando B1.5. Inserir 5 períodos financeiros mensais consecutivos (agosto a dezembro de 2026).
INSERT INTO eleva.periodo (data_inicio, data_fim)
VALUES
    ('2026-08-05', '2026-09-04'),
    ('2026-09-05', '2026-10-04'),
    ('2026-10-05', '2026-11-04'),
    ('2026-11-05', '2026-12-04'),
    ('2026-12-05', '2027-01-04');

-- Comando B1.6. Inserir 5 objetivos financeiros (cofrinhos) dos clientes, incluindo um já concluído e outro sem banco vinculado.
INSERT INTO eleva.objetivo_financeiro (
    nome, icone, valor_meta, valor_depositado, status, id_cliente, id_banco
)
VALUES
    ('Reserva de Emergência', 'objetivos/icones/reserva.png', 15000.00, 6000.00, 'ANDAMENTO', 1, 3),
    ('Viagem para Gramado', 'objetivos/icones/viagem.png', 4500.00, 1800.00, 'ANDAMENTO', 1, 1),
    ('Notebook para Estudos', 'objetivos/icones/notebook.png', 5200.00, 5200.00, 'CONCLUIDO', 2, 4),
    ('Entrada do Apartamento', 'objetivos/icones/imovel.png', 40000.00, 12500.00, 'ANDAMENTO', 3, 2),
    ('Fundo de Intercâmbio', NULL, 12000.00, 3200.00, 'ANDAMENTO', 4, NULL);

-- Comando B1.7. Inserir 10 lançamentos financeiros (abrangendo os 4 tipos do ELEVA: Receita, Despesa, Depósito e Retirada, além de 5 despesas parceladas, recorrência e lançamentos sem banco).
INSERT INTO eleva.lancamento (
    descricao, valor, data, hora, tipo, is_autocadastro, is_excluido,
    id_cliente, id_categoria, id_periodo, id_banco, id_objetivo_financeiro, id_lancamento_origem
)
VALUES
    ('Salário mensal - Desenvolvedora Back-end', 5800.00, '2026-10-05', '08:30:00', 1, TRUE, FALSE, 1, 4, 3, 1, NULL, NULL),
    ('Aluguel apartamento bairro Tirol', 1650.00, '2026-10-06', '09:15:00', 2, FALSE, FALSE, 1, 1, 3, 3, NULL, NULL),
    ('Feira orgânica e supermercado do mês', 780.50, '2026-10-12', '18:40:00', 2, FALSE, FALSE, 2, 2, 3, NULL, NULL, NULL),
    ('Aporte mensal na Reserva de Emergência', 1000.00, '2026-10-15', '10:00:00', 3, FALSE, FALSE, 1, 4, 3, 3, 1, NULL),
    ('Retirada parcial para revisão veicular', 450.00, '2026-11-08', '14:20:00', 4, FALSE, FALSE, 1, 3, 4, 1, 2, NULL),
    ('Compra parcelada - Cadeira Ergonômica (3/3)', 320.00, '2026-09-10', '11:05:00', 2, FALSE, FALSE, 2, 1, 2, 4, NULL, NULL),
    ('Compra parcelada - Notebook Dell (1/5)', 980.00, '2026-10-18', '16:10:00', 2, FALSE, FALSE, 3, 5, 3, 2, NULL, NULL),
    ('Compra parcelada - Notebook Dell (2/5)', 980.00, '2026-11-18', '16:10:00', 2, FALSE, FALSE, 3, 5, 4, 2, NULL, 7),
    ('Mensalidade Pós-Graduação em Finanças (1/4)', 650.00, '2026-11-20', '20:00:00', 2, FALSE, FALSE, 4, 5, 4, NULL, NULL, NULL),
    ('Passagens aéreas para congresso de tecnologia (1/3)', 1200.00, '2026-12-07', '13:45:00', 2, FALSE, FALSE, 5, 3, 5, 1, NULL, NULL);

-- Comando B1.8. Inserir 5 registros de parcelas vinculados aos lançamentos parcelados (relação 1:1 com cada lançamento correspondente).
INSERT INTO eleva.parcela (parcela_atual, qtd_parcelas, valor, data_vencimento, id_lancamento)
VALUES
    (3, 3, 320.00, '2026-09-20', 6),
    (1, 5, 980.00, '2026-10-25', 7),
    (2, 5, 980.00, '2026-11-25', 8),
    (1, 4, 650.00, '2026-11-30', 9),
    (1, 3, 1200.00, '2026-12-20', 10);

-- Comando B1.9. Inserir 5 módulos da trilha de educação financeira do ELEVA.
INSERT INTO eleva.modulo (nome, is_excluido)
VALUES
    ('Orçamento Pessoal', FALSE),
    ('Reserva de Emergência', FALSE),
    ('Primeiros Investimentos', FALSE),
    ('Controle de Dívidas', FALSE),
    ('Planejamento para Aposentadoria', FALSE);

-- Comando B1.10. Inserir 5 materiais de apoio educacionais (4 referências oficiais e 1 cartilha obsoleta).
INSERT INTO eleva.material_apoio (descricao, link, is_excluido)
VALUES
    ('Caderno de Educação Financeira — Gestão de Finanças Pessoais (Banco Central)', 'https://www.bcb.gov.br/cidadaniafinanceira/cadernoeducacaofinanceira', FALSE),
    ('Calculadora do Cidadão — Correção de valores e juros compostos (BCB)', 'https://www3.bcb.gov.br/CALCIDADAO/', FALSE),
    ('Simulador oficial do Tesouro Direto — Compare títulos públicos', 'https://www.tesourodireto.com.br/titulos/calculadora.htm', FALSE),
    ('Portal do Investidor (CVM) — Guia gratuito sobre renda fixa e variável', 'https://www.gov.br/investidor/pt-br', FALSE),
    ('Cartilha obsoleta de tarifas bancárias de 2019 (link descontinuado)', 'https://arquivos.elevafinancas.com.br/cartilha-2019', FALSE);

-- Comando B1.11. Inserir 10 aulas distribuídas entre os 5 módulos (5 aulas para formato texto e 5 aulas para formato vídeo, respeitando a exclusividade mútua da aplicação).
INSERT INTO eleva.aula (titulo, data_publicacao, is_excluido, id_modulo)
VALUES
    ('Mapeando receitas e despesas com a regra 50-30-20', '2026-11-15', FALSE, 1),
    ('Gastos invisíveis e compras parceladas: como retomar o controle', '2026-11-18', FALSE, 1),
    ('Quanto guardar na reserva de emergência e como calcular sua meta', '2026-11-20', FALSE, 2),
    ('Onde deixar a reserva: liquidez diária, segurança e rendimento', '2026-11-23', FALSE, 2),
    ('Renda fixa na prática: Selic, CDI, CDB e Tesouro Direto', '2026-11-26', FALSE, 3),
    ('Como funcionam os juros compostos no longo prazo', '2026-11-28', FALSE, 3),
    ('Estratégias para renegociar dívidas no cartão de crédito', '2026-12-01', FALSE, 4),
    ('Método bola de neve versus avalanche na quitação de débitos', '2026-12-03', FALSE, 4),
    ('Previdência privada PGBL e VGBL: quando vale a pena', '2026-12-05', FALSE, 5),
    ('Construindo renda passiva para a aposentadoria sustentável', '2026-12-08', FALSE, 5);

-- Comando B1.12. Inserir 5 conteúdos em texto/Markdown vinculados às aulas 1 a 5.
INSERT INTO eleva.aula_texto (texto, id_aula)
VALUES
    ('## Regra 50-30-20\nDivida sua renda líquida em 50% para despesas essenciais, 30% para estilo de vida e 20% para reserva e objetivos financeiros.', 1),
    ('## Gastos invisíveis\nPequenas assinaturas e compras parceladas acumuladas comprometem o orçamento dos meses seguintes. Revise o dashboard antes de parcelar.', 2),
    ('## Cálculo da reserva de emergência\nMultiplique seu custo de vida essencial mensal por 6 meses (CLT) ou de 9 a 12 meses (autônomos) para definir sua meta.', 3),
    ('## Os 3 pilares da reserva\nPriorize liquidez diária, baixo risco de crédito e baixa volatilidade, utilizando Tesouro Selic ou CDB 100% CDI com resgate imediato.', 4),
    ('## Indicadores de Renda Fixa\nConheça a taxa Selic, o CDI e o IPCA para escolher títulos públicos ou bancários alinhados ao prazo de cada cofrinho.', 5);

-- Comando B1.13. Inserir 5 conteúdos em vídeo vinculados às aulas 6 a 10.
INSERT INTO eleva.aula_video (url_video, id_aula)
VALUES
    ('https://www.youtube.com/watch?v=d9b76B3M22k', 6),
    ('https://www.youtube.com/watch?v=elevaRenegociacao01', 7),
    ('https://www.youtube.com/watch?v=elevaBolaDeNeve02', 8),
    ('https://www.youtube.com/watch?v=elevaPgblVgbl03', 9),
    ('https://www.youtube.com/watch?v=elevaRendaPassiva04', 10);

-- Comando B1.14. Inserir 5 associações entre aulas e materiais de apoio complementares.
INSERT INTO eleva.aula_material_apoio (id_aula, id_material_apoio)
VALUES
    (1, 1),
    (2, 2),
    (3, 1),
    (4, 3),
    (5, 4);

-- Comando B1.15. Inserir 5 questões de quiz distribuídas pelos módulos educacionais.
INSERT INTO eleva.questao (enunciado, is_excluido, id_modulo)
VALUES
    ('Na regra 50-30-20 de organização do orçamento pessoal, o que cada percentual representa respectivamente?', FALSE, 1),
    ('Qual característica é indispensável ao escolher onde aplicar a sua reserva de emergência?', FALSE, 2),
    ('Qual alternativa descreve corretamente um investimento de renda fixa pós-fixado atrelado à taxa básica de juros?', FALSE, 3),
    ('Qual é a principal diferença entre os métodos bola de neve e avalanche para quitar dívidas?', FALSE, 4),
    ('Para qual perfil de declarante do Imposto de Renda o plano PGBL costuma oferecer benefício fiscal?', FALSE, 5);

-- Comando B1.16. Inserir 8 alternativas de resposta (4 opções para a questão 1 e 1 resposta correta para cada uma das questões 2 a 5).
INSERT INTO eleva.alternativa (texto, correta, id_questao)
VALUES
    ('50% essenciais, 30% estilo de vida/variáveis e 20% metas financeiras e reserva.', TRUE, 1),
    ('50% investimentos, 30% lazer e 20% moradia e alimentação.', FALSE, 1),
    ('50% cartão de crédito, 30% contas fixas e 20% compras à vista.', FALSE, 1),
    ('50% lazer, 30% essenciais e 20% impostos.', FALSE, 1),
    ('Liquidez diária combinada com segurança e baixa volatilidade.', TRUE, 2),
    ('Tesouro Selic, cuja rentabilidade acompanha a taxa básica de juros definida pelo Copom.', TRUE, 3),
    ('O bola de neve prioriza a menor dívida; o avalanche prioriza a dívida com maior taxa de juros.', TRUE, 4),
    ('Para quem faz declaração completa do IR e contribui para a previdência oficial, abatendo até 12% da renda bruta tributável.', TRUE, 5);

-- Comando B1.17. Inserir 5 registros de respostas selecionadas pelos clientes nos quizzes.
INSERT INTO eleva.cliente_alternativa (id_cliente, id_alternativa)
VALUES
    (1, 1),
    (1, 5),
    (2, 2),
    (3, 6),
    (4, 7);

-- Comando B1.18. Inserir 5 registros de acompanhamento do progresso dos clientes nas aulas.
INSERT INTO eleva.progresso_aula (status, id_cliente, id_aula)
VALUES
    ('CONCLUIDA', 1, 1),
    ('EM_ANDAMENTO', 1, 2),
    ('CONCLUIDA', 2, 1),
    ('EM_ANDAMENTO', 3, 3),
    ('NAO_INICIADO', 4, 6);

-- ============================================================================
-- B2 a B7. Comandos UPDATE
-- ============================================================================

-- Comando B2. Ativar as notificações de alerta de gastos para todos os clientes cadastrados na plataforma.
UPDATE eleva.cliente
SET preferencia_alerta = TRUE;

-- Comando B3. Atualizar o código de cor hexadecimal da instituição financeira "Nubank" para o roxo oficial da marca (condição simples).
UPDATE eleva.banco
SET codigo_hexa = '#820AD1'
WHERE nome = 'Nubank';

-- Comando B4. Marcar como autocadastro recorrente todas as despesas (tipo = 2) cujo valor seja maior ou igual a R$ 1.000,00 (condição composta).
UPDATE eleva.lancamento
SET is_autocadastro = TRUE
WHERE tipo = 2
  AND valor >= 1000.00;

-- Comando B5. Atualizar o tema visual para "escuro" e a meta de poupança mensal para 25% do cliente de id 2 (atualizando dois campos com condição).
UPDATE eleva.cliente
SET preferencia_tema = 'escuro',
    preferencia_meta_poupanca = 25.00
WHERE id_cliente = 2;

-- Comando B6. Registrar um novo aporte de R$ 500,00 no objetivo "Reserva de Emergência" somando ao valor já depositado (usando o valor antigo do campo).
UPDATE eleva.objetivo_financeiro
SET valor_depositado = valor_depositado + 500.00
WHERE id_objetivo_financeiro = 1
  AND status = 'ANDAMENTO';

-- Comando B7. Reajustar em 5% pela inflação o valor da meta dos objetivos em andamento utilizando a função de arredondamento ROUND (usando função).
UPDATE eleva.objetivo_financeiro
SET valor_meta = ROUND(valor_meta * 1.05, 2)
WHERE status = 'ANDAMENTO';

-- ============================================================================
-- B8 a B11. Comandos DELETE
-- ============================================================================

-- Comando B8. Remover todos os registros de respostas selecionadas pelos clientes nos quizzes para reinício do ciclo avaliativo.
DELETE FROM eleva.cliente_alternativa;

-- Comando B9. Remover os registros de progresso de aula que ainda estão com o status "NAO_INICIADO" (condição simples).
DELETE FROM eleva.progresso_aula
WHERE status = 'NAO_INICIADO';

-- Comando B10. Remover os registros de parcelas já encerradas (última parcela paga) cujo vencimento ocorreu antes de 01/10/2026 (condição composta).
DELETE FROM eleva.parcela
WHERE parcela_atual = qtd_parcelas
  AND data_vencimento < '2026-10-01';

-- Comando B11. Remover os materiais de apoio cuja descrição contenha o termo "obsoleta" utilizando as funções LOWER e POSITION (remoção usando função).
DELETE FROM eleva.material_apoio
WHERE POSITION('obsoleta' IN LOWER(descricao)) > 0;
