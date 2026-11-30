-- vacina.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em vacina.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: nome (text)
--   $2: especie_alvo (text)
--   $3: id (number)
-- Retorno: exatamente 1 linha completa (id, nome, especie_alvo). rowCount = 1; devolver a linha gravada.
UPDATE vacina
   SET nome = $1,
       especie_alvo = $2
 WHERE id = $3
RETURNING *;
