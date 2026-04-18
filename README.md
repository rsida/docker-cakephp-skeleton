# Docker CakePHP Skeleton

A ready-to-use Docker development environment for **CakePHP 5** applications.

Stack: PHP 8.3-FPM · Nginx (Alpine) · MariaDB 11 · Mailpit · Traefik (external)

---

## Prerequisites

| Requirement | Notes |
|---|---|
| Docker + Docker Compose v2 | `docker compose version` |
| [local-network-multisite](../local-network-multisite) | Traefik reverse proxy must be running |
| [mkcert](https://github.com/FiloSottile/mkcert) | For trusted local HTTPS certificates |

---

## Getting started

### New project (first time)

```bash
# 1. Clone this skeleton
git clone <this-repo> my-app
cd my-app

# 2. Copy and review environment variables
cp .env.example .env
$EDITOR .env

# 3. Add the local domain to /etc/hosts
make hosts
# → 127.0.0.1  cakephp.local mail.cakephp.local

# 4. Verify Traefik network
make check-network

# 5. Install CakePHP, run migrations, start containers
make install
```

After `make install` your app is available at `https://cakephp.local`.

### Existing project

```bash
cp .env.example .env
$EDITOR .env
make setup
```

---

## Available commands

| Command | Description |
|---|---|
| `make install` | Create new CakePHP project, run migrations |
| `make setup` | Set up existing project (composer install + migrate) |
| `make up` | Start containers |
| `make down` | Stop and remove containers |
| `make restart` | Restart all containers |
| `make shell` | Bash shell in PHP container |
| `make cake CMD="..."` | Run any `bin/cake` command |
| `make composer CMD="..."` | Run any `composer` command |
| **`make bake CMD="..."`** | **Scaffold code with CakePHP Bake** |
| `make test` | Run PHPUnit test suite |
| `make db-migrate` | Run pending migrations |
| `make db-seed` | Run database seeds |
| `make db-rollback` | Rollback last migration |
| `make db-shell` | Open MariaDB interactive shell |
| `make cc` | Clear all CakePHP caches |
| `make fix-perms` | Fix `tmp/` and `logs/` write permissions |
| `make logs` | Follow all container logs |
| `make ps` | Show running containers |
| `make check-network` | Verify Traefik network exists |
| `make hosts` | Print the `/etc/hosts` line required |
| `make help` | Display all available targets |

---

## CakePHP Bake — rapid scaffolding

Bake generates controllers, models, templates, and tests from your database schema.

```bash
# Scaffold everything for a "Users" table (model + controller + templates + tests)
make bake CMD="all Users"

# Scaffold only the model
make bake CMD="model Users"

# Scaffold only the controller
make bake CMD="controller Users"

# Scaffold only templates
make bake CMD="template Users"

# List all available bake sub-commands
make bake CMD="--help"
```

> Tip: Run `make db-migrate` first so Bake can introspect your schema.

---

## Architecture

### Services

| Service | Image | Purpose |
|---|---|---|
| `nginx` | `nginx:alpine` | Web server, serves CakePHP and proxies PHP requests |
| `php` | `php:8.3-fpm` (custom) | PHP-FPM with CakePHP extensions, Composer, Xdebug |
| `mariadb` | `mariadb:11` | Relational database |
| `mailer` | `axllent/mailpit` | Local SMTP + web UI for email testing |

### Networks

| Network | Type | Purpose |
|---|---|---|
| `traefik-net` | external (shared) | Traefik routing |
| `internal` | bridge | Isolated services (DB, cache) |

### Xdebug

Xdebug 3 is pre-installed and configured for step debugging on port **9003**.
Set your IDE (e.g. PhpStorm) to listen on that port with IDE key `PHPSTORM`.

To disable Xdebug in production, override `xdebug.ini` with `xdebug.mode=off`.

---

## Environment variables

| Variable | Default | Description |
|---|---|---|
| `APP_NAME` | `cakephp` | Used as Docker container name prefix and Traefik router name |
| `APP_DOMAIN` | `cakephp.local` | Primary application domain |
| `APP_ENV` | `development` | CakePHP environment (`development` / `production`) |
| `TRAEFIK_NETWORK` | `traefik-net` | Name of the external Docker network shared with Traefik |
| `DB_ROOT_PASSWORD` | `root` | MariaDB root password |
| `DB_NAME` | `cakephp` | Database name |
| `DB_USER` | `cakephp` | Database user |
| `DB_PASSWORD` | `cakephp` | Database password |

---

## Related projects

- [local-network-multisite](../local-network-multisite) — Traefik + mkcert infrastructure
- [docker-symfony-skeleton](../docker-symfony-skeleton) — Symfony skeleton
- [docker-sylius-skeleton](../docker-sylius-skeleton) — Sylius e-commerce skeleton
- [docker-wordpress-skeleton](../docker-wordpress-skeleton) — WordPress skeleton
- [docker-woocommerce-skeleton](../docker-woocommerce-skeleton) — WooCommerce skeleton
- [docker-drupal-skeleton](../docker-drupal-skeleton) — Drupal skeleton
- [docker-joomla-skeleton](../docker-joomla-skeleton) — Joomla skeleton
- [docker-prestashop-skeleton](../docker-prestashop-skeleton) — PrestaShop skeleton
- [docker-magento-skeleton](../docker-magento-skeleton) — Magento 2 skeleton
- [docker-laravel-skeleton](../docker-laravel-skeleton) — Laravel skeleton
- [docker-cakephp-skeleton](../docker-cakephp-skeleton) — CakePHP skeleton
- [docker-shopify-skeleton](../docker-shopify-skeleton) — Shopify skeleton
