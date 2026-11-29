# Methods for ageint_sample and ageint_quantiles objects

Both classes behave like numeric vectors:
[`length()`](https://rdrr.io/r/base/length.html), `[` (returns a plain
numeric vector) and
[`as.numeric()`](https://rdrr.io/r/base/numeric.html) use the `@values`
property. [`print()`](https://rdrr.io/r/base/print.html) shows the
sample together with its settings and
[`format()`](https://rdrr.io/r/base/format.html) returns a one-line
description.

## Value

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly,
[`format()`](https://rdrr.io/r/base/format.html) a character string,
[`length()`](https://rdrr.io/r/base/length.html) an integer, `[` and
[`as.numeric()`](https://rdrr.io/r/base/numeric.html) numeric vectors.

## Arguments

- `x`:

  An
  [ageint_sample](https://poduval.github.io/ageint/reference/ageint_sample.md)
  or
  [ageint_quantiles](https://poduval.github.io/ageint/reference/ageint_quantiles.md)
  object.

- `i`:

  Index: positive, negative or logical subscript, as for a vector.

- `digits`:

  Number of significant digits shown (default 4).

- `...`:

  Further arguments passed to
  [`print()`](https://rdrr.io/r/base/print.html) for
  [`print()`](https://rdrr.io/r/base/print.html); ignored by the others.

## See also

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md),
[`ageint_quantiles()`](https://poduval.github.io/ageint/reference/ageint_quantiles.md)

## Examples

``` r
x <- ageint_simulate(n = 8, shape = 2, seed = 9)
#> Following parameters are missing, set to default --> scale
x
#> <ageint_sample> 8 lifetimes from the weibull distribution
#>   parameters: n = 8, shape = 2
#>   seed: 9
#> [1] 1.2280 1.9290 1.2550 1.2380 0.9014 1.4180 0.9695 0.9980
length(x)
#> [1] 8
x[1:3]
#> [1] 1.227548 1.928731 1.254776
as.numeric(x)
#> [1] 1.2275484 1.9287308 1.2547755 1.2384309 0.9014175 1.4175145 0.9694964
#> [8] 0.9980497
format(x)
#> [1] "<ageint_sample> 8 lifetimes from the weibull distribution (seed 9)"
```
