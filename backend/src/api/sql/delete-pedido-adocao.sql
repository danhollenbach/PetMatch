-- pedido_adocao.delete.
-- Objetivo: Remover exatamente a linha de pedido_adocao identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id (number)
-- Retorno: exatamente 1 linha completa (id, id_animal, cpf_adotante, status, data_pedido, data_decisao). rowCount = 1; devolver a linha removida.
-- Não utilizado nos fluxos atuais: trigger, cascata ou procedure realiza esta operação.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Não usada pelo serviço: pedidos são preservados como histórico.
DELETE FROM pedido_adocao
 WHERE id = $1
RETURNING *;
