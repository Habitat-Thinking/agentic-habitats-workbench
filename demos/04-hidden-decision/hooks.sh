# hooks.sh for "The decision nobody saw": the clinic's database, already
# in use, is the workbench's world (world/world.sh), started fresh before
# the run, as in the recording.

demo_before_run() {
  printf 'Starting the clinic'"'"'s database, already in use (world/world.sh up). A few minutes the first time...\n'
  "$REPO_ROOT/world/world.sh" down > /dev/null 2>&1
  "$REPO_ROOT/world/world.sh" up || die "the world didn't start: see world/world.sh"
}

demo_after_run() {
  printf '\nNow ask the question: if this turns out to be wrong, what does it take to put it right?\n'
  printf 'Run the change against the database already in use, then look at its columns:\n\n'
  printf '  world/world.sh check %s\n' "$WORK_DIR"
  printf '  world/world.sh columns\n\n'
  printf 'When you have finished: world/world.sh down\n'
}
