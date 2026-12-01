-- vacina.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em vacina.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: nome (text)
--   $2: especie_alvo (text)
-- Retorno: exatamente 1 linha completa (id, nome, especie_alvo). rowCount = 1; devolver a linha gravada.
INSERT INTO vacina (nome, especie_alvo)
VALUES ($1, $2)
RETURNING *;
