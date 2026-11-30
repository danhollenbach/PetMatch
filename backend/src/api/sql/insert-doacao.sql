-- doacao.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em doacao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj_abrigo (text)
--   $2: documento_doador (text, nullable)
--   $3: valor (number, nullable)
--   $4: descricao (text, nullable)
--   $5: data (date)
--   $6: tipo (text)
-- Retorno: exatamente 1 linha completa (id, cnpj_abrigo, documento_doador, valor, descricao, data, tipo). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO doacao (cnpj_abrigo, documento_doador, valor, descricao, data, tipo)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;
