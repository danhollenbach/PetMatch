-- abrigo.delete.
-- Objetivo: Remover exatamente a linha de abrigo identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cnpj (text)
-- Retorno: exatamente 1 linha completa (cnpj, nome, telefone, capacidade, logradouro, cep, uf, cidade). rowCount = 1; devolver a linha removida.
DELETE FROM abrigo
 WHERE cnpj = $1
RETURNING *;
