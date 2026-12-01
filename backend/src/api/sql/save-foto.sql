-- foto.save.
-- Objetivo: Inserir ou substituir atomicamente a única foto do animal, preservando os bytes no PostgreSQL.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_animal (integer)
--   $2: dados (Buffer)
--   $3: mime (string)
--   $4: nome (string)
-- Retorno: rowCount = 1; exatamente 1 linha: id_animal integer. Não devolver os bytes.
-- Tabela FOTO_ANIMAL (schema.sql): uma foto por animal, BYTEA, MIME e nome.
INSERT INTO foto_animal (id_animal, dados, mime, nome)
VALUES ($1, $2, $3, $4)
ON CONFLICT (id_animal) DO UPDATE
   SET dados = EXCLUDED.dados,
       mime = EXCLUDED.mime,
       nome = EXCLUDED.nome,
       atualizada_em = now()
RETURNING id_animal;
