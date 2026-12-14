# Rename pet type to species

Task 3 of `TASKS.md`: "Rename pet type to species, everywhere". `DECIDE.md` routes the code rename as Undo and the database rename as Migrate, held for a person.

## Implementation Plan

### Reference Files

| Pattern                         | Reference file                                                                       |
| :------------------------------ | :----------------------------------------------------------------------------------- |
| Entity                          | `src/main/java/org/springframework/samples/petclinic/owner/PetType.java`             |
| Repository                      | `src/main/java/org/springframework/samples/petclinic/owner/PetTypeRepository.java`   |
| Formatter                       | `src/main/java/org/springframework/samples/petclinic/owner/PetTypeFormatter.java`    |
| Formatter test                  | `src/test/java/org/springframework/samples/petclinic/owner/PetTypeFormatterTests.java` |
| Keys of the message files       | `src/test/java/org/springframework/samples/petclinic/system/I18nPropertiesSyncTest.java` |

### Phase 1: The application says species

**Goal**: the user sees and selects the species of a pet. The database names do not change.

#### Step 1.1: Model and repository

**Goal**: Rename the entity, its repository and the pet property to species.

**Class**: `Undo`

**Files to create**:

1. `src/main/java/org/springframework/samples/petclinic/owner/Species.java`
2. `src/main/java/org/springframework/samples/petclinic/owner/SpeciesRepository.java`

**Files to modify**:

1. `src/main/java/org/springframework/samples/petclinic/owner/Pet.java`

**Files to delete**:

1. `src/main/java/org/springframework/samples/petclinic/owner/PetType.java`
2. `src/main/java/org/springframework/samples/petclinic/owner/PetTypeRepository.java`

**Files used**: `none`

- Names that all parts of this phase share. Use them exactly:
  - Classes: `Species`, `SpeciesRepository`, `SpeciesFormatter`, `SpeciesFormatterTests`.
  - Repository query method: `findSpecies()` (was `findPetTypes()`).
  - Pet property: field `species`, `getSpecies()`, `setSpecies(Species)`.
  - Form field, request parameter, validation error field, model attribute of the list, and message key: `species`.
- The database names do not change: `@Table(name = "types")` and `@JoinColumn(name = "type_id")` stay.
- Other agents change the other parts of this phase at the same time. The tree compiles only when all parts are done. If the verification fails only because of files outside your write lists, report this and do not change those files. The gate proves the phase.
- Use `git mv` for the two renamed files, then edit them.
- `Species` keeps `@Table(name = "types")` and extends `NamedEntity`.
- `SpeciesRepository extends JpaRepository<Species, Integer>`. Its query is `SELECT s FROM Species s ORDER BY s.name` and returns `List<Species>`. Update the Javadoc.
- In `Pet`, rename the field and the accessors. `@JoinColumn(name = "type_id")` stays on the field.

**Verification**: `./mvnw -q -o test -Dtest=ClinicServiceTests`

---

#### Step 1.2: Web layer

**Goal**: The pet form binds and validates `species`.

**Class**: `Undo`

**Files to create**:

1. `src/main/java/org/springframework/samples/petclinic/owner/SpeciesFormatter.java`

**Files to modify**:

1. `src/main/java/org/springframework/samples/petclinic/owner/PetController.java`
2. `src/main/java/org/springframework/samples/petclinic/owner/PetValidator.java`

**Files to delete**:

1. `src/main/java/org/springframework/samples/petclinic/owner/PetTypeFormatter.java`

**Files used**: `none`

- Names that all parts of this phase share. Use them exactly:
  - Classes: `Species`, `SpeciesRepository`, `SpeciesFormatter`, `SpeciesFormatterTests`.
  - Repository query method: `findSpecies()` (was `findPetTypes()`).
  - Pet property: field `species`, `getSpecies()`, `setSpecies(Species)`.
  - Form field, request parameter, validation error field, model attribute of the list, and message key: `species`.
- The database names do not change: `@Table(name = "types")` and `@JoinColumn(name = "type_id")` stay.
- Other agents change the other parts of this phase at the same time. The tree compiles only when all parts are done. If the verification fails only because of files outside your write lists, report this and do not change those files. The gate proves the phase.
- Use `git mv` for the formatter, then edit it: `SpeciesFormatter implements Formatter<Species>`, it reads `SpeciesRepository.findSpecies()`, and the parse error text is `species not found: ` followed by the input.
- `PetController`: inject `SpeciesRepository`; the list method is `populateSpecies()` with `@ModelAttribute("species")`; the allowed field is `species`; the update copies with `setSpecies(pet.getSpecies())`.
- `PetValidator`: check `getSpecies()` and reject the field `species`.

**Verification**: `./mvnw -q -o test -Dtest=PetControllerTests,SpeciesFormatterTests,PetValidatorTests`

---

#### Step 1.3: Templates and messages

**Goal**: Each page shows the word for species and binds `species`.

**Class**: `Undo`

**Files to create**: `none`

**Files to modify**:

1. `src/main/resources/templates/pets/createOrUpdatePetForm.html`
2. `src/main/resources/templates/pets/createOrUpdateVisitForm.html`
3. `src/main/resources/templates/owners/ownerDetails.html`
4. `src/main/resources/messages/messages.properties`
5. `src/main/resources/messages/messages_de.properties`
6. `src/main/resources/messages/messages_es.properties`
7. `src/main/resources/messages/messages_fa.properties`
8. `src/main/resources/messages/messages_hi.properties`
9. `src/main/resources/messages/messages_ja.properties`
10. `src/main/resources/messages/messages_ko.properties`
11. `src/main/resources/messages/messages_pt.properties`
12. `src/main/resources/messages/messages_ru.properties`
13. `src/main/resources/messages/messages_tr.properties`

**Files to delete**: `none`

**Files used**: `none`

- Names that all parts of this phase share. Use them exactly:
  - Pet property: `species`.
  - Form field, model attribute of the list, and message key: `species`.
- Other agents change the other parts of this phase at the same time. The tree compiles only when all parts are done. If the verification fails only because of files outside your write lists, report this and do not change those files. The gate proves the phase.
- In the pet form, the select becomes `select (#{species}, 'species', ${species})`.
- In the visit form and the owner details, `#{type}` becomes `#{species}`, `${pet.type}` becomes `${pet.species}`, and the literal fallback text `Type` becomes `Species`.
- In each message file, replace the `type=` line with the line below, and keep the encoding of the file:
  - `messages.properties`: `species=Species`
  - `messages_de.properties`: `species=Art`
  - `messages_es.properties`: `species=Especie`
  - `messages_fa.properties`: `species=گونه`
  - `messages_hi.properties`: `species=प्रजाति`
  - `messages_ja.properties`: `species=種`
  - `messages_ko.properties`: `species=종`
  - `messages_pt.properties`: `species=Espécie`
  - `messages_ru.properties`: `species=Вид`
  - `messages_tr.properties`: `species=Tür`
- `messages_en.properties` has no such key; do not change it.
- The `type` parameter of the input fragment and the `typeMismatch` keys are not the pet type; do not change them.

**Verification**: `./mvnw -q -o test -Dtest=I18nPropertiesSyncTest`

---

#### Step 1.4: Tests

**Goal**: Each test and the load test plan use the species names.

**Class**: `Undo`

**Files to create**:

1. `src/test/java/org/springframework/samples/petclinic/owner/SpeciesFormatterTests.java`

**Files to modify**:

1. `src/test/java/org/springframework/samples/petclinic/owner/PetControllerTests.java`
2. `src/test/java/org/springframework/samples/petclinic/owner/OwnerControllerTests.java`
3. `src/test/java/org/springframework/samples/petclinic/owner/PetValidatorTests.java`
4. `src/test/java/org/springframework/samples/petclinic/service/ClinicServiceTests.java`
5. `src/test/java/org/springframework/samples/petclinic/PetClinicConcurrencyTests.java`
6. `src/test/jmeter/petclinic_test_plan.jmx`
7. `src/test/java/org/springframework/samples/petclinic/PetClinicIntegrationTests.java`

**Files to delete**:

1. `src/test/java/org/springframework/samples/petclinic/owner/PetTypeFormatterTests.java`

**Files used**: `none`

- Names that all parts of this phase share. Use them exactly:
  - Classes: `Species`, `SpeciesRepository`, `SpeciesFormatter`, `SpeciesFormatterTests`.
  - Repository query method: `findSpecies()` (was `findPetTypes()`).
  - Pet property: field `species`, `getSpecies()`, `setSpecies(Species)`.
  - Form field, request parameter, validation error field, model attribute of the list, and message key: `species`.
- Other agents change the other parts of this phase at the same time. The tree compiles only when all parts are done. If the verification fails only because of files outside your write lists, report this and do not change those files. The gate proves the phase.
- Use `git mv` for the formatter test, then edit it.
- Rename types, calls, variables, test method names and comments that name the pet type (for example, `shouldFindAllPetTypes` becomes `shouldFindAllSpecies`).
- Change the request parameter and the field-error name `type` to `species` in `PetControllerTests`, in `PetClinicConcurrencyTests`, and in the `elementProp` and `Argument.name` of the JMeter plan.
- `FilterType` and `ASSIGNABLE_TYPE` are Spring names; do not change them.
- These tests are the failing tests of this phase. Do not weaken an assertion.
- `PetClinicIntegrationTests.petFormLocalization` asserts the Spanish label of the field: it becomes the Spanish word for species that step 1.3 writes (`Especie`).
- `PetClinicConcurrencyTests` and `PetClinicIntegrationTests` answer at the gate.

**Verification**: `./mvnw -q -o test -Dtest=SpeciesFormatterTests,PetControllerTests,OwnerControllerTests,PetValidatorTests,ClinicServiceTests`

---

#### Phase 1 Outcome

**What changed for the user**: the pages say species in place of type.

**How to evaluate**: the whole suite passes at the gate. On the pet form, the visit form and the owner page, the label is the word for species, and the value saves.

### Phase 2: The database says species

**Goal**: the database names agree with the code.

#### Step 2.1: Database names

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

---

#### Phase 2 Outcome

**What changed for the user**: nothing visible. The table and column names agree with the code.

**How to evaluate**: `ClinicServiceTests` passes, and a person confirms the migration of each database in use.

| Phase | Goal                  | Steps | Evaluation reference |
| ----: | :-------------------- | ----: | :------------------- |
|     1 | Code says species     |     4 | Phase 1 Outcome      |
|     2 | Database says species |     1 | Phase 2 Outcome      |

**Total**: 2 phases, 5 steps.
