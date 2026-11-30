-- foto.delete.
-- Objetivo: Remover a foto do animal; operação idempotente, também chamada antes da exclusão do animal.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_animal (integer)
-- Retorno: rowCount 0 ou 1; não exige linhas retornadas.
-- Tabela FOTO_ANIMAL (schema.sql): uma foto por animal, BYTEA, MIME e nome.
DELETE FROM foto_animal
WHERE id_animal = $1;
