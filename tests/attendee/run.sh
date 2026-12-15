#!/bin/sh
# run.sh: an attendee's day, as a test. It clones the workbench as an
# attendee would, follows what the pages say, runs every demo in both
# harnesses, and reports what worked and what didn't.
#
#   tests/attendee/run.sh                         docs, then every demo with stand-ins
#   tests/attendee/run.sh --level live --spend    every demo with the real harnesses
#   tests/attendee/run.sh --level persona --spend an agent reads the pages as an attendee
#   tests/attendee/run.sh --level all --spend     all of it
#
# Options:
#
#   --level docs|stand-in|live|persona|all   what to run (default: stand-in,
#                       which runs docs first)
#   --harness claude|copilot|both            (default: both)
#   --demo 06[,13...]   only these demos
#   --spend             allow the real harnesses: live and persona use your
#                       Claude and Copilot plans, as an attendee's runs would
#   --yes               don't ask before spending
#   --throwaway         this machine is throwaway (a container, a VM): run
#                       "Pressing Enter" run 2 live, which asks nothing
#   --skip-readiness    don't run the readiness check (it builds PetClinic)
#   --no-docker         skip what needs Docker, even if it's running
#
# The levels:
#
#   docs      check_docs.py: every link, path and command the pages give
#             points at something real. No harness, no network.
#   stand-in  the attendee's day with stand-ins for Claude Code, Copilot CLI
#             and the GitHub CLI (stand-in/): the readiness check, a clean
#             copy, the world, then every run of every demo, its by-hand
#             commands run for real, its harness started the way the
#             recording started it. No model, no tokens. Docker if running.
#   live      the same with the real harnesses, each prompt sent with -p,
#             in one session per run. A harness that would ask the person
#             uses the run's drive- rules (the person's answers, written
#             down). The factory runs for real. Tokens, and time: about two
#             hours for both harnesses.
#   persona   each harness, as an attendee, reads the pages and follows
#             what it may (persona.txt), and writes a report of what would
#             stop or slow one. Tokens.
#
# Everything happens under tests/attendee/out/<time>/, which git ignores:
# the clone, the copies, every run's log and change, and report.md. The
# clone is of what is committed: commit first, or the test won't see it.
#
# What it deliberately does not do: change the repository, run anything
# in it, or judge whether a model's change is good. A run whose
# expectation misses is a warning, not a failure: runs differ, and that's
# the point of the day. A failure is something an attendee would hit.

set -u
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(git -C "$HERE" rev-parse --show-toplevel) || exit 1

level=stand-in
harnesses="claude copilot"
only=""
spend=""
yes=""
throwaway=""
skip_readiness=""
no_docker=""
while [ $# -gt 0 ]; do
  case "$1" in
    --level) level=${2:?}; shift ;;
    --harness) case "${2:?}" in both) harnesses="claude copilot" ;; claude | copilot) harnesses=$2 ;; *) echo "run: --harness claude|copilot|both" >&2; exit 2 ;; esac; shift ;;
    --demo) only=$(printf '%s' "${2:?}" | tr ',' ' '); shift ;;
    --spend) spend=1 ;;
    --yes) yes=1 ;;
    --throwaway) throwaway=1 ;;
    --skip-readiness) skip_readiness=1 ;;
    --no-docker) no_docker=1 ;;
    -h | --help) sed -n '2,45p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "run: unknown option $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done
case "$level" in docs | stand-in | live | persona | all) ;; *) echo "run: --level docs|stand-in|live|persona|all" >&2; exit 2 ;; esac
case "$level" in
  live | persona | all)
    [ -n "$spend" ] || { echo "run: the $level level uses the real harnesses, and your plans' tokens: add --spend" >&2; exit 2; }
    ;;
esac

ORIG_PATH=$PATH
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
OUT="$HERE/out/$STAMP"
mkdir -p "$OUT/logs"
RESULTS="$OUT/results.tsv"
: > "$RESULTS"
CLONE="$OUT/workbench"

note() { # note <status> <demo> <run> <harness> <what> <detail>
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5" "${6:-}" >> "$RESULTS"
  printf '  %-5s %s%s\n' "$1" "$5" "${6:+ ($6)}"
}
ok_or_fail() { [ "$1" -eq 0 ] && echo PASS || echo FAIL; }
section() { printf '\n\033[1m%s\033[0m\n' "$*"; }

docker_ok() {
  [ -z "$no_docker" ] && docker info > /dev/null 2>&1
}

# --- The clone, as an attendee makes it ----------------------------------------

section "Cloning the workbench, as an attendee would"
if [ -n "$(git -C "$ROOT" status --porcelain)" ]; then
  note WARN - - - "the working tree has uncommitted changes" "the test sees only what is committed"
fi
git clone -q "$ROOT" "$CLONE" || exit 1
git -C "$CLONE" checkout -q "$(git -C "$ROOT" rev-parse HEAD)" 2> /dev/null
git -C "$CLONE" branch -q -f main "$(git -C "$ROOT" rev-parse --verify -q main || git -C "$ROOT" rev-parse HEAD)" 2> /dev/null
note PASS - - - "cloned" "$(git -C "$CLONE" rev-parse --short HEAD)"
cd "$CLONE" || exit 1

# --- docs ----------------------------------------------------------------------------

section "The pages: links, paths and commands"
python3 tests/attendee/check_docs.py . > "$OUT/logs/docs.tsv"
awk -F'\t' -v OFS='\t' '{ print $1, "-", "-", "-", $2, $3 }' "$OUT/logs/docs.tsv" >> "$RESULTS"
awk -F'\t' '{ c[$1]++ } $1 != "PASS" { printf "  %-5s %s (%s)\n", $1, $2, $3 } END { printf "  %d checks: %d passed\n", NR, c["PASS"] }' "$OUT/logs/docs.tsv"

demos_in_scope() {
  for _d in demos/[0-9][0-9]-*/; do
    _n=$(basename "$_d" | cut -c1-2)
    if [ -z "$only" ] || printf ' %s ' "$only" | grep -q " $_n "; then echo "$_n"; fi
  done
}

# expected_mode <demo> <run> <harness>: the mode the run's harness starts in.
expected_mode() {
  (
    _for=$3
    MODE_CLAUDE=default MODE_COPILOT=interactive
    . "$(ls -d demos/"$1"-*/)demo.conf"
    _m=$(awk -v id="$2" '/^run / { split($0, a, "|"); r = a[1]; sub(/^run /, "", r); gsub(/ /, "", r); on = (r == id); next } on && /^mode / { print $2, $3 }' "$(ls -d demos/"$1"-*/)runs.txt")
    if [ -n "$_m" ]; then
      set -- $_m
      MODE_CLAUDE=$1
      MODE_COPILOT=$2
    fi
    case "$_for" in claude) echo "$MODE_CLAUDE" ;; copilot) echo "$MODE_COPILOT" ;; esac
  )
}

is_by_hand() {
  awk -v id="$2" '/^run / { split($0, a, "|"); r = a[1]; sub(/^run /, "", r); gsub(/ /, "", r); on = (r == id); next } on && /^by-hand$/ { f = 1 } END { exit !f }' "$(ls -d demos/"$1"-*/)runs.txt"
}

needs_docker() {
  grep -q '^DEMO_NEEDS=.*docker' "$(ls -d demos/"$1"-*/)demo.conf"
}

# --- An attendee's day: stand-in or live ---------------------------------------------

attendee_day() { # attendee_day test|headless
  drive=$1
  export AHW_WORK="$OUT/ahw-work-$drive"
  export WORLD_HOME="$OUT/world-home"
  mkdir -p "$AHW_WORK"

  section "Before you come: the readiness check"
  if [ -n "$skip_readiness" ]; then
    note SKIP - - - "the readiness check" "--skip-readiness"
  else
    readiness/readiness.sh --json --no-signin > "$OUT/readiness.json" 2> "$OUT/logs/readiness.err"
    python3 - "$OUT/readiness.json" << 'PY' > "$OUT/logs/readiness.txt" 2>&1
import json, sys
d = json.load(open(sys.argv[1]))
for c in d["checks"]:
    print("check", c["status"], c.get("message", "")[:120], sep="\t")
for x in d["demos"]:
    print("demo", x["step"], x["name"], x["track"], sep="\t")
PY
    note "$(ok_or_fail $?)" - - - "the readiness check reports, as JSON" "$(grep -c '^demo' "$OUT/logs/readiness.txt" 2> /dev/null) demos"
  fi

  PATH=$ORIG_PATH
  export PATH
  if [ "$drive" = test ]; then
    PATH="$CLONE/tests/attendee/stand-in:$ORIG_PATH"
    export PATH
    export STANDIN_LOG="$OUT/stand-in.log"
    : > "$STANDIN_LOG"
  fi
  export DEMO_DRIVE=$drive
  export DEMO_TEST_LOG="$RESULTS"

  section "The exercises: a clean copy"
  _c="$HOME/ahw-work/attendee-test"
  rm -rf "$_c"
  exercises/fresh-copy.sh attendee-test > "$OUT/logs/fresh-copy.log" 2>&1 || true
  if [ -d "$_c/.git" ] && [ ! -e "$_c/exercises" ] && [ ! -e "$_c/review" ] && [ ! -e "$_c/demos" ] && [ ! -e "$_c/tests" ] && [ ! -e "$_c/.claude" ]; then
    note PASS - - - "exercises/fresh-copy.sh makes a copy without the workshop's folders"
  else
    note FAIL - - - "exercises/fresh-copy.sh makes a copy without the workshop's folders" "see logs/fresh-copy.log"
  fi
  rm -rf "$_c"

  section "The world: the clinic's database, for steps 2, 10 and 11"
  if docker_ok; then
    for _w in up columns vibe record down; do
      world/world.sh "$_w" > "$OUT/logs/world-$_w.log" 2>&1
      note "$(ok_or_fail $?)" - - - "world/world.sh $_w"
    done
  else
    note SKIP - - - "world/world.sh" "no Docker"
  fi

  section "The demos"
  demos/demo.sh list > "$OUT/logs/demos-list.log" 2>&1
  note "$(ok_or_fail $?)" - - - "demos/demo.sh list"
  for _n in $(demos_in_scope); do
    demos/demo.sh "$_n" show > "$OUT/logs/$_n-show.log" 2>&1
    note "$(ok_or_fail $?)" "$_n" - - "demos/demo.sh $_n show"
    _runs=$(awk -F'|' '/^run / { sub(/^run /, "", $1); gsub(/ /, "", $1); print $1 }' "$(ls -d demos/"$_n"-*/)runs.txt")
    for _h in $harnesses; do
      if needs_docker "$_n" && ! docker_ok; then
        note SKIP "$_n" - "$_h" "the demo" "it needs Docker"
        continue
      fi
      if [ "$drive" = headless ] && grep -q '^DEMO_NEEDS="[^"]*harness' "$(ls -d demos/"$_n"-*/)demo.conf" && ! command -v "$_h" > /dev/null 2>&1; then
        note SKIP "$_n" - "$_h" "the demo" "$_h isn't installed"
        continue
      fi
      for _r in $_runs; do
        if [ "$drive" = headless ] && [ "$_n" = 10 ] && [ "$_r" = 2 ] && [ -z "$throwaway" ]; then
          note SKIP "$_n" "$_r" "$_h" "the run" "it asks nothing: only with --throwaway"
          continue
        fi
        printf '\n  \033[1m%s run %s, %s\033[0m\n' "$_n" "$_r" "$_h"
        _log="$OUT/logs/$_n-$_r-$_h.log"
        _before=$( [ -f "${STANDIN_LOG:-/dev/null}" ] && wc -l < "$STANDIN_LOG" | tr -d ' ' || echo 0)
        demos/demo.sh "$_n" run "$_r" "$_h" < /dev/null > "$_log" 2>&1
        _rc=$?
        grep -E '^  (PASS|FAIL|WARN|SKIP)  ' "$_log" | sed 's/^/  /'
        note "$(ok_or_fail $_rc)" "$_n" "$_r" "$_h" "demos/demo.sh $_n run $_r $_h" "${_rc#0}"
        if [ "$drive" = test ] && ! is_by_hand "$_n" "$_r"; then
          _line=$(sed -n "$((_before + 1)),\$p" "$STANDIN_LOG" | grep "^$_h	" | tail -1)
          _mode=$(expected_mode "$_n" "$_r" "$_h")
          case "$_h" in claude) _flag=--permission-mode ;; copilot) _flag=--mode ;; esac
          if [ -z "$_line" ]; then
            note FAIL "$_n" "$_r" "$_h" "the harness was started" "the stand-in never ran"
          elif printf '%s\n' "$_line" | tr '\t' '\n' | grep -A1 -x -- "$_flag" | tail -1 | grep -qx -- "$_mode"; then
            note PASS "$_n" "$_r" "$_h" "the harness started in $_mode mode, as recorded"
          else
            note FAIL "$_n" "$_r" "$_h" "the harness started in $_mode mode, as recorded" "$(printf '%s' "$_line" | tr '\t' ' ' | cut -c1-200)"
          fi
        fi
      done
      _last=$(printf '%s\n' $_runs | tail -1)
      demos/demo.sh "$_n" compare "$_last" "$_h" > "$OUT/logs/$_n-compare-$_h.log" 2>&1
      note "$(ok_or_fail $?)" "$_n" - "$_h" "demos/demo.sh $_n compare $_last $_h"
      grep -q "not run yet" "$OUT/logs/$_n-compare-$_h.log" && note FAIL "$_n" - "$_h" "the last run was kept, to compare"
    done
    # Keep the copies of a live day, to read; a stand-in day's go.
    if [ "$drive" = test ]; then
      printf 'y\n' | demos/demo.sh "$_n" reset > "$OUT/logs/$_n-reset.log" 2>&1
      note "$(ok_or_fail $?)" "$_n" - - "demos/demo.sh $_n reset"
    fi
  done
  sh demos/18-vibe-one/substrate.sh down > /dev/null 2>&1
  unset DEMO_DRIVE DEMO_TEST_LOG STANDIN_LOG
  PATH=$ORIG_PATH
  export PATH
}

# --- persona -----------------------------------------------------------------------

persona() {
  for _h in $harnesses; do
    section "An attendee's reading, in $_h"
    command -v "$_h" > /dev/null 2>&1 || { note SKIP - - "$_h" "the persona" "$_h isn't installed"; continue; }
    _dir="$OUT/persona-$_h"
    git clone -q "$CLONE" "$_dir"
    _prompt=$(cat "$CLONE/tests/attendee/persona.txt")
    _real=$(PATH=$ORIG_PATH command -v "$_h")
    _token=""
    [ "$_h" = copilot ] && _token=${COPILOT_GITHUB_TOKEN:-$(PATH=$ORIG_PATH gh auth token 2> /dev/null)}
    (
      cd "$_dir" || exit 1
      export AHW_WORK="$OUT/persona-$_h-work"
      # Anything the reader starts gets stand-ins, never a second agent.
      export PATH="$CLONE/tests/attendee/stand-in:$ORIG_PATH" DEMO_DRIVE=test
      case "$_h" in
        claude)
          "$_real" -p "$_prompt" --permission-mode dontAsk \
            --allowedTools "Read Glob Grep Bash(readiness/readiness.sh:*) Bash(demos/demo.sh:*) Bash(exercises/fresh-copy.sh:*) Bash(ls:*) Bash(cat:*) Bash(head:*) Bash(git status)" \
            --disallowedTools "Edit Write WebFetch WebSearch Bash(docker:*) Bash(world/world.sh:*) Bash(claude:*) Bash(copilot:*)"
          ;;
        copilot)
          export COPILOT_HOME="$OUT/persona-copilot-home"
          mkdir -p "$COPILOT_HOME"
          printf '{\n  "trustedFolders": ["%s"]\n}\n' "$_dir" > "$COPILOT_HOME/config.json"
          printf '{ "banner": "never", "customAgents": { "defaultLocalOnly": true }, "permissions": { "disableBypassPermissionsMode": true } }\n' > "$COPILOT_HOME/settings.json"
          COPILOT_GITHUB_TOKEN=$_token
          export COPILOT_GITHUB_TOKEN
          "$_real" -p "$_prompt" -s --no-ask-user \
            --allow-tool 'shell(readiness/readiness.sh:*)' --allow-tool 'shell(demos/demo.sh:*)' \
            --allow-tool 'shell(exercises/fresh-copy.sh:*)' --allow-tool 'shell(ls:*)' --allow-tool 'shell(cat:*)' \
            --allow-tool 'shell(head:*)' --allow-tool 'shell(git status)' \
            --deny-tool 'shell(docker:*)' --deny-tool 'shell(world/world.sh:*)' --deny-tool write
          ;;
      esac
    ) > "$OUT/persona-$_h.md" 2> "$OUT/logs/persona-$_h.err"
    if [ -s "$OUT/persona-$_h.md" ] && grep -q '^## Blockers' "$OUT/persona-$_h.md"; then
      _b=$(awk '/^## Blockers/ { on = 1; next } /^## / { on = 0 } on && /^[-*0-9]/ { n++ } END { print n + 0 }' "$OUT/persona-$_h.md")
      if [ "$_b" -gt 0 ]; then
        note WARN - - "$_h" "an attendee's reading" "$_b blockers: read persona-$_h.md"
      else
        note PASS - - "$_h" "an attendee's reading" "no blockers: persona-$_h.md"
      fi
    else
      note FAIL - - "$_h" "an attendee's reading" "no report: see logs/persona-$_h.err"
    fi
  done
}

# --- Spending: say what, and ask ------------------------------------------------------

confirm_spend() {
  _agent_runs=0
  for _n in $(demos_in_scope); do
    _agent_runs=$((_agent_runs + $(grep -c '^type ' "$(ls -d demos/"$_n"-*/)runs.txt")))
  done
  _hn=$(printf '%s\n' $harnesses | wc -l | tr -d ' ')
  printf '\nThis sends about %s prompts to each of %s harness(es), each in a real session,\n' "$_agent_runs" "$_hn"
  printf 'plus the factory'"'"'s run in "Three tasks, three modes" (several agents), and, with\n'
  printf 'the persona level, one long reading each. It uses your plans'"'"' tokens, as an\n'
  printf 'attendee'"'"'s day would.\n'
  [ -n "$yes" ] && return 0
  printf 'Go on? [y/N] '
  read -r _a
  case "$_a" in y | Y) return 0 ;; *) echo "Nothing spent."; exit 0 ;; esac
}

case "$level" in
  docs) ;;
  stand-in) attendee_day test ;;
  live) confirm_spend; attendee_day headless ;;
  persona) confirm_spend; persona ;;
  all) confirm_spend; attendee_day test; attendee_day headless; persona ;;
esac

# --- The report ----------------------------------------------------------------------------

python3 - "$RESULTS" "$OUT/report.md" "$level" "$STAMP" "$(git -C "$CLONE" rev-parse --short HEAD)" << 'PY'
import sys, collections
rows = [l.rstrip("\n").split("\t") for l in open(sys.argv[1], encoding="utf-8") if l.strip()]
count = collections.Counter(r[0] for r in rows)
out = [f"# An attendee's day, as a test", "",
       f"Level `{sys.argv[3]}`, at {sys.argv[4]}, on commit `{sys.argv[5]}`.", "",
       "| Passed | Warnings | Failed | Skipped |", "|---|---|---|---|",
       f"| {count['PASS']} | {count['WARN']} | {count['FAIL']} | {count['SKIP']} |", ""]
for status, title in (("FAIL", "Failed: an attendee would hit these"), ("WARN", "Warnings: read these"), ("SKIP", "Skipped")):
    sel = [r for r in rows if r[0] == status]
    if not sel:
        continue
    out += [f"## {title}", "", "| Demo | Run | Harness | What | Detail |", "|---|---|---|---|---|"]
    for r in sel:
        r = (r + [""] * 6)[:6]
        out.append("| " + " | ".join(x.replace("|", "\\|") for x in r[1:]) + " |")
    out.append("")
out += ["Every run's log is in `logs/`; its change in `ahw-work-*/demo-*-runs/`; a persona's report in `persona-*.md`."]
open(sys.argv[2], "w").write("\n".join(out) + "\n")
PY
section "Done"
awk -F'\t' '{ c[$1]++ } END { printf "  %d passed, %d warnings, %d failed, %d skipped\n", c["PASS"], c["WARN"], c["FAIL"], c["SKIP"] }' "$RESULTS"
printf '  Report: %s\n' "$OUT/report.md"
! grep -q '^FAIL' "$RESULTS"
