-- database.health.
-- Objetivo: Diagnóstico de conexão: confirma que o PostgreSQL responde (inicialização da API e GET /health/database).
-- Parâmetros (na ordem enviada pelo backend):
--   Nenhum.
-- Retorno: exatamente 1 linha (resultado ignorado).
SELECT 1 AS ok;
