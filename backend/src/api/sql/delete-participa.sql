-- participa.delete.
-- Objetivo: Remover exatamente a linha de participa identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_voluntario (text)
--   $2: id_feira_adocao (number)
-- Retorno: exatamente 1 linha completa (cpf_voluntario, id_feira_adocao). rowCount = 1; devolver a linha removida.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
DELETE FROM participa
 WHERE cpf_voluntario = $1 AND id_feira_adocao = $2
RETURNING *;
