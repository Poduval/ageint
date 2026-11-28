# Inverse Lomax random numbers

Random number generator for the inverse Lomax distribution with
distribution function \\F(x) = (1 + \sigma / x)^{-\alpha}\\.

## Usage

``` r
rinvlomax(n, shape = 1, scale = 1)
```

## Arguments

- n:

  Sample size (a positive integer).

- shape:

  Shape parameter \\\alpha \> 0\\.

- scale:

  Scale parameter \\\sigma \> 0\\.

## Value

A numeric vector of `n` random variates.

## See also

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md),
which uses it for `distribution = "invlomax"`.

## Examples

``` r
set.seed(1)
rinvlomax(5, shape = 2, scale = 1)
#> [1]  1.0630268  1.5642314  3.1130390 20.2763084  0.8151789
```
