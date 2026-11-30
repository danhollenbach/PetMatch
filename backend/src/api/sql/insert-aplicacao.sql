-- aplicacao.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em aplicacao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_prontuario (number)
--   $2: id_vacina (number)
--   $3: dose (number)
--   $4: data_aplicacao (date)
--   $5: lote (text)
-- Retorno: exatamente 1 linha completa (id_prontuario, id_vacina, dose, data_aplicacao, lote). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO aplicacao (id_prontuario, id_vacina, dose, data_aplicacao, lote)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;
