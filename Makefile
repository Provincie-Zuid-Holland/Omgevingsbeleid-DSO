.DEFAULT_GOAL := help
default: help;
.PHONY: help uv-upgrade generate check check-fix format fix test testx testcase coverage
RUN := uv run

help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

uv-upgrade: ## Upgrade all locked dependencies
	uv lock --upgrade
	uv sync


MAIN_FILE ?= ./input/01-initial
OUTPUT_DIR ?= ./output/
generate: ## Generate a publication from MAIN_FILE into OUTPUT_DIR for testing purposes
	@$(RUN) python -m dso.cmds generate $(MAIN_FILE) $(OUTPUT_DIR)

check: ## Check without fixing via Ruff
	$(RUN) ruff check dso/ tests/

check-fix: ## Fix issues found by Ruff
	$(RUN) ruff check --fix dso/ tests/

format: ## Format code via Ruff
	$(RUN) ruff format dso/ tests/

fix: check-fix format ## Fix and Format the code via Ruff

test: ## Run the unit tests
	$(RUN) pytest tests/unit/

testx: ## Run the unit tests verbose
	$(RUN) pytest tests/unit/ -v

testcase: ## Run tests matching a name, e.g. make testcase case=test_name
	@test -n "$(case)" || (echo "Usage: make testcase case=<test_name>"; exit 1)
	$(RUN) pytest tests/unit/ -k "$(case)"

coverage: ## Run tests with coverage and make a HTML report
	$(RUN) pytest tests/unit/ --cov=dso --cov-report=html
