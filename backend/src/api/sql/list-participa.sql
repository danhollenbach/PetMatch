-- TODO: implementar participa.list.
-- Objetivo: Ler TODAS as linhas de participa, ordenadas pela chave cpf_voluntario, id_feira_adocao; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (cpf_voluntario, id_feira_adocao).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * participa FROM participa ORDER BY cpf_voluntario, id_feira_adocao;

