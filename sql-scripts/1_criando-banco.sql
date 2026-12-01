
-- 1) Instalar e carregar a extensão (opcional: ela é carregada automaticamente)
INSTALL 'C:/Users/victor.santana/Downloads/excel.duckdb_extension.gz';
LOAD excel;

-- 2) Leitura direta (lê a primeira aba)
DESCRIBE SELECT *
FROM 'dados/19. Base de Evasão_1026.xlsx'
LIMIT 10;

-- 3) Salvar tabela no banco
CREATE OR REPLACE TABLE evasao_nov as
SELECT
    NUMDBM,
    CATEGORIA,
    ESCOLARIDADE,
    ESTADO_CIVIL,
    IDADE,
    OFERTA,
    SEGMENTO,
    "TIPO DE MATRÍCULA",
    TURNO,
    UO
FROM 'dados/19. Base de Evasão_1026.xlsx';

-- 4) Listando as tabelas
SHOW TABLES;

-- 5) Criando função para remover assentos, colocar primeira letra maiúscula e remover espaços extras.
CREATE OR REPLACE MACRO limpa_texto(s) AS (
    array_to_string(
        list_transform(
            string_split(
                -- remove acentos e junta espaços repetidos (str_squish)
                trim(regexp_replace(strip_accents(s), '[\s\x{00A0}]+', ' ', 'g')),
                ' '
            ),
            -- primeira letra maiúscula, resto minúsculo (str_to_title)
            lambda w: upper(substr(w, 1, 1)) || lower(substr(w, 2))
        ),
        ' '
    )
);

-- 6) Limpando a escrita das colunas de interesse para a margem de erro
CREATE OR REPLACE TABLE evasao_nov AS
SELECT * REPLACE (
    limpa_texto(CATEGORIA)               AS CATEGORIA,
    limpa_texto(ESCOLARIDADE)            AS ESCOLARIDADE,
    limpa_texto(ESTADO_CIVIL)            AS ESTADO_CIVIL,
    limpa_texto(OFERTA)                  AS OFERTA,
    limpa_texto(SEGMENTO)                AS SEGMENTO,
    limpa_texto("TIPO DE MATRÍCULA")     AS "TIPO DE MATRÍCULA",
    limpa_texto(TURNO)                   AS TURNO,
    limpa_texto(UO)                      AS UO
)
FROM evasao_nov;

SELECT
CATEGORIA,
ESCOLARIDADE,
ESTADO_CIVIL,
OFERTA,
SEGMENTO
FROM evasao_nov
LIMIT 10;

SELECT distinct ESCOLARIDADE
FROM evasao_nov;

-- Tratando o caso da ESCOLARIDADE e atualizando no banco
UPDATE evasao_nov
SET ESCOLARIDADE = CASE
    WHEN ESCOLARIDADE LIKE 'Ensino Fundamental%' THEN 'Ensino Fundamental Incompleto/Cursando/Completo'
    WHEN ESCOLARIDADE LIKE 'Ensino Medio%'       THEN 'Ensino Medio Incompleto/Cursando/Completo'
    WHEN ESCOLARIDADE LIKE 'Graduacao%'          THEN 'Graduacao Incompleta/Cursando/Completa'
    WHEN ESCOLARIDADE LIKE 'Pos-graduacao%'      THEN 'Pos-Graduacao Incompleta/Cursando/Completa'
    ELSE ESCOLARIDADE
END;

-- Conferindo se funcionou
SELECT ESCOLARIDADE, COUNT(*) AS Contagem
FROM evasao_nov
GROUP BY ESCOLARIDADE
ORDER BY ESCOLARIDADE;

SELECT
ESCOLARIDADE,
ROUND(AVG(IDADE),0) as media_idade
FROM evasao_nov
GROUP BY ESCOLARIDADE
ORDER BY media_idade DESC;