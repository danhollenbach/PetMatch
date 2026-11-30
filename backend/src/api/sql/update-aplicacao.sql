-- aplicacao.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em aplicacao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: data_aplicacao (date)
--   $2: lote (text)
--   $3: id_prontuario (number)
--   $4: id_vacina (number)
--   $5: dose (number)
-- Retorno: exatamente 1 linha completa (id_prontuario, id_vacina, dose, data_aplicacao, lote). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE aplicacao
   SET data_aplicacao = $1,
       lote = $2
 WHERE id_prontuario = $3 AND id_vacina = $4 AND dose = $5
RETURNING *;
