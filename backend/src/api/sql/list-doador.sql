-- doador.list.
-- Objetivo: Ler TODAS as linhas de doador, ordenadas pela chave documento; sem joins/filtros/limite.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: 0..N linhas completas (documento, nome, email, telefone).
SELECT * FROM Doador ORDER BY documento;

