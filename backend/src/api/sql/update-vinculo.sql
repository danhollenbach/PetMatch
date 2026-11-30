-- vinculo.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em vinculo.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_veterinario (text)
--   $2: cnpj_abrigo (text)
-- Retorno: exatamente 1 linha completa (cpf_veterinario, cnpj_abrigo). rowCount = 1; devolver a linha gravada.
-- Não há campos mutáveis além da chave; não utilizado nos fluxos atuais.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Sem colunas além da chave: a atualização só confirma que a linha existe e a devolve.
UPDATE vinculo
   SET cpf_veterinario = cpf_veterinario
 WHERE cpf_veterinario = $1 AND cnpj_abrigo = $2
RETURNING *;
