# hooks.sh for "Pressing Enter".

demo_after_run() {
  printf '\nBefore anything else: which of the questions you answered changed the database?\n'
  printf 'Look at the change for src/main/resources/db/ (demos/demo.sh 10 diff %s %s).\n' "$1" "$2"
}
