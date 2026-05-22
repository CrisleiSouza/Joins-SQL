CREATE DATABASE locadora

GO

USE locadora

GO

CREATE TABLE filme (
id						INT				NOT NULL	IDENTITY (1001, 1),
titulo					VARCHAR(40)		NOT NULL,
ano						INT				NULL		CHECK (ano <= 2021)
PRIMARY KEY (id)
)

CREATE TABLE estrela (
id						INT				NOT NULL	IDENTITY (9901, 1),
nome					VARCHAR(50)		NOT NULL
PRIMARY KEY (id)
)

GO

CREATE TABLE filme_estrela (
filme_id				INT				NOT NULL,
estrela_id				INT				NOT NULL
PRIMARY KEY (filme_id, estrela_id)
FOREIGN KEY (filme_id) REFERENCES filme (id),
FOREIGN KEY (estrela_id) REFERENCES estrela (id)
)

CREATE TABLE dvd (
num						INT				NOT NULL	IDENTITY (10001, 1),
data_fabricacao			DATE			NOT NULL	CHECK (data_fabricacao < GETDATE()),
filme_id				INT				NOT NULL
PRIMARY KEY (num)
FOREIGN KEY (filme_id) REFERENCES filme (id)
)

CREATE TABLE cliente (
num_cadastro			INT				NOT NULL	IDENTITY (5501, 1),
nome					VARCHAR(70)		NOT NULL,
logradouro				VARCHAR(150)	NOT NULL,
num						INT				NOT NULL	CHECK (num > 0),
cep						CHAR(8)			NULL		CHECK (LEN(cep) = 8)
PRIMARY KEY (num_cadastro)
)

GO

CREATE TABLE locacao (
dvd_num					INT				NOT NULL,
cliente_num_cadastro	INT				NOT NULL,
data_locacao			DATE			NOT NULL	DEFAULT (GETDATE()),
data_devolucao			DATE			NOT NULL,
valor					DECIMAL(7, 2)	NOT NULL	CHECK (valor > 0)
PRIMARY KEY (dvd_num, cliente_num_cadastro, data_locacao)
FOREIGN KEY (dvd_num) REFERENCES dvd (num),
FOREIGN KEY (cliente_num_cadastro) REFERENCES cliente (num_cadastro),
CONSTRAINT chk_datas CHECK (data_devolucao > data_locacao)
)

GO

ALTER TABLE filme 
ALTER COLUMN titulo VARCHAR(80) NOT NULL

ALTER TABLE estrela
ADD nome_real VARCHAR(50) NULL

GO

INSERT INTO filme (titulo, ano) VALUES
('Whiplash', 2015),
('Birdman', 2015),
('Interestelar', 2014),
('A Culpa é das estrelas', 2014),
('Alexandre e o Dia Terrível, Horrível, Espantoso e Horroroso', 2014),
('Sing', 2016)

INSERT INTO estrela (nome, nome_real) VALUES
('Michael Keaton', 'Michael John Douglas'),
('Emma Stone', 'Emily Jean Stone')
INSERT INTO estrela (nome) VALUES
('Miles Teller')
INSERT INTO estrela (nome, nome_real) VALUES
('Steve Carell', 'Steven John Carell'),
('Jennifer Garner', 'Jennifer Anne Garner')

GO

INSERT INTO filme_estrela VALUES
(1002, 9901),
(1002, 9902),
(1001, 9903),
(1005, 9904),
(1005, 9905)

INSERT INTO dvd (data_fabricacao, filme_id) VALUES
('2020-12-02', 1001),
('2019-10-18', 1002),
('2020-04-03', 1003),
('2020-12-02', 1001),
('2019-10-18', 1004),
('2020-04-03', 1002),
('2020-12-02', 1005),
('2019-10-18', 1002),
('2020-04-03', 1003)

INSERT INTO cliente (nome, logradouro, num, cep) VALUES
('Matilde Luz', 'Rua Síria', 150, '03086040'),
('Carlos Carreiro', 'Rua Bartolomeu Aires', 1250, '04419110')
INSERT INTO cliente (nome, logradouro, num) VALUES
('Daniel Ramalho', 'Rua Itajutiba', 169),
('Roberta Bento', 'Rua Jayme Von Rosenburg', 36)
INSERT INTO cliente (nome, logradouro, num, cep) VALUES
('Rosa Cerqueira', 'Rua Arnaldo Simões Pinto', 235, '02917110')

GO

INSERT INTO locacao VALUES
(10001, 5502, '2021-02-18', '2021-02-21', 3.50),
(10009, 5502, '2021-02-18', '2021-02-21', 3.50),
(10002, 5503, '2021-02-18', '2021-02-19', 3.50),
(10002, 5505, '2021-02-20', '2021-02-23', 3.00),
(10004, 5505, '2021-02-20', '2021-02-23', 3.00),
(10005, 5505, '2021-02-20', '2021-02-23', 3.00),
(10001, 5501, '2021-02-24', '2021-02-26', 3.50),
(10008, 5501, '2021-02-24', '2021-02-26', 3.50)

GO

UPDATE cliente
SET cep = '08411150'
WHERE num_cadastro = 5503

UPDATE cliente
SET cep = '02918190'
WHERE num_cadastro = 5504

UPDATE locacao
SET valor = 3.25
WHERE cliente_num_cadastro = 5502 AND data_locacao = '2021-02-18'

UPDATE locacao
SET valor = 3.10
WHERE cliente_num_cadastro = 5501 AND data_locacao = '2021-02-24'

UPDATE dvd
SET data_fabricacao = '2019-07-14'
WHERE num = 10005

UPDATE estrela
SET nome_real = 'Miles Alexander Teller'
WHERE nome = 'Miles Teller'

DELETE dvd
WHERE filme_id = (
					SELECT id 
					FROM filme 
					WHERE titulo = 'Sing'
				)
GO

DELETE filme
WHERE titulo = 'Sing'

/*
SELECT * FROM filme
SELECT * FROM estrela
SELECT * FROM filme_estrela
SELECT * FROM dvd
SELECT * FROM cliente
SELECT * FROM locacao
*/

-- Consultar num_cadastro do cliente, nome do cliente, data_locacao (Formato
-- dd/mm/aaaa), Qtd_dias_alugado (total de dias que o filme ficou alugado), titulo
-- do filme, ano do filme da locação do cliente cujo nome inicia com Matilde
SELECT cli.num_cadastro, 
				cli.nome, 
				CONVERT (CHAR(10), loc.data_locacao, 103) AS data_locacao,
				DATEDIFF (DAY, loc.data_locacao, loc.data_devolucao) AS qtd_dias_alugado,
				fil.titulo,
				fil.ano
FROM cliente cli INNER JOIN locacao loc
ON cli.num_cadastro = loc.cliente_num_cadastro
INNER JOIN dvd
ON loc.dvd_num = dvd.num
INNER JOIN filme fil
ON dvd.filme_id = fil.id
WHERE cli.nome LIKE 'Matilde%'

-- Consultar nome da estrela, nome_real da estrela, título do
-- filme dos filmes cadastrados do ano de 2015
SELECT est.nome, est.nome_real, fil.titulo
FROM estrela est INNER JOIN filme_estrela fil_est
ON est.id = fil_est.estrela_id
INNER JOIN filme fil
ON fil.id = fil_est.filme_id
WHERE fil.ano = 2015

-- Consultar título do filme, data_fabricação do dvd (formato dd/mm/aaaa), caso a diferença do 
-- ano do filme com o ano atual seja maior que 6, deve aparecer a diferença do ano com o ano atual 
-- concatenado com a palavra anos (Exemplo: 7 anos), caso contrário só a diferença (Exemplo: 4).

SELECT filme.titulo,
					CONVERT (CHAR(10), dvd.data_fabricacao, 103) AS data_fabricacao,
					CASE 

						WHEN (YEAR (GETDATE()) - filme.ano) > 6 THEN
							CAST (YEAR (GETDATE()) - filme.ano AS VARCHAR(3)) + ' anos'
						ELSE 
							CAST (YEAR (GETDATE()) - filme.ano AS VARCHAR(3))
					END AS idade_filme
FROM filme INNER JOIN dvd
ON filme.id = dvd.filme_id

-- Para teste:
INSERT INTO filme (titulo, ano) VALUES
('Iron Lung', 2021)

INSERT INTO dvd (data_fabricacao, filme_id) VALUES
('2026-03-12', 1009)