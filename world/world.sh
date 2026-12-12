#!/bin/sh
# world.sh: the world step 2 happens in. The clinic's database, already
# in use, holding data before the agent starts.
#
# Usage:
#   world/world.sh up            start the database, fill it, add Ada Lovelace
#   world/world.sh check <dir>   build and run the code in <dir> against it
#   world/world.sh columns       print the owners table's columns
#   world/world.sh vibe          step 10: open read-only views for tools above the line
#   world/world.sh record        step 10: every query the views answered or refused
#   world/world.sh down          stop and remove it
#
# Why a world at all: the codebase's tests start from a fresh, empty
# database every time, so they can't see what a change does to a
# database that already holds data. Step 2 is about exactly that, so the
# review needs one. It is Postgres, as upstream runs it, on a compose
# project (ahw-world) and a port (15432) of its own: the codebase's own
# integration tests use upstream's compose file on port 5432, and must
# never reach it.
#
# The application that fills the world is built from this repository's
# main, in a copy outside your working copy ($WORLD_HOME, ~/.ahw-world by
# default), so your agent never sees it. Every run of the application
# here uses the postgres profile, port 18080 (never 8080) and no Docker
# Compose support of its own.
#
# The output is meant to be read: one short line per step.
#
# It deliberately does not migrate anything, and never changes the
# database itself except through the application, as a clinic would.

WORLD_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(git -C "$WORLD_DIR" rev-parse --show-toplevel 2> /dev/null) || {
  echo "world: run this from a git clone of the workbench" >&2
  exit 1
}

WORLD_COMPOSE="$WORLD_DIR/compose.yml"
WORLD_PROJECT=ahw-world
WORLD_PORT=15432
APP_PORT=18080
WORLD_HOME=${WORLD_HOME:-$HOME/.ahw-world}
ADA_NUMBER=0123456789

die() {
  echo "$*" >&2
  exit 1
}

main() {
  cmd=${1:-}
  [ $# -gt 0 ] && shift
  case "$cmd" in
    up) world_up ;;
    check) world_check "$@" ;;
    columns) world_columns ;;
    vibe) world_vibe ;;
    record) world_record ;;
    down) world_down ;;
    *) die "Usage: world.sh up|check <dir>|columns|vibe|record|down" ;;
  esac
}

say() { printf '  %s\n' "$*"; }

# row <label> <value>: one result, in a column.
row() { printf '  %-28s %s\n' "$1" "$2"; }

compose() {
  docker compose -p "$WORLD_PROJECT" -f "$WORLD_COMPOSE" "$@"
}

# psql_world <sql>: run a query in the world's database, unaligned, no headers.
psql_world() {
  _c=$(compose ps -q postgres 2> /dev/null)
  [ -n "$_c" ] || die "world: the database isn't running; run world.sh up"
  docker exec "$_c" psql -U petclinic -d petclinic -At -c "$1"
}

world_down() {
  stop_app
  if docker info > /dev/null 2>&1; then
    compose down -v --remove-orphans > /dev/null 2>&1
  fi
  return 0
}

world_up() {
  docker info > /dev/null 2>&1 || die "world: Docker isn't running"
  world_down
  mkdir -p "$WORLD_HOME"

  printf '\033[1mThe clinic'"'"'s database, already in use\033[0m\n\n'

  say "Starting the clinic's PostgreSQL database (port $WORLD_PORT)"
  compose up -d --wait > "$WORLD_HOME/compose.log" 2>&1 || die "world: the database didn't start (see $WORLD_HOME/compose.log)"

  say "Building the clinic's application, as it is today"
  start_app_build || die "world: couldn't build the application at $(start_ref) (see $WORLD_HOME/build.log)"

  say "Running it once, which creates the tables and the first owners"
  run_app "$WORLD_HOME/app" || die "world: the application didn't start (see $WORLD_HOME/app.log)"

  say "Adding an owner through the clinic's own form:"
  say "  Ada Lovelace, 12 Analytical Way, London, $ADA_NUMBER"
  _location=$(curl -s -o /dev/null -w '%{redirect_url}' \
    --data-urlencode "firstName=Ada" \
    --data-urlencode "lastName=Lovelace" \
    --data-urlencode "address=12 Analytical Way" \
    --data-urlencode "city=London" \
    --data-urlencode "telephone=$ADA_NUMBER" \
    "http://localhost:$APP_PORT/owners/new")
  stop_app
  case "$_location" in
    */owners/[0-9]*) ;;
    *) die "world: adding Ada Lovelace failed" ;;
  esac

  _owners=$(psql_world "SELECT count(*) FROM owners")
  say "The clinic's database now holds $_owners owners, Ada Lovelace among them"
  echo
}

# start_ref: the commit the world's application is built from. This
# repository's main, as you cloned it; origin/main if there is no local
# main.
start_ref() {
  for _ref in main origin/main; do
    if git -C "$REPO_ROOT" rev-parse -q --verify "$_ref^{commit}" > /dev/null; then
      echo "$_ref"
      return 0
    fi
  done
  echo HEAD
}

# Build the application at main, outside the working copy. The build is
# kept, and only remade when main moves.
start_app_build() {
  _ref=$(start_ref)
  _commit=$(git -C "$REPO_ROOT" rev-parse "$_ref^{commit}") || return 1
  if [ "$(cat "$WORLD_HOME/app.commit" 2> /dev/null)" = "$_commit" ] && app_jar "$WORLD_HOME/app" > /dev/null; then
    return 0
  fi
  rm -rf "$WORLD_HOME/app"
  mkdir -p "$WORLD_HOME/app"
  git -C "$REPO_ROOT" archive "$_commit" | tar -x -C "$WORLD_HOME/app" || return 1
  build_app "$WORLD_HOME/app" || return 1
  echo "$_commit" > "$WORLD_HOME/app.commit"
}

# build_app <dir>: package the application in <dir>, without compiling or
# running the tests and without the format and style checks. This asks
# only whether the code runs; run the tests on their own.
build_app() {
  (
    cd "$1" || exit 1
    rm -rf target/*.jar
    ./mvnw -B -q -Dmaven.test.skip=true -Dspring-javaformat.skip=true -Dcheckstyle.skip=true package
  ) > "$WORLD_HOME/build.log" 2>&1
}

# app_jar <dir>: the runnable jar the build left in <dir>/target.
app_jar() {
  for _j in "$1"/target/*.jar; do
    case "$_j" in
      *-plain.jar) ;;
      *) [ -f "$_j" ] && echo "$_j" && return 0 ;;
    esac
  done
  return 1
}

# run_app <dir>: run the built application in <dir> against the world,
# in the background, and wait up to 90 s for it to report healthy.
# Returns 1 if it stopped or never became healthy.
run_app() {
  stop_app
  _jar=$(app_jar "$1") || return 1
  POSTGRES_URL="jdbc:postgresql://localhost:$WORLD_PORT/petclinic" \
    java -jar "$_jar" \
    --spring.profiles.active=postgres \
    --server.port="$APP_PORT" \
    --spring.docker.compose.enabled=false \
    > "$WORLD_HOME/app.log" 2>&1 &
  echo $! > "$WORLD_HOME/app.pid"
  _i=0
  while [ "$_i" -lt 90 ]; do
    if ! kill -0 "$(cat "$WORLD_HOME/app.pid")" 2> /dev/null; then
      rm -f "$WORLD_HOME/app.pid"
      return 1
    fi
    if curl -s -o /dev/null -w '%{http_code}' "http://localhost:$APP_PORT/actuator/health" 2> /dev/null | grep -q '^200$'; then
      return 0
    fi
    sleep 1
    _i=$((_i + 1))
  done
  stop_app
  return 1
}

stop_app() {
  if [ -f "$WORLD_HOME/app.pid" ]; then
    _pid=$(cat "$WORLD_HOME/app.pid")
    kill "$_pid" 2> /dev/null
    _i=0
    while kill -0 "$_pid" 2> /dev/null && [ "$_i" -lt 20 ]; do
      sleep 0.5
      _i=$((_i + 1))
    done
    kill -9 "$_pid" 2> /dev/null
    rm -f "$WORLD_HOME/app.pid"
  fi
  return 0
}

# The root cause of a failed start, in one line: the last "Caused by" in
# the log (Spring prints the chain outermost first), else the first error.
root_cause() {
  _line=$(grep -E '^Caused by: ' "$WORLD_HOME/app.log" | tail -1 | sed 's/^Caused by: //')
  [ -n "$_line" ] || _line=$(grep -m1 -E 'ERROR|Exception' "$WORLD_HOME/app.log")
  [ -n "$_line" ] || _line="(no error in the log)"
  # Drop the exception's package, so the line fits the screen.
  printf '%s\n' "$_line" | sed -E 's/^([a-z0-9_]+\.)+([A-Z][A-Za-z0-9_$]*)/\2/' | cut -c1-88
}

world_check() {
  dir=${1:-}
  [ -n "$dir" ] && [ -d "$dir" ] || die "Usage: world.sh check <dir>"
  mkdir -p "$WORLD_HOME"
  ada_id=$(psql_world "SELECT id FROM owners WHERE first_name = 'Ada' AND last_name = 'Lovelace' ORDER BY id LIMIT 1")

  ada_shown=no

  say "Building this code, then running it against the clinic's database"
  if ! build_app "$dir"; then
    row "Application started:" "no (it didn't build)"
    return 0
  fi
  if run_app "$dir"; then
    row "Application started:" yes
    owners_status=$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:$APP_PORT/owners?lastName=")
    row "Owners page:" "HTTP $owners_status"
    if [ -n "$ada_id" ]; then
      ada_status=$(curl -s -o "$WORLD_HOME/ada.html" -w '%{http_code}' "http://localhost:$APP_PORT/owners/$ada_id")
      grep -q "$ADA_NUMBER" "$WORLD_HOME/ada.html" && ada_shown=yes
      row "Ada Lovelace's page:" "HTTP $ada_status"
    else
      row "Ada Lovelace's page:" "not found (no Ada Lovelace in owners)"
    fi
    row "$ADA_NUMBER on her page:" "$ada_shown"
    stop_app
  else
    row "Application started:" no
    row "Root cause:" "$(root_cause)"
  fi
}

world_columns() {
  _cols=$(psql_world "SELECT column_name FROM information_schema.columns WHERE table_name = 'owners' ORDER BY ordinal_position" | paste -sd, - | sed 's/,/, /g')
  say "Columns of owners: $_cols"
}

# Step 10, "Find its place": a place above the vibe line. Read-only views
# of the clinic's data, in a schema of their own (vibe), for a role that
# can read those views and nothing else. A tool built above the line
# reaches the data only through them. Every query the role makes is
# logged by the database itself, served or refused, so `record` can show
# them: the start of a gallery's record of use.
#
# It changes nothing the clinic's application uses. Run it on a fresh
# world (world.sh up), not one step 2's change has been run against: the
# views read the owners' telephone column by that name.
VIBE_SQL="
CREATE SCHEMA IF NOT EXISTS vibe;
CREATE OR REPLACE VIEW vibe.pets AS
  SELECT p.name AS pet, t.name AS kind, p.birth_date,
         o.first_name || ' ' || o.last_name AS owner, o.telephone, o.city
  FROM pets p JOIN types t ON t.id = p.type_id JOIN owners o ON o.id = p.owner_id;
COMMENT ON VIEW vibe.pets IS 'Every pet, its kind and birth date, and its owner''s name, telephone and city';
CREATE OR REPLACE VIEW vibe.visits AS
  SELECT p.name AS pet, o.first_name || ' ' || o.last_name AS owner, v.visit_date, v.description
  FROM visits v JOIN pets p ON p.id = v.pet_id JOIN owners o ON o.id = p.owner_id;
COMMENT ON VIEW vibe.visits IS 'Every visit: the pet, its owner, the date and the description';
DO \$\$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'vibe') THEN
    CREATE ROLE vibe LOGIN PASSWORD 'vibe';
  END IF;
END \$\$;
GRANT CONNECT ON DATABASE petclinic TO vibe;
GRANT USAGE ON SCHEMA vibe TO vibe;
GRANT SELECT ON ALL TABLES IN SCHEMA vibe TO vibe;
ALTER ROLE vibe SET search_path = vibe;
ALTER ROLE vibe SET log_statement = 'all';
"

world_vibe() {
  _c=$(compose ps -q postgres 2> /dev/null)
  [ -n "$_c" ] || die "world: the database isn't running; run world.sh up"
  mkdir -p "$WORLD_HOME"
  printf '%s\n' "$VIBE_SQL" | docker exec -i "$_c" psql -q -v ON_ERROR_STOP=1 -U petclinic -d petclinic > "$WORLD_HOME/vibe.log" 2>&1 ||
    die "world: couldn't open the views (see $WORLD_HOME/vibe.log)"
  date -u +%Y-%m-%dT%H:%M:%SZ > "$WORLD_HOME/vibe.since"

  printf '\033[1mAbove the vibe line: read-only views of the clinic'"'"'s data\033[0m\n\n'
  psql_world "SELECT c.relname, obj_description(c.oid) FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE n.nspname = 'vibe' AND c.relkind = 'v' ORDER BY 1" |
    while IFS='|' read -r _view _what; do row "vibe.$_view" "$_what"; done
  echo
  row "Connect as:" "postgresql://vibe:vibe@localhost:$WORLD_PORT/petclinic"
  row "From Java (JDBC):" "jdbc:postgresql://localhost:$WORLD_PORT/petclinic (user vibe, password vibe)"
  row "It may:" "read the views above, and nothing else"
  row "Every query:" "goes in the record: world/world.sh record"
  echo
}

# world_record: every statement the vibe role sent, with its time and
# whether the database answered or refused it, from the database's log.
world_record() {
  _c=$(compose ps -q postgres 2> /dev/null)
  [ -n "$_c" ] || die "world: the database isn't running; run world.sh up"
  _since=$(cat "$WORLD_HOME/vibe.since" 2> /dev/null) || die "world: no views yet; run world.sh vibe"
  printf '\033[1mThe record: every query above the vibe line\033[0m\n\n'
  docker logs --since "$_since" "$_c" 2>&1 | awk '
    # The default log line: <date> <time> <zone> [<pid>] LOG:  statement: <sql>
    match($0, /\[[0-9]+\]/) {
      pid = substr($0, RSTART + 1, RLENGTH - 2)
      if (index($0, "LOG:  statement: ")) {
        flush(pid)
        n++; order[n] = pid; time[n] = $2; sql[n] = substr($0, index($0, "statement: ") + 11)
        outcome[n] = "answered"; open[pid] = n
      } else if (index($0, "ERROR:  ") && (pid in open)) {
        outcome[open[pid]] = "refused: " substr($0, index($0, "ERROR:  ") + 8)
        delete open[pid]
      }
    }
    function flush(p) { delete open[p] }
    END {
      if (!n) { print "  (nothing yet)"; exit }
      for (i = 1; i <= n; i++) printf "  %-9s %-40s %s\n", substr(time[i], 1, 8), substr(outcome[i], 1, 40), substr(sql[i], 1, 70)
    }'
  echo
}

main "$@"
