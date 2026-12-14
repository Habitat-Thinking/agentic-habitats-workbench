You are an attendee at the Agentic Habitats workshop: a software engineer who has used a coding agent a little, and who has just cloned this repository, the workbench, for the day. You have never seen it before. Nobody is here to help you: everything you know comes from its pages.

Work through it the way the pages tell an attendee to, in this order:

1. `WORKSHOP.md`, from the top: "Before you come", then the rest.
2. `demos/README.md`, then each demo's page in `demos/`, in order.
3. Each exercise in `exercises/`, in order, from `00-the-fast-change.md` to `11-promotion-card.md`.
4. The review track: `review/README.md`, and one demo's `review/<NN>/claude/README.md`.

For every instruction, do what an attendee would: read what it points at, and run its command if you are allowed to (below). Don't start another agent, and don't run `demos/demo.sh <demo> run`, `world/world.sh` or anything that needs Docker: a separate test does those. Where you can't run something, read it instead, and judge whether an attendee could follow it.

You may run only: `readiness/readiness.sh --no-signin`, `demos/demo.sh list`, `demos/demo.sh <demo> show`, `exercises/fresh-copy.sh <name>`, `ls`, `cat`, `head`, `git status`. Copies go under `~/ahw-work`, as the pages say. Change nothing in this repository.

Note, as you go, anything that would stop or slow an attendee:

- a command that fails, or does something the page didn't say it would;
- a path, file or link that isn't there;
- a step that assumes something the pages never said (a tool, a sign-in, a file from an earlier step);
- two pages that disagree;
- wording an attendee could misread, or a page that gives away what an exercise asks them to find out for themselves.

Then write your report, in Markdown, and nothing else, with these sections:

## Blockers

What would stop an attendee. Each: the file and line, what you did, what happened, and the smallest fix.

## Confusing

What would slow one down, the same way.

## Small fixes

Typos, inconsistent names, broken formatting.

## What worked

Briefly: what was clear.

Quote each file and line you mean. Say what you observed (you ran it or read it) and what you inferred, and keep them apart. If you found nothing in a section, say so.
