#!/bin/sh
# test.sh: the world works, on its own. It brings the world up, checks
# this repository's main against it (the application must start and show
# Ada Lovelace's number), prints the owners table's columns, opens step
# 10's read-only views and checks they refuse writes, and takes
# the world down again, whatever happened.
#
# Needs Docker and Java 17 or later. Takes a few minutes the first time.

WORLD_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(git -C "$WORLD_DIR" rev-parse --show-toplevel) || exit 1
WORLD_HOME=${WORLD_HOME:-$HOME/.ahw-world}
export WORLD_HOME
WORLD="$WORLD_DIR/world.sh"

failures=0
fail() {
  echo "FAIL: $*"
  failures=$((failures + 1))
}

trap '"$WORLD" down' EXIT INT TERM

echo "== up"
"$WORLD" up || {
  echo "FAIL: world.sh up"
  exit 1
}

echo "== check, on main"
ref=main
git -C "$REPO_ROOT" rev-parse -q --verify "$ref^{commit}" > /dev/null || ref=origin/main
rm -rf "$WORLD_HOME/test-main"
mkdir -p "$WORLD_HOME/test-main"
git -C "$REPO_ROOT" archive "$ref" | tar -x -C "$WORLD_HOME/test-main" || exit 1
out=$("$WORLD" check "$WORLD_HOME/test-main")
echo "$out"
echo "$out" | grep -Eq 'Application started: +yes' || fail "main didn't start against the world"
echo "$out" | grep -Eq 'Owners page: +HTTP 200' || fail "the owners page didn't load"
echo "$out" | grep -Eq '0123456789 on her page: +yes' || fail "Ada Lovelace's number isn't on her page"

echo "== columns"
cols=$("$WORLD" columns)
echo "$cols"
echo "$cols" | grep -q 'telephone' || fail "owners has no telephone column"

echo "== vibe: read-only views for step 10"
vibe=$("$WORLD" vibe)
echo "$vibe"
echo "$vibe" | grep -q 'vibe.pets' || fail "world.sh vibe didn't list vibe.pets"
c=$(docker compose -p ahw-world ps -q postgres)
as_vibe() { docker exec -e PGPASSWORD=vibe "$c" psql -h localhost -U vibe -d petclinic -At -c "$1" 2>&1; }
n=$(as_vibe "SELECT count(*) FROM vibe.pets")
case "$n" in ''|*[!0-9]*) fail "the vibe role couldn't read vibe.pets: $n" ;; 0) fail "vibe.pets is empty" ;; esac
as_vibe "INSERT INTO vibe.visits (pet) VALUES ('x')" | grep -q 'permission denied' || fail "the vibe role could write to a view"
as_vibe "SELECT count(*) FROM public.owners" | grep -q 'permission denied' || fail "the vibe role could read a table"
record=$("$WORLD" record)
echo "$record"
echo "$record" | grep -q 'answered' || fail "the record shows no answered query"
echo "$record" | grep -q 'refused' || fail "the record shows no refused query"

echo "== down"
"$WORLD" down
trap - EXIT INT TERM
rm -rf "$WORLD_HOME/test-main"
if docker compose -p ahw-world ps -q 2> /dev/null | grep -q .; then
  fail "the world is still running after down"
fi

if [ "$failures" -eq 0 ]; then
  echo "PASS: the world comes up, main starts against it, its views are read-only and recorded, and it comes down"
  exit 0
fi
echo "$failures check(s) failed"
exit 1
