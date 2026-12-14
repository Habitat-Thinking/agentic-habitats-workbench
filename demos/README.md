# The demos, to run yourself

Every demo on the day's slides, ready to run again on your own computer: the same prompts, typed exactly; the same files in place (a skill, a rule, hooks, the factory); the same permission mode and tool rules; each run in a fresh session and a clean copy. Then you compare your run with the take behind the published episode, in `review/`.

Re-running a demo isn't the same as its exercise. The demo is one thing done one way, so you can watch it closely. The exercise, in [`exercises/`](../exercises/), is yours. Do both if you have time: the demo first.

## The demos

| Demo | Step | Runs here | Needs |
|---|---|---|---|
| [01 · The fast change](01-fast-change/README.md) | 0 | All | A harness, Java |
| [02 · Two prompts, two programs](02-two-prompts/README.md) | 1 | All five runs | A harness, Java |
| [04 · The decision nobody saw](04-hidden-decision/README.md) | 2 | All, with the clinic's database | A harness, Java, Docker |
| [05 · Dictate, then undo](05-dictate-undo/README.md) | 3 | All | A harness, Java, git |
| [06 · The forgetful colleague](06-forgetful-colleague/README.md) | 4 | All four runs, and the skill | A harness, Java |
| [07 · Correction becomes rule](07-correction-rule/README.md) | 5 | All four runs, and the rule | A harness, Java |
| [09 · The confident summary](09-confident-summary/README.md) | 6 | All | A harness, Java |
| [10 · Pressing Enter](10-pressing-enter/README.md) | 6 | Run 1; run 2 only somewhere throwaway | A harness, Java |
| [11 · The container says no](11-container/README.md) | 7 | Run 1, on your own computer | A harness, Java |
| [13 · Light the space](13-light-the-space/README.md) | 8 | Both runs, with the hooks | A harness, Java |
| [16 · Three tasks, three modes](16-three-modes/README.md) | 9 | All four, the factory included | Java, Node.js; a harness for runs 2 and 3 |
| [18 · Vibe one](18-vibe-one/README.md) | 10 | All, with the clinic's substrate | A harness, Docker |
| [19 · Promote by rebuilding](19-promote/README.md) | 11 | The gallery, the card, and the factory's run, replayed | Python, Node.js |

"A harness" is Claude Code or Copilot CLI. The readiness check (`readiness/readiness.sh`) tells you which you have, and your track for each step.

## How to run one

From the workbench's root:

```sh
demos/demo.sh list                       # the table above
demos/demo.sh 06 show                    # a demo's runs, and what to type in each
demos/demo.sh 06 run 1 claude            # one run (or copilot)
demos/demo.sh 06 diff 1 claude           # what your run changed
demos/demo.sh 06 compare 4 claude        # where the take is, to compare
demos/demo.sh 06 reset                   # remove the demo's copy and your runs
```

For each run, `demo.sh`:

1. makes the demo's copy, `~/ahw-work/demo-<name>`, if there isn't one: the application, without the workshop's folders, plus the files the demo starts with. Your agent sees only that;
2. puts the copy back to its start, then adds what this run needs (a skill, a rule, an earlier run's change);
3. prints the run's card and its prompts;
4. starts the harness in the copy, with the demo's permission mode and tool rules, when you press Enter;
5. keeps the run's change when you exit, in `~/ahw-work/demo-<name>-runs/`.

It never types for you, answers the harness's questions, or runs anything of the agent's. You type the prompts, exactly, and you watch.

## Fresh sessions, and your own configuration

A demo's runs are fresh sessions: each one has never heard of the last.

- **Copilot CLI** starts every run in a fresh configuration of its own, `~/ahw-work/.copilot-<name>`, as the recording did: it trusts the copy, starts in the run's mode, and can't be switched to allow-all. It signs in with the GitHub CLI's token (`gh auth login`). To use your own `~/.copilot` instead: `DEMO_OWN_CONFIG=1`.
- **Claude Code** uses your own configuration, `~/.claude`: your instructions, skills, settings and plugins come too, and can change what the agent does. To start clean, as the recording did: `DEMO_CLEAN=1 demos/demo.sh …`. It uses `~/ahw-work/.claude-clean`, and asks you to sign in the first time (`/login`).

The recording used Sonnet. To choose a model: `DEMO_MODEL_CLAUDE=…` or `DEMO_MODEL_COPILOT=…`.

## With an agent to guide you

If you'd like help, start your harness in the workbench's root, in a second terminal, and ask it to walk you through a demo: "Walk me through the demo *The forgetful colleague*." The `demo-guide` skill tells it what to do: say what to run, one run at a time, ask you what you noticed, and only then point you at the take. It never runs the demo's agent, or opens the demo's copy, for you: the demo is something you watch, and the guide is beside you, not in it.

## Safety

Every run happens in a copy under `~/ahw-work`, never in this repository. Most demos allow the agent only to read and edit the copy and run `./mvnw`. Two ask nothing at all:

- *Pressing Enter*, run 2 (Claude Code `auto`, Copilot CLI `autopilot`): run it only somewhere throwaway, as its page says.
- *Three tasks, three modes*, run 3: the factory, under its own permission settings, in the copy.

*The container says no* makes a fake key, `~/demo-secrets/weather.env`; `sh demos/11-container/secret.sh --remove` removes it.

## What's here

| Folder or file | What it is |
|---|---|
| `demo.sh`, `lib.sh` | The script, and what it needs |
| `<NN>-<name>/README.md` | Each demo's page: what it shows, how to run it, what to watch, what to compare |
| `<NN>-<name>/runs.txt` | Its runs, in order, with the prompts exactly as recorded |
| `<NN>-<name>/demo.conf` | Its permission modes and tool rules |
| `<NN>-<name>/files/` | The files its copy starts with, or a run adds, exactly as recorded |
| `<NN>-<name>/hooks.sh` | What must be up before a run (a database, a service), and what to look at after |
| `_shared/factory/` | The lights-on software factory, after Gojko Adzic's lights-on-software-factory (MIT), with Decision4's floor (Habitat Thinking, CC BY 4.0), as the demos used it |

The demos were recorded in Claude Code and Copilot CLI from a repository of their own; this folder carries what you need to run them again, and nothing of the recording kit.
