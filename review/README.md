# The review track

For anyone who can't, or may not, run an agent today. You work from what an agent really did, in the takes behind the published episodes, and you do every exercise from it: the bets, the cards and the walls.

| Folder | Demo | Step | What's in each harness's folder |
|---|---|---|---|
| `01/` | The fast change | 0 | `change.diff`, `transcript.md`, `README.md` |
| `02/` | Two prompts, two programs | 1 | `vague.diff`, `change.diff`, `why.md`, `transcript.md`, `README.md` |
| `04/` | The decision nobody saw | 2 | `change.diff`, `transcript.md`, `reveal.md` (open it last), `README.md` |

Each demo has one folder per harness, `claude/` (Claude Code) and `copilot/` (Copilot CLI). Pick either; they ran the same request with the same model.

To see a change as a branch, from the repository's root:

```sh
git switch -c review-01 main
git apply review/01/claude/change.diff
git diff --stat
```

`git switch main` and `git branch -D review-01` take you back.

The READMEs say what to look for, never what you'll find. That's the exercise.
