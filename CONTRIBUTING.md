# Contributing to Jellyfin IMDb Ratings

Issues and pull requests are welcome!

## Getting Started

1. Fork the repository
2. Create a feature branch from `main`
3. Make your changes
4. Submit a pull request

## Building

```bash
dotnet build --configuration Release
```

## Linting

Run lint checks locally before opening a PR:

```bash
dotnet format whitespace --verify-no-changes
dotnet format style --verify-no-changes --severity warn
```

## Badges

The `coverage-N%` badge is maintained by hand from the `line-rate` that `dotnet test --collect:"XPlat Code Coverage"` writes to its Cobertura report, rounded to a whole percent.

Lint fails when that line coverage, from a Release run, is below **98.5%** (`coverage-minimum` in `.github/workflows/lint.yml`). It is not rounded, so 98.49% fails.

## Reporting Issues

- Search existing issues before opening a new one
- Include Jellyfin version, plugin version, and relevant logs

## Rules

- Keep branches, commits, and PRs focused. Do not mix unrelated local changes into the same PR.
- Use semantic names by default.

## Naming

- Branches: `fix/<scope>-<summary>`, `feat/<scope>-<summary>`, `refactor/<scope>-<summary>`
- Commits: `fix(scope): summary`, `feat(scope): summary`, `refactor(scope): summary`
- PR titles: `fix(scope): summary`, `feat(scope): summary`, `refactor(scope): summary`

## Pull Requests

- Keep changes focused and minimal
- Test against a running Jellyfin instance before submitting
- Describe what your PR changes and why
- Merging to `main` does not publish anything by itself. Add the `release` label before merging to cut a new tag and release; unlabelled changes go out with the next labelled merge

## CI

The workflows in `.github/workflows` call the shared plugin workflows in
[voc0der/jellyfin-plugins](https://github.com/voc0der/jellyfin-plugins/blob/main/plugin-ci/README.md),
which build, test, scan and release every plugin in the catalogue the same way. This repository
supplies their inputs, and `build.sh`, which runs the tests, builds the plugin and packages the
installable archive into `artifacts/`:

```bash
./build.sh                  # versioned as the project file says
VERSION=1.0.0.1 ./build.sh  # what a release does
```

Every pull request's **Build and Release** run keeps a develop build as an artifact, versioned
`0.0.0.<pull request>` so it can never outrank a release, for trying it on a server before it
merges. `<JellyfinTargetAbi>` is the Jellyfin ABI the archive and the catalogue declare; revisit
it whenever the Jellyfin packages move.

## LLM Disclosure

This project uses LLM-assisted development. Contributions generated with AI assistance are welcome, but please review and test all code before submitting.
