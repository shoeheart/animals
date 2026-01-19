.PHONY: help setup up down restart logs console test typecheck migrate seed clean

# Default target
.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
NC := \033[0m # No Color

## help: Show this help message
help:
	@echo "$(BLUE)Things v2 - Development Commands$(NC)"
	@echo ""
	@echo "$(GREEN)Setup:$(NC)"
	@echo "  make setup       - Initial project setup"
	@echo ""
	@echo "$(GREEN)Docker:$(NC)"
	@echo "  make up          - Start all services"
	@echo "  make down        - Stop all services"
	@echo "  make restart     - Restart all services"
	@echo "  make logs        - View logs (all services)"
	@echo "  make logs-web    - View web server logs"
	@echo "  make logs-worker - View Sidekiq logs"
	@echo ""
	@echo "$(GREEN)Development:$(NC)"
	@echo "  make console     - Open Rails console"
	@echo "  make routes      - Show all routes"
	@echo "  make bash        - Open bash shell in web container"
	@echo ""
	@echo "$(GREEN)Database:$(NC)"
	@echo "  make db-create   - Create databases"
	@echo "  make migrate     - Run migrations"
	@echo "  make seed        - Seed database"
	@echo "  make db-reset    - Reset database (WARNING: deletes data)"
	@echo "  make db-console  - Open PostgreSQL console"
	@echo ""
	@echo "$(GREEN)Testing:$(NC)"
	@echo "  make test        - Run all tests"
	@echo "  make test-models - Run model tests"
	@echo "  make test-api    - Run API tests"
	@echo "  make coverage    - Run tests with coverage report"
	@echo ""
	@echo "$(GREEN)Quality:$(NC)"
	@echo "  make typecheck   - Run Sorbet type checker"
	@echo "  make lint        - Run RuboCop"
	@echo "  make format      - Auto-fix RuboCop issues"
	@echo ""
	@echo "$(GREEN)Cleanup:$(NC)"
	@echo "  make clean       - Stop services and remove volumes"
	@echo ""

## setup: Initial project setup
setup:
	@echo "$(BLUE)Running initial setup...$(NC)"
	@chmod +x setup.sh
	@./setup.sh

## up: Start all services
up:
	@echo "$(GREEN)Starting services...$(NC)"
	@docker-compose up

## down: Stop all services
down:
	@echo "$(YELLOW)Stopping services...$(NC)"
	@docker-compose down

## restart: Restart all services
restart:
	@echo "$(YELLOW)Restarting services...$(NC)"
	@docker-compose restart

## logs: View logs from all services
logs:
	@docker-compose logs -f

## logs-web: View web server logs
logs-web:
	@docker-compose logs -f web

## logs-worker: View Sidekiq logs
logs-worker:
	@docker-compose logs -f sidekiq

## console: Open Rails console
console:
	@docker-compose exec web rails console

## routes: Show all routes
routes:
	@docker-compose exec web rails routes

## bash: Open bash shell in web container
bash:
	@docker-compose exec web bash

## db-create: Create databases
db-create:
	@echo "$(GREEN)Creating databases...$(NC)"
	@docker-compose exec web rails db:create

## migrate: Run migrations
migrate:
	@echo "$(GREEN)Running migrations...$(NC)"
	@docker-compose exec web rails db:migrate

## seed: Seed database
seed:
	@echo "$(GREEN)Seeding database...$(NC)"
	@docker-compose exec web rails db:seed

## db-reset: Reset database (WARNING: deletes all data)
db-reset:
	@echo "$(YELLOW)WARNING: This will delete all data!$(NC)"
	@echo "Press Ctrl+C to cancel, or wait 5 seconds to continue..."
	@sleep 5
	@docker-compose exec web rails db:reset

## db-console: Open PostgreSQL console
db-console:
	@docker-compose exec db psql -U postgres -d things_development

## test: Run all tests
test:
	@echo "$(GREEN)Running tests...$(NC)"
	@docker-compose exec web rspec

## test-models: Run model tests
test-models:
	@docker-compose exec web rspec spec/models

## test-api: Run API tests
test-api:
	@docker-compose exec web rspec spec/requests/api

## coverage: Run tests with coverage report
coverage:
	@docker-compose exec web rspec --format documentation
	@echo "$(GREEN)Coverage report generated in coverage/index.html$(NC)"

## typecheck: Run Sorbet type checker
typecheck:
	@echo "$(GREEN)Running type checker...$(NC)"
	@docker-compose exec web srb tc

## lint: Run RuboCop
lint:
	@echo "$(GREEN)Running RuboCop...$(NC)"
	@docker-compose exec web rubocop

## format: Auto-fix RuboCop issues
format:
	@echo "$(GREEN)Auto-fixing RuboCop issues...$(NC)"
	@docker-compose exec web rubocop -A

## clean: Stop services and remove volumes (WARNING: deletes all data)
clean:
	@echo "$(YELLOW)WARNING: This will delete all data including database!$(NC)"
	@echo "Press Ctrl+C to cancel, or wait 5 seconds to continue..."
	@sleep 5
	@docker-compose down -v
	@echo "$(GREEN)Cleanup complete$(NC)"

# Utility targets (not listed in help)
.PHONY: up-daemon build

up-daemon:
	@docker-compose up -d

build:
	@docker-compose build

rebuild:
	@docker-compose build --no-cache
