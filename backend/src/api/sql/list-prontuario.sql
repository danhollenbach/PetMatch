-- TODO: implementar prontuario.list.
-- Objetivo: Ler TODAS as linhas de prontuario, ordenadas pela chave id; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id, id_animal, data_abertura, alergias, observacoes, peso).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM prontuario ORDER BY id;

