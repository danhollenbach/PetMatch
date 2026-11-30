-- atua.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em atua.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: cpf_voluntario (text)
--   $3: funcao (text)
-- Retorno: exatamente 1 linha completa (cnpj_abrigo, cpf_voluntario, funcao). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO atua (cnpj_abrigo, cpf_voluntario, funcao)
VALUES ($1, $2, $3)
RETURNING *;
