# Changelog

## Changes in version 0.1.0

First CRAN release.

### Bug fixes

- Fixed the sign of the true ageing intensity function of the `invlomax`
  distribution in
  [`rsCall()`](https://poduval.github.io/r-package.rs/reference/rsCall.md);
  it was negative, but `L_X(t)` is positive.
- Fixed the true ageing intensity function of the `makeham` distribution
  in
  [`rsCall()`](https://poduval.github.io/r-package.rs/reference/rsCall.md):
  the cumulative hazard was missing the `shape` factor and did not match
  the VGAM parameterisation used by the generator.
- [`summary.rsExtract()`](https://poduval.github.io/r-package.rs/reference/rsExtract-methods.md)
  no longer orders positions as text (`P1, P10, P2, ...`) when more than
  nine quantiles are used.
- [`print.rsExtract()`](https://poduval.github.io/r-package.rs/reference/rsExtract-methods.md)
  and
  [`summary.rsExtract()`](https://poduval.github.io/r-package.rs/reference/rsExtract-methods.md)
  now follow the S3 generic signatures (`...`), and
  [`print()`](https://rdrr.io/r/base/print.html) returns its argument
  invisibly.
- `rsKDE(input = )` now returns `Ai` as a vector of `NA` of the right
  length.

### New features

- Added [`print()`](https://rdrr.io/r/base/print.html),
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) methods
  for `rsKDE` objects, a [`print()`](https://rdrr.io/r/base/print.html)
  method for `rsCall` objects and a
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method for
  `rsExtract` objects.
- Added the `bearings` data set (23 ball-bearing lifetimes) as a
  real-data example.
- [`rsKDE()`](https://poduval.github.io/r-package.rs/reference/rsKDE.md)
  results now carry the evaluation `points` and the `distribution` as
  attributes.
- Added a vignette, “Estimating the ageing intensity function”.
- Cited the published article (Austrian Journal of Statistics 52(5),
  2023, <doi:10.17713/ajs.v52i5.1497>) in the documentation,
  `DESCRIPTION` and `CITATION`.
- Input validation with informative errors for lifetimes, `nq` and
  `bw_value`.

### Improvements

- [`rsCall()`](https://poduval.github.io/r-package.rs/reference/rsCall.md)
  no longer changes the global random number stream: the supplied (or
  generated) `seed` is used internally and the session’s RNG state is
  restored.
- Complete documentation: bandwidth rules, return values, references and
  runnable examples for every exported function; package help page
  [`?rs`](https://poduval.github.io/r-package.rs/reference/rs-package.md).
- Added a test suite, GitHub Actions (R CMD check, coverage, pkgdown), a
  `CITATION` file and a pkgdown website.
- `DESCRIPTION`: proper title and description, `URL`, `BugReports`,
  `Suggests`.

### Breaking changes

- Removed the experimental, unfinished bivariate code (`rBED2()`, the
  `biExponential` option of
  [`rsCall()`](https://poduval.github.io/r-package.rs/reference/rsCall.md)),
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
