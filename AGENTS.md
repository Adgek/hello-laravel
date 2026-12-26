# AGENTS.md

<!-- Copied from ai-workflow-skills/project-setup. -->

## Project
A Laravel hello-world app whose home page says "Hello, world". It exists to
prove the ai-workflow-skills conventions work end to end.

- Stack: Laravel 13 + Livewire 4 (Livewire starter kit) + Pest; MySQL 8.4 everywhere, in Docker
- Status: pre-launch: deploy `main` (not deployed yet)

## Commands
| Task | Command |
|---|---|
| Database | `docker compose -f compose.dev.yml up -d --wait` (first: `cp .env.example .env`) |
| Install | `composer setup` (composer install, `.env`, app key, migrations, `npm install`, `npm run build`) |
| Run locally | `composer run dev` (or `php artisan serve`) |
| Test | `php artisan test` |
| Coverage | `docker compose -f compose.dev.yml run --rm test php artisan test --coverage` |
| Lint / format | `pre-commit run --all-files` |
| Deploy | `scripts/deploy.sh [ref]` (needs `deploy.local.env`) |
| Rollback | `scripts/deploy.sh <last-good-sha>` (see `DEPLOYS.log` on server) |

## How we work
Follow these skills (installed globally): **git-workflow**, **tdd**,
**language-defaults**, **definition-of-done**, **ticket-hygiene**, **local-deploy**.
Open the relevant skill before acting; these rules apply even if you don't:

1. **TDD always.** Red → green → refactor. Paste the failing test output;
   pause for the user's OK at the first red of a ticket. Bugs start with a
   reproducing test. Never delete, skip or weaken a test to get green.
2. **Unit + integration + edge cases.** Every ticket has an integration test
   for its demo path.
3. **Conventional Commits**, one per TDD cycle on the ticket branch; squash-merge
   to `main` as `type(TICKET): summary`.
4. **No demo, no done.** Run the ticket's Demo steps yourself and paste the real
   output in the closing comment before merging.
5. **Don't merge** UI changes, blocked work, unrunnable demos or scope
   deviations; move to Needs Review instead.
6. **Never commit secrets** or local config (`.env`, `deploy.local.env`). gitleaks
   runs on pre-commit; never use `--no-verify`.
7. **Never edit code on the server.** Fix via git and redeploy.
8. **Out of scope = new ticket**, proposed to the user, not extra work.

## Project-specific notes
- Laravel's generated `.gitignore` ignores `/AGENTS.md` and `/CLAUDE.md`; those
  two lines were removed so the agent files are committed. Keep it that way.
- Tests use the MySQL database `hello_laravel_testing` (`phpunit.xml`); local dev uses `hello_laravel`.
- The starter kit came with PHPUnit; it was converted to Pest (`pestphp/pest`,
  `pestphp/pest-plugin-laravel`) as `laravel new --pest` would do.
- Larastan runs at level 7 (`phpstan.neon`, starter-kit default).
- `composer test` also runs Pint and PHPStan; `php artisan test` runs only the tests.
- Health check for deploys: Laravel's built-in `/up`.
- Docker files come from local-deploy's Laravel templates; improve them there too.
