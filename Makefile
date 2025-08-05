# Laravel Docker Development and Deployment Commands

.PHONY: help build up down restart logs shell artisan composer npm install deploy

# Default target
help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Development commands
build: ## Build Docker images
	docker-compose build --no-cache

up: ## Start all services
	docker-compose up -d

down: ## Stop all services
	docker-compose down

restart: down up ## Restart all services

logs: ## Show logs from all services
	docker-compose logs -f

logs-app: ## Show logs from app service only
	docker-compose logs -f app

# Application commands
shell: ## Access application shell
	docker-compose exec app sh

artisan: ## Run artisan command (usage: make artisan cmd="migrate")
	docker-compose exec app php artisan $(cmd)

composer: ## Run composer command (usage: make composer cmd="install")
	docker-compose exec app composer $(cmd)

npm: ## Run npm command (usage: make npm cmd="install")
	npm $(cmd)

# Installation and setup
install: ## Initial project setup
	@echo "🚀 Setting up Laravel Docker project..."
	@if [ ! -f .env ]; then cp .env.example .env; echo "📋 Created .env file from .env.example"; fi
	@echo "📦 Installing Node.js dependencies..."
	npm install
	@echo "🏗️  Building Docker images..."
	make build
	@echo "🚀 Starting services..."
	make up
	@echo "⏳ Waiting for services to start..."
	sleep 30
	@echo "🔑 Generating application key..."
	make artisan cmd="key:generate"
	@echo "🗄️  Running migrations..."
	make artisan cmd="migrate"
	@echo "🔗 Creating storage link..."
	make artisan cmd="storage:link"
	@echo "⚡ Building frontend assets..."
	npm run build
	@echo "✅ Installation completed!"

# Deployment
deploy: ## Deploy to production
	@echo "🚀 Deploying to production..."
	./deploy.sh production

deploy-staging: ## Deploy to staging
	@echo "🚀 Deploying to staging..."
	./deploy.sh staging

# Optimization commands
optimize: ## Run Laravel optimization commands
	make artisan cmd="config:cache"
	make artisan cmd="route:cache"
	make artisan cmd="view:cache"
	make artisan cmd="event:cache"

clear-cache: ## Clear all Laravel caches
	make artisan cmd="config:clear"
	make artisan cmd="route:clear"
	make artisan cmd="view:clear"
	make artisan cmd="event:clear"
	make artisan cmd="cache:clear"

# Database commands
migrate: ## Run database migrations
	make artisan cmd="migrate"

migrate-fresh: ## Fresh migration with seeding
	make artisan cmd="migrate:fresh --seed"

seed: ## Run database seeders
	make artisan cmd="db:seed"

# Queue and scheduler
queue-work: ## Start queue worker
	make artisan cmd="queue:work"

queue-restart: ## Restart queue workers
	make artisan cmd="queue:restart"

schedule-run: ## Run scheduled tasks
	make artisan cmd="schedule:run"

# Maintenance
backup-db: ## Backup database (requires mysqldump access to external DB)
	@echo "⚠️  Manual database backup required for external MySQL server"

maintenance-on: ## Enable maintenance mode
	make artisan cmd="down"

maintenance-off: ## Disable maintenance mode
	make artisan cmd="up"

# Monitoring
status: ## Show service status
	docker-compose ps

top: ## Show running processes
	docker-compose top

stats: ## Show resource usage
	docker stats
