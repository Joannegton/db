-- ============================================================================
-- PostgreSQL Setup - Banco Centralizado com Usuários e Permissões
-- ============================================================================
-- Execute este script como SUPERUSER (postgres)
-- Senhas vêm do .env (nunca hardcode). Uso recomendado: ./setup.sh
-- Manual: set -a; source .env; set +a
--   psql -U "$DB_POSTGRES_USER" -d postgres -v AUTH_DB_PASSWORD="$AUTH_DB_PASSWORD" -v BOT_DB_PASSWORD="$BOT_DB_PASSWORD" -v BELEZE_DB_PASSWORD="$BELEZE_DB_PASSWORD" -f postgres-setup.sql
-- ============================================================================

-- ===========================================
-- 1. CRIAR USUÁRIOS (ROLES)
-- ===========================================

-- Deletar usuários se existirem (para reset)
DROP ROLE IF EXISTS auth_app;
DROP ROLE IF EXISTS bot_financas_app;
DROP ROLE IF EXISTS beleze_app;

-- Criar usuários com segurança
CREATE ROLE auth_app WITH LOGIN PASSWORD :'AUTH_DB_PASSWORD';
CREATE ROLE bot_financas_app WITH LOGIN PASSWORD :'BOT_DB_PASSWORD';
CREATE ROLE beleze_app WITH LOGIN PASSWORD :'BELEZE_DB_PASSWORD';

-- Configurar parâmetros padrão para os usuários
ALTER ROLE auth_app SET statement_timeout = '30s';
ALTER ROLE bot_financas_app SET statement_timeout = '30s';
ALTER ROLE beleze_app SET statement_timeout = '30s';

-- ===========================================
-- 2. CRIAR BANCOS DE DADOS
-- ===========================================

-- Criar bancos
CREATE DATABASE auth WITH OWNER auth_app ENCODING 'UTF8';
CREATE DATABASE bot_financas WITH OWNER bot_financas_app ENCODING 'UTF8';
CREATE DATABASE beleze WITH OWNER beleze_app ENCODING 'UTF8';

-- ===========================================
-- 3. PERMISSÕES NO BANCO auth
-- ===========================================

\c auth

-- Criar extension para UUIDs
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- auth_app: OWNER do banco, acesso total
GRANT ALL PRIVILEGES ON DATABASE auth TO auth_app;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO auth_app;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO auth_app;


-- ===========================================
-- 4. PERMISSÕES NO BANCO bot_financas
-- ===========================================

\c bot_financas

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- bot_financas_app: OWNER do banco, acesso total
GRANT ALL PRIVILEGES ON DATABASE bot_financas TO bot_financas_app;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO bot_financas_app;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO bot_financas_app;


-- ===========================================
-- 4b. PERMISSÕES NO BANCO beleze
-- ===========================================

\c beleze

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- beleze_app: OWNER do banco, acesso total
GRANT ALL PRIVILEGES ON DATABASE beleze TO beleze_app;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO beleze_app;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO beleze_app;


-- ===========================================
-- 5. CONFIGURAÇÕES DE SEGURANÇA GLOBAIS
-- ===========================================

\c postgres

-- SSL desabilitado (use em produção com certificados válidos)
-- ALTER SYSTEM SET ssl = on;

-- Configurar log de conexões
ALTER SYSTEM SET log_connections = on;
ALTER SYSTEM SET log_disconnections = on;
ALTER SYSTEM SET log_duration = off;

-- Configurar log de statements lentos (> 1s)
ALTER SYSTEM SET log_min_duration_statement = 1000;

-- Recarregar configurações
SELECT pg_reload_conf();

\echo '✅ Setup concluído! Bancos, usuários e permissões criados.'
