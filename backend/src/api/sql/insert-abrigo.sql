-- abrigo.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em abrigo.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj (text)
--   $2: nome (text)
--   $3: telefone (text)
--   $4: capacidade (number)
--   $5: logradouro (text)
--   $6: cep (text, nullable)
--   $7: uf (text)
--   $8: cidade (text)
-- Retorno: exatamente 1 linha completa (cnpj, nome, telefone, capacidade, logradouro, cep, uf, cidade). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO abrigo (cnpj, nome, telefone, capacidade, logradouro, cep, uf, cidade)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
RETURNING *;
