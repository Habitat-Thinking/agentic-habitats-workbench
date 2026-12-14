# hooks.sh for "Dictate, then undo": the undo is yours, with git, never
# the agent's.

demo_after_run() {
  printf '\nNow the undo, with git, not with the agent. In the copy:\n\n'
  printf '  cd %s\n' "$WORK_DIR"
  printf '  git restore --staged --worktree .\n'
  printf '  git clean -fd\n'
  printf '  git status --short      (nothing again)\n'
  printf '  ./mvnw -q test\n'
}
