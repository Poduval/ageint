# Equidistant sample quantiles

Returns `nq` equidistant interior quantiles of a sample. These are the
default evaluation points of
[`rsKDE()`](https://poduval.github.io/r-package.rs/reference/rsKDE.md).

## Usage

``` r
rsQuantiles(x, nq = 9)
```

## Arguments

- x:

  Numeric vector (the sample).

- nq:

  Number of quantiles, default 9 (the deciles).

## Value

An object of class `rsQuantiles`: a numeric vector of quantiles with
attribute `probs` holding the corresponding probabilities.

## Examples

``` r
rsQuantiles(iris$Sepal.Length, 4)
#> [1] 5.00 5.60 6.10 6.52
#> attr(,"probs")
#> [1] 0.2 0.4 0.6 0.8
#> attr(,"class")
#> [1] "rsQuantiles"
```
