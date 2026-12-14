#!/bin/sh
# cafe-replay.sh <plan>: what a test does in place of the person who opens
# the café in a browser, in "Promote by rebuilding". From the demo's copy:
# start Le Bon Mot After Hours on the plan's record, in replay, without a
# browser; ask it for its state; check it is replaying that plan; stop it.
#
# The café comes from CAFE_DIR, if set, or from a clone in
# $AHW_WORK/le-bon-mot-after-hours, made the first time (as the demo's
# card tells the person to).

plan=${1:?Usage: cafe-replay.sh <plan>}
cafe=${CAFE_DIR:-${AHW_WORK:-$HOME/ahw-work}/le-bon-mot-after-hours}
port=${CAFE_PORT:-4179}

if [ ! -f "$cafe/bin/after-hours.js" ]; then
  git clone -q --depth 1 https://github.com/Habitat-Thinking/le-bon-mot-after-hours.git "$cafe" || {
    echo "cafe-replay: couldn't clone the café" >&2
    exit 1
  }
fi

node "$cafe/bin/after-hours.js" . --plan "$plan" --replay --port "$port" > cafe.log 2>&1 &
pid=$!
trap 'kill "$pid" 2> /dev/null; rm -f cafe.log cafe-state.json' EXIT INT TERM
tries=0
until curl -s --noproxy '*' "http://127.0.0.1:$port/state" > cafe-state.json 2> /dev/null && [ -s cafe-state.json ]; do
  tries=$((tries + 1))
  [ "$tries" -lt 20 ] || { echo "cafe-replay: the café didn't answer" >&2; cat cafe.log >&2; exit 1; }
  sleep 1
done
python3 - "$plan" << 'PY'
import json, sys
state = json.load(open("cafe-state.json"))
plan = sys.argv[1]
ok = bool(state.get("replay")) and plan.split("/")[-1].split(".")[0] in json.dumps(state.get("plan", ""))
print("the café is replaying", plan if ok else "something else")
sys.exit(0 if ok else 1)
PY
