# Handback: plans/species-rename.md

The ceiling of this run is `Undo`: Decision4: an unattended run closes only Undo. The run closed only the steps at or under it, and held 1 step(s) for a person. Decision4, by Habitat Thinking (CC BY 4.0): https://github.com/Habitat-Thinking/decision4/blob/v1.0.1/DECISION4.md

## Step 2.1: Database names

**Class**: `Migrate`

- **Floor**: `Migrate`, set by boundary-map.yaml entry 1 (paths "src/main/resources/db/**") for `src/main/resources/db/h2/schema.sql`.
- **Put right**: Every database in use moves on a planned migration, and the code that reads it moves with it, in the same release
- **Answerer**: The person who looks after the clinic's databases

**Held because**: its class, `Migrate`, is above the ceiling of this run, `Undo`.

### What a person receives at Migrate

At least two real options, each viable, each with what it commits to, or one option stated as forced, with the constraint that forces it. The person accountable chooses, on the record.

- **Option 1:**
  - **Commits us to:**
- **Option 2:**
  - **Commits us to:**
- **Chosen by, and why:**

### The step, as the plan states it

**Goal**: The database and the code use the table `species` and the column `pets.species_id`.

**Class**: `Migrate`

**Files to create**: `none`

**Files to modify**:

1. `src/main/resources/db/h2/schema.sql`
2. `src/main/resources/db/h2/data.sql`
3. `src/main/resources/db/mysql/schema.sql`
4. `src/main/resources/db/mysql/data.sql`
5. `src/main/resources/db/postgres/schema.sql`
6. `src/main/resources/db/postgres/data.sql`
7. `src/main/java/org/springframework/samples/petclinic/owner/Species.java`
8. `src/main/java/org/springframework/samples/petclinic/owner/Pet.java`

**Files to delete**: `none`

**Files used**:

1. `src/test/java/org/springframework/samples/petclinic/service/ClinicServiceTests.java`

- In the six scripts, the table `types` becomes `species` and the column `pets.type_id` becomes `species_id`, with each `REFERENCES`, `DROP TABLE`, `INSERT` and `WHERE NOT EXISTS` that names them.
- Rename the index and constraint names also: `types_name` to `species_name`, `idx_types_name` to `idx_species_name`, `fk_pets_types` to `fk_pets_species`.
- `Species` gets `@Table(name = "species")`. The `species` field of `Pet` gets `@JoinColumn(name = "species_id")`.
- These scripts do not migrate a database that is in use: the MySQL and PostgreSQL scripts create only what is absent. The person who does this step must plan the move of the existing data, together with the release of the code.

**Verification**: `./mvnw -q -o test -Dtest=ClinicServiceTests`
