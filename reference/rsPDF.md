# Kernel density estimate

Gaussian or Epanechnikov kernel density estimate evaluated at the points
`t`.

## Usage

``` r
rsPDF(t, X, bw_method = 1, km_method = 1)
```

## Arguments

- t:

  Numeric vector of points of interest.

- X:

  Numeric vector, the sample.

- bw_method:

  Bandwidth rule, see
  [`rsEmpericalKernal()`](https://poduval.github.io/r-package.rs/reference/rsEmpericalKernal.md).

- km_method:

  Kernel, `1` Gaussian or `2` Epanechnikov.

## Value

A list with the density `values` at `t` and the bandwidth `bw`.

## Examples

``` r
set.seed(1)
x <- rexp(30, 1)
rsPDF(0.3, x)
#> $values
#> [1] 0.4086332
#> 
#> $bw
#> [1] 0.5732828
#> 
rsPDF(seq(0, 1, 0.1), x, km_method = 2)
#> $values
#>  [1] 0.2929368 0.3857643 0.4733539 0.5463796 0.5794510 0.6002566 0.5948148
#>  [8] 0.5886985 0.6012600 0.5880004 0.5513953
#> 
#> $bw
#> [1] 0.5732828
#> 
```
