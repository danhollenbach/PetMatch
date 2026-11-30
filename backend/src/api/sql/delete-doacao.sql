-- doacao.delete.
-- Objetivo: Remover exatamente a linha de doacao identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id (number)
-- Retorno: exatamente 1 linha completa (id, cnpj_abrigo, documento_doador, valor, descricao, data, tipo). rowCount = 1; devolver a linha removida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
DELETE FROM doacao
 WHERE id = $1
RETURNING *;
