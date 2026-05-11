# Contributing

Thanks for taking the time to contribute! This repository is primarily a
personal cheat sheet, but PRs that fix typos, improve clarity, or add
new MongoDB recipes are very welcome.

## Local setup

```bash
git clone https://github.com/chrisindark/mongo-getting-started.git
cd mongo-getting-started
npm install
```

## Conventions

- **Markdown**: linted with [`markdownlint-cli2`][m] (config in
  [`.markdownlint.jsonc`](./.markdownlint.jsonc)).
- **Formatting**: [Prettier][p] (config in
  [`.prettierrc.json`](./.prettierrc.json)). Run before committing:

  ```bash
  npm run format
  ```

- **Shell scripts**: must pass [`shellcheck`][s] and start with
  `#!/usr/bin/env bash` + `set -euo pipefail`.
- **Commit messages**: prefer [Conventional Commits][cc] (`docs:`,
  `chore:`, `fix:`, `feat:`).

[m]: https://github.com/DavidAnson/markdownlint-cli2
[p]: https://prettier.io
[s]: https://www.shellcheck.net/
[cc]: https://www.conventionalcommits.org/

## Before opening a PR

```bash
npm run lint
```

CI runs the same checks (Prettier, markdownlint, shellcheck) on every
push and pull request — see [`.github/workflows/lint.yml`](./.github/workflows/lint.yml).
