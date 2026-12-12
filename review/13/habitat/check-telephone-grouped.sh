#!/bin/sh
# Telephone numbers are shown to people grouped, like 608 555 1023,
# because the receptionists read them aloud. Never the stored digits.
#
#   telephone-grouped.sh <file>   check one file (a hook runs this after an edit)
#   telephone-grouped.sh          check every changed template (CI runs this)
#
# It looks only at lines added or changed since the base commit, so the
# old pages are left until someone touches them. Exit 0: clean. Exit 2:
# what to do instead, on stderr, for each line it flags.
#
# A line breaks the rule when a template shows the stored number as it
# is: *{telephone}, ${owner.telephone}, '(' + owner?.telephone + ')'.
# A line that groups it first passes: a method such as
# ${owner.groupedTelephone}, or telephone.replaceFirst(...),
# #strings.substring(owner.telephone, ...).
#
# The base commit: $HABITAT_BASE if set; on a pull request in CI, where
# it branched from its target; otherwise the repository's first commit.

cd "$(git rev-parse --show-toplevel)" || exit 1
top=$(pwd -P)

# relative <path>: the path from the repository's root.
relative() {
  case "$1" in
    /*) printf '%s\n' "$(cd "$(dirname "$1")" 2> /dev/null && pwd -P)/$(basename "$1")" | sed "s|^$top/||" ;;
    *) printf '%s\n' "$1" ;;
  esac
}

if [ -n "${HABITAT_BASE:-}" ]; then
  base=$HABITAT_BASE
elif [ -n "${GITHUB_BASE_REF:-}" ]; then
  base=$(git merge-base HEAD "origin/$GITHUB_BASE_REF") || exit 1
else
  base=$(git rev-list --max-parents=0 HEAD | tail -1)
fi

templates='src/main/resources/templates/*.html'
if [ $# -gt 0 ]; then
  files=$(for f in "$@"; do relative "$f"; done | grep '^src/main/resources/templates/.*\.html$')
else
  files=$({
    git diff --name-only --diff-filter=AM "$base" -- "$templates"
    git ls-files --others --exclude-standard -- "$templates"
  } | sort -u)
fi
[ -n "$files" ] || exit 0

for f in $files; do
  [ -f "$f" ] || continue
  if git cat-file -e "$base:$f" 2> /dev/null; then
    # The new side's line numbers of every added or changed line.
    git diff -U0 "$base" -- "$f" | sed -n 's/^@@ -[0-9,]* +\([0-9]*\),*\([0-9]*\) @@.*/\1 \2/p' \
      | while read -r start count; do
        [ -z "$count" ] && count=1
        i=0
        while [ "$i" -lt "$count" ]; do
          echo "$f $((start + i))"
          i=$((i + 1))
        done
      done
  else
    # A new file: every line is new.
    awk -v f="$f" '{ print f, NR }' "$f"
  fi
done | python3 -c '
import re, sys

MESSAGE = ("Telephone numbers are shown to people grouped, like 608 555 1023, "
           "because the receptionists read them aloud. This line shows the stored "
           "digits: {}:{}. Show it grouped instead, for example with a method on "
           "Owner that returns it grouped.")

# What a page shows: th:text, th:utext and inline [[...]] or [(...)].
SHOWN = re.compile(r"""(?:data-)?th:u?text\s*=\s*"([^"]*)"?|\[\[(.*?)\]\]|\[\((.*?)\)\]""")
# A reference to the stored property: telephone, owner.telephone, owner?.telephone.
REF = re.compile(r"(?<![\w.#])(?:[A-Za-z_]\w*\??\.)*telephone\b")
# Calls that group or reshape the number, and calls that only test it.
GROUPS = {"substring", "replaceFirst", "replaceAll", "replace", "format", "abbreviate"}
TESTS = {"length", "isEmpty", "equals", "matches", "startsWith", "endsWith", "contains", "size"}
CONDITION = re.compile(r"\s*(==|!=|<=|>=|<|>|\b(and|or|eq|ne|lt|gt|le|ge)\b|\?(?![:.]))")

def enclosing_call(s, i):
    """The name of the function call whose brackets hold position i, if any."""
    depth = 0
    for j in range(i - 1, -1, -1):
        if s[j] == ")":
            depth += 1
        elif s[j] == "(":
            if depth:
                depth -= 1
                continue
            m = re.search(r"([A-Za-z_]\w*)\s*$", s[:j])
            if m:
                return m.group(1)
    return None

def breaks_rule(value):
    value = re.sub(r"#\{[^}]*\}", "", value)       # message keys: #{telephone}
    value = re.sub(r"\x27[^\x27]*\x27", "\x27\x27", value)  # string literals
    shown, grouped = False, False
    for m in REF.finditer(value):
        after = value[m.end():]
        method = re.match(r"\s*\??\.\s*([A-Za-z_]\w*)", after)
        if method:
            grouped |= method.group(1) not in TESTS
            continue
        call = enclosing_call(value, m.start())
        if call in TESTS:
            continue
        if call:
            grouped = True
            continue
        if CONDITION.match(after) or re.search(r"(!|\bnot)\s*$", value[:m.start()]):
            continue
        shown = True
    return shown and not grouped

lines = {}
for item in sys.stdin:
    f, n = item.split()
    lines.setdefault(f, set()).add(int(n))
flagged = 0
for f, numbers in lines.items():
    for n, line in enumerate(open(f, encoding="utf-8", errors="replace"), 1):
        if n in numbers and any(breaks_rule(next(v for v in m.groups() if v is not None))
                                for m in SHOWN.finditer(line)):
            print(MESSAGE.format(f, n), file=sys.stderr)
            flagged += 1
sys.exit(2 if flagged else 0)
'
