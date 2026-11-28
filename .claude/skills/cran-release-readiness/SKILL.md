---
name: cran-release-readiness
description: Full CRAN-readiness gate for ageint. Decides the next version from the commits and changes since the last release (semantic versioning), updates DESCRIPTION and NEWS.md, then runs the complete pre-submission checks (package, tarball contents, docs, URLs, win-builder, reverse deps) and reports a go/no-go. Use when asked if the package is ready for CRAN, to prepare or cut a release, to bump the version, or after a batch of new commits/changes.
---

# CRAN release readiness for `ageint`

Orchestrates `release-package` (build steps), `r-cran-extrachecks` (CRAN ad-hoc rules),
`remove-unneeded-files`, `cleanup-leftovers` and `lint-r-code`. Read those for detail; this skill
defines the order and the gate.

Hard rules (see `CLAUDE.md` and `.claude/rules/git-commits.md`):
- Edit files, but **never commit, tag or push unless the user asks**. When they do, use `commit-by-topic`;
  messages carry no AI attribution or co-author trailers, whatever other tooling suggests.
- Never hand-edit `NAMESPACE` or `man/*.Rd`; use `devtools::document()`.
- Run checks from a copy without `renv/` and with `Rscript --no-init-file` (R 4.5), per CLAUDE.md.
- Report check output verbatim (ERROR/WARNING/NOTE counts). Never claim "ready" with an unresolved ERROR or WARNING.

## Phase 1: Determine what changed

1. Last release reference: the latest `vX.Y.Z` git tag (`git describe --tags --abbrev=0`); if none, the
   version in `DESCRIPTION` is the baseline and the diff is against the last commit that touched
   `DESCRIPTION`'s `Version:` (`git log -S"Version:" -- DESCRIPTION`).
2. Collect `git log <ref>..HEAD --oneline` plus uncommitted work (`git status`, `git diff`). Include
   untracked files in `R/`, `man/`, `tests/`, `vignettes/`.
3. Classify each change by user visibility:
   - **Breaking** (removed/renamed exports, changed argument defaults or return values, changed numerical results,
     new minimum R or dependency version): major bump, or minor while version is `0.x`.
   - **New feature** (new exported function, argument, class, vignette topic, new dependency): minor bump.
   - **Fix / internal / docs only** (bug fix, speed-up with identical values, wording): patch bump.
   - No user-visible change (CI, dev scripts, `.claude/`, `dev/`): no bump needed; say so and stop.

## Phase 2: Set the version

Use semantic versioning `MAJOR.MINOR.PATCH` (CRAN-valid: dot-separated integers; no `-` suffixes).
- Highest class in Phase 1 wins. While `0.x`, breaking changes bump MINOR.
- Development state between releases uses a 4th component `X.Y.Z.9000` (never submit a `.9000` version).
- If `DESCRIPTION` `Version` is already ahead of the last tag and unreleased (the current `0.1.0` before first
  CRAN release), keep it and just update `NEWS.md` under it; do not bump again.
- CRAN rejects a version that equals or is lower than the one on CRAN: verify with
  `Rscript -e 'available.packages(repos="https://cloud.r-project.org")["ageint",]'` (errors if absent = first release).
- Update `Version:` and `Date:` (today, ISO format) in `DESCRIPTION`. Confirm `inst/CITATION`, README
  install/badge text and `cran-comments.md` do not hard-code a stale version.

## Phase 3: NEWS.md

Format used by this repo: top heading `# Changes in version X.Y.Z`, newest first, matching the existing style.
- One new heading per release; never rewrite older release sections.
- Sections by topic (`## Faster simulation studies`), bullets written for users: what changed and what to do,
  with the function in backticks (`ageint_fit()`). Mention new/removed exports, argument changes, new or
  changed dependencies, behaviour changes in numerical results, and bug fixes (with the symptom).
- Every user-visible change from Phase 1 must have an entry; every NEWS entry must correspond to a real change.
  Cross-check by listing exports in `NAMESPACE` diff and `Imports/Suggests` diff against the NEWS text.
- Verify it parses: `Rscript -e 'print(tools:::.build_news_db_from_package_NEWS_md("NEWS.md"))'` and that
  `utils::news(package = "ageint")` works after install.

## Phase 4: Checks (all must pass)

Run in this order and fix before moving on. Use `devtools`, from the `renv`-free copy:

1. **Repo hygiene**: `remove-unneeded-files`, `cleanup-leftovers`, `lint-r-code`.
2. **Docs in sync**: `Rscript -e 'devtools::document()'`; `git diff --stat` shows only expected `man/` and `NAMESPACE` changes.
   Every export has `@return` and `@examples` (S3/S7 method-only `@export` are exempt); no `\dontrun{}` unless unavoidable
   (prefer `\donttest{}`); examples run in < 5 s each.
3. **Tests**: `devtools::test()` all pass, no skips that hide failures; coverage sanity `covr::package_coverage()`.
4. **`R CMD check --as-cran`** on the built tarball (not the directory):
   `devtools::build()` then `R CMD check --as-cran ageint_X.Y.Z.tar.gz`. Target `0 errors | 0 warnings | 0 notes`.
   The only acceptable NOTE is "New submission" (first release) and, if present, a spelling NOTE for author names/terms that
   must be added to `inst/WORDLIST`. Total check time under ~10 minutes; examples + tests CPU time under 5 s per file
   is not required but CRAN flags long ones.
5. **Tarball contents**: `tar tzf dev/build/ageint_X.Y.Z.tar.gz`. Must not contain `dev/`, `data-raw/`, `renv/`, `.claude/`,
   `.github/`, `CLAUDE.md`, `AGENTS.md`, `PROJECT_INDEX.md`, `README.Rmd`, `cran-comments.md`, `_pkgdown.yml`, `.quarto`,
   `vignettes/articles/` (pkgdown-only), hidden files, or large generated artifacts. Fix via `.Rbuildignore` (keep it in sync).
   Tarball under 5 MB; installed size NOTE-free.
6. **DESCRIPTION**: Title in Title Case, no trailing period, no package name or "A Package for"; Description is more than one
   sentence, no starting with the package name, software names in single quotes, DOIs as `<doi:...>`; `Authors@R` has a
   `[cre]` with a working email and `[cph]`; `License` valid; `URL`/`BugReports` set; dependency floors justified; all
   packages used are declared (and `MDBED` is NOT a dependency).
7. **URLs and spelling**: `urlchecker::url_check()` (and `url_update()`), `spelling::spell_check_package()`; add accepted
   words to `inst/WORDLIST`. README links must be absolute; README.md rendered from README.Rmd with
   `devtools::build_readme()`.
8. **Other platforms**: `devtools::check_win_devel()` and `devtools::check_win_release()` (these upload the package to
   an external service: **ask the user first**), plus `rhub::rhub_check()` if configured. Do not run without approval.
9. **Reverse dependencies**: `revdepcheck` only if the package already has reverse dependencies on CRAN (skip for first release).
10. **Reproducibility**: seeds used in examples/tests/vignettes; no writes outside `tempdir()`; no `set.seed()` leaking global state;
    `cores`/threads default to <= 2 in examples, tests and vignettes.

## Phase 5: Submission paperwork

- `cran-comments.md`: test environments (local OS/R, win-builder, GitHub Actions), the verbatim `R CMD check` result line,
  notes explained (e.g. "New submission"), and for resubmissions a point-by-point reply to CRAN's feedback.
- Confirm `.github/workflows/R-CMD-check.yaml` is green on `main` for the release commit.
- Confirm `README.md`, `NEWS.md`, `DESCRIPTION` agree on version, and the pkgdown site config (`_pkgdown.yml`) lists
  all exported functions (`pkgdown::check_pkgdown()`).
- After acceptance (only on request): tag `vX.Y.Z` on the submitted commit, then bump to `X.Y.Z.9000` and add a
  `# ageint (development version)`-style placeholder only if the maintainer wants dev versions tracked.

## Output: go/no-go report

Finish with a short table, then the verdict:

| Gate | Result |
|:--|:--|
| Version chosen and why (bump class, commits covered) | |
| NEWS.md entries added | |
| document() clean | |
| tests | |
| R CMD check --as-cran | `E | W | N` verbatim |
| tarball contents | |
| DESCRIPTION / URLs / spelling | |
| win-builder / other platforms | run or pending approval |
| cran-comments.md | |

Verdict: **READY** (all gates pass), or **NOT READY** with the blocking items listed in priority order and the exact fix
for each. Offer a `commit-by-topic` commit plan and tag `vX.Y.Z`, but do not execute either unprompted.
