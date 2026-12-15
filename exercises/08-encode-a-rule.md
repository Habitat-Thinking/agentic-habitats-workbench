# Step 8 · Light the space, not the shot

**Habitat principle:** Tend the habitat deliberately, and often.

**Level 4 · Orchestrating.** You stop approving each step. The environment checks each one.

**The demo it follows:** *Light the space*. The rule from *Correction becomes rule* is gone from `AGENTS.md`. It's now one check script, run by the harness's hooks on every edit, and by CI. Two fresh sessions, with nothing said about telephone numbers: a hook flags the stored digits, and the agent puts it right on its own. A change to the database's scripts is refused before it's made, with what to do instead.

**Episodes:** *Light the space*: [Claude Code](https://youtu.be/MUw-YTNrnAI) · [Copilot CLI](https://youtu.be/jcnuyyT6szQ), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Run the demo yourself:** [`demos/13-light-the-space/`](../demos/13-light-the-space/README.md), with the same prompts and files as the recording.

## The idea

Put the controls in the environment, outside the agent. An agent that enforces its own rules can turn one off. Light the set once, and every take is lit.

| | In `AGENTS.md` | In a hook |
|---|---|---|
| **When it acts** | Read at the start, weighed against everything else | On every edit, every time |
| **What it costs** | In the context on every turn | Nothing until it fires |
| **If it's ignored** | Nobody notices | Refused, and told what to do instead |
| **In CI** | No | The same check |

Say it three times, then encode it. A rule that needs judgement stays in the Markdown. A refusal that says what to do instead is how a habitat teaches.

## Everyone, whatever your track

In pairs, **audit your `AGENTS.md` first** (two minutes). Rules are written for older models and older code, and stay (after Addy Osmani, "Audit your agent files", 2026). Mark every line:

| Mark | When |
|---|---|
| **Keep** | Only a person could tell the agent this: how to run the right checks, the expensive commands, what not to touch. |
| **Encode** | It must always hold. A check should enforce it. |
| **Point at the code** | The code says it better than the sentence does. Name the file instead. |
| **Delete** | It's generic advice, or the agent can see it in the code anyway. |

Then choose **one rule** to encode: one you marked *encode*, or a sticky from step 5. Write down, before you encode it:

1. what the check looks at (a file, a line, a command);
2. what it refuses;
3. **what its message tells the agent to do instead.**

## Run it

You have a harness.

1. Work in your step 5 copy, or a new one: `exercises/fresh-copy.sh step-8`.
2. Write the check as **one script** that takes a file's path and exits non-zero with its message on standard error. Start from the demo's, in `review/13/habitat/`:
   - `check-telephone-grouped.sh`: a check on one file;
   - `check-hook.sh`: how a hook hands the file to the check, and the answer back to each harness.
3. Call it from your harness's hooks:
   - **Claude Code:** `.claude/settings.json`, as in `review/13/habitat/hooks-claude-code.json`. A `PostToolUse` hook on `Edit|Write`; exit code 2 and standard error reach the model.
   - **Copilot CLI:** `.github/hooks/<name>.json`, as in `review/13/habitat/hooks-copilot-cli.json`. A `postToolUse` hook on `edit|create`; JSON on standard output reaches the model.
4. **Delete the rule from `AGENTS.md`.** Commit.
5. Start a fresh session and give a task that would break the rule, without mentioning it. Watch for the hook firing, and the agent recovering on its own.
6. If you have time: the same script as a CI step (`review/13/habitat/ci-workflow.yml`).

## Work it, or Review it

You work from `review/13/`. Read `habitat/` first: what each check refuses, and what its message says. Then follow `claude/` or `copilot/`'s `README.md`: two runs, and what each hook firing did to them. Then write your own rule's check, on paper: what it looks at, what it refuses, and its message.

## Ask the room

- What did your audit delete?
- Which rule couldn't you encode? Why not?
- What did your refusal tell the agent to do instead?
- Who can switch your hook off?
