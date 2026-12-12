#!/bin/sh
# test.sh: the world works, on its own. It brings the world up, checks
# this repository's main against it (the application must start and show
# Ada Lovelace's number), prints the owners table's columns, and takes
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

echo "== down"
"$WORLD" down
trap - EXIT INT TERM
rm -rf "$WORLD_HOME/test-main"
if docker compose -p ahw-world ps -q 2> /dev/null | grep -q .; then
  fail "the world is still running after down"
fi

if [ "$failures" -eq 0 ]; then
  echo "PASS: the world comes up, main starts against it, and it comes down"
  exit 0
fi
echo "$failures check(s) failed"
exit 1
