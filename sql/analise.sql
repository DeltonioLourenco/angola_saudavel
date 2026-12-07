-- =====================================================================
-- Angola Saudável? O que dizem 30 anos de dados
-- Análise em SQL (MySQL / MariaDB com suporte a funções de janela)
-- Fonte: Banco Mundial (WDI) via HDX. Tabela saude_8: 292 linhas, 8 indicadores
-- =====================================================================

-- 1. Base de dados e tabela 
CREATE DATABASE IF NOT EXISTS saude_angola DEFAULT CHARACTER SET utf8mb4;
USE saude_angola;

-- A chave primária é composta: cada combinação país + ano + indicador
-- só pode existir uma vez. Impede importar o mesmo ficheiro duas vezes.
CREATE TABLE IF NOT EXISTS saude_8 (
    pais              VARCHAR(50),
    codigo_pais       CHAR(3),
    ano               SMALLINT,
    indicador_en      VARCHAR(200),
    codigo_indicador  VARCHAR(30),
    valor             DECIMAL(14,6),
    indicador_pt      VARCHAR(100),
    PRIMARY KEY (codigo_pais, ano, codigo_indicador)
) DEFAULT CHARSET = utf8mb4;

-- 2. Validação 
-- Esperado: 292 linhas
SELECT COUNT(*) AS total_linhas FROM saude_8;

-- Perfil de cada indicador: linhas, nulos, intervalo de anos e de valores.
-- SUM(valor IS NULL) conta nulos porque, no MySQL, uma condição verdadeira vale 1.
SELECT codigo_indicador,
       COUNT(*)            AS linhas,
       SUM(valor IS NULL)  AS nulos,
       MIN(ano)            AS primeiro_ano,
       MAX(ano)            AS ultimo_ano,
       MIN(valor)          AS valor_min,
       MAX(valor)          AS valor_max
FROM saude_8
GROUP BY codigo_indicador;

-- 3. Variação anual da esperança de vida (LAG)
-- LAG(valor) devolve o valor da linha anterior, segundo ORDER BY ano.
-- A primeira linha não tem anterior e fica NULL.
SELECT ano, valor,
       valor - LAG(valor) OVER (ORDER BY ano) AS variacao_abs,
       ROUND((valor - LAG(valor) OVER (ORDER BY ano))
             / LAG(valor) OVER (ORDER BY ano) * 100, 2) AS variacao_pct
FROM saude_8
WHERE codigo_indicador = 'SP.DYN.LE00.IN'
ORDER BY ano;

-- 4. Antes e depois de 2002 (CTE + CASE) 
-- A CTE (WITH ... AS) cria uma tabela temporária com nome, usada pela query seguinte.
-- ano >= 1980 põe os indicadores na mesma janela de tempo.
WITH periodos AS (
    SELECT indicador_pt, ano, valor,
           CASE WHEN ano <= 2002 THEN 'Até 2002' ELSE 'Depois de 2002' END AS periodo
    FROM saude_8
    WHERE codigo_indicador IN ('SP.DYN.LE00.IN', 'SH.DYN.MORT', 'SP.DYN.IMRT.IN')
      AND ano >= 1980
)
SELECT indicador_pt, periodo, ROUND(AVG(valor), 2) AS media, COUNT(*) AS anos
FROM periodos
GROUP BY indicador_pt, periodo
ORDER BY indicador_pt, periodo;

-- 5. Os 5 anos de maior queda da mortalidade de menores de 5 anos --------
-- Uma função de janela só é calculada depois do WHERE, por isso a variação
-- é calculada na CTE e filtrada na query de fora.
-- RANK() ... ASC põe a variação mais negativa (maior queda) em 1.º lugar.
WITH variacoes AS (
    SELECT ano, valor,
           valor - LAG(valor) OVER (ORDER BY ano) AS variacao
    FROM saude_8
    WHERE codigo_indicador = 'SH.DYN.MORT'
)
SELECT ano, valor, variacao,
       RANK() OVER (ORDER BY variacao ASC) AS ranking
FROM variacoes
WHERE variacao IS NOT NULL
ORDER BY ranking
LIMIT 5;

-- 6. Média móvel de 5 anos da malária 
-- ROWS BETWEEN 4 PRECEDING AND CURRENT ROW = linha atual e as 4 anteriores.
SELECT ano, valor,
       ROUND(AVG(valor) OVER (ORDER BY ano
             ROWS BETWEEN 4 PRECEDING AND CURRENT ROW), 1) AS media_movel_5a
FROM saude_8
WHERE codigo_indicador = 'SH.MLR.INCD.P3'
ORDER BY ano;

-- 7. Verificação da queda da vacinação DPT em 1998-1999
SELECT ano, valor
FROM saude_8
WHERE codigo_indicador = 'SH.IMM.IDPT'
  AND ano BETWEEN 1996 AND 2000
ORDER BY ano;
