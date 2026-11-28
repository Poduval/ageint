# Estimating the ageing intensity function

## The ageing intensity function

For a non-negative lifetime $`X`$ with density $`f`$, survival function
$`S`$, hazard rate $`h = f/S`$ and cumulative hazard $`H = -\log S`$,
the **ageing intensity function** is

``` math
L_X(t) = \frac{t\,h(t)}{H(t)} = -\frac{t\,f(t)}{S(t)\log S(t)} .
```

It compares the hazard at time $`t`$ with the average hazard up to
$`t`$, so it is scale free: $`L_X(t) > 1`$ signals an ageing
(increasing-hazard) population, $`L_X(t) < 1`$ the opposite, and for the
Weibull law it equals the shape parameter at every $`t`$.

The package implements two non-parametric estimators:

- $`L_n`$, the **empirical** estimator, based on counts in intervals of
  width equal to the bandwidth
  ([`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md));
- $`L_k`$, the **kernel** estimator, built from a kernel density
  estimate and the empirical distribution function
  ([`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md)).

## One simulated sample

[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
simulates lifetimes, evaluates both estimators at sample quantiles and
attaches the true function:

``` r

fit <- ageint_fit(n = 100, shape = 2, scale = 2, seed = 11)
fit
#> <ageint_fit> ageing intensity estimates (bandwidth = 0.3778)
#>   distribution: weibull, seed: 11
#>       t    Ln    Lk Ai
#>  0.9107 7.997 2.251  2
#>  1.3130 2.697 2.298  2
#>  1.5910 3.637 2.376  2
#>  1.7120 3.913 2.593  2
#>  1.9000 2.032 2.685  2
#>  2.1310 2.278 2.687  2
#>  2.4430 3.341 2.519  2
#>  2.5790 3.526 3.083  2
#>  3.1470 1.715 2.017  2
```

``` r

plot(fit, ylim = c(0, 5))
```

![](ageing-intensity_files/figure-html/unnamed-chunk-3-1.png)

The result is an S7 object; its properties are read with `@`, for
example `fit@lk` (kernel estimates), `fit@ln` (empirical), `fit@ai`
(truth), `fit@t` (evaluation points) and `fit@bw` (bandwidth).

The `seed` is stored in the result, so the run can always be reproduced.
The session’s own random number stream is left untouched.

## Other lifetime distributions

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
supports Weibull, Gompertz, Makeham and inverse Lomax lifetimes and
returns the true $`L_X`$ as a function:

``` r

t <- seq(0.05, 3, length.out = 200)
g <- ageint_simulate(n = 10, shape = 1, rate = 1, distribution = "gompertz", seed = 1)
m <- ageint_simulate(n = 10, shape = 1, scale = 1, epsilon = 0.5,
            distribution = "makeham", seed = 1)
plot(t, g@ai(t), type = "l", lwd = 2, col = "#d62728", ylim = c(0, 4),
     xlab = "t", ylab = expression(L[X](t)))
lines(t, m@ai(t), lwd = 2, col = "#2ca02c")
legend("topright", c("Gompertz", "Makeham"), col = c("#d62728", "#2ca02c"),
       lwd = 2, bty = "n")
```

![](ageing-intensity_files/figure-html/unnamed-chunk-4-1.png)

## Bandwidth and kernel

Two bandwidth rules (`bw_method`) and two kernels (`km_method`) are
available:

| `bw_method` | rule                                                     |
|:------------|:---------------------------------------------------------|
| `1`         | normal reference, $`1.06\, s\, n^{-1/5}`$                |
| `2`         | Silverman, $`0.9 \min(s, \mathrm{IQR}/1.34)\, n^{-1/5}`$ |

`km_method = 1` is the Gaussian and `2` the Epanechnikov kernel. The
empirical estimator can additionally use a fixed `bw_value`.

``` r

ageint_fit(n = 50, shape = 2, seed = 4, bw_method = 2, km_method = 2, nq = 4)
#> Following parameters are missing, set to default --> scale
#> <ageint_fit> ageing intensity estimates (bandwidth = 0.1673)
#>   distribution: weibull, seed: 4
#>       t    Ln    Lk Ai
#>  0.3355 1.123 1.651  2
#>  0.6225 2.087 1.661  2
#>  0.8197 2.716 2.550  2
#>  1.1220 1.566 1.775  2
```

## A Monte Carlo study

[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
aggregates many runs into bias, mean squared error and the relative
efficiency $`RE = \mathrm{MSE}(L_n)/\mathrm{MSE}(L_k)`$; values above 1
favour the kernel estimator.

``` r

runs <- lapply(1:50, function(s) ageint_fit(n = 50, shape = 2, scale = 2,
                                       nq = 5, seed = s))
res <- ageint_study(runs)
summary(res)
#>   position              empirical                 kernel       RE
#> 1       P1 -2.054e+00 (1.209e+01)  1.407e-01 (8.527e-02) 1.42e+02
#> 2       P2 -1.002e+00 (2.956e+00) -2.346e-03 (6.956e-02) 4.25e+01
#> 3       P3 -4.791e-01 (8.575e-01) -8.123e-02 (9.359e-02) 9.16e+00
#> 4       P4 -3.755e-01 (5.752e-01) -1.668e-01 (1.415e-01) 4.06e+00
#> 5       P5 -1.530e-01 (5.456e-01) -2.869e-01 (2.947e-01) 1.85e+00
```

``` r

plot(res)
```

![](ageing-intensity_files/figure-html/unnamed-chunk-7-1.png)

## Real data

The `bearings` data are the lifetimes (millions of revolutions) of 23
ball bearings. Passing them through `input` skips the simulation; with
`nq = NULL` every observation is an evaluation point.

``` r

rb <- ageint_fit(input = bearings, nq = NULL, bw_value = 21)
#> Input variable is considered
#> Parameters will not be available in the output
d <- as.data.frame(rb)
d <- d[is.finite(d$Ln) & is.finite(d$Lk), ]
d <- d[order(d$t), ]
plot(d$t, d$Lk, type = "o", pch = 17, col = "#d62728", lwd = 2, ylim = c(0, 8),
     xlab = "millions of revolutions", ylab = expression(L[X](t)))
lines(d$t, d$Ln, type = "o", pch = 16, col = "#1f77b4", lwd = 2)
abline(h = 2, lty = 2)
```

![](ageing-intensity_files/figure-html/unnamed-chunk-8-1.png)

Away from the extremes the kernel estimate stays close to 2, consistent
with a Weibull law of shape about 2. Estimates in the far tail are
unstable by nature (the survival function approaches zero), and the
empirical estimator returns `NA` where it is undefined.

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)
