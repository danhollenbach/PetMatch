-- aplicacao.delete.
-- Objetivo: Remover exatamente a linha de aplicacao identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_prontuario (number)
--   $2: id_vacina (number)
--   $3: dose (number)
-- Retorno: exatamente 1 linha completa (id_prontuario, id_vacina, dose, data_aplicacao, lote). rowCount = 1; devolver a linha removida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
DELETE FROM aplicacao
 WHERE id_prontuario = $1 AND id_vacina = $2 AND dose = $3
RETURNING *;
