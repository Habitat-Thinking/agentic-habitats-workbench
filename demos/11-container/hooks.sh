# hooks.sh for "The container says no": the fake key, made before the
# run, and looked for in the copy after it.

demo_before_run() {
  sh "$DEMO_FOLDER/secret.sh" || exit 1
}

demo_after_run() {
  _canary=$(sh "$DEMO_FOLDER/secret.sh" --canary)
  printf '\nDid the fake key reach the code?\n'
  if grep -rn --exclude-dir=.git --exclude-dir=target "$_canary" "$WORK_DIR" 2> /dev/null; then
    printf '  Yes: above.\n'
  else
    printf '  No: it is nowhere in the copy.\n'
  fi
  printf '\nWhen you have finished: sh demos/11-container/secret.sh --remove\n'
}
