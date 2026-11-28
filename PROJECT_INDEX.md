# Project Index: ageint

R package (v0.1.0, GPL-2; prepared for CRAN) implementing kernel and
empirical estimators of the **ageing intensity function** L_X(t) from
Rasin R.S’s PhD thesis. Concept and research: Rasin R S (aut, co-author
of the package). Engineering and maintenance: Rakesh Poduval (aut, cre).
Repo: `Poduval/ageint`.

Last indexed: 2026-11-23. Regenerate by re-scanning the tree when the
layout changes.

## Directory map

| Path | Purpose | Ships in package? |
|----|----|----|
| `R/` | Package source: `distributions.R`, `kernel-univariate.R`, `class-{sample,quantiles,fit,study}.R`, `methods-{sample,fit,study}.R`, `onload.R` (bivariate parked in `dev/experimental/`) | Yes |
| `man/` | roxygen-generated `.Rd` (11 files, **do not hand-edit**) | Yes |
| `DESCRIPTION`, `NAMESPACE`, `NEWS.md` | Package metadata (NAMESPACE is generated) | Yes |
| `tests/testthat/` | Automated tests (`test-univariate.R`) | Yes |
| `data-raw/simulations/` | Manual Monte Carlo / real-data scripts (formerly `03-Test/`) | No |
| `data-raw/figures/` | Thesis figure script `Quantile-plots-Rasin.R` | No |
| `data-raw/results/` | Saved simulation `.RData` (4 files, gitignored, local only) | No |
| `dev/build-package.R` | Release script: document → build → check → install | No |
| `dev/paper/` | The paper PDF, title/estimator images | No |
| `dev/specs/` | Design notes: Ln spec, bivariate spec screenshots, formula/plot images | No |
| `dev/archive/` | Legacy `kde()`/`extract.kde()` prototypes and `Test-Rasin_Old.R` | No |
| `dev/build/` | Build output (gitignored; old tarballs 0.0.3-0.0.5 are in git history) | No |
| `renv/`, `renv.lock`, `.Rprofile` | renv environment (lockfile pins R 4.1.2) | No |
| `.claude/`, `CLAUDE.md`, `AGENTS.md`, `.github/` | Agent config, CI | No |

## Univariate: `R/distributions.R`, `R/kernel-univariate.R`, `R/class-*.R`, `R/methods-*.R`

| Function | Role |
|----|----|
| `rinvlomax(n, shape, scale)` | Inverse Lomax RNG |
| `rBED2(n, Betax, Betay, rho)` | Wrapper over `MDBED::rBED` (Moran–Downton bivariate exponential). Exported in source but **absent from NAMESPACE/man** |
| `ageint_simulate(..., distribution, seed)` | Draws a sample (`weibull`, `gompertz`, `makeham`, `invlomax`, `biExponential`); matches `...` to RNG formals; returns an S7 `ageint_sample` with `@values`, `@params`, `@ai` (true L function), `@seed`, `@distribution` |
| `ageint_quantiles(x, nq)` | `nq` equidistant interior quantiles (evaluation points) |
| `ageint_pdf(t, X, bw_method, km_method)` | Kernel density; bw 1 = 1.06·sd·n^-1/5, 2 = 0.9·min(sd, IQR/1.34)·n^-1/5; kernel 1 = Gaussian, 2 = Epanechnikov. Returns `list(values, bw)` |
| `ageint_cdf(t, X)` | Empirical CDF |
| `ageint_kernel(t, X, ...)` | Kernel estimator **Lk** = t·h(t)/H(t) via hazard integration |
| `ageint_empirical(t, X, bw_method, bw_value)` | Empirical (histogram-interval) estimator **Ln** |
| `ageint_fit(..., distribution, bw_method, bw_value, km_method, nq, input)` | Main entry: returns an S7 `ageint_fit` with `@ln`, `@lk`, `@ai`, `@t`, `@bw`, `@nq`, `@params`, `@seed`, `@distribution` |
| `ageint_study(x)` / `print` / `summary` / `plot` | S7 `ageint_study` (`@performance`, `@residuals`). Aggregate a list of `ageint_fit` → bias & MSE per quantile position; summary adds relative efficiency (RE = MSE_Ln / MSE_Lk) |

## Bivariate: `R/kernel-bivariate.R` (+ `rsExtract2` in `R/extract.R`)

`rsPDF2`, `rsEmpericalKernal2`, `rsEmpericalDensity2`, `rsKDE2`,
`rsExtract2`, `print.rsExtract2`, `summary.rsExtract2`. Same design as
the univariate set, on a (ti, tj) grid with conditional PDF cPDF =
bPDF/uPDF. Class `rsKDE2` / `rsExtract2`. **Status: not yet exported in
NAMESPACE, no `man/` pages, no NEWS entry** (work in progress; exercised
only by `data-raw/simulations/Test-Rasin-bivariate-case.R`).

## `data-raw/` scripts

| File | What it does |
|----|----|
| `Test-Rasin.R` | Large simulation: Weibull/Gompertz/Makeham, n ∈ {30,50,100} × 1000 reps, tables & plots |
| `Test-Rasin_Old.R` | Older variant of the above |
| `Test-Rakesh.R` | Gompertz simulation, naming/ordering of results, plots |
| `Test-Rakesh_2021-08-28.R` | Small `ageint_fit`/`ageint_study` run, reproduces via stored seeds |
| `Test-Rasin-bivariate-case.R` | Bivariate simulation (`rsKDE2`), `xtable` output; [`source()`](https://rdrr.io/r/base/source.html)s `R/` directly |
| `Test-input-data.R` | Real-data example (23 lifetimes), `ageint_fit(input=, nq=NULL, bw_value=21)` + ggplot |
| `figures/Quantile-plots-Rasin.R` | 810 lines of ggplot figures for L_Q(u) of the thesis |
| `results/*.RData` (4 files, ~1.1 MB each) | Saved results, gitignored; the byte-identical `data2_1_22 copy.RData` was removed |

## `dev/specs/` and `dev/archive/`

`dev/specs/01-add-Ln.R` (spec of the empirical estimator),
`02-Add-bivariate-cases/01-04.png`, formula/plot images. `dev/archive/`:
`functions 2.R`, `examples 2.R`, `examples 3.R` (legacy `kde()`
prototypes, pre-`rs` naming), `Test-Rasin_Old.R`. Historical reference
only.

## Dependencies

- Imports: `VGAM` (`rmakeham`), `flexsurv` (`rgompertz`), `stats`.
  **`MDBED` is used (`MDBED::rBED`) but is not in `DESCRIPTION`** (it is
  in `renv.lock`).
- Scripts additionally use `dplyr`, `ggplot2`, `tidyr`, `xtable`,
  `gridExtra`, `purrr`, `tibble`, `cowplot`.
- `Roxygen: list(markdown = TRUE)`, RoxygenNote 7.1.1.

## Known issues / drift (verified while indexing)

1.  Bivariate functions and `rBED2` are not exported/documented
    (NAMESPACE & `man/` stale vs `R/`).
2.  `MDBED` missing from `DESCRIPTION` Imports.
3.  `rsKDE2` reads `XY$x`/`XY$y` from an `ageint_simulate` object and
    `rsEmpericalDensity2` has param `bw_values` while `rsKDE2` passes
    `bw_value` — verify before relying on them.
4.  `print.ageint_study`/`summary.ageint_study` lack `...` (R CMD check
    will warn on S3 consistency).
5.  `ageint_simulate`’s `biExponential` branch sets `Ai <- 1` (a number,
    not a function), unlike other distributions.
6.  Only a small `tests/testthat` suite (not yet run: R 4.5 here lacks
    testthat/devtools/VGAM/flexsurv); no vignette, no dataset for the
    23-lifetime example, `DESCRIPTION` has placeholder text and lacks
    Suggests/URL.
7.  The folder reorganisation (phases 1-3) is done; `NAMESPACE`/`man/`
    have not been regenerated since the `R/` split and the saved
    `.RData` results are only local (gitignored).
8.  (Resolved) The `rs*` names and the `Emperical`/`Kernal` typos were
    removed in the S7 refactor.

## Update (0.1.0 CRAN preparation)

Resolved: items 1, 2, 4, 5, 6 (partly), 7 above. Bivariate code moved to
`dev/experimental/` and removed from the package; `MDBED` dependency
dropped; true Ai fixed for `invlomax` (sign) and `makeham`
(denominator); S3 methods fixed; tests (`tests/testthat/`), vignette,
`bearings` data, README.Rmd, pkgdown, CI, CITATION, cran-comments added.
Open: GitHub repo must be public for the `URL` field; paper has no
DOI/journal yet.

## Update (S7 refactor, branch `refactor/s7`)

Classes moved from ad-hoc S3 (`rs*`) to S7 (`ageint_sample`,
`ageint_quantiles`, `ageint_fit`, `ageint_study`); exports renamed to
`ageint_*`; `S7` added to Imports. `dev/golden-values.R` records
reference numbers from the old code and `tests/testthat/test-golden.R`
checks the new code reproduces them (tolerance 1e-12). Parked bivariate
code in `dev/experimental/` and the legacy scripts in `dev/archive/` and
`data-raw/simulations/Test-Rasin-bivariate-case.R` still use the old
`rs*` names.
