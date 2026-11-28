# Kernel estimator of the ageing intensity function

Computes the kernel estimator \\L_k(t)\\ of the ageing intensity
function \\L_X(t) = t h(t) / H(t)\\, where \\h\\ is the hazard rate and
\\H\\ the cumulative hazard. The density is estimated with
[`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md),
the distribution function with
[`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md)
and \\H\\ is obtained by numerical integration of \\h\\.

## Usage

``` r
ageint_kernel(t, X, bw_method = 1, km_method = 1)
```

## Arguments

- t:

  Numeric vector of points (`t > 0`) at which to evaluate the estimator.

- X:

  Numeric vector of observed lifetimes (at least 3 non-negative, finite
  values) or an
  [ageint_sample](https://poduval.github.io/ageint/reference/ageint_sample.md).

- bw_method:

  Bandwidth rule: `1` (default) is the normal-reference rule \\1.06\\
  s\\ n^{-1/5}\\, `2` is Silverman's rule \\0.9 \min(s, IQR/1.34)\\
  n^{-1/5}\\.

- km_method:

  Kernel: `1` Gaussian (default), `2` Epanechnikov.

## Value

A numeric vector of estimates (same length as `t`) with attribute `bw`,
the bandwidth used.

## Details

The bandwidth is computed once from the whole sample `X` (not from `t`)
and returned as the `bw` attribute.

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

[`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md)
for the empirical estimator,
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
for the full pipeline.

## Examples

``` r
set.seed(1)
x <- rexp(30, 1)
ageint_kernel(0.5, x)
#> [1] 1.315247
#> attr(,"bw")
#> [1] 0.5732828
ageint_kernel(seq(0.1, 1, 0.1), x)
#>  [1] 1.080605 1.227669 1.266048 1.293105 1.315247 1.538758 1.594716 1.661959
#>  [9] 1.508930 1.599005
#> attr(,"bw")
#> [1] 0.5732828
```
