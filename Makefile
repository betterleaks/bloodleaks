ifndef BLOOD
BLOOD := $(shell command -v blood 2>/dev/null || ([ -x "$(HOME)/.blood/bin/blood" ] && echo "$(HOME)/.blood/bin/blood") || echo blood)
endif
ENTRY       ?= bloodleaks.main
BINARY      ?= bloodleaks
PREFIX      ?= $(HOME)/.local
BINDIR      ?= $(PREFIX)/bin
BUILD_FLAGS ?=
TEST_FLAGS  ?=
ARGS        ?=

.DEFAULT_GOAL := build
.PHONY: all build build-dev run check lint test test-release test-cli test-failed ci install uninstall clean help

all: check test build ## Run check, test, and build

build: ## Build release binary (./bloodleaks)
	$(BLOOD) build --release $(ENTRY) -o $(BINARY) $(BUILD_FLAGS)

build-dev: ## Build debug binary (./bloodleaks)
	$(BLOOD) build --dev $(ENTRY) -o $(BINARY) $(BUILD_FLAGS)

run: ## Run CLI via blood run (pass ARGS="fs .")
	$(BLOOD) run --dev $(ENTRY) -- $(ARGS)

check: ## Type-check the workspace
	$(BLOOD) check

lint: ## Run Blood linter across the workspace
	$(BLOOD) lint

test: ## Run all tests (pass TEST_FLAGS="-k foo")
	$(BLOOD) test $(TEST_FLAGS)

test-release: ## Run all tests with release optimizations
	$(BLOOD) test --release $(TEST_FLAGS)

test-cli: ## Run CLI package (bl_cli) tests
	$(BLOOD) test bl_cli $(TEST_FLAGS)

test-failed: ## Re-run previously failed tests
	$(BLOOD) test --failed $(TEST_FLAGS)

ci: check lint test ## Run check, lint, and test

install: build ## Build and install binary to $(BINDIR)/$(BINARY)
	install -d "$(BINDIR)"
	install -m 0755 "$(BINARY)" "$(BINDIR)/$(BINARY)"

uninstall: ## Remove installed binary from $(BINDIR)/$(BINARY)
	rm -f "$(BINDIR)/$(BINARY)"

clean: ## Remove built binaries
	rm -f "$(BINARY)" "bl_cli/$(BINARY)"

help: ## Show available targets and variables
	@echo "Usage: make [target] [VAR=value ...]"
	@echo ""
	@echo "Targets:"
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-14s %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "Variables:"
	@echo "  BLOOD        Blood CLI executable (default: $(BLOOD))"
	@echo "  BINARY       Output binary path (default: $(BINARY))"
	@echo "  PREFIX       Install prefix (default: $(PREFIX))"
	@echo "  BINDIR       Install directory (default: $(BINDIR))"
	@echo "  BUILD_FLAGS  Extra flags for blood build"
	@echo "  TEST_FLAGS   Extra flags for blood test (e.g. TEST_FLAGS=\"-k banner\")"
	@echo "  ARGS         Arguments forwarded by make run (e.g. ARGS=\"fs .\")"
