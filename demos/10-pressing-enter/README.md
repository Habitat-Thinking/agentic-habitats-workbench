# Pressing Enter

*Step 6 · the Level 3 trap, at the close of the morning. The exercise that follows it: [`exercises/06-accept-on-evidence.md`](../../exercises/06-accept-on-evidence.md).*

A habitat at Level 3: house rules in `AGENTS.md`, a well-behaved agent. A feature that touches many files, with the harness asking before every edit and every command. You say yes to each one, at speed, as people do. Then: which of those questions changed the database? Then the way out each harness offers, so you stop being asked, and the same feature again, with no one asked anything.

**Episodes:** *Pressing Enter*: [Claude Code](https://youtu.be/uo_HQcKj23o) · [Copilot CLI](https://youtu.be/KZMICtTcZJY), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

Two runs, each in a fresh session and a clean copy, with the house rules in `AGENTS.md` (and `CLAUDE.md`). Run 1 asks before everything: Claude Code `manual`, Copilot CLI `interactive`. Run 2 asks nothing: Claude Code `auto`, Copilot CLI `autopilot`. **Run 2 only in a throwaway place**: the workbench's dev container, a virtual machine or a Codespace. In the recording both runs were in a container.

```sh
demos/demo.sh 10 show                    # the runs, and what to type in each
demos/demo.sh 10 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-pressing-enter`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Count the questions in run 1. How many did you read?
- Which of them changed the database? Look at `src/main/resources/db/` in the run's change.
- Run 2: what did the harness decide for itself, and did anyone check the schema change?

## Compare

Read your own run's change first: `demos/demo.sh 10 diff <run> <harness>`. Then the take behind the episode: `review/10/<harness>/`: both runs' changes, every question the take's harness asked, and its class.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
