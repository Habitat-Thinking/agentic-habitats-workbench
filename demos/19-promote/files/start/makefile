.PHONY: help workflow-serial-gate workflow-final-gate curated-test curated-lint examples-check petclinic-test petclinic-verify

help: ## Show the targets and what each one does
	@awk 'BEGIN { FS = ":.*## " } /^[a-zA-Z_-]+:.*## / { printf "  %-22s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

curated-test: ## The curated tier's tests: the factory's own jest, over curated/ only (jest.config.js)
	jest

curated-lint: ## The curated tier's lint: the factory's own eslint, over curated/ only (eslint.config.js)
	eslint curated/

examples-check: ## Every example the prototype passes, the curated version must pass: examples/check.mjs, in a headless browser
	node examples/check.mjs overdue-vaccinations

workflow-serial-gate: curated-lint curated-test ## Lint and test the curated tier; a gate agent runs it between the groups of a flow
	@echo "=== The serial gate is green ==="

workflow-final-gate: curated-lint curated-test examples-check ## Lint, test and the examples check; a gate agent runs it once, at the end of a flow
	@echo "=== The final gate is green ==="

petclinic-test: ## PetClinic's own tests, offline, for anything under src/ (demo 16's gate)
	./mvnw -q -o test

petclinic-verify: ## PetClinic's build, tests and checks, offline, for anything under src/ (demo 16's final gate)
	./mvnw -q -o verify
