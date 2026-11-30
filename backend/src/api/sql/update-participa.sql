-- participa.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em participa.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_voluntario (text)
--   $2: id_feira_adocao (number)
-- Retorno: exatamente 1 linha completa (cpf_voluntario, id_feira_adocao). rowCount = 1; devolver a linha gravada.
-- Não há campos mutáveis além da chave; não utilizado nos fluxos atuais.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Sem colunas além da chave: a atualização só confirma que a linha existe e a devolve.
UPDATE participa
   SET cpf_voluntario = cpf_voluntario
 WHERE cpf_voluntario = $1 AND id_feira_adocao = $2
RETURNING *;
