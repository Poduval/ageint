---
name: release-package
description: Prepare and build a new ageint package release (version bump, NEWS, document, check, tarball into dev/build). Use when asked to cut, build, or publish a version.
---

# Release `ageint`

Do not commit, tag, or push unless the user asks. Steps:

1. Decide the next version (current: see `DESCRIPTION`; history `0.0.3 → 0.0.5`).
2. Update `DESCRIPTION` `Version` and `Date` (today), and add `# Changes in version X.Y.Z` at the top of `NEWS.md`.
3. `Rscript -e 'devtools::document()'`; verify `NAMESPACE`/`man/` diffs are expected.
4. `Rscript -e 'devtools::check()'`: report ERROR/WARNING/NOTE counts verbatim. Known baseline problems:
   missing `MDBED` import, S3 method signatures without `...`, bivariate functions undocumented.
5. Build: `Rscript -e 'devtools::build(path = "dev/build/")'` (as in `dev/build-package.R`, which should be run in a fresh R session).
6. Confirm `dev/build/ageint_X.Y.Z.tar.gz` exists and installs: `R CMD INSTALL dev/build/ageint_X.Y.Z.tar.gz` into a temp library.
7. Summarise changes; offer a commit message and tag `vX.Y.Z`.

Gotchas: `.Rbuildignore` must exclude `dev`, `data-raw`,
`renv`, `.claude`, `AGENTS.md`, `CLAUDE.md`, `PROJECT_INDEX.md`, `tests` is *kept*.
Check the built tarball with `tar tzf` that no stray files ship.
