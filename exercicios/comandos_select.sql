--1. Listar todos os dados de todas as pessoas cadastradas.

select * from PESSOA

--2. Listar nome, e-mail e data de nascimento das pessoas cadastradas.

select nome, email, data_nasc from pessoa

--3. Listar nome, e-mail e data de nascimento da 3a à 8a pessoa cadastrada. 

select nome, email, data_nasc from pessoa where cpf::integer >= 3 and cpf::integer <= 8
--cpf ta como caracter foi preciso fazer o casting para inteiro


--4. Listar nome, e-mail e idade das pessoas cadastradas.

select nome, email, extract(year from age(current_date, data_nasc)) as idade from pessoa

--5 Listar a quantidade de agendamentos.
SELECT * FROM agendamento


--6 Listar a data/hora das consultas e os respectivos valores com desconto de 5%. Os valores devem ser precedidos com "R$". Por exemplo: R$ 150.00.
select dh_consulta, 'R$' || (valor_consulta * 0.95)::Text  as promocao from agendamento


--7 Listar nome, cpf e e-mail dos pacientes que não possuem plano de saúde.


--8 Listar os dados dos agendamentos registrados para o mesmo o mês da consulta.


--9 Listar cpf, nome e e-mail dos pacientes que não possuem telefone.


--10 Listar a data das consultas cujo o valor está entre R$ 50.00 e R$ 100.00.


--11 Listar cpf, nome e e-mail dos pacientes que moram em "Natal".

--12 Listar cpf, nome, e-mail e data de nascimento dos pacientes ordenados pela data de nascimento.

--13 Listar a quantidade de pacientes que não possuem plano de saúde.

--14 Listar o maior e o menor valor das consultas agendadas para cada dia que contém consulta.

--15 Listar a média dos valores das consultas agendadas para o mês de Dezembro.

--16 Listar nome e e-mail das pessoas que agendaram alguma consulta para o dia do seu aniversário.

--17 Listar o nome, e-mail, cpf dos médicos e as suas respectivas especialidades.

--18 Listar a quantidade de consultas para cada médico.
