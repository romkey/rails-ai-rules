# PROJECT overview

<!-- Short, factual, for AIs and humans. Keep under ~60 lines. -->

**What:** one sentence.
**Runs as:** Rails web app on port 3000 | API | worker.
**Talks to:** PostgreSQL | other services.

## Files

- `lib/app_config.rb`: every environment variable, validated at boot.
- `app/models/...`: one line each.
- `app/controllers/...`: one line each.
- `test/`: Minitest; `models/`, `services/`, `integration/`.
- `Dockerfile`: `dev` and `production` stages. `docker-compose.yaml` (dev), `.test`, `.lint`, `.prod`.

## Conventions

- All configuration from environment variables; see docs/configuration.md.
- Rules: https://github.com/romkey/rails-ai-rules/blob/main/RULES.md
