# hooks.sh for "Vibe one": the clinic's substrate, started fresh before
# the run with an empty record, and its record read after it.

demo_before_run() {
  sh "$DEMO_FOLDER/substrate.sh" up "$WORK_DIR" || exit 1
}

demo_after_run() {
  sh "$DEMO_FOLDER/substrate.sh" record
  printf '\nThe page, as reception sees it: http://localhost:8090/tools/<name>/ (its folder under vibe/).\n'
  printf 'When you have finished: sh demos/18-vibe-one/substrate.sh down\n'
}

demo_reset() {
  sh "$DEMO_FOLDER/substrate.sh" down
}
