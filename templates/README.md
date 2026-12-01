# my-app

[![CI](https://github.com/OWNER/my-app/actions/workflows/ci.yaml/badge.svg)](https://github.com/OWNER/my-app/actions/workflows/ci.yaml)
[![Ruby 4.0](https://img.shields.io/badge/ruby-4.0-CC342D?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails 8.1](https://img.shields.io/badge/rails-8.1-D30001?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

One paragraph: what it is and who it's for.

> **AI disclosure:** This project was written by AI under human oversight,
> following [these rules](https://github.com/romkey/rails-ai-rules/blob/main/RULES.md).

## Project breakdown

| Part | What it does |
|---|---|

## Technical details

How it works, its API, what it talks to.

## Running it

```bash
cp .env.example .env    # fill it in
docker compose -f docker-compose.prod.yaml run --rm migrate
docker compose -f docker-compose.prod.yaml up -d
```

## Development

```bash
cp .env.example .env
docker compose run --rm app bin/rails db:prepare
docker compose up
docker compose -f docker-compose.test.yaml run --rm test
docker compose -f docker-compose.lint.yaml run --rm lint
docker compose -f docker-compose.lint.yaml run --rm secrets
```

## License

[MIT](LICENSE)
