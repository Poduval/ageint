# Summarise many ageing intensity runs

Aggregates a list of
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
results (a Monte Carlo study) into the bias and mean squared error of
both estimators at each evaluation position. With bias \\=
\mathrm{mean}(L_X - \hat L)\\ and MSE \\= \mathrm{mean}((L_X - \hat
L)^2)\\; the relative efficiency of the kernel estimator is \\RE =
MSE(L_n) / MSE(L_k)\\ (see
[`summary()`](https://rdrr.io/r/base/summary.html) in
[ageint_study-methods](https://poduval.github.io/ageint/reference/ageint_study-methods.md)).
Here \\\hat L\\ is \\L_n\\ or \\L_k\\ and `NA` estimates are dropped.

## Usage

``` r
ageint_study(x)
```

## Arguments

- x:

  A non-empty list of
  [ageint_fit](https://poduval.github.io/ageint/reference/ageint_fit.md)
  objects from simulated data, all evaluated at the same number of
  points (`nq`).

## Value

An object of class `ageint_study`.

## Details

Properties, read with `@`:

- `performance`: data frame with columns `estimator` (`"Ln"` or `"Lk"`),
  `position` (`"P1"`, `"P2"`, ...), `bias` and `mse`.

- `residuals`: data frame with one row per run and estimator and columns
  `estimator`, `sample`, `bw` (bandwidth of the run) and `P1`, `P2`, ...
  holding \\L_X - \hat L\\ at each evaluation position.

All runs must come from simulated data, since the true function is
needed.

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

[ageint_study-methods](https://poduval.github.io/ageint/reference/ageint_study-methods.md),
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)

## Examples

``` r
x <- lapply(rep(40, 5), ageint_fit, shape = 1, scale = 2, distribution = "weibull")
#> Following parameters are missing, set to default --> n
#> Following parameters are not usable, removing them --> 
#> Following parameters are missing, set to default --> n
#> Following parameters are not usable, removing them --> 
#> Following parameters are missing, set to default --> n
#> Following parameters are not usable, removing them --> 
#> Following parameters are missing, set to default --> n
#> Following parameters are not usable, removing them --> 
#> Following parameters are missing, set to default --> n
#> Following parameters are not usable, removing them --> 
r <- ageint_study(x)
r
#>    estimator position        bias        mse
#> 1         Ln       P1         NaN        NaN
#> 2         Ln       P2         NaN        NaN
#> 3         Ln       P3 -0.45636587 0.20826981
#> 4         Ln       P4 -0.23076073 0.46006100
#> 5         Ln       P5  0.05998004 0.10747839
#> 6         Ln       P6  0.04731776 0.06337075
#> 7         Ln       P7 -0.28753708 0.27499179
#> 8         Ln       P8 -0.32236289 0.35646009
#> 9         Ln       P9 -0.09267589 0.32651035
#> 10        Lk       P1 -0.12410463 0.01619531
#> 11        Lk       P2 -0.22452050 0.05211948
#> 12        Lk       P3 -0.30558871 0.09397348
#> 13        Lk       P4 -0.36218749 0.13410882
#> 14        Lk       P5 -0.42996005 0.20629806
#> 15        Lk       P6 -0.40298114 0.18581017
#> 16        Lk       P7 -0.53521180 0.31061561
#> 17        Lk       P8 -0.60407051 0.43684675
#> 18        Lk       P9 -0.56659975 0.43099166
summary(r)
#>   position              empirical                 kernel       RE
#> 1       P1              NaN (NaN) -1.241e-01 (1.620e-02)      NaN
#> 2       P2              NaN (NaN) -2.245e-01 (5.212e-02)      NaN
#> 3       P3 -4.564e-01 (2.083e-01) -3.056e-01 (9.397e-02) 2.22e+00
#> 4       P4 -2.308e-01 (4.601e-01) -3.622e-01 (1.341e-01) 3.43e+00
#> 5       P5  5.998e-02 (1.075e-01) -4.300e-01 (2.063e-01) 5.21e-01
#> 6       P6  4.732e-02 (6.337e-02) -4.030e-01 (1.858e-01) 3.41e-01
#> 7       P7 -2.875e-01 (2.750e-01) -5.352e-01 (3.106e-01) 8.85e-01
#> 8       P8 -3.224e-01 (3.565e-01) -6.041e-01 (4.368e-01) 8.16e-01
#> 9       P9 -9.268e-02 (3.265e-01) -5.666e-01 (4.310e-01) 7.58e-01
```
