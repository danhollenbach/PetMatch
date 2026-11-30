-- atendimento.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em atendimento.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: cpf_veterinario (text)
--   $2: id_prontuario (number)
--   $3: data (date)
--   $4: diagnostico (text)
--   $5: tratamento (text, nullable)
--   $6: tipo (text)
--   $7: peso (number, nullable)
-- Retorno: exatamente 1 linha completa (id, cpf_veterinario, id_prontuario, data, diagnostico, tratamento, tipo, peso). rowCount = 1; devolver a linha gravada.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
INSERT INTO atendimento (cpf_veterinario, id_prontuario, data, diagnostico, tratamento, tipo, peso)
VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING *;
