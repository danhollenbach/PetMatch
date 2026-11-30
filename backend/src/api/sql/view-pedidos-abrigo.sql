-- view.pedidos_abrigo.
-- Objetivo: pedidos de um abrigo com animal e adotante, a partir da view vw_pedidos_detalhados.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
-- Retorno: 0..N linhas da view, as mais recentes primeiro.
SELECT *
  FROM vw_pedidos_detalhados
 WHERE cnpj_abrigo = $1
 ORDER BY data_pedido DESC, id DESC;
