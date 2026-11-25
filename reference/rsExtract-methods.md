# Methods for rsExtract objects

[`print()`](https://rdrr.io/r/base/print.html) shows the bias/MSE table,
[`summary()`](https://rdrr.io/r/base/summary.html) a compact table with
bias (MSE) of each estimator and the relative efficiency \\RE =
MSE(L_n)/MSE(L_k)\\, and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws bias and
MSE per position.

## Usage

``` r
# S3 method for class 'rsExtract'
print(x, ...)

# S3 method for class 'rsExtract'
summary(object, ...)

# S3 method for class 'rsExtract'
plot(x, ...)
```

## Arguments

- x, object:

  An
  [`rsExtract()`](https://poduval.github.io/r-package.rs/reference/rsExtract.md)
  object.

- ...:

  Further arguments (ignored for `print` and `summary`; passed to
  [`graphics::matplot()`](https://rdrr.io/r/graphics/matplot.html) for
  `plot`).

## Value

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly,
[`summary()`](https://rdrr.io/r/base/summary.html) a data frame,
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) `x` invisibly.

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
print(r)
#>    estimator position       bias        mse
#> 1         Ln       P1        NaN        NaN
#> 2         Ln       P2        NaN        NaN
#> 3         Ln       P3 -0.5619870 0.31582937
#> 4         Ln       P4 -0.2541457 0.27167105
#> 5         Ln       P5 -0.3018944 0.44025522
#> 6         Ln       P6 -0.5035262 1.13063803
#> 7         Ln       P7  0.1519336 0.06005449
#> 8         Ln       P8 -0.1104203 0.08787679
#> 9         Ln       P9 -0.5052029 0.71476777
#> 10        Lk       P1 -0.1159375 0.01565123
#> 11        Lk       P2 -0.2187706 0.05245680
#> 12        Lk       P3 -0.2813919 0.08646898
#> 13        Lk       P4 -0.3719654 0.14592799
#> 14        Lk       P5 -0.4231480 0.20908195
#> 15        Lk       P6 -0.4079684 0.21342506
#> 16        Lk       P7 -0.2542951 0.07985594
#> 17        Lk       P8 -0.4645620 0.28262824
#> 18        Lk       P9 -0.7692511 0.85400464
summary(r)
#>   position              emperical                 kernal       RE
#> 1       P1              NaN (NaN) -1.159e-01 (1.565e-02)      NaN
#> 2       P2              NaN (NaN) -2.188e-01 (5.246e-02)      NaN
#> 3       P3 -5.620e-01 (3.158e-01) -2.814e-01 (8.647e-02) 3.65e+00
#> 4       P4 -2.541e-01 (2.717e-01) -3.720e-01 (1.459e-01) 1.86e+00
#> 5       P5 -3.019e-01 (4.403e-01) -4.231e-01 (2.091e-01) 2.11e+00
#> 6       P6 -5.035e-01 (1.131e+00) -4.080e-01 (2.134e-01) 5.30e+00
#> 7       P7  1.519e-01 (6.005e-02) -2.543e-01 (7.986e-02) 7.52e-01
#> 8       P8 -1.104e-01 (8.788e-02) -4.646e-01 (2.826e-01) 3.11e-01
#> 9       P9 -5.052e-01 (7.148e-01) -7.693e-01 (8.540e-01) 8.37e-01
plot(r)
```
