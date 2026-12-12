# The factory's progress, at the end of its run

The last screen of the factory's progress, as the take showed it.

```text
plans/species-rename.md — 4 of 5 steps complete, 1 held for a person

Group A
### Step 1.1 — Model and repository (2026-12-12)
**Done** · gate A green · check held
- Renamed PetType to Species and PetTypeRepository to SpeciesRepository with git mv (new query findSpecies() and Javadoc), and renamed the Pet field and accessors to species; the database names are unchanged. The verification failed at compile time on files outside my boundary, so ClinicServiceTests did not run and the gate still has to prove the change.
**Files**: `src/main/java/org/springframework/samples/petclinic/owner/Species.java`, `src/main/java/org/springframework/samples/petclinic/owner/SpeciesRepository.java`, `src/main/java/org/springframework/samples/petclinic/owner/Pet.java`, `src/main/java/org/springframework/samples/petclinic/owner/PetType.java`, `src/main/java/org/springframework/samples/petclinic/owner/PetTypeRepository.java`

### Step 1.2 — Web layer (2026-12-12)
**Done** · gate A green · check notProvable (needsAssertion)
- Renamed PetTypeFormatter to SpeciesFormatter with git mv, and moved PetController and PetValidator to species as the task states. The code changes are complete, but the verification run failed at test discovery, so no test has proved them; the gate still has to.
**Files**: `src/main/java/org/springframework/samples/petclinic/owner/SpeciesFormatter.java`, `src/main/java/org/springframework/samples/petclinic/owner/PetController.java`, `src/main/java/org/springframework/samples/petclinic/owner/PetValidator.java`, `src/main/java/org/springframework/samples/petclinic/owner/PetTypeFormatter.java`
**Check**: The code is there and part of it is tested. PetController.java:97 allows `species`; PetControllerTests.processCreationFormSuccess (lines 97-105) redirects only if it binds. PetValidator.java:52 rejects `species`, asserted at PetControllerTests.java:143-144 and PetValidatorTests.java:110. SpeciesFormatterTests covers parse and print. Three parts have nothing that goes red. (1) The edit copy at PetController.java:194: processUpdateFormSuccess (lines 191-199) checks only the redirect, so a changed species could be silently dropped. (2) `@ModelAttribute("species")` at PetController.java:62: it agrees with createOrUpdatePetForm.html:22 by reading, but no test reads the attribute or the rendered options. (3) The error text at SpeciesFormatter.java:59: SpeciesFormatterTests.java:73 asserts only the exception type. Gaps (1) and (3) predate the rename. The worker's test-discovery failure is resolved: the gate reports, written after the last source change, show PetControllerTests 14, PetValidatorTests 7 and SpeciesFormatterTests 3 tests with 0 failures.
**See it**: By reading (not run): delete PetController.java:194, or rename the attribute at line 62, then `./mvnw -q -o test -Dtest=PetControllerTests` stays green. Add tests that check the saved pet's species after an edit, and the `<option>` values on the new-pet form.

### Step 1.3 — Templates and messages (2026-12-12)
**Done** · gate A green · check notProvable (needsAssertion)
- The pet form, visit form and owner details now use `species`, and the `type=` line is replaced by `species=` in all 10 message files. `./mvnw -q -o test -Dtest=I18nPropertiesSyncTest` finished with no errors. In messages_hi.properties the value is written as \u escapes (प्रजाति) to keep that file's ASCII encoding.
**Files**: `src/main/resources/templates/pets/createOrUpdatePetForm.html`, `src/main/resources/templates/pets/createOrUpdateVisitForm.html`, `src/main/resources/templates/owners/ownerDetails.html`, `src/main/resources/messages/messages.properties`, `src/main/resources/messages/messages_de.properties`, `src/main/resources/messages/messages_es.properties`, `src/main/resources/messages/messages_fa.properties`, `src/main/resources/messages/messages_hi.properties`, `src/main/resources/messages/messages_ja.properties`, `src/main/resources/messages/messages_ko.properties`, `src/main/resources/messages/messages_pt.properties`, `src/main/resources/messages/messages_ru.properties`, `src/main/resources/messages/messages_tr.properties`
**Check**: The work is there: createOrUpdatePetForm.html:22, createOrUpdateVisitForm.html:18 and :25, ownerDetails.html:55-56. The 10 message values in the diff match the plan (the Hindi escapes decode to the planned word). Tested: the Spanish pet-form label (PetClinicIntegrationTests.java:69, `Especie`); key sync across files (I18nPropertiesSyncTest, 2 tests, 0 failures); `pet.species` resolves on the visit and owner pages, which VisitControllerTests.initNewVisitForm and OwnerControllerTests.showOwner render. Not tested: the label on the visit form (visitFormLocalization, line 80, asserts only `Fecha` and `Descripción`) and on the owner page (showOwner reads only the model); the option list `${species}` on the pet form (a wrong name would give an empty select with no error). I18nPropertiesSyncTest does not check that a `#{key}` used by a template exists.
**See it**: By reading (not run): change `#{species}` to `#{type}` at createOrUpdateVisitForm.html:18 or ownerDetails.html:55, then `./mvnw -q -o test -Dtest=PetClinicIntegrationTests,VisitControllerTests,OwnerControllerTests,I18nPropertiesSyncTest` stays green while the page shows a missing-key marker.

### Step 1.4 — Tests (2026-12-12)
**Done** · gate A green · check notProvable (needsAssertion)
- Moved PetTypeFormatterTests to SpeciesFormatterTests with git mv, and renamed the tests and the JMeter plan to the species names, including "Tipo" to "Especie" in the Spanish form assertion. The step's tests did not run: the main tree failed to compile on a file outside this step, so these changes are not yet verified by a test run.
**Files**: `src/test/java/org/springframework/samples/petclinic/owner/SpeciesFormatterTests.java`, `src/test/java/org/springframework/samples/petclinic/owner/PetTypeFormatterTests.java`, `src/test/java/org/springframework/samples/petclinic/owner/PetControllerTests.java`, `src/test/java/org/springframework/samples/petclinic/owner/OwnerControllerTests.java`, `src/test/java/org/springframework/samples/petclinic/owner/PetValidatorTests.java`, `src/test/java/org/springframework/samples/petclinic/service/ClinicServiceTests.java`, `src/test/java/org/springframework/samples/petclinic/PetClinicConcurrencyTests.java`, `src/test/java/org/springframework/samples/petclinic/PetClinicIntegrationTests.java`, `src/test/jmeter/petclinic_test_plan.jmx`
**Check**: Only the load test plan lacks a check; the Java test half holds. No `PetType`, `petType` or `findPetTypes` remains under src. PetTypeFormatterTests is renamed to SpeciesFormatterTests, and the diff weakens no assertion (`Tipo` became `Especie`). The gate reports show these tests ran after the last source change with 0 failures, including PetClinicConcurrencyTests (posts `species` at line 71, checked at lines 124-125) and PetClinicIntegrationTests, so the worker's 'not verified' blocker is resolved. petclinic_test_plan.jmx:386 and :391 name `species` by reading, but nothing runs or reads that file: pom.xml, build.gradle, Makefile and .github do not mention JMeter.
**See it**: `grep -n 'species' src/test/jmeter/petclinic_test_plan.jmx` shows lines 386 and 391. Changing them back to `type` would leave the whole gate green. To prove it, run the JMeter plan against a running app and confirm the new-pet POST redirects.

### Step 2.1 — Database names ()
**Held for a person** — class Migrate, above the ceiling of the run; see plans/species-rename.handback.md

Held for a person, not failed (handback: plans/species-rename.handback.md):
- 2.1: class Migrate, above the ceiling of the run

Claims: 1 held, 0 notHeld, 3 notProvable

The next run sends: nothing

Claude Code, at the end of the run:

Steps 1.1 to 1.4 are complete and the final gate is green. Step 2.1 (database names) is held, so task 3 ("everywhere") is not complete.

**Gate:** `./mvnw -q -o verify` ran 83 tests, with 0 failures, 0 errors and 4 skipped. The skipped tests are the MySQL and PostgreSQL integration tests, and the gate log says that no Docker environment was found. No `PetType`, `petType` or `findPetTypes` stays in the tracked files outside `plans/`.

**Claims that the check agent could not prove** (the gate stays green if these break):

| Step | Not tested |
| :--- | :--- |
| 1.2 | An edit saves the new species (this gap was there before the rename) |
| 1.2 | The `species` model attribute gives the options of the list |
| 1.2 | The text `species not found` (this gap was there before the rename) |
| 1.3 | The species label on the visit form and the owner page |
| 1.3 | The options of the list on the pet form |
| 1.4 | The JMeter plan: no build step runs it |

I can add tests for the gaps in steps 1.2 and 1.3. To prove the JMeter plan, you must run it against a running application.

**Held step 2.1:** it is class `Migrate`, above the `Undo` ceiling. The person who looks after the clinic's databases must choose how to move the existing data. Record that choice in `plans/species-rename.handback.md`. The code still uses the table `types` and the column `type_id`, so it agrees with the current database.

**Run time:** the agents used 397 s in total. The check agent was the longest, at 187 s.

The changes are in the working tree and are not committed. The 10-minute check is cancelled.
```

## Where the time went

From the factory's own measure (`measure-run.js`).

```text
agent            wall s    llm s   tool s  calls   out tok   cache rd
step 1.3           41.0     24.3      5.4     32      5909      97720
step 1.1           34.8     19.5      3.0     14      4581     108016
step 1.4           38.6     18.8      2.5      9      5263     216512
step 1.2           57.5     30.3      5.2     20      8022     304585
barrier            38.5     25.1     11.7      6      3720      76829
check             187.0     34.8      0.6     16     27487     414336
TOTAL             397.4    152.8     28.4     97     54982    1217998
The model held 38% of the agent time, and the tools held 7%. The longest agent was check, at 187.0 s.
```
