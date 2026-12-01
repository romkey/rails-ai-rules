# Rails Project Rules for AI Assistants

Rules for AI assistants writing Ruby on Rails applications for romkey and
pdxhackerspace. Follow every rule unless the human says otherwise. Templates
live in [`templates/`](templates/); copy them and fill them in rather than
inventing new ones.

This is the Rails counterpart of
[python-ai-rules](https://github.com/romkey/python-ai-rules/blob/main/RULES.md):
same principles, Rails tools. CI and releases follow
[pdxhackerspace/ci-workflows](https://github.com/pdxhackerspace/ci-workflows);
where the two disagree, ci-workflows wins (§8, §9).

Canonical URL: https://github.com/romkey/rails-ai-rules/blob/main/RULES.md

## 0. How to work

- **Never invent APIs.** Gem methods, options, environment variables and
  protocol details come from the gem's docs or source; link the source in a
  comment when it isn't obvious. If you can't find it, ask.
- **Ask before adding** a framework, a service (database, queue, cache,
  Redis, Sidekiq) or a gem that Rails or an existing gem already covers.
- **Prove it before claiming it.** Run the tests and lint (§13) before saying
  something works. Say plainly what you did not test, e.g. "tests pass; not
  tried against the real Authentik".
- **Never trust your memory for versions.** Look up current releases of Ruby,
  Rails, gems, images and actions (see §8).
- **Review autocorrections.** `rubocop -a` is safe; `rubocop -A` is not (it
  turns optional `params[:x]` into `params.expect(:x)`, which raises). Run
  the tests after any autocorrect.
- **When first applying these rules to a repo**, new or existing, ask the
  owner which license to use (§11) before adding or changing `LICENSE`.
- **Never expose secrets.** Don't put real secret values in code, tests,
  docs, commit messages, PR text, issues or chat, and don't print `.env`.
  Configuration comes from the environment (§2). If you find a real secret in
  the repo or its history, stop and tell the owner to rotate it; rewriting
  history doesn't make it secret again.
- Small, focused commits with messages that say why. `main` is protected:
  work on a branch and open a pull request; never push to `main`. Don't
  push, merge, tag or release without being asked.

## 1. Repository layout

```
app/  config/  db/  lib/  test/   the Rails app
lib/app_config.rb                 every environment variable, validated
scripts/                          check-env-example.rb, check-env-secrets.rb
bin/lint                          every Ruby lint check
docs/                             configuration.md, overview.md
.github/workflows/                ci.yaml, release.yaml
Gemfile  Gemfile.lock  .ruby-version  Dockerfile  .dockerignore
docker-compose.yaml  docker-compose.test.yaml  docker-compose.lint.yaml
docker-compose.prod.yaml  .env.example  renovate.json  .pre-commit-config.yaml
.rubocop.yml  .yamllint.yaml  .hadolint.yaml  .gitleaks.toml  .gitignore
README.md  CHANGELOG.md  LICENSE  SECURITY.md  AGENTS.md (+ CLAUDE.md symlink)
```

- The repo name is lowercase with hyphens and is also the image name
  (`my-app`); the Rails app name is the same in snake_case (`my_app`).
- Start a new app with `rails new` (current Rails), then copy the templates
  over it. Skip what the app doesn't use rather than deleting it later:
  `--database=postgresql --skip-git --skip-docker --skip-kamal --skip-ci
  --skip-devcontainer --skip-rubocop` and, unless needed, `--skip-solid
  --skip-action-mailer --skip-action-mailbox --skip-action-text
  --skip-active-storage --skip-action-cable --skip-jbuilder --skip-system-test
  --skip-javascript`. The templates replace the generated Docker, CI and
  RuboCop setup.
- Delete `config/master.key` and `config/credentials.yml.enc`: secrets come
  from the environment, not Rails credentials.

## 2. Ruby and Rails

- **Version:** the newest Ruby with an official `ruby:X.Y.Z-slim-trixie`
  image, and the newest Rails. `.ruby-version`, the Gemfile's
  `ruby file: '.ruby-version'` and the Dockerfile's `ARG RUBY_VERSION` always
  name the same version; change them together.
- **Bundler**, with `Gemfile.lock` committed and the `x86_64-linux` and
  `aarch64-linux` platforms in it. Lock in Docker
  (`docker run --rm -v "$PWD":/app -w /app ruby:X.Y.Z-slim-trixie bundle lock`)
  when Ruby isn't installed locally.
- **RuboCop** with `rubocop-rails` and `rubocop-minitest`, config from the
  template's `.rubocop.yml`: every new cop, single quotes, 120 columns, no
  `frozen_string_literal` comments. Fix findings rather than disabling cops;
  when a disable is right, put it on the line with the reason.
- **Brakeman** and **bundler-audit** pass with no warnings.
- **Configuration comes from environment variables**, read once at boot into
  `AppConfig` (template: `lib/app_config.rb`), which validates every value
  and raises an error naming the variable. Secrets have no defaults. It lives
  in `lib/` loaded with `config.autoload_lib_once`, and
  `config/initializers/app_config.rb` calls `AppConfig.current` so a bad
  value stops the app at boot (skipped under `SECRET_KEY_BASE_DUMMY`, which
  asset precompilation sets). Elsewhere read `AppConfig.current`, never `ENV`.
  Each variable is described in `docs/configuration.md`.
- **Generate and maintain `.env.example`.** It lists every environment
  variable the project uses: everything the app reads, what compose services
  need (e.g. `POSTGRES_PASSWORD`), and credentials for tooling, each with a
  comment and a dummy value, never a real one. Optional ones are commented
  out (`# PORT=3000`). Update it in the same change that adds, renames or
  removes a variable. `scripts/check-env-example.rb` fails if the app reads a
  variable it doesn't list. Values containing `$` (bcrypt hashes) go in single
  quotes, which both dotenv and Compose read literally.
- **Logging** with `Rails.logger`, to stdout in production. Never log secrets
  or full request bodies; add sensitive parameter names to
  `filter_parameters`.
- Keep controllers thin: logic in models and plain service objects
  (`app/services/<area>/<verb>.rb` with a `.call`) that are easy to test.
  Plain Ruby that doesn't need Rails goes in `lib/`. Rescue specific
  exceptions; never `rescue Exception` or an empty rescue.
- Time zone-aware times (`Time.current`, never `Time.now`), timeouts on every
  network call.
- **Authorization** in one concern shared by the web UI and the API, so the
  rules cannot drift. Look records up through a scope of what the current
  user may see (`visible_widgets.find(id)`), so someone else's record is a
  404.
- Server-rendered HTML first. Add JavaScript (importmap, Turbo, Stimulus)
  only when a page needs it; a strict Content Security Policy is easier
  without it.

## 3. Dependencies

- Prefer Rails and the standard library. Add a gem only when it removes real
  work, is maintained, and is widely used; say why in the PR.
- Gemfile entries take pessimistic constraints at the current minor
  (`'~> 2.4'`); `Gemfile.lock` pins exact versions. Development and test
  tools go in their groups.
- Lint tools that are not Ruby (yamllint, actionlint, ShellCheck, hadolint,
  gitleaks) are pinned in `.pre-commit-config.yaml`, not the Gemfile.

## 4. Tests

- Minitest in `test/`, fixtures, `ActionDispatch::IntegrationTest` for
  controllers and the API. SimpleCov with branch coverage; the suite fails
  under 80% line coverage. New code comes with tests; a bug fix comes with a
  test that failed before it.
- Tests are fast and deterministic: no real network (WebMock with
  `disable_net_connect!(allow_localhost: true)`), no sleeping (`travel_to`),
  no dependence on order. Stub external services at their boundary
  (`OmniAuth.config.test_mode` for sign-in).
- Test configuration goes in `config/environments/test.rb`, set into `ENV`
  before the initializers read it, with dummy values marked `# not-a-secret`.
  Tests that need other settings swap `AppConfig.current`.
- Every authorization boundary gets a test: a user reaching another user's
  record, a user using an admin-only option.
- Tests run against a real PostgreSQL (§5), in Docker locally and as a
  service container in CI, never SQLite standing in.
- A script the app ships (e.g. for another system to call) is tested by
  running it against the app served by Puma on port 0 inside the test.

## 5. Databases

- Don't add one unless the app needs persistent, shared or queryable state;
  ask first.
- **PostgreSQL** is the default: current major `postgres:N-trixie` image,
  the `pg` gem, connection from `DB_HOST`/`DB_PORT`/`DB_USERNAME`/
  `DB_PASSWORD`/`DB_NAME` (the names `rails-ci.yml` sets) with
  `DATABASE_URL` as an override (template: `config/database.yml`). Use
  Postgres types where they fit (`inet`, `macaddr`, `jsonb`) and enforce
  uniqueness with indexes, not only validations.
- Schema changes are reversible migrations committed with `db/schema.rb`,
  applied by the explicit `migrate` service in production (`db:prepare`),
  never on container start and never by hand.
- Mount Postgres 18+ data at `/var/lib/postgresql`, not `.../data`.
- **SQLite** only when the owner agrees it fits: one process, small data,
  nothing else reads it.
- No Redis, Sidekiq or Solid Queue until a job actually needs to run outside
  a request. Derive time-based state on read (`expires_at <= now`) instead of
  a job that flips a column.

## 6. Docker

Everything runs in Docker with nothing else installed. Use the template's
[`Dockerfile`](templates/Dockerfile) and four compose files unchanged except
for names, ports, image pins and added services:

| File | Use | Services |
|------|-----|----------|
| `docker-compose.yaml` | development: `docker compose up` | `db`, `app`, working tree mounted |
| `docker-compose.test.yaml` | tests, as CI runs them | `db` (tmpfs), `test` |
| `docker-compose.lint.yaml` | lint, as CI runs it | `lint` (`bin/lint`), `secrets` (gitleaks) |
| `docker-compose.prod.yaml` | production | `db`, `app` from the released image, `migrate` (profile `tools`) |

Name them exactly so (`.yaml`, never `compose.yaml` or `.yml`); run the
non-dev ones with `docker compose -f <file>`.

- The Dockerfile has a `dev` stage (build tools, all gem groups, ShellCheck;
  the repo is bind-mounted and gems live in a named volume) and a
  `production` stage, last in the file so builds without `--target` get it:
  `BUNDLE_WITHOUT=development:test`, assets precompiled with
  `SECRET_KEY_BASE_DUMMY=1`, bootsnap precompiled, non-root uid 1000,
  `ARG APP_VERSION` baked into `ENV APP_VERSION` and the OCI version label.
  Gems install in a layer before the source is copied.
- Production config comes from `.env` via `env_file`; nothing secret is baked
  into an image (`.dockerignore` excludes `.env*`). The production compose
  file adds a health check, `restart: unless-stopped`, `read_only: true` with
  tmpfs at `/rails/tmp` (owned by uid 1000) and `/tmp`, `cap_drop: [ALL]`
  and `no-new-privileges`.
- `GET /up` (Rails' health check: no auth, no dependencies beyond the
  process) is the health check. When `APP_URL` is `https://`, force SSL but
  exclude `/up` from the redirect.

## 7. Git and pre-commit

- Use [`templates/.gitignore`](templates/.gitignore): ignores `log/`,
  `tmp/`, `coverage/`, `public/assets`, and `.env`/`.env.*` except
  `.env.example`.
- **Secrets never reach the repo.** The pre-commit hooks enforce it:
  - `env-secrets` (`scripts/check-env-secrets.rb`) fails if a value from your
    local `.env` files appears in any committed file. It names the file, line
    and variable, never the value. `not-a-secret` on a line allows it.
  - `gitleaks` checks staged changes for tokens and keys; CI's Lint job and
    the lint compose file's `secrets` service scan the whole history.
    [`.gitleaks.toml`](templates/.gitleaks.toml) exempts only `.env.example`
    and `config/environments/test.rb`; accept a false positive by adding its
    fingerprint to `.gitleaksignore`.
- [`.pre-commit-config.yaml`](templates/.pre-commit-config.yaml) holds the
  file checks (whitespace, large files, private keys, merge conflicts),
  yamllint, actionlint, ShellCheck, hadolint, gitleaks, RuboCop and the two
  `.env` checks. Install the git hook with `pipx run pre-commit install`.
  `bin/lint` runs the Ruby checks (RuboCop, Brakeman, bundler-audit,
  `.env.example`, ShellCheck); the lint compose file runs `bin/lint`.

## 8. GitHub workflows

Start from [`templates/.github/`](templates/.github/) and
[`templates/renovate.json`](templates/renovate.json). Both workflows call the
shared ones in pdxhackerspace/ci-workflows at `@v1`, so CI and releases
cannot drift between projects.

**Versions.** Your training data is months old. Before writing or editing any
workflow, look up the latest release of every action, image and tool, e.g.
`gh api repos/actions/checkout/releases/latest --jq .tag_name`, and use a
major tag (`@v7`) only if it exists
(`gh api repos/actions/checkout/git/ref/tags/v7`). Do the same for Ruby,
Rails, gems, base images and pre-commit hook revs. A Node.js deprecation
warning in a run log means an action is out of date: fix it. Afterwards
Renovate keeps everything current, including `Gemfile.lock`.

**Protected main.** Every change reaches `main` through a pull request, and
only when the required check **`ci`** passes. Apply the ruleset with
ci-workflows' `bin/apply-ruleset main-solo OWNER/REPO` (`main-team` once a
project has more than one maintainer: one approving review). In the repo's
settings also turn on secret scanning with push protection, Dependabot
alerts, private vulnerability reporting, CodeQL default setup, read-only
workflow tokens and branch deletion on merge.

- Never use `paths`/`paths-ignore` on `ci.yaml`; a workflow that doesn't run
  blocks the PR forever.
- The ruleset requires a check named exactly `ci`. A reusable workflow's
  check is named `<caller job> / <called job>`, so `ci.yaml` ends with a
  summary job named `ci` that `needs` every other job and fails unless all
  succeeded.

**ci.yaml** (on pull requests to and pushes to `main`), jobs:

- **Rails**: `rails-ci.yml@v1` with Postgres, `lint-command: bin/lint`,
  `test-command: bin/rails test`, `node-version: ''` when there is no JS.
- **Lint**: `pipx run pre-commit run --all-files` (skipping the hooks that
  need the bundle, which the Rails job covers) and gitleaks over the whole
  history.
- **Production image**: builds the `production` target and boots it
  read-only against a throwaway Postgres until `/up` answers.
- **ci**: the summary.

**release.yaml**: `workflow_dispatch` with `bump` (patch, minor, major),
optional `sha` and `dry_run`, calling `release.yml@v1` with
`image-name: ${{ github.repository_owner }}/<repo>`. Run it from the
Actions tab (**Run workflow**) or `gh workflow run release.yaml -f bump=minor`.

**Speed:** Buildx with the GitHub Actions layer cache
(`cache-from: type=gha`, `cache-to: type=gha,mode=max`); cache pre-commit
environments; `concurrency` with `cancel-in-progress: true` (except
releases); `timeout-minutes` on every job; least-privilege `permissions`,
`contents: read` unless a job needs more.

## 9. Releases

Follows ci-workflows, not python-ai-rules:

- [Semantic versioning](https://semver.org/), tags `vX.Y.Z`; the first release
  is 0.1.0. Breaking (major): removing or renaming an environment variable,
  HTTP endpoint or response field; changing a default that changes behavior;
  a migration without a path for existing data; raising the minimum of
  anything users must provide. Minor: new features, options, endpoints.
  Patch: fixes and dependency updates. Before 1.0.0, breaking changes bump
  the minor.
- **The newest `v*` tag is the version.** There is no version file and no
  commit ever edits a version number. The release workflow computes the next
  version, builds the production image with `APP_VERSION=X.Y.Z+<sha>`,
  pushes `ghcr.io/<owner>/<repo>:latest`, `:X.Y.Z` and `:X`, then tags the
  commit and creates the GitHub Release with generated notes. Read the
  version from `ENV['APP_VERSION']` (`dev` when unset); show it in the UI.
- `main` is always releasable. Merging publishes nothing; someone runs the
  release workflow.
- The shared workflow builds `linux/amd64` only (it sets up no QEMU); ask the
  ci-workflows owner before relying on arm64 images.

## 10. Documentation

**README.md**, in this order:

1. Title and badges (below)
2. One-paragraph introduction
3. AI disclosure (verbatim, below)
4. Project breakdown: what each part of the code does
5. Technical details: how it works, its API, what it talks to
6. Running it (production compose and `.env`), then development with
   Docker, and the test and lint commands
7. License

Badges, in this order, exactly this style. Red means an error: only the CI
badge may show it, and only because a build failed. Never color a badge red
for any other reason, including a brand color (Ruby's and Rails' logos are
red; their badges are blue):

```markdown
[![CI](https://github.com/OWNER/REPO/actions/workflows/ci.yaml/badge.svg)](https://github.com/OWNER/REPO/actions/workflows/ci.yaml)
[![Ruby 4.0](https://img.shields.io/badge/ruby-4.0-blue?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails 8.1](https://img.shields.io/badge/rails-8.1-blue?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
```

The Ruby and Rails badges name the major.minor in `.ruby-version` and
`Gemfile.lock`. For another license, use its SPDX id in the license badge
(`License-Apache--2.0-yellow`). Add a release badge once tagged:
`https://img.shields.io/github/v/release/OWNER/REPO?color=blue`. Any other
badge uses `blue` (info) or `lightgrey` (neutral), never red or a shade of it.

AI disclosure:

```markdown
> **AI disclosure:** This project was written by AI under human oversight,
> following [these rules](https://github.com/romkey/rails-ai-rules/blob/main/RULES.md).
```

**CHANGELOG.md**: [Keep a Changelog](https://keepachangelog.com/) format,
`## [Unreleased]` at the top. Add to it with every change. Because releases
commit nothing, entries stay under Unreleased; the GitHub Release notes are
the per-version record. Move entries under a version heading by PR when it
helps readers.

**docs/configuration.md**: every environment variable: default (or
required), allowed values and meaning.

**docs/overview.md**: under ~60 lines, for AIs and humans. What the project
is, how it runs, the file map, each file in one line, conventions.

**AGENTS.md** (with `CLAUDE.md` a symlink to it): tells AI tools to follow
these rules and records the rules version the repo follows ("Follows
rails-ai-rules vX.Y.Z"), plus project-specific traps.

## 11. License

- Default: MIT, in `LICENSE`, `Copyright (c) <year> John Romkey`.
- The first time these rules are applied to a repo, ask the owner: "MIT, or
  a different license?" If different, use that license's official text
  (`gh api licenses/<spdx-id-lowercase> --jq .body`) and never copy the MIT
  `LICENSE`. Match the README badge and License section to it.
- Never change an existing repo's license without the owner's explicit
  confirmation; if it already has one, ask whether to keep it.

## 12. Keeping repos current

These rules change. When you re-scan a repo that already follows them, read
[UPGRADING.md](UPGRADING.md) and apply every entry newer than the version in
the repo's `AGENTS.md`, then update that line. When you change these rules
in a way existing repos must follow, add an entry to UPGRADING.md in the
same PR.

## 13. Before finishing

- `docker compose -f docker-compose.test.yaml run --rm test` passes.
- `docker compose -f docker-compose.lint.yaml run --rm lint` passes, and
  `pre-commit run --all-files` passes.
- For Dockerfile or dependency changes,
  `docker compose -f docker-compose.prod.yaml build` succeeds and the image
  boots read-only and answers `/up`.
- `.env.example`, README, docs and CHANGELOG reflect the change.
- Changes are on a branch with a PR open, not on `main`.
- You've told the human what you did not test.
