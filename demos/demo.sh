#!/bin/sh
# demo.sh: run the day's demos yourself, the way they were recorded.
#
#   demos/demo.sh list                           every demo, and what it needs
#   demos/demo.sh <demo> show                    its runs, and what to type in each
#   demos/demo.sh <demo> run <run> <harness>     one run, in a fresh session
#   demos/demo.sh <demo> diff <run> <harness>    what your run changed
#   demos/demo.sh <demo> compare <run> <harness> where the take behind the episode is, to compare
#   demos/demo.sh <demo> reset                   remove the demo's copy and your runs
#
# <demo> is its number (01) or its folder (01-fast-change). <harness> is
# claude or copilot.
#
# Why a script at all: a demo is a sequence of fresh sessions, each in
# a clean copy of the application, some with a file added between them
# (a skill, a rule, hooks). Doing that by hand is where re-runs go
# wrong. The script does the plumbing; you do the typing, and the
# watching.
#
# What it does for a run:
#
#   1. Makes the demo's copy, if there isn't one: ~/ahw-work/demo-<slug>,
#      the application as it is on main, without the workshop's own
#      folders, plus the files the demo starts with, in one commit,
#      "Start". Your agent sees only that.
#   2. Puts the copy back to that commit, then adds what this run needs
#      (a skill, a rule, an earlier run's change).
#   3. Prints the run's card and the prompts, to type exactly.
#   4. Starts the harness in the copy, with the demo's permission mode
#      and tool rules, and waits for you to exit it.
#   5. Keeps the run's change: ~/ahw-work/demo-<slug>-runs/<run>-<harness>.diff.
#
# What it deliberately does not do: type for you, answer the harness's
# questions, or run anything of the agent's. Nor does it hide the
# harness's own configuration: your ~/.claude or ~/.copilot travels
# with you, unless you set DEMO_CLEAN=1 (README.md says how).

DEMOS_DIR=$(cd "$(dirname "$0")" && pwd)
. "$DEMOS_DIR/lib.sh"

main() {
  [ $# -ge 1 ] || usage
  case "$1" in
    list) list_demos; return ;;
    -h | --help | help) usage ;;
  esac
  load_demo "$1"
  cmd=${2:-show}
  case "$cmd" in
    show) show_demo ;;
    run)
      [ $# -ge 4 ] || die "Usage: demos/demo.sh $1 run <run> claude|copilot"
      run_demo "$3" "$4"
      ;;
    diff)
      [ $# -ge 4 ] || die "Usage: demos/demo.sh $1 diff <run> claude|copilot"
      show_run_diff "$3" "$4"
      ;;
    compare)
      [ $# -ge 4 ] || die "Usage: demos/demo.sh $1 compare <run> claude|copilot"
      compare_run "$3" "$4"
      ;;
    reset) reset_demo ;;
    *) usage ;;
  esac
}

usage() {
  sed -n '3,11p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

main "$@"
