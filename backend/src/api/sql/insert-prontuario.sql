-- prontuario.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em prontuario.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_animal (number)
--   $2: data_abertura (date)
--   $3: alergias (text, nullable)
--   $4: observacoes (text, nullable)
--   $5: peso (number, nullable)
-- Retorno: exatamente 1 linha completa (id, id_animal, data_abertura, alergias, observacoes, peso). rowCount = 1; devolver a linha gravada.
-- Não utilizado nos fluxos atuais: trigger, cascata ou procedure realiza esta operação.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Não usada pelo serviço: o prontuário nasce pelo trigger trg_animal_cria_prontuario.
-- Como todo animal já tem prontuário, este INSERT só passa para um animal sem prontuário (UNIQUE em id_animal).
INSERT INTO prontuario (id_animal, data_abertura, alergias, observacoes, peso)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;
