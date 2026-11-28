# Methods for ageint_study objects

[`print()`](https://rdrr.io/r/base/print.html) shows the bias/MSE table,
[`summary()`](https://rdrr.io/r/base/summary.html) a compact table with
bias (MSE) of each estimator and the relative efficiency \\RE =
MSE(L_n)/MSE(L_k)\\, and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws bias and
MSE per position.

## Arguments

- x, object:

  An
  [ageint_study](https://poduval.github.io/ageint/reference/ageint_study.md)
  object (`x` for [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), `object` for
  [`summary()`](https://rdrr.io/r/base/summary.html)).

- ...:

  Further arguments: passed to
  [`print()`](https://rdrr.io/r/base/print.html) for
  [`print()`](https://rdrr.io/r/base/print.html), to
  [`graphics::matplot()`](https://rdrr.io/r/graphics/matplot.html) for
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), ignored by
  [`summary()`](https://rdrr.io/r/base/summary.html).

## Value

[`print()`](https://rdrr.io/r/base/print.html) and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) return `x`
invisibly. [`summary()`](https://rdrr.io/r/base/summary.html) returns a
data frame with columns `position`, `empirical` and `kernel` (bias
(MSE), formatted) and `RE`, the relative efficiency.

## See also

[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)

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
print(r)
#>    estimator position       bias        mse
#> 1         Ln       P1        NaN        NaN
#> 2         Ln       P2        NaN        NaN
#> 3         Ln       P3 -0.5619870 0.31582937
#> 4         Ln       P4 -0.5624803 0.34179492
#> 5         Ln       P5 -0.1636965 0.51514096
#> 6         Ln       P6 -0.5608924 1.08342639
#> 7         Ln       P7  0.1957305 0.05543070
#> 8         Ln       P8 -0.1417392 0.10870608
#> 9         Ln       P9 -0.2168860 0.41044154
#> 10        Lk       P1 -0.1162055 0.01569702
#> 11        Lk       P2 -0.2170964 0.05185068
#> 12        Lk       P3 -0.2822887 0.08682882
#> 13        Lk       P4 -0.3726596 0.14633554
#> 14        Lk       P5 -0.4439604 0.21964915
#> 15        Lk       P6 -0.4094186 0.21393007
#> 16        Lk       P7 -0.2529892 0.07934015
#> 17        Lk       P8 -0.4465763 0.26350657
#> 18        Lk       P9 -0.6576290 0.61050688
summary(r)
#>   position              empirical                 kernel       RE
#> 1       P1              NaN (NaN) -1.162e-01 (1.570e-02)      NaN
#> 2       P2              NaN (NaN) -2.171e-01 (5.185e-02)      NaN
#> 3       P3 -5.620e-01 (3.158e-01) -2.823e-01 (8.683e-02) 3.64e+00
#> 4       P4 -5.625e-01 (3.418e-01) -3.727e-01 (1.463e-01) 2.34e+00
#> 5       P5 -1.637e-01 (5.151e-01) -4.440e-01 (2.196e-01) 2.35e+00
#> 6       P6 -5.609e-01 (1.083e+00) -4.094e-01 (2.139e-01) 5.06e+00
#> 7       P7  1.957e-01 (5.543e-02) -2.530e-01 (7.934e-02) 6.99e-01
#> 8       P8 -1.417e-01 (1.087e-01) -4.466e-01 (2.635e-01) 4.13e-01
#> 9       P9 -2.169e-01 (4.104e-01) -6.576e-01 (6.105e-01) 6.72e-01
plot(r)
```
