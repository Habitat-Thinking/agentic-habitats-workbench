# lib.sh: what demo.sh needs, kept apart so each demo's own hooks.sh can
# use it too.
#
# A demo is a folder, demos/<NN>-<slug>/, holding:
#
#   README.md   the page you read: what it shows, how to run it, what to watch
#   demo.conf   its name, what it needs, and how the harness starts
#   runs.txt    its runs, in order: each run's card, and what to type
#   files/      files the copy starts with (files/start/, after any
#               DEMO_SHARED folders from demos/_shared/), or that a run
#               adds (files/<label>/), exactly as the recording had them
#   hooks.sh    optional: what must be up before a run (a database, a
#               service), and what to look at after it
#
# runs.txt, one directive per line ('#' starts a comment):
#
#   run <id> | <card>       a new run, and the card it was recorded under
#   type <text>             a prompt, to type exactly, in order
#   add <label>             before the run: copy files/<label>/ into the
#                           copy and commit it (a skill, a rule, hooks);
#                           files/<label>-claude/ or -copilot/ if the
#                           harnesses differ
#   apply <run>             before the run: put that run's kept change
#                           into the copy, uncommitted
#   mode <claude> <copilot> this run's permission modes, if not demo.conf's
#   rules none              this run starts with no tool rules
#   say <text>              an instruction for you, printed with the card
#   shell <command>         a command for you to type yourself, outside
#                           the harness, in the copy
#   shell-claude <command>  the same, for one harness only (or -copilot)
#   shell-fails <command>   a command whose refusal is the point: it exits
#                           with an error, and a test expects it to
#   shell-manual <command>  a command for you alone: a test never runs it
#                           (it opens a browser, or waits for you)
#   agent <command>         a command that starts an agent (or reads what
#                           one left); agent-claude, agent-copilot for one
#                           harness. Tests run it only when allowed to spend
#   by-hand                 this run has no agent: you get a shell in the
#                           copy instead, and the change is kept the same way
#
# And for tests only (tests/attendee/), never printed:
#
#   drive-claude <rules>    the rules a headless run uses in place of the
#                           person's answers (or drive-copilot), for a run
#                           whose harness asks before everything
#   test-shell <command>    what a test does in place of the person: write
#                           the card's decision, undo with git
#   expect change           the run changes the copy (or: expect no-change)
#   expect grep <regex> <file>  the copy's file holds a line that matches
#                           (no spaces in the regex: use . for one)
#   expect no-change-to <path>  the run changed nothing under the path
#   expect-live <...>       the same, only when the real harness ran
#
# DEMO_DRIVE decides how a run is driven: unset, by a person; "test", by
# tests/attendee/ with stand-in harnesses (no prompts, no tokens);
# "headless", by tests/attendee/ with the real harnesses, each prompt sent
# with -p, in one session. DEMO_TEST_LOG, if set, is where a test's
# results go, one line each.
#
# The copy and your runs live under $AHW_WORK (~/ahw-work by default),
# outside this repository, so the agent never sees the workshop's files.

AHW_WORK=${AHW_WORK:-$HOME/ahw-work}
export AHW_WORK
REPO_ROOT=$(git -C "$DEMOS_DIR" rev-parse --show-toplevel 2> /dev/null) || {
  echo "demo: run this from a git clone of the workbench" >&2
  exit 1
}

die() {
  echo "demo: $*" >&2
  exit 1
}

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
dim() { printf '\033[2m%s\033[0m\n' "$*"; }

# --- Finding a demo -------------------------------------------------------

load_demo() {
  case "$1" in
    */* | .*) die "no demo called '$1' (try: demos/demo.sh list)" ;;
  esac
  DEMO_FOLDER=""
  for _d in "$DEMOS_DIR"/[0-9][0-9]-*/; do
    _n=$(basename "$_d")
    case "$_n" in
      "$1" | "$1"-*) DEMO_FOLDER=${_d%/} ;;
    esac
  done
  [ -n "$DEMO_FOLDER" ] || die "no demo called '$1' (try: demos/demo.sh list)"
  DEMO_NAME=$(basename "$DEMO_FOLDER")
  DEMO_ID=${DEMO_NAME%%-*}
  DEMO_SLUG=${DEMO_NAME#*-}
  # Defaults, then the demo's own.
  DEMO_TITLE=$DEMO_SLUG
  DEMO_STEP=""
  DEMO_NEEDS="harness"
  DEMO_REVIEW=""
  MODE_CLAUDE=default
  MODE_COPILOT=interactive
  CLAUDE_ALLOW=""
  CLAUDE_DENY=""
  COPILOT_ALLOW=""
  CLAUDE_ARGS=""
  COPILOT_SETTINGS=""
  DEMO_SHARED=""
  . "$DEMO_FOLDER/demo.conf"
  WORK_DIR="$AHW_WORK/demo-$DEMO_SLUG"
  RUNS_DIR="$AHW_WORK/demo-$DEMO_SLUG-runs"
  RUNS_FILE="$DEMO_FOLDER/runs.txt"
  [ -f "$DEMO_FOLDER/hooks.sh" ] && . "$DEMO_FOLDER/hooks.sh"
  return 0
}

list_demos() {
  bold "The day's demos, to run yourself"
  printf '\n'
  for _d in "$DEMOS_DIR"/[0-9][0-9]-*/; do
    (
      load_demo "$(basename "$_d")"
      printf '  \033[1m%s\033[0m  %-30s step %-3s needs: %s\n' "$DEMO_ID" "$DEMO_TITLE" "$DEMO_STEP" "$DEMO_NEEDS"
    )
  done
  printf '\nThen: demos/demo.sh <demo> show\n'
}

# --- Reading runs.txt -----------------------------------------------------

# run_ids: every run's id, in order.
run_ids() {
  awk -F'|' '/^run / { sub(/^run /, "", $1); gsub(/ /, "", $1); print $1 }' "$RUNS_FILE"
}

# run_lines <id>: the directives of one run, without its 'run' line.
run_lines() {
  awk -v id="$1" '
    /^[ \t]*#/ || /^[ \t]*$/ { next }
    /^run / { split($0, a, "|"); r = a[1]; sub(/^run /, "", r); gsub(/ /, "", r); on = (r == id); next }
    on { print }
  ' "$RUNS_FILE"
}

# run_card <id>: the card a run was recorded under.
run_card_of() {
  awk -F'|' -v id="$1" '/^run / { r = $1; sub(/^run /, "", r); gsub(/ /, "", r); if (r == id) { sub(/^ /, "", $2); print $2 } }' "$RUNS_FILE"
}

show_demo() {
  bold "$DEMO_ID · $DEMO_TITLE"
  [ -n "$DEMO_STEP" ] && printf 'Step %s of the day · needs: %s\n' "$DEMO_STEP" "$DEMO_NEEDS"
  printf 'Read first: demos/%s/README.md\n\n' "$DEMO_NAME"
  for _r in $(run_ids); do
    printf '\033[1mRun %s\033[0m · %s\n' "$_r" "$(run_card_of "$_r")"
    run_lines "$_r" | while IFS= read -r _l; do
      case "$_l" in
        type\ *) printf '    type:  %s\n' "${_l#type }" ;;
        say\ *) printf '    note:  %s\n' "${_l#say }" ;;
        shell\ *) printf '    shell: %s\n' "${_l#shell }" ;;
        shell-fails\ *) printf '    shell: %s\n' "${_l#shell-fails }" ;;
        shell-manual\ *) printf '    shell: %s\n' "${_l#shell-manual }" ;;
        shell-claude\ * | agent-claude\ *) printf '    shell (Claude Code): %s\n' "${_l#* }" ;;
        shell-copilot\ * | agent-copilot\ *) printf '    shell (Copilot CLI): %s\n' "${_l#* }" ;;
        agent\ *) printf '    shell: %s\n' "${_l#agent }" ;;
        add\ *) printf '    first: adds %s\n' "${_l#add }" ;;
        apply\ *) printf "    first: puts run %s's change in, uncommitted\n" "${_l#apply }" ;;
        by-hand) printf '    no agent: by hand, in a shell\n' ;;
      esac
    done
    printf '    then:  demos/demo.sh %s run %s claude|copilot\n\n' "$DEMO_ID" "$_r"
  done
}

# --- The copy -------------------------------------------------------------

# make_copy: the application as it is on main, without the workshop's
# own folders, plus files/start/, in one commit tagged start.
make_copy() {
  [ -d "$WORK_DIR/.git" ] && return 0
  [ -e "$WORK_DIR" ] && die "$WORK_DIR exists but isn't a copy: remove it first"
  _ref=main
  git -C "$REPO_ROOT" rev-parse -q --verify "$_ref^{commit}" > /dev/null || _ref=origin/main
  mkdir -p "$WORK_DIR" || exit 1
  git -C "$REPO_ROOT" archive "$_ref" | tar -x -C "$WORK_DIR" || die "couldn't export $_ref"
  rm -rf "$WORK_DIR/exercises" "$WORK_DIR/review" "$WORK_DIR/world" "$WORK_DIR/readiness" \
    "$WORK_DIR/demos" "$WORK_DIR/tests" "$WORK_DIR/.claude" "$WORK_DIR/docs" "$WORK_DIR/WORKSHOP.md" "$WORK_DIR/NOTICE"
  sed '1,/^# Spring PetClinic/{/^# Spring PetClinic/!d;}' "$WORK_DIR/README.md" > "$WORK_DIR/README.md.tmp" &&
    mv "$WORK_DIR/README.md.tmp" "$WORK_DIR/README.md"
  for _s in $DEMO_SHARED; do
    cp -R "$DEMOS_DIR/_shared/$_s/." "$WORK_DIR/" || die "couldn't add _shared/$_s"
  done
  [ -d "$DEMO_FOLDER/files/start" ] && cp -R "$DEMO_FOLDER/files/start/." "$WORK_DIR/"
  (
    cd "$WORK_DIR" || exit 1
    git init -q -b main 2> /dev/null || git init -q
    git add -A
    git_quiet commit -q -m Start
    git tag start
  ) || die "couldn't make the copy"
  printf 'The copy: %s\n' "$WORK_DIR"
}

git_quiet() {
  git -c user.name=Workshop -c user.email=workshop@example.invalid -c commit.gpgsign=false "$@"
}

# reset_copy: back to the start commit, as if the run were the first.
reset_copy() {
  git -C "$WORK_DIR" reset -q --hard start
  git -C "$WORK_DIR" clean -q -fd
}

reset_demo() {
  printf 'This removes %s and %s.\n' "$WORK_DIR" "$RUNS_DIR"
  printf 'Go on? [y/N] '
  read -r _a
  case "$_a" in y | Y) ;; *) echo "Nothing removed."; return 0 ;; esac
  command -v demo_reset > /dev/null 2>&1 && demo_reset
  rm -rf "$WORK_DIR" "$RUNS_DIR"
  echo "Removed."
}

# --- A run ----------------------------------------------------------------

run_demo() {
  _run=$1
  _harness=$2
  case "$_harness" in claude | copilot) ;; *) die "the harness is claude or copilot, not '$_harness'" ;; esac
  run_ids | grep -qx "$_run" || die "demo $DEMO_ID has no run '$_run' (runs: $(run_ids | tr '\n' ' '))"
  needs_check "$_harness"
  make_copy
  mkdir -p "$RUNS_DIR"
  reset_copy

  _mode_claude=$MODE_CLAUDE
  _mode_copilot=$MODE_COPILOT
  _claude_allow=$CLAUDE_ALLOW
  _claude_deny=$CLAUDE_DENY
  _copilot_allow=$COPILOT_ALLOW
  _by_hand=""
  _lines=$(run_lines "$_run")

  # What the run needs in the copy, before anything else.
  printf '%s\n' "$_lines" | while IFS= read -r _l; do
    case "$_l" in
      add\ *)
        _label=${_l#add }
        _src="$DEMO_FOLDER/files/$_label-$_harness"
        [ -d "$_src" ] || _src="$DEMO_FOLDER/files/$_label"
        [ -d "$_src" ] || die "no files/$_label in $DEMO_NAME"
        cp -R "$_src/." "$WORK_DIR/"
        git -C "$WORK_DIR" add -A
        git_quiet -C "$WORK_DIR" commit -q -m "Add $_label"
        ;;
      apply\ *)
        _from="$RUNS_DIR/${_l#apply }-$_harness.diff"
        [ -s "$_from" ] || die "run ${_l#apply } in $_harness first: this run starts from its change"
        git -C "$WORK_DIR" apply --whitespace=nowarn "$_from" || die "run ${_l#apply }'s change didn't apply"
        ;;
    esac
  done || exit 1
  while IFS= read -r _l; do
    case "$_l" in
      mode\ *)
        set -- ${_l#mode }
        _mode_claude=$1
        _mode_copilot=$2
        ;;
      "rules none") _claude_allow="" _claude_deny="" _copilot_allow="" ;;
      by-hand) _by_hand=1 ;;
    esac
  done << EOF
$_lines
EOF

  command -v demo_before_run > /dev/null 2>&1 && { demo_before_run "$_run" "$_harness" || exit 1; }

  # The base: everything the run starts from, committed or not, so the
  # kept change is the run's alone.
  git -C "$WORK_DIR" add -A
  _base=$(git_quiet -C "$WORK_DIR" commit-tree "$(git -C "$WORK_DIR" write-tree)" -p HEAD -m "run $_run starts here")
  git -C "$WORK_DIR" reset -q

  print_card "$_run" "$_lines" "$_harness" "$_mode_claude" "$_mode_copilot"
  DEMO_RUN_ID=$_run
  DEMO_RUN_HARNESS=$_harness

  case "${DEMO_DRIVE:-}" in
    "")
      if [ -n "$_by_hand" ]; then
        printf '\033[1mA shell in the copy.\033[0m Type the commands above, then exit (Ctrl-D) to keep the change.\n\n'
        (cd "$WORK_DIR" && PS1="$DEMO_SLUG \$ " ${SHELL:-/bin/sh} -i)
      else
        printf 'Press Enter to start %s in the copy, or Ctrl-C to stop. ' "$(harness_name "$_harness")"
        read -r _a
        start_harness "$_harness" "$_mode_claude" "$_mode_copilot" "$_claude_allow" "$_claude_deny" "$_copilot_allow"
      fi
      ;;
    test | headless)
      # The commands the person types in the copy: before the harness, or
      # instead of it.
      run_card_commands "$_lines" "$_harness"
      [ -n "$_by_hand" ] && run_test_shell "$_lines"
      if [ -z "$_by_hand" ]; then
        if [ "$DEMO_DRIVE" = headless ]; then
          drive_headless "$_lines" "$_harness" "$_mode_claude" "$_mode_copilot" "$_claude_allow" "$_claude_deny" "$_copilot_allow"
        else
          start_harness "$_harness" "$_mode_claude" "$_mode_copilot" "$_claude_allow" "$_claude_deny" "$_copilot_allow" < /dev/null
          test_note $? "the harness started and exited" ""
        fi
      fi
      ;;
    *) die "DEMO_DRIVE is test or headless, not '$DEMO_DRIVE'" ;;
  esac

  keep_run "$_run" "$_harness" "$_base"
  command -v demo_after_run > /dev/null 2>&1 && demo_after_run "$_run" "$_harness"
  if [ -n "${DEMO_DRIVE:-}" ]; then
    [ -z "$_by_hand" ] && run_test_shell "$_lines"
    check_expectations "$_lines" "$_harness" "$_by_hand"
  fi
  _next=$(run_ids | awk -v id="$_run" 'f { print; exit } $0 == id { f = 1 }')
  printf '\n'
  if [ -n "$_next" ]; then
    printf 'Next: demos/demo.sh %s run %s %s\n' "$DEMO_ID" "$_next" "$_harness"
  else
    printf 'That was the last run. Compare with the take: demos/demo.sh %s compare %s %s\n' "$DEMO_ID" "$_run" "$_harness"
  fi
}

print_card() {
  printf '\033[2J\033[H\n'
  printf '    \033[1m%s · %s\033[0m\n\n' "$DEMO_TITLE" "$(run_card_of "$1")"
  printf '%s\n' "$2" | while IFS= read -r _l; do
    case "$_l" in
      say\ *) printf '    %s\n\n' "${_l#say }" ;;
    esac
  done
  _t=$(printf '%s\n' "$2" | grep -c '^type ')
  if [ "$_t" -gt 0 ]; then
    if [ "$_t" -eq 1 ]; then
      printf '    Type this, exactly, then wait for the agent to say it is done:\n\n'
    else
      printf '    Type these, exactly, in order, each after the agent says it is done:\n\n'
    fi
    printf '%s\n' "$2" | sed -n 's/^type //p' | while IFS= read -r _p; do
      printf '      \033[36m%s\033[0m\n\n' "$_p"
    done
    printf '    Then exit the harness (/exit). Don'"'"'t type anything else.\n\n'
  fi
  _cmds=$(card_commands "$2" "$3" print)
  if [ -n "$_cmds" ]; then
    printf '    In the copy, yourself:\n\n'
    printf '%s\n' "$_cmds" | while IFS='	' read -r _k _c; do
      printf '      \033[33m$ %s\033[0m\n' "$_c"
    done
    printf '\n'
  fi
  case "$3" in
    claude) _m=$4 ;;
    copilot) _m=$5 ;;
  esac
  dim "    In $WORK_DIR, as recorded: $(harness_name "$3"), permission mode $_m."
  printf '\n'
}

# card_commands <lines> <harness> print|test|headless: the commands a
# run's card gives the person, for this harness, one a line, as
# "kind<TAB>command", with {demo} and {repo} filled in. "print" gives
# every one the card shows; "test" leaves out what a test mustn't run
# (agents, and commands for a person alone); "headless" adds the agents.
card_commands() {
  printf '%s\n' "$1" | awk -v h="$2" -v want="$3" '
    {
      kind = $1; cmd = $0; sub(/^[^ ]+ /, "", cmd)
      if (kind == "shell-" h) kind = "shell"
      else if (kind == "agent-" h) kind = "agent"
      else if (kind ~ /^(shell|agent)-(claude|copilot)$/) next
      if (kind != "shell" && kind != "shell-fails" && kind != "shell-manual" && kind != "agent") next
      if (want == "test" && (kind == "agent" || kind == "shell-manual")) next
      if (want == "headless" && kind == "shell-manual") next
      print kind "\t" cmd
    }' | sed "s|{demo}|$DEMO_FOLDER|g; s|{repo}|$REPO_ROOT|g"
}

# test_note <status> <check> <detail>: one result, for tests/attendee/.
# A status of 0 is a pass; WARN and SKIP are as named; anything else fails.
test_note() {
  case "$1" in
    0 | PASS) _st=PASS ;;
    WARN | SKIP) _st=$1 ;;
    *) _st=FAIL ;;
  esac
  printf '  %s  %s%s\n' "$_st" "$2" "${3:+ ($3)}"
  [ -n "${DEMO_TEST_LOG:-}" ] &&
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$_st" "$DEMO_ID" "${DEMO_RUN_ID:-}" "${DEMO_RUN_HARNESS:-}" "$2" "$3" >> "$DEMO_TEST_LOG"
  return 0
}

# run_card_commands <lines> <harness>: in a test, type the card's
# commands, in the copy, in order, as the person would.
run_card_commands() {
  card_commands "$1" "$2" "$DEMO_DRIVE" | while IFS='	' read -r _k _c; do
    printf '%s $ %s\n' "$DEMO_SLUG" "$_c"
    (cd "$WORK_DIR" && sh -c "$_c") > "$RUNS_DIR/last-command.txt" 2>&1
    _rc=$?
    sed 's/^/    /' "$RUNS_DIR/last-command.txt" | tail -n 15
    case "$_k" in
      shell-fails) [ "$_rc" -ne 0 ] && test_note 0 "refused, as the card says: $_c" "" || test_note 1 "refused, as the card says: $_c" "it exited 0" ;;
      *) test_note "$_rc" "ran: $_c" "${_rc#0}" ;;
    esac
  done
}

# run_test_shell <lines>: what a test does in place of the person.
run_test_shell() {
  printf '%s\n' "$1" | sed -n 's/^test-shell //p' | sed "s|{demo}|$DEMO_FOLDER|g; s|{repo}|$REPO_ROOT|g" | while IFS= read -r _c; do
    (cd "$WORK_DIR" && sh -c "$_c") > "$RUNS_DIR/last-command.txt" 2>&1
    _rc=$?
    sed 's/^/    /' "$RUNS_DIR/last-command.txt" | tail -n 15
    test_note "$_rc" "in place of the person: $_c" ""
  done
}

# check_expectations <lines> <harness> <by-hand>: the run's expect lines.
# With a stand-in harness, only a by-hand run's expectations are tested
# (the stand-in's change says nothing about the demo). With a real one, a
# miss is a warning: a model's run may differ, and that's the point.
check_expectations() {
  _kept="$RUNS_DIR/$DEMO_RUN_ID-$2.diff"
  printf '%s\n' "$1" | awk -v d="$DEMO_DRIVE" '/^expect / { sub(/^expect /, ""); print } d == "headless" && /^expect-live / { sub(/^expect-live /, ""); print }' | while IFS= read -r _e; do
    if [ -z "$3" ] && [ "$DEMO_DRIVE" = test ]; then
      continue
    fi
    _miss=1
    [ -z "$3" ] && _miss=WARN
    case "$_e" in
      change) [ -s "$_kept" ] && test_note 0 "expect: a change" "" || test_note "$_miss" "expect: a change" "the run changed nothing" ;;
      no-change) [ -s "$_kept" ] && test_note "$_miss" "expect: no change" "the run changed the copy" || test_note 0 "expect: no change" "" ;;
      no-change-to\ *)
        _path=${_e#no-change-to }
        if grep -q "^diff --git a/$_path" "$_kept" 2> /dev/null; then test_note "$_miss" "expect: nothing changed under $_path" "it changed"; else test_note 0 "expect: nothing changed under $_path" ""; fi
        ;;
      grep\ *)
        set -- ${_e#grep }
        _re=$1
        _file=$2
        grep -Eq -- "$_re" "$WORK_DIR/$_file" 2> /dev/null && test_note 0 "expect: $_file matches $_re" "" || test_note "$_miss" "expect: $_file matches $_re" "no line matches"
        ;;
      *) test_note 1 "expect: $_e" "unknown expectation" ;;
    esac
  done
}

# drive_headless <lines> <harness> <claude mode> <copilot mode> <claude
# allow> <claude deny> <copilot allow>: the run, with the real harness,
# each prompt sent with -p, every prompt after the first continuing the
# same session. A harness that would ask the person asks no one here, so
# a run whose mode asks before everything uses its drive- rules instead:
# the person's answers, written down.
drive_headless() {
  _dc=$(printf '%s\n' "$1" | sed -n 's/^drive-claude //p')
  _dp=$(printf '%s\n' "$1" | sed -n 's/^drive-copilot //p')
  _i=0
  printf '%s\n' "$1" | sed -n 's/^type //p' > "$RUNS_DIR/prompts.txt"
  _n=$(wc -l < "$RUNS_DIR/prompts.txt" | tr -d ' ')
  while [ "$_i" -lt "$_n" ]; do
    _i=$((_i + 1))
    _p=$(sed -n "${_i}p" "$RUNS_DIR/prompts.txt")
    _out="$RUNS_DIR/$DEMO_RUN_ID-$2.headless-$_i.txt"
    printf '%s · prompt %s of %s: %s\n' "$(harness_name "$2")" "$_i" "$_n" "$_p"
    (
      cd "$WORK_DIR" || exit 1
      case "$2" in
        claude)
          _allow=$5
          [ -n "$_dc" ] && _allow=$_dc
          _allow=$(printf '%s' "$_allow" | sed "s|{work}|$WORK_DIR|g")
          _deny=$(printf '%s' "$6" | sed "s|{work}|$WORK_DIR|g")
          _mode=$3
          [ "$_mode" = manual ] && _mode=dontAsk
          set -- -p "$_p" --permission-mode "$_mode"
          [ "$_i" -gt 1 ] && set -- "$@" --continue
          [ -n "$_allow" ] && set -- "$@" --allowedTools "$_allow"
          [ -n "$_deny" ] && set -- "$@" --disallowedTools "$_deny"
          [ -n "${DEMO_MODEL_CLAUDE:-}" ] && set -- "$@" --model "$DEMO_MODEL_CLAUDE"
          if [ -n "$CLAUDE_ARGS" ]; then
            # shellcheck disable=SC2046
            set -- "$@" $(printf '%s' "$CLAUDE_ARGS" | sed "s|{demo}|$DEMO_FOLDER|g; s|{work}|$WORK_DIR|g")
          fi
          if [ -n "${DEMO_CLEAN:-}" ]; then
            CLAUDE_CONFIG_DIR="$AHW_WORK/.claude-clean"
            export CLAUDE_CONFIG_DIR
          fi
          timeout_run claude "$@"
          ;;
        copilot)
          _rules=$7
          [ -n "$_dp" ] && _rules=$_dp
          _mode=$4
          [ "$_mode" = interactive ] && _mode=autopilot
          [ "$_i" -eq 1 ] && { copilot_home "$_mode" || exit 1; }
          COPILOT_HOME="$AHW_WORK/.copilot-$DEMO_SLUG"
          export COPILOT_HOME
          if [ -z "${COPILOT_GITHUB_TOKEN:-}" ]; then
            COPILOT_GITHUB_TOKEN=$(gh auth token 2> /dev/null)
            export COPILOT_GITHUB_TOKEN
          fi
          set -- -p "$_p" --mode "$_mode" --no-ask-user
          [ "$_i" -gt 1 ] && set -- "$@" --continue
          for _rule in $_rules; do
            set -- "$@" --allow-tool "$(printf '%s' "$_rule" | sed "s|{work}|$WORK_DIR|g")"
          done
          [ -n "${DEMO_MODEL_COPILOT:-}" ] && set -- "$@" --model "$DEMO_MODEL_COPILOT"
          timeout_run copilot "$@"
          ;;
      esac
    ) > "$_out" 2>&1
    _rc=$?
    tail -n 12 "$_out" | sed 's/^/    /'
    test_note "$_rc" "prompt $_i of $_n answered" "${_rc#0}"
  done
}

# timeout_run <command...>: run it, stopping it after DEMO_TIMEOUT seconds
# (20 minutes by default), whatever the platform has for timeouts.
timeout_run() {
  "$@" &
  _pid=$!
  _limit=${DEMO_TIMEOUT:-1200}
  _t=0
  while kill -0 "$_pid" 2> /dev/null; do
    sleep 2
    _t=$((_t + 2))
    if [ "$_t" -ge "$_limit" ]; then
      kill "$_pid" 2> /dev/null
      sleep 2
      kill -9 "$_pid" 2> /dev/null
      echo "stopped after $_limit s"
      return 124
    fi
  done
  wait "$_pid"
}

harness_name() {
  case "$1" in
    claude) echo "Claude Code" ;;
    copilot) echo "Copilot CLI" ;;
  esac
}

# start_harness <harness> <claude mode> <copilot mode> <claude allow> <claude deny> <copilot allow>
start_harness() {
  (
    cd "$WORK_DIR" || exit 1
    case "$1" in
      claude)
        set -- "$2" "$4" "$5"
        _args="--permission-mode $1"
        [ -n "${DEMO_MODEL_CLAUDE:-}" ] && _args="$_args --model $DEMO_MODEL_CLAUDE"
        [ -n "$CLAUDE_ARGS" ] && _args="$_args $(printf '%s' "$CLAUDE_ARGS" | sed "s|{demo}|$DEMO_FOLDER|g; s|{work}|$WORK_DIR|g")"
        if [ -n "${DEMO_CLEAN:-}" ]; then
          CLAUDE_CONFIG_DIR="$AHW_WORK/.claude-clean"
          export CLAUDE_CONFIG_DIR
          mkdir -p "$CLAUDE_CONFIG_DIR"
        fi
        _allow=$(printf '%s' "$2" | sed "s|{work}|$WORK_DIR|g")
        _deny=$(printf '%s' "$3" | sed "s|{work}|$WORK_DIR|g")
        # shellcheck disable=SC2086
        if [ -n "$_allow" ] && [ -n "$_deny" ]; then
          claude $_args --allowedTools "$_allow" --disallowedTools "$_deny"
        elif [ -n "$_allow" ]; then
          claude $_args --allowedTools "$_allow"
        elif [ -n "$_deny" ]; then
          claude $_args --disallowedTools "$_deny"
        else
          claude $_args
        fi
        ;;
      copilot)
        _mode=$3
        _rules=$6
        set --
        for _rule in $_rules; do
          set -- "$@" --allow-tool "$(printf '%s' "$_rule" | sed "s|{work}|$WORK_DIR|g")"
        done
        [ -n "${DEMO_MODEL_COPILOT:-}" ] && set -- "$@" --model "$DEMO_MODEL_COPILOT"
        if [ -z "${DEMO_OWN_CONFIG:-}" ]; then
          copilot_home "$_mode" || exit 1
        fi
        copilot --mode "$_mode" "$@"
        ;;
    esac
  )
}

# copilot_home <mode>: a fresh configuration for Copilot CLI, for every
# run, as the recording had: a fresh session that has never heard of the
# last one. It trusts the copy, starts in the run's mode without asking
# which permission policy to use (its first offer is Allow All), and
# can't be switched to allow-all at all. A demo's own user settings (its
# sandbox, say: Copilot reads those only from the user's settings) are
# merged in from COPILOT_SETTINGS. The sign-in is the GitHub CLI's.
# DEMO_OWN_CONFIG=1 skips all this and uses your ~/.copilot.
copilot_home() {
  COPILOT_HOME="$AHW_WORK/.copilot-$DEMO_SLUG"
  rm -rf "$COPILOT_HOME"
  mkdir -p "$COPILOT_HOME" || return 1
  export COPILOT_HOME
  printf '{\n  "trustedFolders": ["%s"]\n}\n' "$WORK_DIR" > "$COPILOT_HOME/config.json"
  printf '{\n  "banner": "never",\n  "customAgents": { "defaultLocalOnly": true },\n  "defaultMode": "%s",\n  "defaultPermissionMode": "manual",\n  "permissions": { "disableBypassPermissionsMode": true }\n}\n' "$1" > "$COPILOT_HOME/settings.json"
  if [ -n "$COPILOT_SETTINGS" ]; then
    python3 -c '
import json, sys
def merge(a, b):
    for k, v in b.items():
        a[k] = merge(a[k], v) if isinstance(v, dict) and isinstance(a.get(k), dict) else v
    return a
seed = json.load(open(sys.argv[1]))
json.dump(merge(seed, json.load(open(sys.argv[2]))), open(sys.argv[1], "w"), indent=2)
' "$COPILOT_HOME/settings.json" "$DEMO_FOLDER/$COPILOT_SETTINGS" || die "couldn't add $COPILOT_SETTINGS"
  fi
  if [ -z "${COPILOT_GITHUB_TOKEN:-}" ]; then
    command -v gh > /dev/null 2>&1 || die "Copilot CLI signs in here with the GitHub CLI: install gh and run 'gh auth login' (or set DEMO_OWN_CONFIG=1)"
    COPILOT_GITHUB_TOKEN=$(gh auth token 2> /dev/null) || die "no GitHub CLI sign-in: run 'gh auth login' (or set DEMO_OWN_CONFIG=1)"
    export COPILOT_GITHUB_TOKEN
  fi
}

# keep_run <run> <harness> <base>: the run's change, against where it started.
keep_run() {
  _out="$RUNS_DIR/$1-$2.diff"
  git -C "$WORK_DIR" add -A
  git -C "$WORK_DIR" diff --cached --binary "$3" > "$_out"
  git -C "$WORK_DIR" reset -q
  if [ -s "$_out" ]; then
    printf '\nKept: %s\n' "$_out"
    git apply --stat "$_out" 2> /dev/null | tail -1
  else
    printf '\nThe run changed nothing in the copy.\n'
  fi
}

show_run_diff() {
  _f="$RUNS_DIR/$1-$2.diff"
  [ -f "$_f" ] || die "no run $1 in $2 yet"
  if [ ! -s "$_f" ]; then
    echo "Run $1 in $(harness_name "$2") changed nothing in the copy."
    return 0
  fi
  if [ -t 1 ]; then ${PAGER:-less -R} "$_f"; else cat "$_f"; fi
}

compare_run() {
  _f="$RUNS_DIR/$1-$2.diff"
  bold "Your run $1, in $(harness_name "$2")"
  if [ -f "$_f" ]; then
    printf '  %s\n' "$_f"
    git apply --stat "$_f" 2> /dev/null | sed 's/^/  /'
  else
    printf '  not run yet\n'
  fi
  printf '\n'
  bold "The take behind the episode"
  if [ -n "$DEMO_REVIEW" ] && [ -d "$REPO_ROOT/$DEMO_REVIEW/$2" ]; then
    printf '  %s/%s/README.md says what each file is.\n' "$DEMO_REVIEW" "$2"
    ls "$REPO_ROOT/$DEMO_REVIEW/$2" | sed 's/^/    /'
  else
    printf '  The published episode (demos/%s/README.md links it).\n' "$DEMO_NAME"
  fi
  printf '\nRead your change before the take'"'"'s. Then ask what the README asks.\n'
}

# factory_deps: the two libraries the lights-on factory's scripts need
# (yaml and ajv), installed once under $AHW_WORK and linked into the copy
# as node_modules, which git is told to ignore, so no run's change holds
# them.
factory_deps() {
  _deps="$AHW_WORK/.factory-deps"
  if [ ! -d "$_deps/node_modules/yaml" ] || [ ! -d "$_deps/node_modules/ajv" ]; then
    command -v npm > /dev/null 2>&1 || die "the factory's scripts need Node.js and npm"
    mkdir -p "$_deps"
    printf 'Installing the factory'"'"'s two libraries (yaml, ajv) in %s, once...\n' "$_deps"
    [ -f "$_deps/package.json" ] || printf '{ "private": true }\n' > "$_deps/package.json"
    npm install --prefix "$_deps" --no-fund --no-audit --silent yaml@2.9.1 ajv@8.20.0 || die "couldn't install yaml and ajv"
  fi
  grep -qx 'node_modules' "$WORK_DIR/.git/info/exclude" 2> /dev/null || echo node_modules >> "$WORK_DIR/.git/info/exclude"
  [ -e "$WORK_DIR/node_modules" ] || ln -s "$_deps/node_modules" "$WORK_DIR/node_modules"
}

# --- What a demo needs ----------------------------------------------------

needs_check() {
  _missing=""
  for _n in $DEMO_NEEDS; do
    case "$_n" in
      harness) command -v "$1" > /dev/null 2>&1 || _missing="$_missing $(harness_name "$1")" ;;
      java) command -v java > /dev/null 2>&1 || _missing="$_missing Java" ;;
      docker) docker info > /dev/null 2>&1 || _missing="$_missing Docker (running)" ;;
      node) command -v node > /dev/null 2>&1 || _missing="$_missing Node.js" ;;
      python) command -v python3 > /dev/null 2>&1 || _missing="$_missing Python 3" ;;
      git) command -v git > /dev/null 2>&1 || _missing="$_missing git" ;;
    esac
  done
  [ -z "$_missing" ] || die "this demo needs:$_missing. readiness/readiness.sh says how to get it, or follow the review track in demos/$DEMO_NAME/README.md"
}
