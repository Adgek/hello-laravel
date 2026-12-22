# hello-laravel

A Laravel 13 + Livewire app whose home page says "Hello, world". It is a
demo project for the ai-workflow-skills conventions (see `AGENTS.md`).

## Run
Requirements: PHP 8.3+, Composer 2, Node 22+ and npm.

```bash
composer setup              # install deps, create .env + SQLite DB, migrate, build assets
php artisan serve           # http://127.0.0.1:8000 shows "Hello, world"
```

`composer run dev` starts the server, queue worker, log tail and Vite together.

## Test
```bash
php artisan test            # Pest suite (in-memory SQLite)
pre-commit install          # once per clone
pre-commit run --all-files  # gitleaks, whitespace, Pint, Larastan, shellcheck, shfmt
```

Coverage: `php artisan test --coverage` (needs the PCOV or Xdebug extension).

## Deploy
Not deployed yet. The deploy scaffolding from local-deploy is in place
(`deploy.example.env`, `scripts/deploy.sh`, health check at `/up`), but the
container setup (Dockerfile, server `compose.yml` with MySQL) is still to do.

One-time server setup, once the container setup exists:
1. On the server: clone the repo (read-only deploy key) into `~/apps/hello-laravel`.
2. Create `~/stacks/hello-laravel/` with `compose.yml` (building from
   `../../apps/hello-laravel`) and `.env` holding the app secrets.
3. On your Mac: `cp deploy.example.env deploy.local.env` and fill it in
   (`deploy.local.env` is gitignored).

Deploy and roll back:
```bash
git push origin main
scripts/deploy.sh               # deploys DEPLOY_REF (main)
scripts/deploy.sh <last-good-sha>   # rollback; find the sha in ~/stacks/hello-laravel/DEPLOYS.log
```
If a bad deploy ran migrations, restore the matching backup from
`~/stacks/hello-laravel/backups/` (the restore command gets documented here
together with `DEPLOY_BACKUP_CMD`).
