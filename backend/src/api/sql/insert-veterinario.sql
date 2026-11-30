-- veterinario.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em veterinario.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf (text)
--   $2: email (text, nullable)
--   $3: nome (text)
--   $4: telefone (text, nullable)
--   $5: crmv (text)
-- Retorno: exatamente 1 linha completa (cpf, email, nome, telefone, crmv). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO veterinario (cpf, email, nome, telefone, crmv)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;
