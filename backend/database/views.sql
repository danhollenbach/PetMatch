-- =====================================================================
-- vw_animais_disponiveis: catálogo de adoção
-- No CRUD: GET /api/catalogo (sql/view-animais-disponiveis.sql), página inicial
-- =====================================================================

CREATE VIEW vw_animais_disponiveis AS
SELECT
    a.Id,
    a.Nome,
    a.Especie,
    a.Raca,
    a.Sexo,
    a.Castrado,
    a.Data_nascimento,
    (EXTRACT(YEAR  FROM age(CURRENT_DATE, a.Data_nascimento)) * 12
   + EXTRACT(MONTH FROM age(CURRENT_DATE, a.Data_nascimento)))::INT AS Idade_meses,
    pr.Peso,
    ab.CNPJ   AS CNPJ_abrigo,
    ab.Nome   AS Nome_abrigo,
    ab.Cidade,
    ab.UF,
    COALESCE(pend.Total, 0) AS Pedidos_pendentes
FROM ANIMAL a
JOIN ABRIGO ab     ON ab.CNPJ = a.CNPJ_abrigo
JOIN PRONTUARIO pr ON pr.Id_animal = a.Id
LEFT JOIN (
    SELECT Id_animal, COUNT(*)::INT AS Total
      FROM PEDIDO_ADOCAO
     WHERE Status = 'pendente'
     GROUP BY Id_animal
) pend ON pend.Id_animal = a.Id
WHERE a.Status = 'disponivel';

-- =====================================================================
-- vw_resumo_abrigo: números do abrigo (uma linha por abrigo)
-- No CRUD: GET /api/resumo-abrigos (sql/view-resumo-abrigos.sql): catálogo de abrigos,
-- página do abrigo, visão geral e contador de pendentes do painel
-- Cada contagem é agregada numa subconsulta antes do JOIN, para que
-- uma tabela não multiplique as linhas da outra.
-- =====================================================================

CREATE VIEW vw_resumo_abrigo AS
SELECT
    ab.CNPJ,
    ab.Nome,
    ab.Cidade,
    ab.UF,
    ab.Capacidade,
    COALESCE(an.Ocupacao, 0)                   AS Ocupacao,
    ab.Capacidade - COALESCE(an.Ocupacao, 0)   AS Vagas_livres,
    COALESCE(an.Disponiveis, 0)                AS Disponiveis,
    COALESCE(an.Adotados, 0)                   AS Adotados,
    COALESCE(pe.Pendentes, 0)                  AS Pedidos_pendentes,
    COALESCE(dc.Arrecadado, 0)                 AS Total_arrecadado,
    fe.Proxima_feira
FROM ABRIGO ab
LEFT JOIN (
    SELECT CNPJ_abrigo,
           COUNT(*) FILTER (WHERE Status <> 'adotado')::INT    AS Ocupacao,
           COUNT(*) FILTER (WHERE Status = 'disponivel')::INT  AS Disponiveis,
           COUNT(*) FILTER (WHERE Status = 'adotado')::INT     AS Adotados
      FROM ANIMAL
     GROUP BY CNPJ_abrigo
) an ON an.CNPJ_abrigo = ab.CNPJ
LEFT JOIN (
    SELECT a.CNPJ_abrigo, COUNT(*)::INT AS Pendentes
      FROM PEDIDO_ADOCAO p
      JOIN ANIMAL a ON a.Id = p.Id_animal
     WHERE p.Status = 'pendente'
     GROUP BY a.CNPJ_abrigo
) pe ON pe.CNPJ_abrigo = ab.CNPJ
LEFT JOIN (
    SELECT CNPJ_abrigo, SUM(Valor) AS Arrecadado
      FROM DOACAO
     WHERE Tipo = 'dinheiro'
     GROUP BY CNPJ_abrigo
) dc ON dc.CNPJ_abrigo = ab.CNPJ
LEFT JOIN (
    SELECT CNPJ_abrigo, MIN(Data) AS Proxima_feira
      FROM FEIRA_ADOCAO
     WHERE Data >= CURRENT_DATE
     GROUP BY CNPJ_abrigo
) fe ON fe.CNPJ_abrigo = ab.CNPJ;

-- =====================================================================
-- vw_pedidos_detalhados: pedido com animal, adotante e abrigo
-- No CRUD: GET /api/abrigos/:cnpj/pedidos (sql/view-pedidos-abrigo.sql): aba Pedidos
-- do painel e detalhe do pedido antes de decidir
-- Outros_pendentes: quantos pedidos pendentes o mesmo animal tem além deste
-- (janela por animal, sem subconsulta).
-- =====================================================================

CREATE VIEW vw_pedidos_detalhados AS
SELECT
    p.Id,
    p.Status,
    p.Data_pedido,
    p.Data_decisao,
    a.Id          AS Id_animal,
    a.Nome        AS Nome_animal,
    a.Especie,
    a.Raca,
    a.Sexo,
    a.Data_nascimento,
    a.Castrado,
    a.Status      AS Status_animal,
    ab.CNPJ       AS CNPJ_abrigo,
    ab.Nome       AS Nome_abrigo,
    ad.CPF        AS CPF_adotante,
    ad.Nome       AS Nome_adotante,
    ad.Email      AS Email_adotante,
    ad.Telefone   AS Telefone_adotante,
    (COUNT(*) FILTER (WHERE p.Status = 'pendente') OVER (PARTITION BY p.Id_animal)
     - CASE WHEN p.Status = 'pendente' THEN 1 ELSE 0 END)::INT AS Outros_pendentes
FROM PEDIDO_ADOCAO p
JOIN ANIMAL a    ON a.Id = p.Id_animal
JOIN ABRIGO ab   ON ab.CNPJ = a.CNPJ_abrigo
JOIN ADOTANTE ad ON ad.CPF = p.CPF_adotante;
