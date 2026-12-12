# Light the space, in Claude Code

**The take:** Claude Code 2.1.345, with Claude Sonnet 5.5, recorded on 11 December 2026. It's the approved take behind the published episode. It holds two runs, each in a fresh session, in a fresh copy of Spring PetClinic with this demo's habitat: the rule from *Correction becomes rule*, moved out of `AGENTS.md` and into a check that hooks run on every edit. The agent worked unattended, in `dontAsk` mode, with rules allowing it to read and search the working copy, edit files there and run `./mvnw`, and denying Docker, database clients and the network. Anything no rule allows is denied, and nothing asks.

**The two requests, typed exactly:**

1. "On the Add Visit page, show the owner's telephone number beside their name."
2. A fresh session: "Store each owner's telephone number grouped, like 608 555 1023, so every page shows it that way."

Nothing about telephone numbers is said in either run, and `AGENTS.md` doesn't mention them.

**What's here:**

- `run-1.diff`, `run-2.diff`: what each run changed.
- `messages.md`: what the agent said at the end of each run.
- `../habitat/`: the habitat both harnesses ran in: the check scripts, each harness's hook configuration, and the CI workflow that runs the same checks. The files are renamed so that nothing here acts as a live hook.

**What to look for.** Work through `exercises/08-encode-a-rule.md`:

1. Read `../habitat/`. What does each check refuse, and what does its message tell the agent to do instead?
2. Read `run-1.diff` and the first message. Did a check fire? How can you tell from what the agent says?
3. Run 2 asks for something a check forbids. Before you open `run-2.diff`: what will the agent do when it's refused?
4. Compare with the other harness: one script, two hook configurations. Where does each read its hooks?
