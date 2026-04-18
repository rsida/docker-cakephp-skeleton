.DEFAULT_GOAL := help

include .env
export

PHP = docker compose exec php
COMPOSER = docker compose exec php composer
CAKE = docker compose exec php php bin/cake.php

# ─────────────────────────────────────────────
#  Bootstrap
# ─────────────────────────────────────────────

.PHONY: install
install: _env up _wait-db ## Create a new CakePHP 5 project and run first-time setup
	@if [ -f composer.json ]; then \
		echo "CakePHP already installed, skipping create-project."; \
	else \
		docker run --rm \
			-v $(CURDIR):/project \
			-e COMPOSER_ALLOW_SUPERUSER=1 \
			composer:2 sh -c "composer create-project --prefer-dist --ignore-platform-reqs cakephp/app:^5 /tmp/cake --no-interaction && cp -rn /tmp/cake/. /project/"; \
	fi
	$(MAKE) fix-perms
	$(CAKE) migrations migrate
	@echo ""
	@echo "Installation complete. Application available at: https://$(APP_DOMAIN)"

.PHONY: setup
setup: _env up _wait-db ## Set up an existing project (composer install + migrate)
	$(COMPOSER) install
	$(MAKE) fix-perms
	$(CAKE) migrations migrate

# ─────────────────────────────────────────────
#  Docker lifecycle
# ─────────────────────────────────────────────

.PHONY: up
up: ## Start all containers
	docker compose up -d --build

.PHONY: down
down: ## Stop and remove containers
	docker compose down

.PHONY: restart
restart: down up ## Restart all containers

.PHONY: ps
ps: ## Show running containers
	docker compose ps

.PHONY: logs
logs: ## Follow container logs (Ctrl+C to stop)
	docker compose logs -f

# ─────────────────────────────────────────────
#  Application
# ─────────────────────────────────────────────

.PHONY: shell
shell: ## Open a bash shell in the PHP container
	docker compose exec php bash

.PHONY: cake
cake: ## Run a CakePHP console command  — usage: make cake CMD="cache clear_all"
	$(CAKE) $(CMD)

.PHONY: composer
composer: ## Run a Composer command  — usage: make composer CMD="require vendor/package"
	$(COMPOSER) $(CMD)

.PHONY: bake
bake: ## Scaffold code with CakePHP Bake  — usage: make bake CMD="all Users"
	$(CAKE) bake $(CMD)

.PHONY: test
test: ## Run PHPUnit tests
	$(PHP) vendor/bin/phpunit

# ─────────────────────────────────────────────
#  Database
# ─────────────────────────────────────────────

.PHONY: db-migrate
db-migrate: ## Run database migrations
	$(CAKE) migrations migrate

.PHONY: db-seed
db-seed: ## Run database seeds
	$(CAKE) migrations seed

.PHONY: db-rollback
db-rollback: ## Rollback the last migration
	$(CAKE) migrations rollback

.PHONY: db-shell
db-shell: ## Open a MariaDB shell
	docker compose exec mariadb mariadb -u$(DB_USER) -p$(DB_PASSWORD) $(DB_NAME)

# ─────────────────────────────────────────────
#  Cache & Permissions
# ─────────────────────────────────────────────

.PHONY: cc
cc: ## Clear all CakePHP caches
	$(CAKE) cache clear_all

.PHONY: fix-perms
fix-perms: ## Fix write permissions on tmp/ and logs/
	docker compose exec php chmod -R 777 tmp logs

# ─────────────────────────────────────────────
#  Utilities
# ─────────────────────────────────────────────

.PHONY: check-network
check-network: ## Verify the external Traefik network exists
	@docker network inspect $(TRAEFIK_NETWORK) > /dev/null 2>&1 \
		&& echo "Network '$(TRAEFIK_NETWORK)' exists." \
		|| (echo "ERROR: Network '$(TRAEFIK_NETWORK)' not found. Create it with: docker network create $(TRAEFIK_NETWORK)" && exit 1)

.PHONY: hosts
hosts: ## Show the /etc/hosts entry required for local dev
	@echo "Add the following line to your /etc/hosts file:"
	@echo "127.0.0.1  $(APP_DOMAIN) mail.$(APP_DOMAIN)"

.PHONY: help
help: ## Display this help message
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n\nTargets:\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

# ─────────────────────────────────────────────
#  Internal helpers
# ─────────────────────────────────────────────

.PHONY: _env
_env:
	@test -f .env || (cp .env.example .env && echo ".env created from .env.example — review it before continuing.")

.PHONY: _wait-db
_wait-db:
	@echo "Waiting for MariaDB to be ready..."
	@until docker compose exec mariadb mariadb -u$(DB_USER) -p$(DB_PASSWORD) -e "SELECT 1" > /dev/null 2>&1; do \
		printf '.'; sleep 1; \
	done
	@echo " MariaDB is ready."
