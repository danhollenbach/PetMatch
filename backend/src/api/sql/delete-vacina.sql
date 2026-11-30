-- vacina.delete.
-- Objetivo: Remover exatamente a linha de vacina identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id (number)
-- Retorno: exatamente 1 linha completa (id, nome, especie_alvo). rowCount = 1; devolver a linha removida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
DELETE FROM vacina
 WHERE id = $1
RETURNING *;
