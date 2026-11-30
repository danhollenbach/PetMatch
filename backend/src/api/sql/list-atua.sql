-- atua.list.
-- Objetivo: Ler TODAS as linhas de atua, ordenadas pela chave cnpj_abrigo, cpf_voluntario; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (cnpj_abrigo, cpf_voluntario, funcao).
SELECT * FROM Atua ORDER BY cnpj_abrigo, cpf_voluntario;

