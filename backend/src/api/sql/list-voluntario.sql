-- TODO: implementar voluntario.list.
-- Objetivo: Ler TODAS as linhas de voluntario, ordenadas pela chave cpf; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (cpf, email, nome, telefone).
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
SELECT * FROM voluntario ORDER BY cpf;

