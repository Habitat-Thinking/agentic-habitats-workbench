# Step 11 · Promote by rebuilding

**Habitat principle:** Anyone can steer the work; answering for it takes understanding.

**Levels 4 and 5.** Factories between tiers start at Level 4. At Level 5 you set the limits and read the evidence.

**The demo it follows:** *Promote by rebuilding*. A week after reception's page was built, the gallery reads the record of every call and flags it: used most mornings, by several people, and copied once. A custodian decides to promote it, on a card. The factory rebuilds it into the curated tier, from the prototype's own examples. The step that changes the page people use is held for the custodian. Every example the prototype passed, the rebuild passes. Then the custodian rewires the prototype by hand. (The week of use in the demo is a seeded record, made for the demo.)

**Episodes:** *Promote by rebuilding*: [Claude Code](https://youtu.be/1ZJePQlyks0) · [Copilot CLI](https://youtu.be/fui1xjGT5uE), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Run the demo yourself:** [`demos/19-promote/`](../demos/19-promote/README.md), with the same prompts and files as the recording.

## The idea

**Promotion is a rebuild, not a move.** Moving a tool below the line moves code nobody there has read. Rebuilding makes code a custodian can answer for, proven against the prototype's own examples. A custodian must understand what they will answer for: accountability must not exceed comprehension, below the line as well as above it.

Use raises a tool's class. Once people rely on a page every morning, changing it is no longer Undo: putting it right means a revert *and* a word with the people who use it.

## Everyone, whatever your track: the promotion card

In pairs, about twelve minutes, for your tool from step 10 (or the page in `review/18/`):

```text
TOOL       what it is, and where it lives
EVIDENCE   who uses it, how often, and who copied it
TO         the tier it goes to, and its custodian
CLASS      of the promotion, with the reason
EXAMPLES   what the rebuild must pass: cases, each with its input and what should show
OUT        what stays out, and why
DECISION   (left empty: it's the custodian's)
```

The hardest line is **EXAMPLES**. A description isn't an example. Write cases: for this data, on this date, the tool shows this.

## Run it

You have a harness, Docker (for the clinic's views), and your tool from step 10.

1. With `world/world.sh up` and `vibe` running, capture two of your examples for real: the views' answer for a case, and what your tool shows for it.
2. Ask your agent, in a fresh session, to write a test for each example that the rebuild would have to pass. Read the tests: do they check what your card says?

## Work it, or Review it

Write the card for the page in `review/18/<harness>/`, from what's there: `page.md` is what it shows, and `record.md` is the start of its evidence. What would you need to see before you'd promote it?

Then compare with the demo's own promotion, in `review/19/<harness>/`: the gallery's flag, the custodian's card, the rebuild, and the step held for a person.

## Ask the room

- What evidence would convince your custodian?
- Which examples would the rebuild have to pass?
- What did you leave out, and why?
