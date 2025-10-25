create database titanic;

use titanic;

CREATE TABLE TitanicPassengers (
    PassengerId INT PRIMARY KEY, -- Removido o auto_increment
    Survived TINYINT(1),
    Pclass TINYINT, -- TINYINT é suficiente (1, 2, 3)
    Name VARCHAR(255),
    Sex VARCHAR(10), -- 'female' ou 'male' cabem em 10
    Age INT NULL,
    SibSp INT,
    Parch INT,
    Ticket VARCHAR(100),
    Fare DECIMAL(10, 4) NULL, -- <<< TIPO CORRETO PARA DINHEIRO/DECIMAIS
    Cabin VARCHAR(50) NULL,
    Embarked CHAR(1) NULL
);


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Titanic-Dataset.csv'
INTO TABLE TitanicPassengers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
-- Mapeia as colunas do CSV, colocando as que podem ser vazias em variáveis
(
    PassengerId, 
    Survived, 
    Pclass, 
    Name, 
    Sex, 
    @Age,  -- Carrega 'Age' em uma variável temporária
    SibSp, 
    Parch, 
    Ticket, 
    @Fare, -- Faz o mesmo para 'Fare' (boa prática)
    @Cabin, -- E para 'Cabin'
    @Embarked -- E para 'Embarked'
)
-- Agora, define o valor final das colunas usando as variáveis
SET 
    Age = NULLIF(@Age, ''),         -- Se @Age for '', insere NULL, senão insere @Age
    Fare = NULLIF(@Fare, ''),       -- Se @Fare for '', insere NULL, senão insere @Fare
    Cabin = NULLIF(@Cabin, ''),     -- Se @Cabin for '', insere NULL, senão insere @Cabin
    Embarked = NULLIF(@Embarked, ''); -- Se @Embarked for '', insere NULL, senão insere @Embarked

select * from titanicpassengers;

-- Desafio 01 - Análise Básica de Sobrevivência

-- Sobreviventes
with 
Total_Não_Sobreviventes as (
	select count(survived) as Não_Sobreviventes from titanicpassengers where survived = 0
),
Total_Sobreviventes as (
	select count(survived) as Sobreviventes from titanicpassengers where survived = 1
),
Total_Passageiros as (
	select count(PassengerId) as Total_Passageiros from titanicpassengers
)
select Não_Sobreviventes, Sobreviventes, Total_Passageiros, (Sobreviventes / Total_Passageiros)*100 as 'Taxa de Sobrevida'
from Total_Não_Sobreviventes, Total_Sobreviventes, Total_Passageiros;

select count(survived) as 'Não Sobreviventes' from titanicpassengers where survived = 0;
select count(survived) as 'Sobreviventes' from titanicpassengers where survived = 1;
select count(PassengerId) as 'Total Passageiros' from titanicpassengers;

-- Total passageiros: 891
-- Mortes: 549
-- Vivos: 342

-- taxa de sobrevivência
SELECT 
    SUM(Survived) / COUNT(PassengerId) AS TaxaSobrevivencia
FROM 
    TitanicPassengers;

-- Desafio 02 - Sobrevivência por Gênero

SELECT sum(survived)/count(passengerId) as 'Taxa Sobrevida Mulheres' 
from titanicpassengers where sex = 'female';

SELECT sum(survived)/count(passengerId) as 'Taxa Sobrevida Homens'
from titanicpassengers where sex = 'male';

WITH 
TotalHomens AS (
    SELECT COUNT(Sex) AS total_homens
    FROM TitanicPassengers 
    WHERE sex = 'male'
),
TotalMulheres AS (
    SELECT COUNT(Sex) AS total_mulheres
    FROM TitanicPassengers 
    WHERE sex = 'female'
),
totalHomensVivos as (
	SELECT count(survived) as total_homens_vivos
    from titanicPassengers
    where sex = 'male'
),
totalMulheresVivas as (
	SELECT count(survived) as total_mulheres_vivas
    from titanicPassengers
    where sex = 'female'
)
SELECT 
    total_mulheres_vivas as 'Homens Vivos',
    total_homens_vivos as 'Mulheres Vivas',
    total_mulheres_vivas + total_homens_vivos as 'Total Passageiros',
    total_mulheres_vivas / (total_mulheres_vivas + total_homens_vivos) as 'Sobrevida Mulheres',
    total_homens_vivos / (total_mulheres_vivas + total_homens_vivos) as 'Sobrevida Homens'
FROM TotalHomens, TotalMulheres, totalHomensVivos, totalMulheresVivas;

-- DESAFIO 03 - Sobrevivência por Classe Social

-- Liste a quantidade de passageiros e a taxa de sobrevivência agrupando por classe (Pclass).


select pclass, count(PassengerId) as 'Total Passageiros', sum(survived)/count(PassengerId) as 'Taxa de Sobrevida' from titanicpassengers group by pclass order by pclass;

-- DESAFIO 04 - Faixas Etárias e Sobrevivência