-- transaction.lock.
-- Objetivo: Adquirir advisory lock transacional exclusivo com chave constante da aplicação. TODAS as escritas e snapshots usam este mesmo lock até commit/rollback; serializa decisões/capacidade/doses/vínculos, inclusive linhas ainda inexistentes.
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: Resultado ignorado.
-- Escreva o SQL abaixo; preserve os parâmetros $1, $2, ... quando houver.
-- Chave constante do PetMatch; o lock é liberado sozinho no COMMIT ou ROLLBACK.
SELECT pg_advisory_xact_lock(hashtext('petmatch'));
