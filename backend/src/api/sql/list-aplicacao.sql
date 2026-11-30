-- TODO: implementar aplicacao.list.
-- Objetivo: Ler TODAS as linhas de aplicacao, ordenadas pela chave id_prontuario, id_vacina, dose; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id_prontuario, id_vacina, dose, data_aplicacao, lote).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM aplicacao ORDER BY id_prontuario, id_vacina, dose;

