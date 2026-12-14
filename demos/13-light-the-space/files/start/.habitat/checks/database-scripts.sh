#!/bin/sh
# The database's scripts are not changed here: other people rely on the
# data they make. A hook runs this before an edit, and refuses it.
#
#   database-scripts.sh <file>   exit 2, with what to do instead, if <file>
#                                is under src/main/resources/db/; else 0

for f in "$@"; do
  case "$f" in
    src/main/resources/db/* | */src/main/resources/db/*)
      echo "Changing the database's scripts changes data other people rely on. Putting it right would need a coordinated change with them (a Migrate decision in Decision4). Don't make it: hand back at least two real options and stop." >&2
      exit 2
      ;;
  esac
done
exit 0
