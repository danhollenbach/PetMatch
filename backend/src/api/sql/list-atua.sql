-- TODO: implementar atua.list.
-- Objetivo: Ler TODAS as linhas de atua, ordenadas pela chave cnpj_abrigo, cpf_voluntario; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (cnpj_abrigo, cpf_voluntario, funcao).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM Atua ORDER BY cnpj_abrigo, cpf_voluntario;

