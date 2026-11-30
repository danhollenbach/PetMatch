-- animal.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em animal.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: sexo (text)
--   $3: nome (text)
--   $4: data_nascimento (date, nullable)
--   $5: raca (text)
--   $6: status (text)
--   $7: castrado (boolean)
--   $8: especie (text)
--   $9: id (number)
-- Retorno: exatamente 1 linha completa (id, cnpj_abrigo, sexo, nome, data_nascimento, raca, status, castrado, especie). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE animal
   SET cnpj_abrigo = $1,
       sexo = $2,
       nome = $3,
       data_nascimento = $4,
       raca = $5,
       status = $6,
       castrado = $7,
       especie = $8
 WHERE id = $9
RETURNING *;
