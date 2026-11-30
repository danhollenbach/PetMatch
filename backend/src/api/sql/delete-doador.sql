-- doador.delete.
-- Objetivo: Remover exatamente a linha de doador identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: documento (text)
-- Retorno: exatamente 1 linha completa (documento, nome, email, telefone). rowCount = 1; devolver a linha removida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
DELETE FROM doador
 WHERE documento = $1
RETURNING *;
