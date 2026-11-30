-- TODO: implementar vinculo.list.
-- Objetivo: Ler TODAS as linhas de vinculo, ordenadas pela chave cpf_veterinario, cnpj_abrigo; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (cpf_veterinario, cnpj_abrigo).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM vinculo ORDER BY cpf_veterinario, cnpj_abrigo;

