-- pedido_adocao.insert.
-- Objetivo: Criar uma linha, gerando id quando SERIAL em pedido_adocao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_animal (number)
--   $2: cpf_adotante (text)
--   $3: status (text)
--   $4: data_pedido (date)
--   $5: data_decisao (date, nullable)
-- Retorno: exatamente 1 linha completa (id, id_animal, cpf_adotante, status, data_pedido, data_decisao). rowCount = 1; devolver a linha gravada.
-- Não utilizado nos fluxos atuais: trigger, cascata ou procedure realiza esta operação.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Não usada pelo serviço: o pedido é aberto por sp_solicitar_adocao.
-- O trigger trg_pedido_exige_animal_disponivel exige status pendente e animal disponível.
INSERT INTO pedido_adocao (id_animal, cpf_adotante, status, data_pedido, data_decisao)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;
