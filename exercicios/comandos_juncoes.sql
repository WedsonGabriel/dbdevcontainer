-- 1 - Listar o nome, e-mail e crm dos médicos.
SELECT PES.nome, PES.email, MED.crm
FROM agendamento.Medico MED
JOIN agendamento.Pessoa PES
    ON MED.cpf_pessoa = PES.cpf;

-- 2 - Listar o nome, e-mail e senha dos pacientes.
SELECT PES.nome, PES.email, PAC.senha
FROM agendamento.Paciente PAC
JOIN agendamento.Pessoa PES
    ON PAC.cpf_pessoa = PES.cpf;

-- 3 - Listar os CRM dos médicos e as descrições das suas respectivas especialidades.
SELECT MED.crm, ESP.descricao
FROM agendamento.Medico MED
JOIN agendamento.MedicoEspecialidade ME
    ON ME.cpf_medico = MED.cpf_pessoa
JOIN agendamento.Especialidade ESP
    ON ME.id_especialidade = ESP.id;

-- 4 - Listar o crm de todos os médicos cardiologistas.
SELECT MED.crm
FROM agendamento.Medico MED
JOIN agendamento.MedicoEspecialidade ME
    ON ME.cpf_medico = MED.cpf_pessoa
JOIN agendamento.Especialidade ESP
    ON ME.id_especialidade = ESP.id
WHERE ESP.descricao ILIKE 'Cardiologia';

-- 5 - Listar o nome, CPF, crm e senha dos pacientes que também são médicos.
SELECT PES.nome, PES.cpf, MED.crm, PAC.senha
FROM agendamento.Paciente PAC
JOIN agendamento.Medico MED
    ON PAC.cpf_pessoa = MED.cpf_pessoa
JOIN agendamento.Pessoa PES
    ON PAC.cpf_pessoa = PES.cpf;

-- 6 - Listar o nome dos médicos e as respectivas quantidades de consultas agendadas. Observem que alguns médicos podem não ter consulta agendada.
SELECT PES.nome, COUNT(AGD.dh_consulta) AS qtd_consultas
FROM agendamento.Medico MED
JOIN agendamento.Pessoa PES
    ON MED.cpf_pessoa = PES.cpf
LEFT JOIN agendamento.Agendamento AGD
    ON AGD.cpf_medico = MED.cpf_pessoa
GROUP BY PES.cpf, PES.nome;

-- 7 - Listar as especialidades e a quantidade de médicos cadastrados nessa especialidade. Observem que algumas especialidades podem não ter médicos associados.
SELECT ESP.descricao, COUNT(ME.cpf_medico) AS qtd_medicos
FROM agendamento.Especialidade ESP
LEFT JOIN agendamento.MedicoEspecialidade ME
    ON ME.id_especialidade = ESP.id
GROUP BY ESP.id, ESP.descricao;

-- 8 - Listar os dados dos agendamentos, exibindo: (a) o nome e e-mail do paciente, (b) data/hora e valor da consulta, e (c) o nome e crm dos médicos.
SELECT PES_PAC.nome AS nome_paciente, PES_PAC.email AS email_paciente,
       AGD.dh_consulta, AGD.valor_consulta,
       PES_MED.nome AS nome_medico, MED.crm
FROM agendamento.Agendamento AGD
JOIN agendamento.Pessoa PES_PAC
    ON AGD.cpf_paciente = PES_PAC.cpf
JOIN agendamento.Medico MED
    ON AGD.cpf_medico = MED.cpf_pessoa
JOIN agendamento.Pessoa PES_MED
    ON MED.cpf_pessoa = PES_MED.cpf;

-- 9 - Listar a data/hora das consultas agendadas para todos os cardiologistas  cadastrados.  
SELECT AGD.dh_consulta
FROM agendamento.Agendamento AGD
JOIN agendamento.MedicoEspecialidade ME
    ON AGD.cpf_medico = ME.cpf_medico
JOIN agendamento.Especialidade ESP
    ON ME.id_especialidade = ESP.id
WHERE ESP.descricao ILIKE 'Cardiologia';

-- 10 - Listar o nome e CRM dos médicos e a média das suas consultas agendadas para o mês de dezembro/2020.
SELECT PES.nome, MED.crm, AVG(AGD.valor_consulta) AS media_valor
FROM agendamento.Medico MED
JOIN agendamento.Pessoa PES
    ON MED.cpf_pessoa = PES.cpf
JOIN agendamento.Agendamento AGD
    ON AGD.cpf_medico = MED.cpf_pessoa
WHERE EXTRACT(MONTH FROM AGD.dh_consulta) = 12
    AND EXTRACT(YEAR FROM AGD.dh_consulta) = 2020
GROUP BY MED.cpf_pessoa, PES.nome, MED.crm;
