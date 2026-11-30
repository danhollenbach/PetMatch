-- foto.get.
-- Objetivo: Buscar a única foto do animal na tabela FOTO_ANIMAL; sem codificar em base64.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_animal (integer)
-- Retorno: 0..1 linha: id_animal integer, dados Buffer BYTEA, mime image/jpeg ou image/png, nome string.
-- Tabela FOTO_ANIMAL (schema.sql): uma foto por animal, BYTEA, MIME e nome.
SELECT id_animal, dados, mime, nome
FROM foto_animal
WHERE id_animal = $1;
