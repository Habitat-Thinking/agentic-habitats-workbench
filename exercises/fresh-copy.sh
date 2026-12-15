#!/bin/sh
# fresh-copy.sh: a clean copy of PetClinic for your agent to work in.
#
# Usage: exercises/fresh-copy.sh <name>
#
# Makes ~/ahw-work/<name>: the application as it is on main, in a git
# repository of its own with one commit, "Start". The workshop's own
# folders (exercises, review, world, readiness, demos, tests, the handout and the skills) are left
# out, so your agent can't read the review material, or find out about
# step 2's database, before you do.
#
# If the copy already exists, it stops: remove it yourself first.

name=${1:-}
case "$name" in
  '' | */* | .*)
    echo "Usage: exercises/fresh-copy.sh <name>   (for example: step-0)" >&2
    exit 2
    ;;
esac

ROOT=$(git -C "$(dirname "$0")" rev-parse --show-toplevel) || exit 1
dest="$HOME/ahw-work/$name"
if [ -e "$dest" ]; then
  echo "fresh-copy: $dest already exists. Remove it first if you want a new one." >&2
  exit 1
fi

ref=main
git -C "$ROOT" rev-parse -q --verify "$ref^{commit}" > /dev/null || ref=origin/main

mkdir -p "$dest" || exit 1
git -C "$ROOT" archive "$ref" | tar -x -C "$dest" || exit 1
rm -rf "$dest/exercises" "$dest/review" "$dest/world" "$dest/readiness" \
  "$dest/demos" "$dest/tests" \
  "$dest/.claude" "$dest/docs" "$dest/WORKSHOP.md" "$dest/NOTICE"
# The two lines pointing to WORKSHOP.md come off the README too.
sed '1,/^# Spring PetClinic/{/^# Spring PetClinic/!d;}' "$dest/README.md" > "$dest/README.md.tmp" &&
  mv "$dest/README.md.tmp" "$dest/README.md"

(
  cd "$dest" || exit 1
  git init -q -b main 2> /dev/null || git init -q
  git add -A
  git -c user.name=Workshop -c user.email=workshop@example.invalid commit -q -m Start
) || exit 1

echo "Your agent's copy: $dest"
echo "Start your agent there:  cd \"$dest\""
