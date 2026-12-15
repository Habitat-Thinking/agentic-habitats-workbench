#!/bin/sh
# readiness.sh: is this machine ready for the workshop?
#
# Usage: readiness/readiness.sh [--json] [--no-signin | --signin]
#
#   --json       print the results as JSON, for the workshop-readiness skill
#   --no-signin  skip the sign-in check (no prompt is sent to any model)
#   --signin     send the sign-in check without asking (use it only after
#                you, or your agent, have asked the person first)
#
# It checks each tool the day's demos need, one line per check, and then
# prints which track you're on for each demo. It changes nothing on your
# machine: it installs nothing, signs nothing in and edits no settings.
# The build writes to target/, as any build does.
#
# Each check reports ok, missing or warn, with one line saying why and
# what to do. The exit code is 0 whenever every check ran, whatever the
# results.
#
# The one thing that leaves the machine is the sign-in check: one short
# prompt per installed harness, with Sonnet, asking for one word back. It
# asks before sending it. It never reads or prints a token, a
# configuration file or an environment value: each harness is asked
# through its own command line.
#
# POSIX shell, for macOS, Linux and WSL.

ROOT=$(cd "$(dirname "$0")/.." && pwd) || exit 2
cd "$ROOT" || exit 2

JSON=no
SIGNIN=ask
for _arg in "$@"; do
  case "$_arg" in
    --json) JSON=yes ;;
    --no-signin) SIGNIN=no ;;
    --signin) SIGNIN=yes ;;
    -h | --help)
      sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Usage: readiness/readiness.sh [--json] [--no-signin | --signin]" >&2
      exit 2
      ;;
  esac
done

WORK=$(mktemp -d "${TMPDIR:-/tmp}/readiness.XXXXXX") || exit 2
chmod 700 "$WORK"
trap 'rm -rf "$WORK"' EXIT INT TERM
RESULTS="$WORK/results"
: > "$RESULTS"
LOGS="$ROOT/target/readiness"

# --- Reporting ---------------------------------------------------------------

# report <id> <status> <label> <message>: record one check, and print it
# unless the output is JSON.
report() {
  printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" >> "$RESULTS"
  if [ "$JSON" = no ]; then
    printf '%-8s %-22s %s\n' "$2" "$3" "$4"
  fi
}

# status_of <id>: the status a check reported, or nothing.
status_of() {
  awk -F '\t' -v id="$1" '$1 == id { print $2 }' "$RESULTS"
}

json_escape() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/	/ /g'
}

say() {
  [ "$JSON" = no ] && printf '%s\n' "$*"
  return 0
}

# --- Helpers -----------------------------------------------------------------

has() { command -v "$1" > /dev/null 2>&1; }

# with_timeout <seconds> <command...>: run a command, and stop it if it
# runs longer than <seconds>. Returns 124 if it was stopped.
with_timeout() {
  _secs=$1
  shift
  "$@" &
  _pid=$!
  (
    sleep "$_secs"
    kill "$_pid" 2> /dev/null && touch "$WORK/timed-out.$_pid"
  ) > /dev/null 2>&1 &
  _watch=$!
  wait "$_pid"
  _rc=$?
  kill "$_watch" 2> /dev/null
  if [ -f "$WORK/timed-out.$_pid" ]; then
    rm -f "$WORK/timed-out.$_pid"
    return 124
  fi
  return "$_rc"
}

now() { date +%s; }

# json_field <file> <key>: the first string value of "key" in a file of
# JSON lines, without a JSON tool.
json_field() {
  grep -o "\"$2\" *: *\"[^\"]*\"" "$1" 2> /dev/null | head -1 | sed 's/.*: *"\(.*\)"$/\1/'
}

# --- The checks --------------------------------------------------------------

check_git() {
  if ! has git; then
    report git missing "git" "Not installed. Install git: every exercise starts from a git working copy."
    report worktree warn "Working tree" "Not checked without git."
    return
  fi
  report git ok "git" "$(git --version 2> /dev/null)"
  if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    report worktree warn "Working tree" "This folder isn't a git clone. Clone the workbench with git, so you can see and undo what an agent changes."
    return
  fi
  _n=$(git status --porcelain 2> /dev/null | wc -l | tr -d ' ')
  if [ "$_n" -eq 0 ]; then
    report worktree ok "Working tree" "Clean, on $(git rev-parse --abbrev-ref HEAD 2> /dev/null)."
  else
    report worktree warn "Working tree" "$_n file(s) changed or untracked. Commit or stash them before the day: each exercise starts from a clean main."
  fi
}

check_java() {
  if ! has java; then
    report java missing "Java 17+" "Not installed. Install a JDK, 17 or later (for example Eclipse Temurin), to build PetClinic."
    return
  fi
  _v=$(java -version 2>&1)
  _rc=$?
  _ver=$(printf '%s\n' "$_v" | grep -o '"[^"]*"' | head -1 | tr -d '"')
  if [ "$_rc" -ne 0 ] || [ -z "$_ver" ]; then
    report java missing "Java 17+" "The java command is there but no JDK answers. Install a JDK, 17 or later."
    return
  fi
  _major=$(printf '%s' "$_ver" | cut -d. -f1)
  [ "$_major" = 1 ] && _major=$(printf '%s' "$_ver" | cut -d. -f2)
  case "$_major" in
    '' | *[!0-9]*) _major=0 ;;
  esac
  if [ "$_major" -ge 17 ]; then
    report java ok "Java 17+" "Java $_ver."
  else
    report java missing "Java 17+" "Java $_ver is too old. Install a JDK, 17 or later, and put it first on your PATH."
  fi
}

# mvn_step <log> <goals...>: run the Maven wrapper offline, and online if
# offline fails (the first build has to download what it needs). Prints
# "offline" or "online" for the mode that worked.
mvn_step() {
  _log=$1
  shift
  if with_timeout 900 ./mvnw -q -B -o "$@" > "$_log" 2>&1; then
    echo offline
    return 0
  fi
  if with_timeout 900 ./mvnw -q -B "$@" > "$_log" 2>&1; then
    echo online
    return 0
  fi
  return 1
}

check_build() {
  if [ "$(status_of java)" != ok ]; then
    report build missing "Build" "Not run: it needs Java 17 or later."
    report tests missing "Tests" "Not run: they need Java 17 or later."
    return
  fi
  mkdir -p "$LOGS"
  say "         (building PetClinic: this can take a minute or two the first time)"
  _t0=$(now)
  if _mode=$(mvn_step "$LOGS/build.log" -DskipTests package); then
    report build ok "Build" "Built in $(($(now) - _t0)) s ($_mode)."
  else
    report build missing "Build" "Failed after $(($(now) - _t0)) s. See target/readiness/build.log, or bring it to the workshop's facilitator."
    report tests missing "Tests" "Not run: the build failed."
    return
  fi
  say "         (running the tests: with Docker running, two of them start database containers)"
  _t0=$(now)
  if _mode=$(mvn_step "$LOGS/tests.log" test); then
    _count=$(cat target/surefire-reports/*.txt 2> /dev/null | sed -n 's/^Tests run: \([0-9]*\),.*/\1/p' | awk '{ s += $1 } END { print s + 0 }')
    report tests ok "Tests" "$_count tests passed in $(($(now) - _t0)) s ($_mode)."
  else
    report tests warn "Tests" "Some failed, after $(($(now) - _t0)) s. See target/readiness/tests.log. You can still take part: bring it to the workshop's facilitator."
  fi
}

check_claude() {
  if ! has claude; then
    report claude missing "Claude Code" "Not installed. You need one harness, Claude Code or Copilot CLI, to run the demos; without one you take the review track."
    return
  fi
  _ver=$(claude --version 2> /dev/null | head -1)
  # Only the loggedIn field is looked at; nothing else is kept or printed.
  if claude auth status --json 2> /dev/null | grep -q '"loggedIn" *: *true'; then
    report claude ok "Claude Code" "$_ver, signed in."
  else
    report claude missing "Claude Code" "$_ver, not signed in. Run claude, then /login."
  fi
}

check_copilot() {
  if ! has copilot; then
    report copilot missing "Copilot CLI" "Not installed. You need one harness, Claude Code or Copilot CLI, to run the demos; without one you take the review track."
    return
  fi
  _ver=$(copilot --version 2> /dev/null | head -1 | sed 's/\.$//')
  if [ "$SIGNIN" = no ]; then
    report copilot ok "Copilot CLI" "$_ver. Sign-in not checked (--no-signin)."
  else
    report copilot ok "Copilot CLI" "$_ver. Sign-in is checked below."
  fi
}

ask_signin() {
  [ "$SIGNIN" = ask ] || return 0
  if ! has claude && ! has copilot; then
    SIGNIN=no
    return 0
  fi
  # In a subshell: a failed redirection on a special built-in such as :
  # ends a POSIX shell outright (dash, and macOS's sh), with no output, as
  # it does when there's no terminal: an agent's shell, a pipe, CI.
  if [ ! -r /dev/tty ] || ! (: < /dev/tty) 2> /dev/null; then
    SIGNIN=unasked
    return 0
  fi
  printf '\nThe sign-in check sends one short prompt to each installed harness,\n' > /dev/tty
  printf 'with Sonnet, asking for one word back. It uses a few tokens of your plan.\n' > /dev/tty
  printf 'Send it? [y/N] ' > /dev/tty
  read -r _answer < /dev/tty
  case "$_answer" in
    y | Y | yes | Yes | YES) SIGNIN=yes ;;
    *) SIGNIN=no ;;
  esac
  [ "$JSON" = no ] && echo
  return 0
}

not_checked_reason() {
  case "$SIGNIN" in
    no) echo "Not checked: the sign-in check was skipped." ;;
    unasked) echo "Not checked: there was no one to ask. Run it in a terminal, or with --signin once you've agreed." ;;
  esac
}

# The prompt, the same for both harnesses. It runs in an empty folder, so
# the harness reads nothing of this repository.
SIGNIN_PROMPT="Reply with the single word: ready"

check_signin_claude() {
  has claude || return 0
  if [ "$SIGNIN" != yes ]; then
    report signin-claude warn "Signed in (Claude)" "$(not_checked_reason)"
    report model-claude warn "Model (Claude)" "$(not_checked_reason)"
    report permissions-claude warn "Permissions (Claude)" "$(not_checked_reason) It reads the default mode from the same answer."
    return
  fi
  mkdir -p "$WORK/claude"
  (
    cd "$WORK/claude" || exit 1
    with_timeout 120 claude -p "$SIGNIN_PROMPT" --model sonnet \
      --output-format stream-json --verbose --no-session-persistence \
      --max-turns 1 --disable-slash-commands --tools "" < /dev/null > out 2> /dev/null
  )
  _rc=$?
  _out="$WORK/claude/out"
  _answer=$(json_field "$_out" result)
  _model=$(json_field "$_out" model)
  _mode=$(json_field "$_out" permissionMode)
  if [ "$_rc" -eq 0 ] && printf '%s' "$_answer" | grep -qi ready; then
    report signin-claude ok "Signed in (Claude)" "Claude Code answered the prompt."
  elif [ "$_rc" -eq 124 ]; then
    report signin-claude missing "Signed in (Claude)" "No answer within 2 minutes. Check your network, then run claude and /login."
  else
    report signin-claude missing "Signed in (Claude)" "The prompt didn't get an answer. Run claude, then /login, and check your plan includes Sonnet."
  fi
  case "$_model" in
    *sonnet*) report model-claude ok "Model (Claude)" "The answer came from $_model." ;;
    '') report model-claude warn "Model (Claude)" "No model reported. The demos were recorded with Sonnet." ;;
    *) report model-claude warn "Model (Claude)" "The answer came from $_model, not Sonnet. The demos were recorded with Sonnet; yours may differ." ;;
  esac
  case "$_mode" in
    bypassPermissions)
      report permissions-claude warn "Permissions (Claude)" "Claude Code starts in bypassPermissions by default. Today's exercises need the prompts on: start it with --permission-mode default."
      ;;
    '') report permissions-claude warn "Permissions (Claude)" "Claude Code didn't report its default mode." ;;
    *) report permissions-claude ok "Permissions (Claude)" "Default mode: $_mode, not bypassPermissions." ;;
  esac
}

check_signin_copilot() {
  has copilot || return 0
  # The default permission mode, asked of Copilot itself. An unset key
  # exits 1, and means the default, manual.
  _pmode=$(copilot config defaultPermissionMode 2> /dev/null | head -1 | tr -d '"')
  case "$_pmode" in
    allow-all)
      report permissions-copilot warn "Permissions (Copilot)" "Copilot CLI starts in allow-all by default. Today's exercises need the prompts on: run copilot config defaultPermissionMode manual, or start it without --yolo."
      ;;
    *) report permissions-copilot ok "Permissions (Copilot)" "Default mode: ${_pmode:-manual}. It asks before writes and commands." ;;
  esac
  if [ "$SIGNIN" != yes ]; then
    report signin-copilot warn "Signed in (Copilot)" "$(not_checked_reason)"
    report model-copilot warn "Model (Copilot)" "$(not_checked_reason)"
    return
  fi
  mkdir -p "$WORK/copilot"
  (
    cd "$WORK/copilot" || exit 1
    with_timeout 120 copilot -p "$SIGNIN_PROMPT" --model claude-sonnet-5.5 \
      --output-format json --no-ask-user --no-custom-instructions \
      --available-tools "" < /dev/null > out 2> /dev/null
  )
  _rc=$?
  _out="$WORK/copilot/out"
  _answer=$(grep '"type" *: *"assistant.message"' "$_out" 2> /dev/null > "$WORK/copilot/msg"; json_field "$WORK/copilot/msg" content)
  _model=$(grep '"type" *: *"model.call' "$_out" 2> /dev/null > "$WORK/copilot/calls"; json_field "$WORK/copilot/calls" model)
  if [ "$_rc" -eq 0 ] && printf '%s' "$_answer" | grep -qi ready; then
    report signin-copilot ok "Signed in (Copilot)" "Copilot CLI answered the prompt."
  elif [ "$_rc" -eq 124 ]; then
    report signin-copilot missing "Signed in (Copilot)" "No answer within 2 minutes. Check your network, then run copilot and /login."
  else
    report signin-copilot missing "Signed in (Copilot)" "The prompt didn't get an answer. Run copilot, then /login, and check your plan includes Claude Sonnet."
  fi
  case "$_model" in
    *sonnet*) report model-copilot ok "Model (Copilot)" "The answer came from $_model." ;;
    '') report model-copilot warn "Model (Copilot)" "No model reported. The demos were recorded with Sonnet." ;;
    *) report model-copilot warn "Model (Copilot)" "The answer came from $_model, not Sonnet. The demos were recorded with Sonnet; yours may differ." ;;
  esac
}

check_docker() {
  if ! has docker; then
    report docker missing "Docker" "Not installed. Install Docker Desktop (or another Docker engine) to run step 2's database; without it you take the work track there."
    report compose missing "Docker Compose" "Not checked without Docker."
    return
  fi
  if with_timeout 20 docker info > /dev/null 2>&1; then
    report docker ok "Docker" "Running, server $(docker version --format '{{.Server.Version}}' 2> /dev/null)."
  else
    report docker missing "Docker" "Installed but not running. Start Docker before the day."
  fi
  _cv=$(docker compose version --short 2> /dev/null)
  if [ -n "$_cv" ]; then
    report compose ok "Docker Compose" "Version $_cv."
  else
    report compose missing "Docker Compose" "Not found. Docker Desktop includes it; on Linux, install the docker-compose-plugin package."
  fi
}

# port_user <port>: what is listening on a port, if anything.
port_user() {
  if has lsof; then
    lsof -nP -iTCP:"$1" -sTCP:LISTEN 2> /dev/null | awk 'NR == 2 { print $1 }'
  elif has ss; then
    ss -ltnH "sport = :$1" 2> /dev/null | head -1 | grep -q . && echo "a process"
  elif has nc; then
    nc -z localhost "$1" > /dev/null 2>&1 && echo "a process"
  else
    echo "?"
  fi
}

check_port() {
  _port=$1
  _what=$2
  _user=$(port_user "$_port")
  case "$_user" in
    '') report "port-$_port" ok "Port $_port" "Free, for $_what." ;;
    '?') report "port-$_port" warn "Port $_port" "Couldn't check (no lsof, ss or nc). $_what needs it free." ;;
    *) report "port-$_port" warn "Port $_port" "In use by $_user. $_what needs it: stop that before the day." ;;
  esac
}

check_disk() {
  _kb=$(df -Pk . 2> /dev/null | awk 'NR == 2 { print $4 }')
  case "$_kb" in
    '' | *[!0-9]*)
      report disk warn "Disk" "Couldn't read the free space. You need at least 5 GB."
      return
      ;;
  esac
  _gb=$((_kb / 1048576))
  if [ "$_gb" -ge 5 ]; then
    report disk ok "Disk" "$_gb GB free."
  else
    report disk missing "Disk" "Only $_gb GB free. Free at least 5 GB for the build and the database image."
  fi
}

check_playwright() {
  if ! has npx; then
    report playwright warn "Playwright (optional)" "Not found (no npx). It's only for an afternoon review; you can skip it."
    return
  fi
  # --no stops npx from offering to install it.
  _pv=$(with_timeout 60 npx --no playwright --version 2> /dev/null | head -1)
  if [ -n "$_pv" ]; then
    report playwright ok "Playwright (optional)" "$_pv."
  else
    report playwright warn "Playwright (optional)" "Not installed. It's only for an afternoon review; you can skip it."
  fi
}

# --- The demo table ----------------------------------------------------------

# have <need>: whether this machine has what a demo needs.
have() {
  case "$1" in
    git) [ "$(status_of git)" = ok ] ;;
    java) [ "$(status_of java)" = ok ] ;;
    docker) [ "$(status_of docker)" = ok ] && [ "$(status_of compose)" = ok ] ;;
    harness)
      for _h in claude copilot; do
        [ "$(status_of "$_h")" = ok ] || continue
        [ "$(status_of "signin-$_h")" = missing ] && continue
        return 0
      done
      return 1
      ;;
    *) return 1 ;;
  esac
}

need_name() {
  case "$1" in
    harness) echo "a harness" ;;
    java) echo "Java 17+" ;;
    git) echo "git" ;;
    docker) echo "Docker" ;;
    *) echo "$1" ;;
  esac
}

# demos.yaml as one line per demo: name, step, needs, without, work-if.
read_demos() {
  awk '
    function flush() { if (name != "") print name "\t" step "\t" needs "\t" without "\t" workif }
    function value(s) { sub(/^[^:]*:[ \t]*/, "", s); return s }
    function list(s) { s = value(s); gsub(/[\[\]]/, "", s); gsub(/,[ \t]*/, " ", s); return s }
    /^[ \t]*- name:/ { flush(); name = value($0); step = "-"; needs = ""; without = "Review"; workif = ""; next }
    /^[ \t]*step:/ { step = value($0); next }
    /^[ \t]*needs:/ { needs = list($0); next }
    /^[ \t]*without:/ { without = value($0); next }
    /^[ \t]*work_if_only_missing:/ { workif = list($0); next }
    END { flush() }
  ' "$ROOT/readiness/demos.yaml"
}

demo_table() {
  read_demos | while IFS='	' read -r _name _step _needs _without _workif; do
    _missing=""
    for _n in $_needs; do
      have "$_n" || _missing="$_missing $_n"
    done
    if [ -z "$_missing" ]; then
      _track=Run
    else
      _track=$_without
      if [ -n "$_workif" ]; then
        _only=yes
        for _m in $_missing; do
          case " $_workif " in
            *" $_m "*) ;;
            *) _only=no ;;
          esac
        done
        [ "$_only" = yes ] && _track=Work
      fi
    fi
    _gap=""
    for _m in $_missing; do
      _gap="${_gap:+$_gap, }$(need_name "$_m")"
    done
    printf '%s\t%s\t%s\t%s\n' "$_name" "$_step" "$_track" "${_gap:--}"
  done
}

# --- Output ------------------------------------------------------------------

print_table() {
  echo
  printf '%-28s %-7s %-10s %s\n' "Demo" "Step" "Track" "Gap"
  printf '%-28s %-7s %-10s %s\n' "----" "----" "-----" "---"
  demo_table | while IFS='	' read -r _name _step _track _gap; do
    printf '%-28s %-7s %-10s %s\n' "$_name" "$_step" "$_track it" "$_gap"
  done
  echo
  echo "Run it: you can run the exercise as shown."
  echo "Work it: you do it with your own agent, and part of it from the review material."
  echo "Review it: you work from the review material and the published episode."
  echo "Everyone does the bets, the cards and the walls, whatever their track."
}

print_json() {
  printf '{\n  "signin": "%s",\n  "checks": [\n' "$SIGNIN"
  _first=yes
  while IFS='	' read -r _id _status _label _message; do
    [ "$_first" = yes ] || printf ',\n'
    _first=no
    printf '    {"id": "%s", "status": "%s", "label": "%s", "message": "%s"}' \
      "$_id" "$_status" "$(json_escape "$_label")" "$(json_escape "$_message")"
  done < "$RESULTS"
  printf '\n  ],\n  "demos": [\n'
  demo_table > "$WORK/table"
  _first=yes
  while IFS='	' read -r _name _step _track _gap; do
    [ "$_first" = yes ] || printf ',\n'
    _first=no
    printf '    {"name": "%s", "step": "%s", "track": "%s", "gap": "%s"}' \
      "$(json_escape "$_name")" "$_step" "$_track" "$(json_escape "$_gap")"
  done < "$WORK/table"
  printf '\n  ]\n}\n'
}

# --- Main --------------------------------------------------------------------

say "Workshop readiness: $(basename "$ROOT")"
say ""
check_git
check_java
check_claude
check_copilot
check_docker
check_port 8080 "PetClinic"
check_port 15432 "step 2's database"
check_disk
check_playwright
ask_signin
check_signin_claude
check_signin_copilot
check_build

if [ "$JSON" = yes ]; then
  print_json
else
  print_table
fi
exit 0
