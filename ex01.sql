CREATE DATABASE trabalho

GO

USE trabalho

GO

CREATE TABLE projects (
id						INT			NOT NULL		IDENTITY(10001, 1),
name_					VARCHAR(45) NOT NULL,
description_			VARCHAR(45) NULL,
date_					DATE		NOT NULL		CHECK (date_ > '01/09/2014')
PRIMARY KEY (id)
)

CREATE TABLE users (
id						INT			NOT NULL		IDENTITY,
name_					VARCHAR(45) NOT NULL,
username				VARCHAR(45) NOT NULL		UNIQUE,
password_				VARCHAR(45) NOT NULL		DEFAULT('123mudar'),
email					VARCHAR(45) NOT NULL
PRIMARY KEY (id)
)

GO

CREATE TABLE users_has_projects (
users_id				INT			NOT NULL,
projects_id				INT			NOT NULL
PRIMARY KEY (users_id, projects_id)
FOREIGN KEY (users_id) REFERENCES users (id),
FOREIGN KEY (projects_id) REFERENCES projects (id)
)

GO

--ALTER TABLE users 
--ALTER COLUMN username VARCHAR(10) NOT NULL

ALTER TABLE users
ALTER COLUMN password_ VARCHAR(8) NOT NULL

GO

exec sp_help users

GO

INSERT INTO users (name_, username, email) VALUES
('Maria', 'Rh_maria', 'maria@empresa.com')

INSERT INTO users (name_, username, password_, email) VALUES
('Paulo', 'Ti_paulo', '123@456', 'paulo@empresa.com')

INSERT INTO users (name_, username, email) VALUES
('Ana', 'Rh_ana', 'ana@empresa.com'),
('Clara', 'Ti_clara', 'clara@empresa.com')

INSERT INTO users (name_, username, password_, email) VALUES
('Aparecido', 'Rh_apareci', '55@!cido', 'aparecido@empresa.com')

INSERT INTO projects (name_, description_, date_) VALUES
('Re-Folha', 'Refatoração das Folhas', '05-09-2014'),
('Manutenção PC''s', 'Manutenção PC''s', '06-09-2014'),
('Auditoria', NULL, '07-09-2014')

GO

INSERT INTO users_has_projects VALUES
(1, 10001),
(5, 10001),
(3, 10003),
(4, 10002),
(2, 10002)

GO

UPDATE projects
SET date_ = '12-09-2014'
WHERE name_ = 'Manutenção PC''s'

UPDATE users
SET username = 'Rh_cido'
WHERE name_ = 'Aparecido'

UPDATE users
SET password_ = '888@*'
WHERE username = 'Rh_maria' AND password_ = '123mudar'

DELETE users_has_projects
WHERE users_id = 2 AND projects_id = 10002

GO
/*
SELECT * FROM users
SELECT * FROM projects
SELECT * FROM users_has_projects
*/

INSERT INTO users (name_, username, email) VALUES
('Joao', 'Ti_joao', 'joao@empresa.com')

INSERT INTO projects (name_, description_, date_) VALUES
('Atualização de Sistemas', 'Modificação de Sistemas Operacionais nos PC''s', '12-09-2014')

-- Id, Name e Email de Users, Id, Name, Description e Data de Projects, 
-- dos usuários que participaram do projeto Name Re-folha
SELECT usr.id, usr.name_, usr.email, prj.id, prj.name_, prj.description_, prj.date_
FROM users usr INNER JOIN users_has_projects usr_prj
ON usr_prj.users_id = usr.id
INNER JOIN projects prj
ON usr_prj.projects_id = prj.id
WHERE prj.name_ = 'Re-Folha'

-- Name dos Projects que não tem Users
SELECT prj.name_
FROM projects prj LEFT OUTER JOIN users_has_projects usr_prj
ON usr_prj.projects_id = prj.id
WHERE usr_prj.projects_id IS NULL

-- Name dos Users que não tem Projects
SELECT usr.name_
FROM users usr LEFT OUTER JOIN users_has_projects usr_prj
ON usr.id = usr_prj.users_id
WHERE usr_prj.users_id IS NULL