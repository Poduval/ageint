---
name: remove-unneeded-files
description: Find and remove unnecessary files from the ageint repo and the built package (generated artifacts, stale scripts, duplicates, files that should not ship in the tarball). Use when asked to tidy the repo, remove unneeded files, or before a release.
---

# Remove unnecessary files

Deleting is hard to reverse: **list candidates first, get the user's OK for anything tracked by git**.
Untracked generated files (see below) can be removed directly.

## Safe to delete (generated, untracked or ignored)

`Rplots.pdf`, `.RData`, `.Rhistory`, `README.html`, `*.Rcheck/`, `ageint_*.tar.gz`, `.DS_Store`,
`docs/` (pkgdown output), `dev/build/` contents, stray scratch/copy directories.

```sh
git status --short --ignored
git clean -nd                      # dry run only; review the list before any `git clean -fd`
```

## Never delete without explicit instruction

`data/bearings.rda`, `renv.lock`, `tests/testthat/_fixtures/golden.rds` (cannot be re-recorded),
`dev/paper/` (the paper PDF), `dev/specs/`, `dev/archive/`, `data-raw/` scripts, `dev/experimental/`
(parked bivariate code), `.claude/`, `LICENSE*`, anything under `renv/` (managed by renv).
`data-raw/results/` is gitignored local-only research output: ask before removing.

## Finding dead weight

```sh
git ls-files | xargs ls -S | head -20      # biggest tracked files
git ls-files | grep -iE '\.(pdf|html|rds|RData|tar\.gz|log|bak|orig|swp)$|Rplots|\.DS_Store'
grep -rn "<function name>" R tests         # before removing an unused function, prove it is unused
```

Also check for man pages with no matching roxygen block (`devtools::document()` removes them) and
duplicate or superseded scripts in `data-raw/` (ask first).

## What ships in the tarball

Build and inspect; `.Rbuildignore` must exclude everything that is not part of the package
(`dev`, `data-raw`, `renv`, `.claude`, `CLAUDE.md`, `PROJECT_INDEX.md`, `README.Rmd`, `_pkgdown.yml`, ...):

```sh
Rscript --no-init-file -e 'pkgbuild::build(".", tempdir())'   # run on a copy without renv/ and .Rprofile
tar tzf <tarball> | sort
```

Fix a stray file by adding it to `.Rbuildignore` (anchored regex, e.g. `^notes\.md$`), not by moving it.

## Report

What was deleted, what was kept and why, and anything awaiting the user's decision. Do not commit unless asked.
