-- 1 - Listar todos os dados de todas as pessoas cadastradas.
SELECT * FROM agendamento.Pessoa;

-- 2 - Listar nome, e-mail e data de nascimento das pessoas cadastradas.
SELECT nome, email, data_nasc
FROM agendamento.Pessoa;

-- 3 - Listar nome, e-mail e data de nascimento da 3a à 8a pessoa cadastrada.
SELECT nome, email, data_nasc 
FROM agendamento.Pessoa
ORDER BY nome
LIMIT 6 OFFSET 2;

-- 4 - Listar nome, e-mail e idade das pessoas cadastradas.
SELECT nome, email, EXTRACT(YEAR FROM AGE(data_nasc)) AS idade
FROM agendamento.Pessoa;

-- 5 - Listar a quantidade de agendamentos.
SELECT COUNT(*) FROM agendamento.Agendamento;

-- 6 - Listar a data/hora das consultas e os respectivos valores com desconto de 5%. Os valores devem ser precedidos com "R$". Por exemplo: R$ 150.00.
SELECT dh_consulta, 
    'R$ ' || ROUND((valor_consulta * 0.95)::numeric, 2) AS valor_desconto
FROM agendamento.Agendamento;

-- 7 - Listar nome, cpf e e-mail dos pacientes que não possuem plano de saúde.
SELECT PES.nome, PES.cpf, PES.email
FROM agendamento.Paciente PAC
JOIN agendamento.Pessoa PES
    ON PAC.cpf_pessoa = PES.cpf
WHERE PAC.plano_saude = FALSE;

-- 8 - Listar os dados dos agendamentos registrados para o mesmo o mês da consulta.
SELECT *
FROM agendamento.Agendamento
WHERE EXTRACT(MONTH FROM dh_agendamento) = EXTRACT(MONTH FROM dh_consulta)
  AND EXTRACT(YEAR FROM dh_agendamento) = EXTRACT(YEAR FROM dh_consulta);

-- 9 - Listar cpf, nome e e-mail dos pacientes que não possuem telefone.
SELECT PES.cpf, PES.nome, PES.email
FROM agendamento.Paciente PAC
JOIN agendamento.Pessoa PES
    ON PAC.cpf_pessoa = PES.cpf
WHERE PES.telefone IS NULL or PES.telefone = '';

-- 10 - Listar a data das consultas cujo o valor está entre R$ 50.00 e R$ 100.00.
SELECT dh_consulta::date AS data_consulta
FROM agendamento.Agendamento
WHERE valor_consulta BETWEEN 50.00 AND 100.00;

-- 11 - Listar cpf, nome e e-mail dos pacientes que moram em "Natal".
SELECT PES.cpf, PES.nome, PES.email
FROM agendamento.Paciente PAC
JOIN agendamento.Pessoa PES
    ON PAC.cpf_pessoa = PES.cpf
WHERE PES.endereco ILIKE '%Natal%';

-- 12 - Listar cpf, nome, e-mail e data de nascimento dos pacientes ordenados pela data de nascimento.
SELECT PES.cpf, PES.nome, PES.email, PES.data_nasc
FROM agendamento.Paciente PAC
JOIN agendamento.Pessoa PES
    ON PAC.cpf_pessoa = PES.cpf
ORDER BY PES.data_nasc;

-- 13 - Listar a quantidade de pacientes que não possuem plano de saúde.
SELECT COUNT(*) AS qtd_sem_plano 
FROM agendamento.Paciente
WHERE plano_saude = FALSE;

-- 14 - Listar o maior e o menor valor das consultas agendadas para cada dia que contém consulta.
SELECT dh_consulta::date AS dia,
       MIN(valor_consulta) AS menor_valor,
       MAX(valor_consulta) AS maior_valor
FROM agendamento.Agendamento
GROUP BY dh_consulta::date;

-- 15 - Listar a média dos valores das consultas agendadas para o mês de Dezembro.
SELECT AVG(valor_consulta) AS media_valor
FROM agendamento.Agendamento
WHERE EXTRACT(MONTH FROM dh_consulta) = 12;

-- 16 - Listar nome e e-mail das pessoas que agendaram alguma consulta para o dia do seu aniversário.
SELECT DISTINCT PES.nome, PES.email
FROM agendamento.Agendamento AGD
JOIN agendamento.Pessoa PES
    ON AGD.cpf_paciente = PES.cpf
WHERE EXTRACT(DAY FROM AGD.dh_consulta) = EXTRACT(DAY FROM PES.data_nasc)
    AND EXTRACT(MONTH FROM AGD.dh_consulta) = EXTRACT(MONTH FROM PES.data_nasc);

-- 17 - Listar o nome, e-mail, cpf dos médicos e as suas respectivas especialidades.
SELECT PES.nome, PES.email, ME.cpf_medico, ESP.descricao
FROM agendamento.MedicoEspecialidade ME
JOIN agendamento.Pessoa PES
    ON ME.cpf_medico = PES.cpf
JOIN agendamento.Especialidade ESP
    ON ME.id_especialidade = ESP.id;

-- 18 - Listar a quantidade de consultas para cada médico.
SELECT PES.nome, COUNT(AGD.dh_consulta) AS qtd_consultas
FROM agendamento.Agendamento AGD
JOIN agendamento.Pessoa PES
    ON AGD.cpf_medico = PES.cpf
GROUP BY PES.cpf, PES.nome;