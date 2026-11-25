# Summarise many ageing intensity runs

Aggregates a list of
[`rsKDE()`](https://poduval.github.io/r-package.rs/reference/rsKDE.md)
results (a Monte Carlo study) into the bias and mean squared error of
both estimators at each evaluation position. With bias \\=
\mathrm{mean}(L_X - \hat L)\\ and MSE \\= \mathrm{mean}((L_X - \hat
L)^2)\\; the relative efficiency of the kernel estimator is \\RE =
MSE(L_n) / MSE(L_k)\\ (see
[`summary.rsExtract()`](https://poduval.github.io/r-package.rs/reference/rsExtract-methods.md)).

## Usage

``` r
rsExtract(x)
```

## Arguments

- x:

  A list of `rsKDE` objects, all evaluated at the same number of
  quantiles.

## Value

An object of class `rsExtract`: a list with `performance` (bias and MSE
per estimator and position) and `res` (the residuals of every run).

## References

Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## Examples

``` r
x <- lapply(rep(40, 5), rsKDE, shape = 1, scale = 2, distribution = "weibull")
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
r <- rsExtract(x)
r
#>    estimator position        bias        mse
#> 1         Ln       P1         NaN        NaN
#> 2         Ln       P2         NaN        NaN
#> 3         Ln       P3 -0.45636587 0.20826981
#> 4         Ln       P4 -0.40937463 0.68209454
#> 5         Ln       P5  0.30035978 0.13948396
#> 6         Ln       P6  0.10627517 0.08098339
#> 7         Ln       P7 -0.08878418 0.10001901
#> 8         Ln       P8 -0.16383478 0.10054734
#> 9         Ln       P9 -0.16595439 0.27137190
#> 10        Lk       P1 -0.10708852 0.01181807
#> 11        Lk       P2 -0.20204202 0.04164299
#> 12        Lk       P3 -0.27608836 0.07765284
#> 13        Lk       P4 -0.34170167 0.11991281
#> 14        Lk       P5 -0.43428134 0.20884845
#> 15        Lk       P6 -0.38210381 0.17620927
#> 16        Lk       P7 -0.46245211 0.25588282
#> 17        Lk       P8 -0.52228491 0.32380596
#> 18        Lk       P9 -0.58907694 0.46495360
summary(r)
#>   position              emperical                 kernal       RE
#> 1       P1              NaN (NaN) -1.071e-01 (1.182e-02)      NaN
#> 2       P2              NaN (NaN) -2.020e-01 (4.164e-02)      NaN
#> 3       P3 -4.564e-01 (2.083e-01) -2.761e-01 (7.765e-02) 2.68e+00
#> 4       P4 -4.094e-01 (6.821e-01) -3.417e-01 (1.199e-01) 5.69e+00
#> 5       P5  3.004e-01 (1.395e-01) -4.343e-01 (2.088e-01) 6.68e-01
#> 6       P6  1.063e-01 (8.098e-02) -3.821e-01 (1.762e-01) 4.60e-01
#> 7       P7 -8.878e-02 (1.000e-01) -4.625e-01 (2.559e-01) 3.91e-01
#> 8       P8 -1.638e-01 (1.005e-01) -5.223e-01 (3.238e-01) 3.11e-01
#> 9       P9 -1.660e-01 (2.714e-01) -5.891e-01 (4.650e-01) 5.84e-01
```
