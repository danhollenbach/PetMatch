-- prontuario.delete.
-- Objetivo: Remover exatamente a linha de prontuario identificada por TODOS os componentes da chave; respeitando as regras ON DELETE do schema.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id (number)
-- Retorno: exatamente 1 linha completa (id, id_animal, data_abertura, alergias, observacoes, peso). rowCount = 1; devolver a linha removida.
-- Não utilizado nos fluxos atuais: trigger, cascata ou procedure realiza esta operação.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Não usada pelo serviço: o prontuário sai pelo ON DELETE CASCADE do animal.
-- O trigger trg_prontuario_bloqueia_exclusao recusa esta exclusão enquanto o animal existir.
DELETE FROM prontuario
 WHERE id = $1
RETURNING *;
