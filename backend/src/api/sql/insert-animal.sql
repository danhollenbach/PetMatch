-- animal.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em animal.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: sexo (text)
--   $3: nome (text)
--   $4: data_nascimento (date, nullable)
--   $5: raca (text)
--   $6: status (text)
--   $7: castrado (boolean)
--   $8: especie (text)
-- Retorno: exatamente 1 linha completa (id, cnpj_abrigo, sexo, nome, data_nascimento, raca, status, castrado, especie). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO animal (cnpj_abrigo, sexo, nome, data_nascimento, raca, status, castrado, especie)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
RETURNING *;
