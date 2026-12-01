-- voluntario.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em voluntario.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: email (text, nullable)
--   $2: nome (text)
--   $3: telefone (text, nullable)
--   $4: cpf (text)
-- Retorno: exatamente 1 linha completa (cpf, email, nome, telefone). rowCount = 1; devolver a linha gravada.
UPDATE voluntario
   SET email = $1,
       nome = $2,
       telefone = $3
 WHERE cpf = $4
RETURNING *;
