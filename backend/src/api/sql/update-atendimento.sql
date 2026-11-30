-- atendimento.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em atendimento.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_veterinario (text)
--   $2: id_prontuario (number)
--   $3: data (date)
--   $4: diagnostico (text)
--   $5: tratamento (text, nullable)
--   $6: tipo (text)
--   $7: peso (number, nullable)
--   $8: id (number)
-- Retorno: exatamente 1 linha completa (id, cpf_veterinario, id_prontuario, data, diagnostico, tratamento, tipo, peso). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
UPDATE atendimento
   SET cpf_veterinario = $1,
       id_prontuario = $2,
       data = $3,
       diagnostico = $4,
       tratamento = $5,
       tipo = $6,
       peso = $7
 WHERE id = $8
RETURNING *;
