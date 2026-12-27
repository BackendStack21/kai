# Kai: generated agents and tests. Run `make help` for the targets.

COMPOSE := $(shell if docker compose version >/dev/null 2>&1; then echo "docker compose"; \
	elif command -v docker-compose >/dev/null 2>&1; then echo "docker-compose"; fi)

.DEFAULT_GOAL := help
.PHONY: help agents lint-agents test test-all test-preflight test-installers test-main clean

help: ## Show this help
	@awk -F ':.*## ' '/^[a-z-]+:.*## / { printf "  %-17s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

agents: ## Generate agents/, claude/agents/, and gemini/ from src/
	@python3 tools/build_agents.py

lint-agents: ## Check that generated agents are current and valid
	@python3 tools/build_agents.py --check
	@bash tests/check_agents.sh
	@bash tests/check_gemini_agents.sh
	@bash tests/check_claude_agents.sh
	@python3 tests/check_guardrails.py

test-preflight: lint-agents ## Lint agents and check installer permissions
	@bash tests/check_executables.sh

test-installers: ## Run all three installers in throwaway directories (no Docker)
	@bash tests/check_installers.sh

test-main: ## Run the OpenCode installer in a clean Debian container
	@test -n "$(COMPOSE)" || { echo "[FAIL] Docker Compose not found"; exit 1; }
	@$(COMPOSE) up --build --abort-on-container-exit --exit-code-from tester

test: test-preflight test-installers test-main ## Run everything

test-all: test ## Alias for test

clean: ## Remove test containers
	@test -z "$(COMPOSE)" || $(COMPOSE) down --remove-orphans
