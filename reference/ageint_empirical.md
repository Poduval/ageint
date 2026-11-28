# Empirical estimator of the ageing intensity function

Computes the empirical (histogram-interval) estimator \\L_n(t)\\ of the
ageing intensity function. The lifetime axis is cut into intervals of
width `h` (the bandwidth) and \\L_n(t) = -t (N_1 - N_2) / (N_1 h
\log(N_1 / n))\\, where \\N_1\\ and \\N_2\\ count the observations
beyond the interval start of `t` and `t + h`.

## Usage

``` r
ageint_empirical(t, X, bw_method = 1, bw_value = NULL)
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

- bw_value:

  Fixed bandwidth, a single positive number (the interval width `h`). If
  `NULL` (default) the bandwidth of `bw_method` is used.

## Value

A numeric vector of estimates (same length as `t`; `NA` where the
estimator is undefined) with attribute `bw`.

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

[`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md)

## Examples

``` r
set.seed(1)
x <- rexp(30, 1)
ageint_empirical(1.1, x)
#> [1] 2.366139
#> attr(,"bw")
#> [1] 0.5732828
ageint_empirical(seq(0.1, 1, 0.1), x)
#>  [1]       NA       NA       NA       NA       NA 1.290621 1.505725 1.720828
#>  [9] 1.935932 2.151036
#> attr(,"bw")
#> [1] 0.5732828
ageint_empirical(seq(0.1, 1, 0.1), x, bw_value = 0.5)
#>  [1]       NA       NA       NA       NA       NA 1.758652 2.051761 2.344869
#>  [9] 2.637978 2.931086
#> attr(,"bw")
#> [1] 0.5
```
