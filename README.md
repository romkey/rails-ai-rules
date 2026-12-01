# rails-ai-rules

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Rules for AI assistants writing my Ruby on Rails applications, and template
files they start from. The Rails counterpart of
[python-ai-rules](https://github.com/romkey/python-ai-rules); CI and releases
follow [pdxhackerspace/ci-workflows](https://github.com/pdxhackerspace/ci-workflows).

> **AI disclosure:** This project was written by AI under human oversight,
> following [python-ai-rules](https://github.com/romkey/python-ai-rules/blob/main/RULES.md),
> adapted to itself.

## What's here

| Path | What it is |
|------|------------|
| [RULES.md](RULES.md) | The rules. Point an AI at this file. |
| [templates/](templates/) | Files to copy over a fresh `rails new`: Dockerfile, dev/test/lint/prod compose files, CI and release workflows, RuboCop, pre-commit, gitleaks, Renovate, `AppConfig`, `.env` checks, docs skeletons |
| [UPGRADING.md](UPGRADING.md) | Fixes repos set up under older rules must apply |
| [CHANGELOG.md](CHANGELOG.md) | Changes to the rules |

The templates were taken from
[macvlan-registry](https://github.com/pdxhackerspace/macvlan-registry), the
first app built under these rules, where they are tested end to end.

## What the rules cover

- **How the AI works:** no invented APIs, ask before adding services or gems,
  run the tests and lint before claiming success, say what wasn't tested,
  look up current versions, review RuboCop autocorrections.
- **Ruby and Rails:** newest versions, Bundler, RuboCop + Brakeman +
  bundler-audit, configuration from environment variables validated at boot
  with a complete `.env.example`, one authorization concern for UI and API.
- **Tests:** Minitest with an 80% coverage floor, real PostgreSQL, no network.
- **Databases:** PostgreSQL by default, migrations applied by an explicit
  service, no background job system until one is needed.
- **Docker:** dev, test, lint and production compose files; a non-root,
  read-only production image.
- **Tooling:** pre-commit for YAML, workflows, shell, Dockerfile and secrets;
  shared ci-workflows; Renovate; protected `main` with one `ci` check.
- **Releases:** the newest `v*` tag is the version, cut by a manual workflow
  run; image on ghcr.io.
- **Docs:** README layout, badges, AI disclosure, CHANGELOG, configuration
  reference, a short overview for AIs.

## Using it

Tell your AI assistant: "Follow
https://github.com/romkey/rails-ai-rules/blob/main/RULES.md", or copy
[templates/AGENTS.md](templates/AGENTS.md) into the project.

By hand: run `rails new` with the flags in RULES.md §1, copy `templates/`
over it, then replace `my-app` / `my_app` / `OWNER` and the example settings
in `lib/app_config.rb`.

## License

[MIT](LICENSE)
