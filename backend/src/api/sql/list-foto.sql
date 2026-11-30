-- foto.list.
-- Objetivo: Informar quais animais têm foto guardada, sem trafegar os bytes (miniaturas do catálogo).
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas: id_animal integer e versao (milissegundos de atualizada_em, usado para evitar cache antigo).
SELECT id_animal,
       (extract(epoch FROM atualizada_em) * 1000)::bigint AS versao
FROM foto_animal
ORDER BY id_animal;
