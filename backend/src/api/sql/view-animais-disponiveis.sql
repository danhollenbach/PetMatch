-- view.animais_disponiveis.
-- Objetivo: catálogo de adoção a partir da view vw_animais_disponiveis (animal + abrigo + idade + pedidos pendentes).
-- Parâmetros: nenhum. Os filtros do catálogo são aplicados na tela.
-- Retorno: 0..N linhas da view.
SELECT *
  FROM vw_animais_disponiveis
 ORDER BY nome, id;
