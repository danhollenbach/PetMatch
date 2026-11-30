-- atua.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em atua.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: funcao (text)
--   $2: cnpj_abrigo (text)
--   $3: cpf_voluntario (text)
-- Retorno: exatamente 1 linha completa (cnpj_abrigo, cpf_voluntario, funcao). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE atua
   SET funcao = $1
 WHERE cnpj_abrigo = $2 AND cpf_voluntario = $3
RETURNING *;
