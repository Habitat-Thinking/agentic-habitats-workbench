---
name: workshop-readiness
description: Checks whether this machine is ready for the Agentic Habitats workshop, and which track the person is on for each demo. Use it only when someone asks to check their readiness for the workshop, or to check their tools or environment for the workshop. Do not use it for ordinary coding, building, testing or debugging requests, even in this repository.
---

# Workshop readiness

*This is also the day's first example of a skill. Steps 4 and 5 come back to it.*

A script does the checking, never you. Your job is to run it and explain what it found, in plain words.

## 1. Ask before the sign-in check

The script can send one short prompt to each installed harness (Claude Code, Copilot CLI), with Sonnet, asking for one word back. It costs a few tokens of the person's plan. Ask first, in one sentence:

> The check can send one short test prompt to each installed agent, to see you're signed in. It uses a few tokens. Shall I include it?

- If they say yes: run `readiness/readiness.sh --json --signin`.
- If they say no, or don't answer: run `readiness/readiness.sh --json --no-signin`.

Run it from the repository's root. It can take a few minutes, because it builds PetClinic and runs its tests. Say so before you start.

## 2. Explain the result

The JSON has `checks` (each with `status` ok, missing or warn, and a `message`) and `demos` (each with a `track` and a `gap`).

1. **Start with the morning.** The demos with a `step` from 0 to 6 are the morning's. For each, say the step, the demo's name and the person's track: Run it, Work it or Review it.
2. **Then the gaps.** For every check that is `missing` or `warn`, one line: what's missing and the fix, from its `message`, in plain words. Leave out the checks that are `ok`, unless they ask.
3. **Then the rest of the day,** briefly: the demo table, by track.
4. **End with the reassurance:** no one needs an agent to take part. The review track works from the approved takes in `review/` and the published episodes, and everyone does the bets, the cards and the walls. Ask for help before the first step, or, on your own, start from `WORKSHOP.md`.

The tracks:

- **Run it:** you can run the exercise as shown.
- **Work it:** you do the exercise with your own agent, and part of it from the review material.
- **Review it:** you work from the review material and the published episode.

## 3. What you never do

- Never install anything, update anything, change a setting, or sign anyone in. Say what to do; the person does it.
- Never read or print a token, a configuration file or an environment value, to check something the script didn't.
- Never run the checks yourself instead of the script, and never change the script to make a check pass.
- If the script fails to run, say so, show its error, and point to `WORKSHOP.md` and the workshop's facilitator.
