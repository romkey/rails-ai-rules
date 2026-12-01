# Upgrading

Changes that repos following an older version of these rules must apply,
newest first. Each entry is headed by the version that introduced it. Apply
every entry newer than the version in the repo's AGENTS.md, then update it.

## Unreleased: no red badges

Red is only for an error. Recolor the Ruby and Rails badges in `README.md`
from their brand reds to `blue`:

```markdown
[![Ruby 4.0](https://img.shields.io/badge/ruby-4.0-blue?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails 8.1](https://img.shields.io/badge/rails-8.1-blue?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
```

Any other badge colored red, or a shade of red, for a reason other than a
failed build becomes `blue` or `lightgrey`.
