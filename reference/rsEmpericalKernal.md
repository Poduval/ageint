# Kernel estimator of the ageing intensity function

Computes the kernel estimator \\L_k(t)\\ of the ageing intensity
function \\L_X(t) = t h(t) / H(t)\\, where \\h\\ is the hazard rate and
\\H\\ the cumulative hazard. The density is estimated with
[`rsPDF()`](https://poduval.github.io/r-package.rs/reference/rsPDF.md),
the distribution function with
[`rsCDF()`](https://poduval.github.io/r-package.rs/reference/rsCDF.md)
and \\H\\ is obtained by numerical integration of \\h\\.

## Usage

``` r
rsEmpericalKernal(t, X, bw_method = 1, km_method = 1)
```

## Arguments

- t:

  Numeric vector of points at which to evaluate the estimator.

- X:

  Numeric vector of observed lifetimes.

- bw_method:

  Bandwidth rule: `1` is the normal-reference rule \\1.06\\ s\\
  n^{-1/5}\\, `2` is Silverman's rule \\0.9 \min(s, IQR/1.34)\\
  n^{-1/5}\\.

- km_method:

  Kernel: `1` Gaussian, `2` Epanechnikov.

## Value

A numeric vector of estimates (same length as `t`) with attribute `bw`,
the bandwidth used.

## References

Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

[`rsEmpericalDensity()`](https://poduval.github.io/r-package.rs/reference/rsEmpericalDensity.md)
for the empirical estimator,
[`rsKDE()`](https://poduval.github.io/r-package.rs/reference/rsKDE.md)
for the full pipeline.

## Examples

``` r
set.seed(1)
x <- rexp(30, 1)
rsEmpericalKernal(0.5, x)
#> [1] 1.315247
#> attr(,"bw")
#> [1] 0.5732828
rsEmpericalKernal(seq(0.1, 1, 0.1), x)
#>  [1] 1.080605 1.227669 1.266048 1.293105 1.315247 1.538758 1.594716 1.661959
#>  [9] 1.508930 1.599005
#> attr(,"bw")
#> [1] 0.5732828
```
