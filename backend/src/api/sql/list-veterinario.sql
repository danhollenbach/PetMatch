-- TODO: implementar veterinario.list.
-- Objetivo: Ler TODAS as linhas de veterinario, ordenadas pela chave cpf; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (cpf, email, nome, telefone, crmv).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM veterinario ORDER BY cpf;

