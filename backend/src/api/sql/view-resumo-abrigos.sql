-- view.resumo_abrigos.
-- Objetivo: números de cada abrigo a partir da view vw_resumo_abrigo (ocupação, vagas, disponíveis,
-- adotados, pedidos pendentes, total arrecadado e próxima feira).
-- Parâmetros: nenhum.
-- Retorno: 1 linha por abrigo.
SELECT *
  FROM vw_resumo_abrigo
 ORDER BY nome;
