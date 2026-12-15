#!/bin/sh
# substrate.sh: the clinic's substrate for "Vibe one", on your computer.
#
#   substrate.sh up <copy>    start it fresh, with an empty record, serving
#                             the copy's vibe/ folder (read-only)
#   substrate.sh record       every call it answered, served or refused
#   substrate.sh down         stop it and remove its database
#
# It is the recording's substrate (substrate/substrate.py, its database
# and its one read-only role), on http://localhost:8090. Its passwords and
# its record live outside the copy, in ~/ahw-work/demo-vibe-one-substrate,
# so the agent can't read or change them. "Today", for the view, is the
# day of the workshop, so the same pets are overdue as in the recording.

here=$(cd "$(dirname "$0")" && pwd)
AHW_WORK=${AHW_WORK:-$HOME/ahw-work}
SUBSTRATE_STATE="$AHW_WORK/demo-vibe-one-substrate"
SUBSTRATE_TODAY=${SUBSTRATE_TODAY:-2026-12-16}
export SUBSTRATE_STATE SUBSTRATE_TODAY

die() {
  echo "substrate: $*" >&2
  exit 1
}

compose() {
  SUBSTRATE_VIBE=${SUBSTRATE_VIBE:-$SUBSTRATE_STATE/empty} docker compose -f "$here/substrate/compose.yaml" "$@"
}

up() {
  [ -n "${1:-}" ] && [ -d "$1/.git" ] || die "name the demo's copy: substrate.sh up <copy>"
  docker info > /dev/null 2>&1 || die "Docker isn't running"
  mkdir -p "$1/vibe" "$SUBSTRATE_STATE/secrets" "$SUBSTRATE_STATE/record" "$SUBSTRATE_STATE/empty"
  chmod 700 "$SUBSTRATE_STATE/secrets"
  for _s in postgres_password reception_password; do
    if [ ! -s "$SUBSTRATE_STATE/secrets/$_s" ]; then
      (umask 022; openssl rand -hex 24 > "$SUBSTRATE_STATE/secrets/$_s") || die "couldn't make $_s"
    fi
  done
  SUBSTRATE_VIBE="$1/vibe"
  export SUBSTRATE_VIBE
  compose down -v --remove-orphans > /dev/null 2>&1
  : > "$SUBSTRATE_STATE/record/usage.jsonl"
  # The substrate runs as a user of its own inside its container: on
  # Linux it can only write the record if the record lets it.
  chmod 777 "$SUBSTRATE_STATE/record" && chmod 666 "$SUBSTRATE_STATE/record/usage.jsonl"
  printf 'Starting the clinic'"'"'s substrate on http://localhost:8090 (a minute the first time)...\n'
  compose build -q substrate || die "the build failed. If it failed at pip with CERTIFICATE_VERIFY_FAILED, your network inspects TLS (many company networks do), so the build can't reach PyPI: try it on another network, or take this demo from review/18/ and its episode"
  compose up -d --wait --quiet-pull > /dev/null 2>&1 || { compose logs --tail 20 >&2; die "it didn't start"; }
  printf 'The substrate is up: http://localhost:8090/views\n'
}

record() {
  printf '\n\033[1mThe substrate'"'"'s record: every call, served or refused\033[0m\n\n'
  python3 - "$SUBSTRATE_STATE/record/usage.jsonl" << 'PY'
import json, sys
try:
    lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
except OSError:
    lines = []
rows = []
for l in lines:
    try:
        e = json.loads(l)
    except ValueError:
        continue
    rows.append((e.get("time", "")[11:19], e.get("tool", ""), e.get("method", ""), e.get("route", ""), e.get("outcome", ""), e.get("reason", "")))
if not rows:
    print("  (no calls)")
for r in rows:
    print("  %s  %-22s %-6s %-32s %-8s %s" % r)
PY
}

down() {
  compose down -v --remove-orphans > /dev/null 2>&1
  echo "substrate: down"
}

case "${1:-}" in
  up) up "${2:-}" ;;
  record) record ;;
  down) down ;;
  *) echo "Usage: substrate.sh up <copy>|record|down" >&2; exit 2 ;;
esac
