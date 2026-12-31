#!/usr/bin/env bash
# Teste completo no computador: cria um PostgreSQL temporário, testa e apaga.
set -euo pipefail
cd "$(dirname "$0")/.."
D="$(mktemp -d)"
export PGHOST=127.0.0.1 PGPORT="${PORTA_TESTE:-55439}" PGUSER=postgres PGPASSWORD=teste PGDATABASE=postgres
limpar() { pg_ctl -D "$D/pg" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$D"; }
trap limpar EXIT
for d in .venv/Scripts/dbt.exe .venv/bin/dbt; do [ -x "$d" ] && export DBT="$PWD/$d"; done
export DBT_TARGET_PATH="$D/target" DBT_LOG_PATH="$D/logs"
initdb -D "$D/pg" -U postgres -A trust -E UTF8 --no-locale >/dev/null
pg_ctl -D "$D/pg" -o "-p $PGPORT -c listen_addresses=127.0.0.1" -l "$D/log" -w start >/dev/null
bash testes/aplicar.sh
