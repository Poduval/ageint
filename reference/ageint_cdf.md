# Empirical distribution function

Empirical cumulative distribution function of a sample, evaluated at the
points `t`.

## Usage

``` r
ageint_cdf(t, X)
```

## Arguments

- t:

  Numeric vector of points at which to evaluate the function.

- X:

  Numeric vector, the sample, or an
  [ageint_sample](https://poduval.github.io/ageint/reference/ageint_sample.md).

## Value

A numeric vector with \\F_n(t)\\ for each `t`.

## See also

[`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md),
[`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md)

## Examples

``` r
ageint_cdf(1, seq(0, 10, 1))
#> [1] 0.1818182
ageint_cdf(c(1, 3), seq(0, 10, 1))
#> [1] 0.1818182 0.3636364
```
