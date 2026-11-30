-- voluntario.delete.
-- Objetivo: Remover exatamente a linha de voluntario identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf (text)
-- Retorno: exatamente 1 linha completa (cpf, email, nome, telefone). rowCount = 1; devolver a linha removida.
DELETE FROM voluntario
 WHERE cpf = $1
RETURNING *;
