-- atua.delete.
-- Objetivo: Remover exatamente a linha de atua identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: cpf_voluntario (text)
-- Retorno: exatamente 1 linha completa (cnpj_abrigo, cpf_voluntario, funcao). rowCount = 1; devolver a linha removida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
DELETE FROM atua
 WHERE cnpj_abrigo = $1 AND cpf_voluntario = $2
RETURNING *;
