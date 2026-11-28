# Assistant skills for the `ageint` package

Skills are short instruction files (`SKILL.md`) that a coding assistant such as Claude Code loads
when a task matches the skill's `description`. They live in `.claude/skills/<name>/` and are
excluded from the built package (`.Rbuildignore`). Standing rules live separately in `.claude/rules/`.

## Project skills (written for this repo)

| Skill | Use it to |
|---|---|
| `add-distribution` | Add a lifetime distribution (generator plus true ageing intensity) to `ageint_simulate` / `ageint_fit`. |
| `add-tests` | Create or extend testthat tests for `ageint` functions. |
| `commit-by-topic` | Commit changes as topic-grouped commits with no AI attribution. |
| `document-api` | Fix roxygen2 docs, NAMESPACE exports and NEWS entries. |
| `export-bivariate` | Finish and ship `rsKDE2` and the other bivariate functions. |
| `cran-release-readiness` | Pick the semver bump from new commits, update DESCRIPTION and NEWS, run the full CRAN gate and report go/no-go. |
| `release-package` | Bump version, update NEWS, document, check and build a tarball into `dev/build/`. |
| `run-simulation-study` | Run or adapt Monte Carlo studies of the Ln/Lk estimators. |

## Third-party R skills (from Posit)

Copied from [posit-dev/skills](https://github.com/posit-dev/skills) (`r-lib/`, MIT licence) on
2026-11-25. They are general R practice and carry no knowledge of this package.

| Skill | Use it to | Works alongside |
|---|---|---|
| `r-testthat` | Apply testthat 3e practices: structure, fixtures, withr cleanup, snapshots, mocking. | `add-tests` |
| `r-cran-extrachecks` | Run the manual checks CRAN asks for that `devtools::check()` misses. | `release-package` |
| `r-lifecycle` | Deprecate, rename or supersede functions and arguments with the `lifecycle` package. | `document-api` |
| `r-tidyverse-style` | Review or clean up R code for tidyverse style without changing behaviour. | `.claude/rules/r-code-style.md` |

### Precedence

Where a Posit skill disagrees with this repo, the repo wins:

- `CLAUDE.md` and `.claude/rules/` override any skill. In particular `r-tidyverse-style` must not
  rename the `Emperical` / `Kernal` spellings, which are public API, and must not touch estimator
  formulas (`.claude/rules/statistical-correctness.md`).
- Commit messages follow `commit-by-topic` and `.claude/rules/git-commits.md`.
- `r-lifecycle` applies only once a breaking change has been decided. Any rename needs a version bump
  and a NEWS entry.
- `r-cran-extrachecks` is only relevant if the package is going to CRAN.

## Considered but not added

- `r-package-development`: overlaps with `document-api`, `add-tests` and `release-package`.
- `r-mirai`: could parallelise the slow 1000-replicate simulations. Add it if that becomes a need.
- `r-cli`, `r-cli-app`: no command-line interface in this package.
- `r-cran-status`: needs the package to be on CRAN.
- Community collections (RPkgAgent, seabbs `r-development`, ab604 `r-package-development`): not reviewed
  in detail.

## Maintaining the skills

- Third-party skills are copies. To update one, re-download its `SKILL.md` from the upstream repo
  and re-check it against the precedence rules above.
- Add a project skill by creating `.claude/skills/<name>/SKILL.md` with `name` and `description`
  frontmatter. Keep the description specific about when to use it.
- Skills are not tests. Behaviour that must hold belongs in `tests/testthat/`.
