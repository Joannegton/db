#!/bin/sh
# Cria bancos/usuários lendo as senhas do .env (nunca hardcode no SQL).
set -eu
cd "$(dirname "$0")"
[ -f .env ] || { echo "Crie .env a partir de .env.example e troque as senhas."; exit 1; }
set -a; . ./.env; set +a
for v in DB_POSTGRES_USER AUTH_DB_PASSWORD BOT_DB_PASSWORD BELEZE_DB_PASSWORD; do
  eval "val=\${$v:-}"
  [ -n "$val" ] && [ "$val" != "troque-esta-senha" ] || { echo "Defina $v no .env"; exit 1; }
done
docker exec -i postgres-central psql -U "$DB_POSTGRES_USER" -d postgres \
  -v AUTH_DB_PASSWORD="$AUTH_DB_PASSWORD" \
  -v BOT_DB_PASSWORD="$BOT_DB_PASSWORD" \
  -v BELEZE_DB_PASSWORD="$BELEZE_DB_PASSWORD" \
  < postgres-setup.sql
