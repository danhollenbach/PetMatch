-- doador.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em doador.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: nome (text)
--   $2: email (text, nullable)
--   $3: telefone (text, nullable)
--   $4: documento (text)
-- Retorno: exatamente 1 linha completa (documento, nome, email, telefone). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE doador
   SET nome = $1,
       email = $2,
       telefone = $3
 WHERE documento = $4
RETURNING *;
