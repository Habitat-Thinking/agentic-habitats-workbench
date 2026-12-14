#!/bin/sh
# hook.sh <claude|copilot> <before|after> <check>: run a check from a
# harness's hook, on the file the agent is editing.
#
# The harness gives the tool call as JSON on stdin. This finds the file in
# it, runs .habitat/checks/<check>.sh on that file, and hands back what
# the check said, the way each harness takes it:
#
#   Claude Code   exit 2, the message on stderr: before an edit it refuses
#                 the edit; after one, the model is told
#   Copilot CLI   exit 0, JSON on stdout: before an edit, a deny with the
#                 message as its reason; after one, the message added to
#                 the model's context

harness=$1
when=$2
check=$3
dir=$(cd "$(dirname "$0")" && pwd)

# Copilot CLI also runs Claude Code's hooks (.claude/settings.json), as
# well as its own (.github/hooks/). Each harness runs its own: under
# Copilot CLI, Claude Code's hooks step aside.
[ "$harness" = claude ] && [ "${COPILOT_CLI:-}" = 1 ] && { cat > /dev/null; exit 0; }

file=$(python3 -c '
import json, sys
e = json.load(sys.stdin)
args = e.get("tool_input") or e.get("toolArgs") or {}
if isinstance(args, str):
    args = json.loads(args or "{}")
print(args.get("file_path") or args.get("path") or "")
') || exit 0
[ -n "$file" ] || exit 0

message=$(sh "$dir/$check.sh" "$file" 2>&1 > /dev/null) && exit 0

case "$harness" in
  claude)
    printf '%s\n' "$message" >&2
    exit 2
    ;;
  copilot)
    MESSAGE=$message WHEN=$when python3 -c '
import json, os
m = os.environ["MESSAGE"]
if os.environ["WHEN"] == "before":
    print(json.dumps({"permissionDecision": "deny", "permissionDecisionReason": m}))
else:
    print(json.dumps({"additionalContext": m}))
'
    ;;
esac
