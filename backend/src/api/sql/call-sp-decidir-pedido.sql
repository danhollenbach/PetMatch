-- procedure.sp_decidir_pedido.
-- Objetivo: Chamar a procedure sp_decidir_pedido. Na aprovação, trg_pedido_aprovado_adota_animal marca o animal como adotado e reprova os outros pedidos pendentes; trg_pedido_data_decisao grava a data da decisão.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_pedido (integer)
--   $2: decisao (aprovado | reprovado)
-- Retorno: Nenhuma linha exigida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
CALL sp_decidir_pedido($1, $2);
