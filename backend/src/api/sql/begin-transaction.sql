-- transaction.begin.
-- Objetivo: Iniciar transação READ COMMITTED no cliente dedicado; snapshots seguintes devem enxergar o commit de quem liberou o lock.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: Nenhuma linha.
BEGIN ISOLATION LEVEL READ COMMITTED;
