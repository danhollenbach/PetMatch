-- pedido_adocao.update.
-- Objetivo: Atualizar todos os campos mutáveis de uma linha pela chave completa em pedido_adocao.
-- Parâmetros (na ordem enviada pelo backend):
--   $1: id_animal (number)
--   $2: cpf_adotante (text)
--   $3: status (text)
--   $4: data_pedido (date)
--   $5: data_decisao (date, nullable)
--   $6: id (number)
-- Retorno: exatamente 1 linha completa (id, id_animal, cpf_adotante, status, data_pedido, data_decisao). rowCount = 1; devolver a linha gravada.
-- Não utilizado nos fluxos atuais: trigger, cascata ou procedure realiza esta operação.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Não usada pelo serviço: a decisão é feita por sp_decidir_pedido.
-- Se mudar o status para aprovado, o trigger trg_pedido_aprovado_adota_animal adota o animal.
UPDATE pedido_adocao
   SET id_animal = $1,
       cpf_adotante = $2,
       status = $3,
       data_pedido = $4,
       data_decisao = $5
 WHERE id = $6
RETURNING *;
