# Kernel density estimate

Gaussian or Epanechnikov kernel density estimate evaluated at the points
`t`.

## Usage

``` r
ageint_pdf(t, X, bw_method = 1, km_method = 1)
```

## Arguments

- t:

  Numeric vector of points at which to evaluate the density.

- X:

  Numeric vector, the sample, or an
  [ageint_sample](https://poduval.github.io/ageint/reference/ageint_sample.md).

- bw_method:

  Bandwidth rule: `1` (default) normal-reference or `2` Silverman; see
  [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md).

- km_method:

  Kernel, `1` Gaussian (default) or `2` Epanechnikov.

## Value

A list with the density `values` at `t` and the bandwidth `bw`.

## See also

[`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md),
[`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md)

## Examples

``` r
set.seed(1)
x <- rexp(30, 1)
ageint_pdf(0.3, x)
#> $values
#> [1] 0.4086332
#> 
#> $bw
#> [1] 0.5732828
#> 
ageint_pdf(seq(0, 1, 0.1), x, km_method = 2)
#> $values
#>  [1] 0.2929368 0.3857643 0.4733539 0.5463796 0.5794510 0.6002566 0.5948148
#>  [8] 0.5886985 0.6012600 0.5880004 0.5513953
#> 
#> $bw
#> [1] 0.5732828
#> 
```
