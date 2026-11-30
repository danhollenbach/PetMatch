-- doacao.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em doacao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: documento_doador (text, nullable)
--   $3: valor (number, nullable)
--   $4: descricao (text, nullable)
--   $5: data (date)
--   $6: tipo (text)
--   $7: id (number)
-- Retorno: exatamente 1 linha completa (id, cnpj_abrigo, documento_doador, valor, descricao, data, tipo). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE doacao
   SET cnpj_abrigo = $1,
       documento_doador = $2,
       valor = $3,
       descricao = $4,
       data = $5,
       tipo = $6
 WHERE id = $7
RETURNING *;
