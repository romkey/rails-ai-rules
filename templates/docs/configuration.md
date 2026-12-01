# Configuration

Everything comes from environment variables, read once at boot by
`lib/app_config.rb`. A missing or invalid value stops the app with a message
naming the variable. `.env.example` lists them all with dummy values.

| Variable | Default | Meaning |
|---|---|---|
| `UPSTREAM_TOKEN` | required | Token for the upstream service. |
| `GREETING` | `hello` | |
| `WIDGET_LIMIT` | `10` | 1 to 1000. |
| `SECRET_KEY_BASE` | required in production | Signs cookies. `openssl rand -hex 64`. |
| `PORT` | `3000` | |
| `RAILS_LOG_LEVEL` | `info` | |
| `RAILS_MAX_THREADS` | `3` | Puma threads and database connections. |
| `APP_VERSION` | `dev` | Baked into released images. |
| `POSTGRES_PASSWORD` | required by `docker-compose.prod.yaml` | |
| `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD`, `DB_NAME` | | Database connection. |
| `DATABASE_URL` | none | Overrides the `DB_` settings. |
