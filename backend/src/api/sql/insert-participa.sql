-- participa.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em participa.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_voluntario (text)
--   $2: id_feira_adocao (number)
-- Retorno: exatamente 1 linha completa (cpf_voluntario, id_feira_adocao). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO participa (cpf_voluntario, id_feira_adocao)
VALUES ($1, $2)
RETURNING *;
