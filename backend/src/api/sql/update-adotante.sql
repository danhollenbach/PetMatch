-- adotante.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em adotante.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: email (text)
--   $2: nome (text)
--   $3: telefone (text)
--   $4: cpf (text)
-- Retorno: exatamente 1 linha completa (cpf, email, nome, telefone). rowCount = 1; devolver a linha gravada.
UPDATE adotante
   SET email = $1,
       nome = $2,
       telefone = $3
 WHERE cpf = $4
RETURNING *;
