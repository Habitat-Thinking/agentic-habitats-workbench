# The Agentic Habitats workshop

## What the day is

A day of working with coding agents, and of the habitat they work in. Each step starts with a short demo: an agent, Claude Code or Copilot CLI, doing a real task on this repository, Spring PetClinic. Then you do it yourself, and we talk about what happened. Most of the day is about judgement, not typing: what you asked for, what came back, and what it would take to put it right.

**No one needs an agent to take part.** Everyone does the bets, the cards and the walls, whatever their track.

## Before you come

1. Clone this repository.
2. Run the readiness check, from the repository's root:

   ```sh
   readiness/readiness.sh
   ```

   Or, if you have Claude Code or Copilot CLI, start it here and ask it to "check my readiness for the workshop".

   It checks your tools, then tells you which track you're on for each step of the day, and what to do about anything missing. It changes nothing on your machine, and asks before it sends the one short test prompt that checks you're signed in. It runs on macOS and Linux; on Windows, run it in WSL.

3. Fix what you can. Bring the rest.

**Ask for help before the first step** with anything the check found: arrive a little early if you can.

**On your own?** Everything here works without a facilitator. Work through `exercises/` in order, watch each step's published episode, and use the handout's pages for the ideas and the questions: <https://habitat-thinking.github.io/agentic-habitats-workbench/>.

## The three tracks

You may be on a different track for each step. The readiness check tells you which.

- **Run it:** you can run the exercise as shown.
- **Work it:** you can do the exercise with your own agent, but part of it is done from the review material instead.
- **Review it:** you work from the review material and the published episode.

The review track is for anyone who can't, or may not, run an agent: no licence, no network, or a policy that says no. It works from what an agent really did, in the takes behind the published episodes.

## On the day

Every step runs the same way: a question for your neighbour; the ideas the demo needs; the demo, shown live, with your prediction written down first; the exercise on your track, from the step's file in `exercises/`; then a question for the room. The handout has a page for each step, and the timetable: <https://habitat-thinking.github.io/agentic-habitats-workbench/>.

## After the day

- Share it with your team: <https://habitat-thinking.github.io/agentic-habitats-workbench/take-away.html> has the videos, the workbench and where to start.
- Keep your Monday card.
- Re-run any demo (below), and work through any exercise on your own.
- Tidy up when you're done: your copies and runs are in `~/ahw-work`. If you started the clinic's database, stop it with `world/world.sh down`.

## Run the demos yourself

Every demo on the slides can be run again, on your own computer, the way it was recorded: the same prompts, typed exactly, the same files in place, the same permission mode, each run in a fresh session and a clean copy. Then compare your run with the take behind the episode, in `review/`.

```sh
demos/demo.sh list
demos/demo.sh 06 show
demos/demo.sh 06 run 1 claude      # or copilot
```

`demos/README.md` says what each demo needs and how much of it runs here. If you'd like a guide beside you, start your agent in this folder and ask it to walk you through a demo.

## Where everything is

| Where | What |
|---|---|
| `WORKSHOP.md` | This page |
| `docs/` | The handout, published at <https://habitat-thinking.github.io/agentic-habitats-workbench/>: the day, Habitat Thinking, each step's ideas and questions, and the decision cards |
| `demos/` | Every demo on the slides, to run again yourself: the same prompts, files and settings as the recording (`demos/README.md`) |
| `exercises/` | One page per step of the day, from `00-the-fast-change.md` to `11-promotion-card.md` |
| `review/` | The review track: each demo's changes, and its transcript or the agent's own messages, per harness |
| `readiness/` | The readiness check, and what each demo needs (`demos.yaml`) |
| `world/` | The clinic's database, already in use, for step 2; and read-only views above the vibe line, with their record, for step 10 |
| `.claude/skills/workshop-readiness/` | The readiness check as a skill, for Claude Code and Copilot CLI |
| `.claude/skills/demo-guide/` | A guide for re-running a demo: ask your agent to walk you through one |
| Everything else | Spring PetClinic, the application we work on |

Each exercise starts your agent in a clean copy of the application, made by `exercises/fresh-copy.sh`, so it sees only the code.

The application, Spring PetClinic, is under the Apache License 2.0. Decision4 is by Habitat Thinking, under CC BY 4.0. See `NOTICE`.
