-- TODO: implementar vacina.list.
-- Objetivo: Ler TODAS as linhas de vacina, ordenadas pela chave id; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id, nome, especie_alvo).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM vacina ORDER BY id;

