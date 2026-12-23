GO ?= go
ADHCL ?= adhcl
ADHCL_VERSION := v0.3.0
SPEC := eventmodeling.hclspec.md
DESIGN := design
# Every zero influence of the design model is claimed in this operating range.
DESIGN_CONTEXT := context.accepted_edits
# design-first checks the commits since this ref forked from HEAD.
BASE ?= origin/main

.DEFAULT_GOAL := help

.PHONY: help check design-check design-first gate-test adhcl-install hooks

help: ## List available commands.
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_-]+:.*##/ {printf "%-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

check: design-check design-first gate-test ## Run every gate. CI runs this target.

design-check: ## Validate the design model and match its specification version.
	@version=$$(sed -n '1s/^# Event Modeling HCL Specification //p' $(SPEC)); \
	test -n "$$version" || { echo "design-check: no version in the first line of $(SPEC)" >&2; exit 1; }; \
	grep -qF "title = \"Event Modeling HCL Specification $$version\"" $(DESIGN)/*.ad.hcl || { \
		echo "design-check: $(SPEC) is $$version, but no source in $(DESIGN)/ cites that version." >&2; \
		echo "Update the design model for $$version first (CONTRIBUTING.md)." >&2; \
		exit 1; \
	}
	@report=$$(mktemp); \
	trap 'rm -f "$$report"' EXIT; \
	if $(ADHCL) validate --context $(DESIGN_CONTEXT) $(DESIGN) >"$$report" 2>&1; then \
		echo "design-check: adhcl reports no errors ($$(grep -c '^- warning' "$$report") warnings; see '$(ADHCL) validate --context $(DESIGN_CONTEXT) $(DESIGN)')"; \
	else \
		cat "$$report" >&2; \
		exit 1; \
	fi

design-first: ## Fail if a spec change since BASE comes before its design change.
	@sh scripts/check-design-first.sh --base "$(BASE)"

gate-test: ## Test the design-first gate.
	@sh scripts/test-check-design-first.sh

adhcl-install: ## Install the pinned adhcl validator with Go.
	$(GO) install github.com/axiomatic-design-hcl/adhcl/cmd/adhcl@$(ADHCL_VERSION)

hooks: ## Install the commit-msg hook that runs the design-first gate.
	git config core.hooksPath .githooks
