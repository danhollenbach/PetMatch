-- veterinario.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em veterinario.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: email (text, nullable)
--   $2: nome (text)
--   $3: telefone (text, nullable)
--   $4: crmv (text)
--   $5: cpf (text)
-- Retorno: exatamente 1 linha completa (cpf, email, nome, telefone, crmv). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE veterinario
   SET email = $1,
       nome = $2,
       telefone = $3,
       crmv = $4
 WHERE cpf = $5
RETURNING *;
