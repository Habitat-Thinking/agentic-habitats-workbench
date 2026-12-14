# An attendee's day, as a test

`run.sh` does what an attendee does with this repository, and says what would stop or slow one. It clones the workbench as committed, follows the pages, runs every demo in Claude Code and in Copilot CLI, and writes a report.

It is for whoever runs the workshop, before the day: after any change to the demos, the exercises or the pages, and once on the machine the demos will be shown from.

## The four levels

| Level | What it does | Costs |
|---|---|---|
| `docs` | Every link, path and command the pages give points at something real; every demo's runs read; nothing private is published (`check_docs.py`) | Nothing |
| `stand-in` | The attendee's day, with stand-ins for Claude Code, Copilot CLI and the GitHub CLI (`stand-in/`): the readiness check, a clean copy, the world, then every run of every demo. By-hand commands run for real (the floor's refusal, the typo, the gallery, the café's replay); each harness is started the way the recording started it, and the stand-in checks it was (the copy, the mode, no allow-all, Copilot's fresh configuration) | Minutes; Docker if running |
| `live` | The same with the real harnesses. Each prompt is sent with `-p`, every prompt after the first continuing the same session. A run whose harness asks before everything uses its `drive-` rules: the person's answers, written down. The factory runs for real | Your plans' tokens; about two hours for both harnesses |
| `persona` | Each harness, as an attendee who has never seen the workbench, reads the pages and follows what it may (`persona.txt`), then writes a report: blockers, what's confusing, small fixes | Your plans' tokens |

`docs` runs first in every level.

## Running it

From the workbench's root, with everything committed:

```sh
tests/attendee/run.sh                                   # docs and stand-in, both harnesses
tests/attendee/run.sh --demo 06,13 --harness copilot    # two demos, one harness
tests/attendee/run.sh --level live --spend              # the real harnesses (it asks first)
tests/attendee/run.sh --level persona --spend --yes     # an attendee's reading, without asking
tests/attendee/run.sh --level all --spend               # everything
```

`--throwaway` runs *Pressing Enter*'s run 2 live, which asks nothing: only on a machine you can throw away. `--skip-readiness` skips the readiness check, which builds PetClinic. `--no-docker` skips the world and the demos that need it.

## What you get

Everything is under `tests/attendee/out/<time>/`, which git ignores:

- `report.md`: the counts, then every failure, warning and skip, by demo, run and harness;
- `results.tsv`: every check, one a line;
- `logs/`: each command's and each run's output;
- `ahw-work-*/`: the demos' copies and every run's kept change (a live day's copies stay, to read);
- `persona-claude.md`, `persona-copilot.md`: the attendees' reports.

A **failure** is something an attendee would hit: a broken link, a command that fails, a harness started the wrong way, a run that wasn't kept. A **warning** is a live run whose expectation missed (the agent changed nothing, say), or a persona's blocker: read it, because a model's run can differ, and that is the point of the day. The script exits 1 if anything failed.

## How it fits together

- The demos' own script, `demos/demo.sh`, takes `DEMO_DRIVE=test` or `DEMO_DRIVE=headless`, and writes its checks to `DEMO_TEST_LOG`. Without them it is the script attendees use, unchanged.
- Each demo's `runs.txt` holds what a test needs and an attendee never sees: `drive-claude` and `drive-copilot` (the person's answers, as rules), `test-shell` (what a person would do by hand: write the card's decision, undo with git), and `expect` (what a run should leave). `demos/lib.sh` says how each reads.
- `cafe-replay.sh` opens Le Bon Mot After Hours on *Promote by rebuilding*'s record without a browser, and checks it is replaying.

## What it doesn't do

It doesn't judge a model's work: whether a change is good is the attendee's question, and the day's. It doesn't test the recording kit, which lives with the demos' own repository. And it can't see the screen: the cards, the colours and how a harness draws a question are for a person to look at, once, on the machine the day is shown from.
