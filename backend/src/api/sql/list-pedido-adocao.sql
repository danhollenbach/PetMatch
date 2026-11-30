-- TODO: implementar pedido_adocao.list.
-- Objetivo: Ler TODAS as linhas de pedido_adocao, ordenadas pela chave id; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id, id_animal, cpf_adotante, status, data_pedido, data_decisao).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM pedido_adocao ORDER BY id;

