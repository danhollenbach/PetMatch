-- feira_adocao.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em feira_adocao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: nome (text)
--   $3: logradouro (text)
--   $4: data (date)
-- Retorno: exatamente 1 linha completa (id, cnpj_abrigo, nome, logradouro, data). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO feira_adocao (cnpj_abrigo, nome, logradouro, data)
VALUES ($1, $2, $3, $4)
RETURNING *;
