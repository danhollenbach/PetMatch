-- TODO: implementar atendimento.list.
-- Objetivo: Ler TODAS as linhas de atendimento, ordenadas pela chave id; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (id, cpf_veterinario, id_prontuario, data, diagnostico, tratamento, tipo, peso).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM Atendimento ORDER BY id;

