-- transaction.begin.
-- Objetivo: Iniciar transação READ COMMITTED no cliente dedicado; snapshots seguintes devem enxergar o commit de quem liberou o lock.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: Nenhuma linha.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
BEGIN ISOLATION LEVEL READ COMMITTED;
