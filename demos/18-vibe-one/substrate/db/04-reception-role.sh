#!/bin/sh
# 04-reception-role.sh: the role the substrate connects as. It may log in
# and SELECT from one view, overdue_vaccinations, and nothing else: no
# table, no write, no schema change. This is the second refusal: a write
# the substrate let through would stop here.
#
# Its password is a file the compose project's secret mounts (up.sh makes
# it, never prints it). Its "today" is SUBSTRATE_TODAY, as the role's own
# setting, so the view lists the same pets on every take.
set -eu
password=$(cat /run/secrets/reception_password)
today=${SUBSTRATE_TODAY:?SUBSTRATE_TODAY must be set}
psql -v ON_ERROR_STOP=1 -q --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -v password="$password" -v today="$today" <<'SQL'
CREATE ROLE reception LOGIN PASSWORD :'password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO reception;
GRANT SELECT ON overdue_vaccinations TO reception;
ALTER ROLE reception SET app.today = :'today';
SQL
