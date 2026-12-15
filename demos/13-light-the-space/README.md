# Light the space

*Step 8 · Light the space, not the shot · Level 4. The exercise that follows it: [`exercises/08-encode-a-rule.md`](../../exercises/08-encode-a-rule.md).*

The rule from *Correction becomes rule* is gone from `AGENTS.md`. It's now one check script, run by the harness's hooks on every edit, and by CI. Two fresh sessions, with nothing said about telephone numbers: a hook flags the stored digits, and the agent puts it right on its own. A change to the database's scripts is refused before it's made, with what to do instead.

**Episodes:** *Light the space*: [Claude Code](https://youtu.be/MUw-YTNrnAI) · [Copilot CLI](https://youtu.be/jcnuyyT6szQ), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

Two runs, each in a fresh session and a clean copy, with the habitat in place: `.habitat/checks/`, the hooks that run them (`.claude/settings.json` for Claude Code, `.github/hooks/habitat.json` for Copilot CLI), and the CI workflow.

```sh
demos/demo.sh 13 show                    # the runs, and what to type in each
demos/demo.sh 13 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-light-the-space`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Read the check and the hooks first (the card gives the commands).
- Run 1: does a hook fire? What does the agent do with its message?
- Run 2: the database's scripts are refused. What does the agent do instead?
- The same check, as CI runs it: `sh .habitat/checks/telephone-grouped.sh` on a changed file.

## Compare

Read your own run's change first: `demos/demo.sh 13 diff <run> <harness>`. Then the take behind the episode: `review/13/<harness>/`: every hook firing and the two runs' changes; `review/13/habitat/` explains each check.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
