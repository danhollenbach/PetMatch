-- doador.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em doador.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: documento (text)
--   $2: nome (text)
--   $3: email (text, nullable)
--   $4: telefone (text, nullable)
-- Retorno: exatamente 1 linha completa (documento, nome, email, telefone). rowCount = 1; devolver a linha gravada.
INSERT INTO doador (documento, nome, email, telefone)
VALUES ($1, $2, $3, $4)
RETURNING *;
