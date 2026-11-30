-- feira_adocao.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em feira_adocao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: nome (text)
--   $3: logradouro (text)
--   $4: data (date)
--   $5: id (number)
-- Retorno: exatamente 1 linha completa (id, cnpj_abrigo, nome, logradouro, data). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE feira_adocao
   SET cnpj_abrigo = $1,
       nome = $2,
       logradouro = $3,
       data = $4
 WHERE id = $5
RETURNING *;
