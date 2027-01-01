#!/usr/bin/env bash
# Aplica e testa tudo no banco VAZIO indicado por PGHOST, PGPORT, PGUSER, PGPASSWORD e PGDATABASE.
# Só aceita banco local: cria usuários de mentira e não pode rodar no Supabase.
set -euo pipefail
cd "$(dirname "$0")/.."
case "${PGHOST:-}" in 127.0.0.1|localhost) ;; *) echo "Recusado: PGHOST precisa ser local"; exit 1 ;; esac
# PGSSLMODE: o dbt também lê o .env, e o banco local não usa criptografia
export PGCLIENTENCODING=UTF8 PYTHONUTF8=1 PGSSLMODE=prefer PSQL_PAGER=cat # cat: mostra tudo, sem pausar a cada página
sql() { psql -X -q -v ON_ERROR_STOP=1 "$@"; }
sql -f testes/00_simular_supabase.sql
for f in supabase/migrations/*.sql; do sql -f "$f"; done
sql -f supabase/seed.sql
sql -f supabase/seed_programas.sql
sql -f supabase/seed_alimentacao.sql
sql -f supabase/seed_restaurante.sql
sql -f supabase/seed_medidas.sql
sql -f supabase/seed_cardapios.sql
sql -o /dev/null -f testes/01_testar_rls.sql
sql -o /dev/null -f testes/03_testar_alimentacao.sql
sql -o /dev/null -f testes/04_testar_papel_dbt.sql
sql -f testes/02_dados_ficticios.sql
DBT_ROLE=dbt_agendador "${DBT:-dbt}" build --project-dir dbt --profiles-dir dbt
sql -f consultas/01_primeiras_consultas.sql
sql -f consultas/02_conferir_cardapios.sql
