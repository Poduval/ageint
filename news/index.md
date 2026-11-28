# Changelog

## Changes in version 0.1.0

First CRAN release.

The package is named `ageint`.

The project dates back to August 2021 (first commit on 2021-08-20, as
the `rs` package, versions 0.0.1 to 0.0.5, last updated in January
2022). The git history of this repository starts at the S7 refactoring
that produced `ageint`; the earlier history is not kept here.

### Clearer errors in simulation

- [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
  now stops with an informative error when a required parameter (`n`, or
  `shape` for the Weibull and Makeham laws, which have no default) is
  missing, instead of announcing a default and failing with an obscure
  message.

### Faster simulation studies

- Added
  [`ageint_replicate()`](https://poduval.github.io/ageint/reference/ageint_replicate.md),
  which runs many
  [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
  replications, optionally in parallel (`cores`, base `parallel`; or
  `backend = "future"` with `future.apply`), and can return the
  [`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
  summary directly (`study = TRUE`). Every run gets its own seed derived
  from a master `seed`, so results do not depend on `cores`.
- [`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md)
  and
  [`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md)
  are vectorised over `t` (matrix kernel sum and
  [`findInterval()`](https://rdrr.io/r/base/findInterval.html) instead
  of an R loop); values are unchanged, and
  [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md)
  and
  [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
  run about 1.3 to 3 times faster.
- `parallel` is a new dependency (part of base R); `future.apply` is
  suggested.

### S7 classes and new function names

Results are now [S7](https://rconsortium.github.io/S7/) objects with
validated properties instead of attribute-laden S3 objects, and every
exported function uses the `ageint_` prefix (the legacy `rs` prefix and
the `Emperical`/`Kernal` spellings are gone). The estimators and their
numerical results are unchanged. `S7` is a new dependency. Version 0.1.0
was never released, so no deprecation layer is provided.

| Old | New |
|:---|:---|
| `rsCall()` | [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md), returns an `ageint_sample` |
| `rsKDE()` | [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md), returns an `ageint_fit` |
| `rsExtract()` | [`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md), returns an `ageint_study` |
| `rsQuantiles()` | [`ageint_quantiles()`](https://poduval.github.io/ageint/reference/ageint_quantiles.md), returns an `ageint_quantiles` |
| `rsEmpericalKernal()` | [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md) |
| `rsEmpericalDensity()` | [`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md) |
| `rsPDF()`, `rsCDF()` | [`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md), [`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md) |

Read results with `@` instead of `$` or
[`attr()`](https://rdrr.io/r/base/attr.html): `fit@ln`, `fit@lk`,
`fit@ai`, `fit@t`, `fit@bw`, `fit@seed`, `sample@ai` (the true
function), `study@performance` and `study@residuals` (formerly `$res`).
`ageint_sample` and `ageint_quantiles` keep
[`length()`](https://rdrr.io/r/base/length.html), `[` and
[`as.numeric()`](https://rdrr.io/r/base/numeric.html); use `@values` for
the plain vector.

### Bug fixes

- Fixed the sign of the true ageing intensity function of the `invlomax`
  distribution in
  [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md);
  it was negative, but `L_X(t)` is positive.
- Fixed the true ageing intensity function of the `makeham` distribution
  in
  [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md):
  the cumulative hazard was missing the `shape` factor and did not match
  the VGAM parameterisation used by the generator.
- [`summary()`](https://rdrr.io/r/base/summary.html) for `ageint_study`
  no longer orders positions as text (`P1, P10, P2, ...`) when more than
  nine quantiles are used.
- The [`print()`](https://rdrr.io/r/base/print.html) and
  [`summary()`](https://rdrr.io/r/base/summary.html) methods for
  `ageint_study` follow the generic signatures (`...`), and
  [`print()`](https://rdrr.io/r/base/print.html) returns its argument
  invisibly.
- `ageint_fit(input = )` now returns `@ai` as a vector of `NA` of the
  right length.
- [`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md)
  returns `numeric(0)` (not an empty list with a deprecation warning)
  for an empty `t`, and no longer warns about recycling when `t`
  contains `NA`.
- [`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md)
  (and so
  [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md))
  rejects vector-valued `bw_method` and `km_method` instead of silently
  recycling them.
- [`ageint_quantiles()`](https://poduval.github.io/ageint/reference/ageint_quantiles.md)
  and
  [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
  reject a non-integer `nq` (`nq = 2.5` used to return two quantiles).
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) for
  `ageint_study` accepts `main` (and other arguments that it sets
  itself) in `...` instead of failing with a duplicated argument.
- [`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
  gives a clear error for fits of real data (no true function) instead
  of returning `NaN` tables.

### New features

- Added [`print()`](https://rdrr.io/r/base/print.html),
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) methods
  for `ageint_fit` objects, a
  [`print()`](https://rdrr.io/r/base/print.html) method for
  `ageint_sample` objects and a
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method for
  `ageint_study` objects.
- Added the `bearings` data set (23 ball-bearing lifetimes) as a
  real-data example.
- [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
  results now carry the evaluation points (`@t`) and the `@distribution`
  as properties.
- Added a vignette, “Estimating the ageing intensity function”.
- Cited the published article (Austrian Journal of Statistics 52(5),
  2023, <doi:10.17713/ajs.v52i5.1497>) in the documentation,
  `DESCRIPTION` and `CITATION`.
- Input validation with informative errors for lifetimes, `nq` and
  `bw_value`.

### Improvements

- [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
  no longer changes the global random number stream: the supplied (or
  generated) `seed` is used internally and the session’s RNG state is
  restored.
- Complete documentation: bandwidth rules, return values, references and
  runnable examples for every exported function; package help page
  [`?ageint`](https://poduval.github.io/ageint/reference/ageint-package.md).
- Revised the roxygen documentation of every function and class: each
  argument now states its default and constraints, `ageint_sample`
  properties are documented individually, `ageint_study` documents the
  columns of `@performance` and `@residuals`,
  [`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md)/[`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md)
  document that they accept an `ageint_sample`, the Gompertz and inverse
  Lomax true functions are spelled out in
  [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md),
  and cross-references (`@seealso`) link the classes, methods and
  estimators.
- Added a test suite, GitHub Actions (R CMD check, coverage, pkgdown), a
  `CITATION` file and a pkgdown website.
- `DESCRIPTION`: proper title and description, `URL`, `BugReports`,
  `Suggests`.

### Breaking changes

- Removed the experimental, unfinished bivariate code (`rBED2()`, the
  `biExponential` option of
  [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)),
  which depended on the `MDBED` package that is not on CRAN. It is kept
  for future development in `dev/experimental/`.

## Changes in version 0.0.5

- Modified project structure to standard R package structure.

## Changes in version 0.0.4

- Added `gompertz` distribution in the `rsCall` function.
- Added `makeham` distribution in the `rsCall` function.
- Added `invlomax` distribution in the `rsCall` function.
- Removed `lognormal` distribution in the `rsCall` function.

## Changes in version 0.0.3

- Renamed all functions with prefix `rs`.
- Updated `print` method for `rsExtract`.
- Updated `summary` method for `rsExtract`.
- Added a flexible function `rsCall` to define random variable from
  different distribution. Currently only `weibull` and `lognormal` are
  supported.
- Added seed value to the `rsKDE` output
- Added parameter `bw_value` to the empirical estimator function.

## Changes in version 0.0.2

- Added empirical density function inside `kde()`

## Changes in version 0.0.1

- Added `kde()` with Kernel density function only.
- Added probability density function
- Added cumulative density function
- Added function to extract from a list of kde output
