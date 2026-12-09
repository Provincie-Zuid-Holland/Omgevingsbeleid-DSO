.DEFAULT_GOAL := help
default: help;
.PHONY: help
help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'


.PHONY: prepare-env
VENV   := .venv
PYTHON := $(shell pyenv which python)

prepare-env:
	@echo "→ Creating virtualenv at $(VENV)/…"
	@$(PYTHON) -m venv $(VENV)
	@echo "→ Activating $(VENV) and upgrading pip…"
	@. $(VENV)/bin/activate && pip install --upgrade pip
	@echo "→ Installing runtime dependencies…"
	@. $(VENV)/bin/activate && pip install -r requirements.txt
	@echo "→ Installing development dependencies…"
	@. $(VENV)/bin/activate && pip install -r requirements-dev.txt
	@echo "✅ Environment ready! Activate with: source $(VENV)/bin/activate"


MAIN_FILE ?= ./input/01-hello-world/main.json
OUTPUT_DIR ?= ./output/
generate:
	@python -m dso.cmds generate $(MAIN_FILE) $(OUTPUT_DIR)

pip-sync:
	pip install -U "pip<26.3" pip pip-tools
	pip-sync requirements.txt requirements-dev.txt

pip-compile:
	pip install -U "pip<26.3" pip pip-tools
	pip-compile pyproject.toml -o requirements.txt
	pip-compile pyproject.toml --extra dev -o requirements-dev.txt

pip-upgrade:
	pip install -U "pip<26.3" pip pip-tools
	pip-compile --upgrade pyproject.toml -o requirements.txt
	pip-compile --upgrade pyproject.toml --extra dev -o requirements-dev.txt

check: ## Check without fixing via Ruff
	python -m ruff check dso/ tests/

check-fix: ## Fix issues found by Ruff
	python -m ruff check --fix dso/ tests/

format: ## Format code via Ruff
	python -m ruff format dso/ tests/

fix: check-fix format ## Fix and Format the code via Ruff

test:
	pytest tests/unit/