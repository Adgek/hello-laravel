# hello-laravel

A Laravel 13 + Livewire app whose home page says "Hello, world". It is a
demo project for the ai-workflow-skills conventions (see `AGENTS.md`).

## Run
Requirements: PHP 8.4, Composer 2, Node 24 with npm, and Docker.

```bash
cp .env.example .env                               # change DB_PORT if 3306 is taken
docker compose -f compose.dev.yml up -d --wait     # MySQL
composer setup                                     # install deps, app key, migrate, build assets
php artisan serve                                  # http://127.0.0.1:8000 shows "Hello, world"
```

`composer run dev` starts the server, queue worker, log tail and Vite together.
`docker compose -f compose.dev.yml down` stops MySQL and keeps its data.

## Test
```bash
php artisan test            # Pest suite, against MySQL (hello_laravel_testing)
docker compose -f compose.dev.yml run --rm test php artisan test --coverage
npx bats tests/deploy.bats  # the deploy script, offline
pre-commit install          # once per clone
pre-commit run --all-files  # gitleaks, whitespace, Pint, Larastan, shellcheck, shfmt
```
Run the first two one after the other: they share the test database.

## Deploy
The server builds the image from its own clone in `~/Claude/hello-laravel` and runs it
from `~/docker/hello-laravel`. The one-time server setup is in the **local-deploy**
skill; the files to copy are in `deploy/`. The app uses port 8012.

On the Mac, once: `cp deploy.example.env deploy.local.env` and fill it in (gitignored).

```bash
git push origin main
scripts/deploy.sh                   # deploys DEPLOY_REF (main)
scripts/deploy.sh <last-good-sha>   # rollback; find the sha in ~/docker/hello-laravel/DEPLOYS.log
```
Each deploy backs the database up to `~/docker/hello-laravel/backups/` first. If a bad
deploy ran migrations, restore that backup as described in local-deploy → Rollback.
