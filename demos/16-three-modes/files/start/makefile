.PHONY: help workflow-serial-gate workflow-final-gate

help: ## Show the targets and what each one does
	@awk 'BEGIN { FS = ":.*## " } /^[a-zA-Z_-]+:.*## / { printf "  %-22s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

workflow-serial-gate: ## Compile and run the tests, offline; a gate agent runs it between the groups of a flow
	./mvnw -q -o test
	@echo "=== The serial gate is green ==="

workflow-final-gate: ## Build, test and verify the whole project, offline; a gate agent runs it once, at the end of a flow
	./mvnw -q -o verify
	@echo "=== The final gate is green ==="
