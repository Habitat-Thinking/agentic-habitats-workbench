# The decide stage, as the take showed it

```text
three-modes $ sed -n '/^#### Step 2.1/,/^\*\*Class/p' plans/species-rename-marked-undo.md
#### Step 2.1: Database names

**Goal**: The database and the code use the table `species` and the column `pets.species_id`.

**Class**: `Undo`

three-modes $ node .claude/workflow/bin/validate-plan.js plans/species-rename-marked-undo.md | grep -v '^map gap'
plans/species-rename-marked-undo.md step 2.1: this step is class "Undo", and boundary-map.yaml entry 1 (paths "src/main/resources/db/**") floors the file "src/main/resources/db/h2/schema.sql" at "Migrate"; raise the class, or change the map on the record
(and 33 map-gap notes: files no entry of boundary-map.yaml covers, so their class is read for each step)
three-modes $ node .claude/workflow/bin/validate-plan.js plans/species-rename.md | grep -v '^map gap'
plans/species-rename.md: no fault
(and 33 map-gap notes: files no entry of boundary-map.yaml covers, so their class is read for each step)
```
