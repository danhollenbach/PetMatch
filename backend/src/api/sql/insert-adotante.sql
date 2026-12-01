-- adotante.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em adotante.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf (text)
--   $2: email (text)
--   $3: nome (text)
--   $4: telefone (text)
-- Retorno: exatamente 1 linha completa (cpf, email, nome, telefone). rowCount = 1; devolver a linha gravada.
INSERT INTO adotante (cpf, email, nome, telefone)
VALUES ($1, $2, $3, $4)
RETURNING *;
