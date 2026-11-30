-- abrigo.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em abrigo.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: nome (text)
--   $2: telefone (text)
--   $3: capacidade (number)
--   $4: logradouro (text)
--   $5: cep (text, nullable)
--   $6: uf (text)
--   $7: cidade (text)
--   $8: cnpj (text)
-- Retorno: exatamente 1 linha completa (cnpj, nome, telefone, capacidade, logradouro, cep, uf, cidade). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE abrigo
   SET nome = $1,
       telefone = $2,
       capacidade = $3,
       logradouro = $4,
       cep = $5,
       uf = $6,
       cidade = $7
 WHERE cnpj = $8
RETURNING *;
