-- prontuario.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em prontuario.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_animal (number)
--   $2: data_abertura (date)
--   $3: alergias (text, nullable)
--   $4: observacoes (text, nullable)
--   $5: peso (number, nullable)
--   $6: id (number)
-- Retorno: exatamente 1 linha completa (id, id_animal, data_abertura, alergias, observacoes, peso). rowCount = 1; devolver a linha gravada.
-- O prontuário é criado pelo trigger do animal; esta query completa/atualiza o registro existente.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE prontuario
   SET id_animal = $1,
       data_abertura = $2,
       alergias = $3,
       observacoes = $4,
       peso = $5
 WHERE id = $6
RETURNING *;
