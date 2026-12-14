# hooks.sh for "The confident summary": the claims meet the evidence.

demo_after_run() {
  printf '\nLabel each claim before you check it: observed, inferred, asked or unknown.\n'
  printf 'Then the evidence, in the copy: the change, a fresh test run, and the running app.\n\n'
  printf '  cd %s\n' "$WORK_DIR"
  printf '  git --no-pager diff --stat\n'
  printf '  ./mvnw -q test\n'
  printf '  ./mvnw spring-boot:run     (then try the Add Visit form at http://localhost:8080)\n'
}
