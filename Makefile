.PHONY: help start stop restart status logs health setup format lint test test-cov clean

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

start: ## Start all services
	docker compose up --build -d

stop: ## Stop all services
	docker compose down

restart: ## Restart all services
	docker compose down && docker compose up --build -d

status: ## Show service status
	docker compose ps

logs: ## Show service logs (use: make logs s=api)
	@if [ -z "$(s)" ]; then docker compose logs --tail=50; else docker compose logs --tail=50 $(s); fi

health: ## Check all services health
	@echo "--- API ---" && curl -sf http://localhost:8000/health || echo "API: DOWN"
	@echo "\n--- OpenSearch ---" && curl -sf http://localhost:9200/_cluster/health || echo "OpenSearch: DOWN"
	@echo "\n--- PostgreSQL ---" && docker compose exec -T postgres pg_isready -U curator || echo "PostgreSQL: DOWN"
	@echo "\n--- Ollama ---" && curl -sf http://localhost:11434/api/tags || echo "Ollama: DOWN"

setup: ## Install Python dependencies with UV
	uv sync --all-extras

format: ## Format code with Ruff
	uv run ruff format src/ tests/

lint: ## Lint and type check
	uv run ruff check src/ tests/
	uv run mypy src/

test: ## Run tests
	uv run pytest

test-cov: ## Run tests with coverage
	uv run pytest --cov=src --cov-report=html

clean: ## Clean up everything (containers, volumes, caches)
	docker compose down --volumes --remove-orphans
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	rm -rf .pytest_cache .mypy_cache .ruff_cache htmlcov .coverage
