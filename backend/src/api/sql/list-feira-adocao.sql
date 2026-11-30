-- TODO: implementar feira_adocao.list.
-- Objetivo: Ler TODAS as linhas de feira_adocao, ordenadas pela chave id; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id, cnpj_abrigo, nome, logradouro, data).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM feira_adocao ORDER BY id;

