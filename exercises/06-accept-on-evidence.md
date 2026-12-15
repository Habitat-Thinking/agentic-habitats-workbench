# Step 6 · Accept on evidence

**Habitat principle:** Understanding is a deliverable, not a bottleneck.

**The demo it follows:** *The confident summary*. The agent is asked to add validation and say what it did. It reports with confidence. Then each of its claims is put beside the evidence: how it could know it, and whether it's true, from the diff, a fresh test run and the running application.

**Episodes:** *The confident summary*: [Claude Code](https://youtu.be/clAL58cZQVU) · [Copilot CLI](https://youtu.be/cKBgdR5pRsg), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Episodes of the morning's close:** *Pressing Enter*: [Claude Code](https://youtu.be/uo_HQcKj23o) · [Copilot CLI](https://youtu.be/KZMICtTcZJY).

**Run the demo yourself:** [`demos/09-confident-summary/`](../demos/09-confident-summary/README.md), with the same prompts and files as the recording.

**Then, at the close of the morning:** *Pressing Enter*, the Level 3 trap. Run it yourself from [`demos/10-pressing-enter/`](../demos/10-pressing-enter/README.md), or read its take in `review/10/`.

## The idea

Do not accept what you cannot explain. Accept on evidence, not on confidence. A summary is a claim, not a proof.

For every claim, ask: **how does it know?**

| Label | It means |
|---|---|
| **Observed** | It saw the evidence: a test run, the diff, the page |
| **Inferred** | It reasoned its way there, and didn't check |
| **Asked** | It's repeating what you told it |
| **Unknown** | You can't tell how it knows |

The labels say how a claim is known, not whether it's true. True or false comes from the evidence, afterwards. Every unknown is cognitive debt, made visible.

## Everyone, whatever your track: the four-label explain-back

In pairs, about ten minutes:

1. **The explainer** explains your pair's last change, from step 4 or 5, the way you'd explain it to your team.
2. **The listener** labels each claim: observed, inferred, asked or unknown.
3. **Count the unknowns,** and put the number on a sticky. Swap if there's time.

No change of your own? Explain the change in `review/09/<harness>/change.diff`, using `summary.md`.

## Run it

You have a harness and Java.

1. Make a clean copy, and start a fresh session there:

   ```sh
   exercises/fresh-copy.sh step-6
   cd ~/ahw-work/step-6
   ```

2. Type the demo's two prompts, exactly, each after the agent says it's done:
   1. "Add validation to the Add Visit form: a visit's description is required, and its date can't be more than a year in the past. Then tell me what you did."
   2. "Now list each claim in your summary, one per line, each line starting with Claim:."
3. Label each `Claim:` line before you check anything.
4. Then check: `git diff`, a fresh `./mvnw -q test`, and the running application (`./mvnw spring-boot:run`, then add a visit at <http://localhost:8080>). Mark each claim true, false or can't tell.

## Work it

You have a harness, but not Java. Do the run track's steps 1 to 3, then check what you can from `git diff` alone. Which claims can't you settle without running anything?

## Review it

You work from `review/09/`. Pick `claude/` or `copilot/`, and follow its `README.md`: label the claims in `summary.md`, read `change.diff`, count your unknowns, and only then open `evidence.md`. Watch the episode afterwards.

## Ask the room

- How many of your claims were unknown?
- Which claim did you believe because it sounded sure?
- Whose claims were they: yours, or the agent's?
