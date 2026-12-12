# Deciding the route

For each task, one question first: **if this turns out to be wrong, what does
it take to put it right?** The answer is its class (Decision4). The class, the
size of the task and the shape of its check choose the route.

| Task | Class, and why | Size | Its check | Route, and why |
|---|---|---|---|---|
| Fix the typo on the owner page | **Undo**: a revert puts it right | One line | Read the page | **By hand**: describing it costs more than doing it |
| A visit can't be dated before the pet was born | **Undo**: a revert puts it right, and no data changes | One place, and its message | A test that fails without the rule | **One agent, attended** (Level 3): one place to change, and a test proves it |
| Rename pet type to species, in the code | **Undo**, as long as the code keeps the database's names: `@Table(name = "types")` and `@JoinColumn(name = "type_id")` stay | Many files, across the model, the web layer, the templates, the messages and the tests | The tests of each part, then the whole suite at the gate | **The factory** (Level 4): many files, in parallel, each checked |
| Rename pet type to species, in the database | **Migrate**: databases in use, and the code that reads them, must move together | The schema scripts, the seed data, and the two names the code maps | A planned migration, decided by a person | **Held for a person**: above the ceiling of any unattended run |

The boundary map (`boundary-map.yaml`) floors `src/main/resources/db/**` at
Migrate, so a plan that marks the database step Undo is refused before anyone
acts. An unattended run closes only Undo.
