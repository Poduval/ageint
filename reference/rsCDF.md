# Empirical distribution function

Empirical cumulative distribution function of a sample, evaluated at the
points `t`.

## Usage

``` r
rsCDF(t, X)
```

## Arguments

- t:

  Numeric vector of points of interest.

- X:

  Numeric vector, the sample.

## Value

A numeric vector with \\F_n(t)\\ for each `t`.

## Examples

``` r
rsCDF(1, seq(0, 10, 1))
#> [1] 0.1818182
rsCDF(c(1, 3), seq(0, 10, 1))
#> [1] 0.1818182 0.3636364
```
