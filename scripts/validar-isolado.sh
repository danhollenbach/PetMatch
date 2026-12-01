#!/usr/bin/env bash
# Reproduz os testes em volume vazio; remove APENAS petmatch-validacao.
set -euo pipefail
cd "$(dirname "$0")/.."
export POSTGRES_PORT=55433
export PETMATCH_VALIDACAO=1
project=petmatch-validacao
docker compose -p "$project" down -v
docker compose -p "$project" up -d --wait
psql_test() {
  docker compose -p "$project" exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
}
psql_test < backend/database/validacao-peso.sql
psql_test < backend/database/validacao-falha-instalar.sql
# Remover a falha controlada mesmo quando algum teste falhar.
trap 'psql_test < backend/database/validacao-falha-remover.sql' EXIT
(cd backend && npm run test:e2e)
# Migração deve poder ser reaplicada sem substituir fotos ou registros.
python3 scripts/atualizar-banco.py | psql_test
psql_test < backend/database/validacao-ambiente.sql
