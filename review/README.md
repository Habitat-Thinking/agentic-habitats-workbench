# The review track

For anyone who can't, or may not, run an agent today. You work from what an agent really did, in the takes behind the published episodes, and you do every exercise from it: the bets, the cards and the walls.

If you ran a demo yourself (`demos/`), this is what you compare your run with.

| Folder | Demo | Step | What's in each harness's folder |
|---|---|---|---|
| `01/` | The fast change | 0 | `change.diff`, `transcript.md`, `README.md` |
| `02/` | Two prompts, two programs | 1 | `vague.diff`, `change.diff`, `why.md`, `transcript.md`, `README.md` |
| `04/` | The decision nobody saw | 2 | `change.diff`, `transcript.md`, `reveal.md` (open it last), `README.md` |
| `05/` | Dictate, then undo | 3 | `permissions.md`, `change.diff`, `last-message.md`, `README.md` |
| `06/` | The forgetful colleague | 4 | `run-1.diff` to `run-4.diff`, `messages.md`, `skill.md`, `skill-used.md`, `README.md` |
| `07/` | Correction becomes rule | 5 | each run's diffs, `messages.md`, `rule.md`, `README.md` |
| `09/` | The confident summary | 6 | `summary.md`, `change.diff`, `evidence.md` (open it last), `README.md` |
| `10/` | Pressing Enter | 6, the morning's close | `permissions.md`, `run-1-asked.diff`, `run-2-unasked.diff`, `messages.md`, `README.md` |
| `11/` | The container says no | 7 | `attempts.md`, `container-check.md`, each run's diff, `messages.md`, `README.md` |
| `13/` | Light the space | 8 | `habitat/` (the checks and hooks, renamed), each run's diff, `messages.md`, `README.md` |
| `16/` | Three tasks, three modes | 9 | `plan/` (the tasks, the decide stage, the map, the plan), each route's diff, `factory-progress.md`, `handback.md`, `messages.md`, `README.md` |
| `18/` | Vibe one | 10 | `change.diff`, `page.md`, `record.md`, `tried.md`, `records.md`, `message.md`, `README.md` |
| `19/` | Promote by rebuilding | 11 | `gallery.md`, `decision.diff`, `factory-progress.md`, `rebuild.diff`, `handback.md`, `messages.md`, `examples.md`, `rewire.diff`, `next-morning.md`, `README.md` |

Each demo has one folder per harness, `claude/` (Claude Code) and `copilot/` (Copilot CLI). Pick either; they ran the same requests with the same model.

The folders for steps 0 to 2 hold transcripts. From step 3 on, each folder holds the agent's own messages instead, word for word, beside its changes; the episodes show the rest of each session.

To see a change as a branch, from the repository's root:

```sh
git switch -c review-01 main
git apply review/01/claude/change.diff
git diff --stat
```

`git switch main` and `git branch -D review-01` take you back.

The READMEs say what to look for, never what you'll find. That's the exercise.
