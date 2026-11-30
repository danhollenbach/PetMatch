-- TODO: implementar animal.list.
-- Objetivo: Ler TODAS as linhas de animal, ordenadas pela chave id; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id, cnpj_abrigo, sexo, nome, data_nascimento, raca, status, castrado, especie).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM Animal ORDER BY id;
