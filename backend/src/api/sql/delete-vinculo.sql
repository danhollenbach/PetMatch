-- vinculo.delete.
-- Objetivo: Remover exatamente a linha de vinculo identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_veterinario (text)
--   $2: cnpj_abrigo (text)
-- Retorno: exatamente 1 linha completa (cpf_veterinario, cnpj_abrigo). rowCount = 1; devolver a linha removida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
DELETE FROM vinculo
 WHERE cpf_veterinario = $1 AND cnpj_abrigo = $2
RETURNING *;
