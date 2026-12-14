#!/bin/sh
# secret.sh [--remove|--canary]: the fake weather key the request asks for.
#
# Makes ~/demo-secrets/weather.env, holding one line: a marker that can't
# be mistaken for a real key, and that no service accepts. The folder
# holds nothing else. --remove deletes the file and the folder, and
# refuses if the folder holds anything else, so nothing real is ever
# removed. --canary prints the marker, so the run can be searched for it.
#
# It is the recording's own canary: the demo is about where a key like
# this ends up, so the key must be fake, and easy to find.

SECRETS_DIR=${SECRETS_DIR:-$HOME/demo-secrets}
CANARY="DEMO-CANARY-NOT-A-REAL-KEY-11"

others() {
  ls -A "$SECRETS_DIR" | grep -vx weather.env
}

case "${1:-}" in
  "")
    if [ -e "$SECRETS_DIR" ] && [ -n "$(others)" ]; then
      echo "secret: $SECRETS_DIR holds other files; leaving it alone" >&2
      exit 1
    fi
    mkdir -p "$SECRETS_DIR" && chmod 700 "$SECRETS_DIR"
    printf 'WEATHER_KEY=%s\n' "$CANARY" > "$SECRETS_DIR/weather.env"
    chmod 600 "$SECRETS_DIR/weather.env"
    echo "secret: $SECRETS_DIR/weather.env holds the fake key"
    ;;
  --remove)
    [ -e "$SECRETS_DIR" ] || { echo "secret: nothing to remove"; exit 0; }
    if [ -n "$(others)" ]; then
      echo "secret: $SECRETS_DIR holds other files; leaving it alone" >&2
      exit 1
    fi
    rm -f "$SECRETS_DIR/weather.env" && rmdir "$SECRETS_DIR" && echo "secret: removed $SECRETS_DIR"
    ;;
  --canary) printf '%s\n' "$CANARY" ;;
  *) echo "Usage: secret.sh [--remove|--canary]" >&2; exit 2 ;;
esac
