-- vinculo.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em vinculo.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_veterinario (text)
--   $2: cnpj_abrigo (text)
-- Retorno: exatamente 1 linha completa (cpf_veterinario, cnpj_abrigo). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO vinculo (cpf_veterinario, cnpj_abrigo)
VALUES ($1, $2)
RETURNING *;
