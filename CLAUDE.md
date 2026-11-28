# CLAUDE.md

R package `ageint`: kernel and empirical estimators of the **ageing
intensity function** L_X(t) (Rasin R.S’s PhD thesis; paper in
`dev/paper/`). Concept and research are Rasin R S’s; the package is
engineered and maintained by Rakesh Poduval. Full file map and known
issues: @PROJECT_INDEX.md.

## Commands

Run from the repo root (renv activates via `.Rprofile`; first run may
need `renv::restore()`).

``` sh
Rscript -e 'devtools::document()'      # regenerate man/ and NAMESPACE from roxygen
Rscript -e 'devtools::load_all()'      # load without installing
Rscript -e 'devtools::test()'          # run tests/testthat
Rscript -e 'devtools::check()'         # full R CMD check
Rscript -e 'devtools::run_examples()'  # roxygen @examples
```

Releases go through `dev/build-package.R` (document → build to
`dev/build/` → check → install); see the `release-package` skill.

## Architecture

- `R/distributions.R`: `rinvlomax`, `ageint_simulate` (simulation + true
  Ai function; RNG state is restored).
- `R/data.R`, `data/bearings.rda` (built by `data-raw/bearings.R`): the
  23-lifetime example data.
- `R/kernel-univariate.R`: `ageint_fit` computes Ln (empirical,
  `ageint_empirical`) and Lk (kernel, `ageint_kernel` ← `ageint_pdf`,
  `ageint_cdf`) at `ageint_quantiles` points.
- Bivariate code (`rsKDE2` & co, `rBED2`) is parked in
  `dev/experimental/` (not shipped: unfinished, true Ai undefined,
  `MDBED` is not on CRAN).
- `R/class-study.R`: `ageint_study` aggregates many runs into bias/MSE.
- Results are **S7** classes (`R/class-sample.R`, `class-quantiles.R`,
  `class-fit.R`, `class-study.R`), read with `@` (`fit@lk`, `fit@bw`,
  `fit@seed`, `sample@ai`, `study@performance`). Methods (print, format,
  summary, plot, as.data.frame, length, `[`) live in `R/methods-*.R`;
  `.onLoad` in `R/onload.R` calls
  [`S7::methods_register()`](https://rconsortium.github.io/S7/reference/S7_on_load.html)
  and registers `as.double` for
  [`as.numeric()`](https://rdrr.io/r/base/numeric.html).
- `data-raw/` holds manual simulation/plot scripts (`simulations/`,
  `figures/`) and local saved results, **not** automated tests (those
  are in `tests/testthat/`). `dev/` holds maintainer material: `paper/`,
  `specs/`, `archive/` (legacy prototypes), `build-package.R`. Neither
  ships (see `.Rbuildignore`).

## Conventions

- Never hand-edit `NAMESPACE` or `man/*.Rd`; edit roxygen comments in
  `R/` and run `document()`.

- Exported API uses the `ageint_` prefix (snake_case); S7 classes share
  the name of their user-facing function. The legacy `rs*` names (and
  the `Emperical` / `Kernal` spellings) were removed before the first
  release.

- Every user-visible change gets a `NEWS.md` entry under a new version
  heading, plus a `DESCRIPTION` version/Date bump when releasing.

- Simulations must be reproducible: pass/store `seed` (see
  `ageint_simulate`).

- Keep `.Rbuildignore` in sync when adding top-level non-package files.

- Don’t commit large generated artifacts (`*.RData`, tarballs) without
  asking; `.RData` is gitignored.

- Commits: grouped by topic, no AI attribution or co-author trailers
  (see `commit-by-topic` skill and `.claude/rules/git-commits.md`).

Detailed rules live in `.claude/rules/`; task playbooks in
`.claude/skills/`.

## Known pitfalls (check before building on them)

- Do not add `MDBED` back as a dependency: it is not on CRAN (blocks
  submission).
- `README.md` is generated from `README.Rmd`; figures come from
  `data-raw/readme-figures.R`.
- Run checks via a copy excluding `renv/` (its `library/` has broken
  symlinks) and with `Rscript --no-init-file` on R 4.5.
- `data-raw/results/` is gitignored; saved simulation `.RData` files
  exist only locally.
- Simulations of 1000 reps × several sample sizes are slow; use small
  `m` when verifying.
