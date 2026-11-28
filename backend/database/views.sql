-- =====================================================================
-- vw_animais_disponiveis: catálogo de adoção
-- No CRUD: usar no GET /animals?status=disponivel (filtros viram WHERE na view)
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