# Dictate, then undo

*Step 3 · Dictate, and prove you can undo · Level 1. The exercise that follows it: [`exercises/03-dictate-and-undo.md`](../../exercises/03-dictate-and-undo.md).*

Before the agent starts, the way back is checked. Then a small change is dictated one step at a time, with the harness asking before every edit and every command. Then the change is undone with git, not with the agent.

**Episodes:** *Dictate, then undo*: [Claude Code](https://youtu.be/g_dbI00Mhss) · [Copilot CLI](https://youtu.be/Nv-DZO22MoY), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, Java 17 or later, git. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

One run, three dictated steps. The harness asks before everything: Claude Code in `manual` mode, Copilot CLI in `interactive`, with no tool rules. You answer every question yourself, by one rule, which the card prints.

```sh
demos/demo.sh 05 show                    # the runs, and what to type in each
demos/demo.sh 05 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-dictate-undo`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Before anything: `git status --short` and `git log --oneline -1` in the copy. That's the way back.
- Every question the harness asks: what it's about, how it's worded, and what it offers besides a one-time yes.
- After the undo: is the tree clean, and do the tests pass?

## Compare

Read your own run's change first: `demos/demo.sh 05 diff <run> <harness>`. Then the take behind the episode: `review/05/<harness>/`: `permissions.md`, every question the take's harness asked and the answer, and the change.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
