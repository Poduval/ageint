# Technical notes: algorithms, objects and reproducibility

This article describes how `ageint` is built: the data flow, what each
estimator does numerically, the S7 result classes, reproducibility, and
the practical limits. The mathematics is in
[`vignette("theory")`](https://poduval.github.io/ageint/articles/theory.md).

## Data flow

    ageint_simulate()  --->  ageint_sample  (values, params, ai, seed, distribution)
            |                       |
            v                       v
       ageint_fit()  <---  input = real data
            |
            |-- ageint_quantiles()   evaluation points t
            |-- ageint_kernel()  --> ageint_pdf() + ageint_cdf() + numerical integral
            |-- ageint_empirical()   interval counts
            v
       ageint_fit  (ln, lk, ai, t, bw, nq, params, seed, distribution)
            |
            v
       ageint_study()  over a list of fits --> bias, MSE, relative efficiency

[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
is the entry point. It either simulates a sample (arguments are
forwarded to
[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md))
or takes observed lifetimes through `input`. It then evaluates $`L_k`$
and $`L_n`$ at the same points and stores the truth alongside (`NA` for
real data).

## Evaluation points

`ageint_quantiles(x, nq)` returns the interior quantiles at
probabilities $`1/(nq+1), \dots, nq/(nq+1)`$; the default `nq = 9` gives
the deciles. With `nq = NULL` in
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
every observation is an evaluation point.

``` r

ageint_quantiles(bearings, 4)
#> <ageint_quantiles>
#>    20%    40%    60%    80% 
#>  43.51  53.69  68.69 102.50
```

## The kernel estimator

`ageint_kernel(t, X)` is built from three pieces:

1.  [`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md):
    the kernel density estimate, a direct $`O(n)`$ sum per evaluation
    point (no FFT or binning), exact for the chosen kernel.
2.  [`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md):
    the empirical distribution function, $`O(n)`$ per point.
3.  The cumulative hazard $`\hat H(t) = \int_0^t \hat f/(1-\hat F_n)`$,
    computed with
    [`stats::integrate()`](https://rdrr.io/r/stats/integrate.html)
    separately for each $`t`$, with `stop.on.error = FALSE` so that a
    failed integration returns its best value instead of an error.

The cost is therefore about (number of
[`integrate()`](https://rdrr.io/r/stats/integrate.html) evaluations)
$`\times\, n`$ per evaluation point. This is negligible for the default
nine quantiles, and is why large Monte Carlo studies (1000 runs, several
sample sizes) are slow.

The bandwidth is computed once from the full sample, not from `t`, and
is returned as the `bw` attribute.
[`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md)
returns a list with the density `values` and the `bw` used.

``` r

x <- ageint_simulate(n = 40, shape = 2, scale = 2, seed = 3)@values
d <- ageint_pdf(c(1, 2, 3), x)
d$bw
#> [1] 0.3978903
d$values
#> [1] 0.3282616 0.4086497 0.1951767
ageint_cdf(c(1, 2, 3), x)
#> [1] 0.175 0.600 0.950
```

Kernels are Gaussian or Epanechnikov; bandwidth rules are
normal-reference or Silverman (`bw_method`), see the theory article.

## The empirical estimator

`ageint_empirical(t, X)` builds the interval grid $`0, h, 2h, \dots`$ up
to $`\max X + h`$ and counts observations beyond the interval start of
$`t`$ and of $`t + h`$. Returned values are `NA` where the formula is
not finite (no observations left, or $`N_1 = n`$). `bw_value` fixes the
width; otherwise the common bandwidth from `bw_method` is used, and
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
checks that both estimators then share it.

``` r

ageint_empirical(c(0.5, 1, 2), x)
#> [1]       NA 3.313037 1.714287
#> attr(,"bw")
#> [1] 0.3978903
ageint_empirical(c(0.5, 1, 2), x, bw_value = 0.5)
#> [1]       NA       NA 3.063806
#> attr(,"bw")
#> [1] 0.5
```

Both estimators accept a vector `t`, and attach the bandwidth used as
the `bw` attribute.

## Inputs are validated

Lifetimes must be a numeric vector of at least three finite,
non-negative values; otherwise an informative error is raised.

``` r

ageint_kernel(1, c(1, 2))
#> Error:
#> ! `X` must be a numeric vector with at least 3 values
ageint_empirical(1, c(1, 2, NA))
#> Error:
#> ! `X` must not contain missing or infinite values
ageint_simulate(n = 10, distribution = "normal")
#> Error:
#> ! `distribution` must be one of: weibull, gompertz, makeham, invlomax
```

## S7 result classes

Results are [S7](https://rconsortium.github.io/S7/) objects with typed,
validated properties, read with `@`:

| class | created by | main properties |
|:---|:---|:---|
| `ageint_sample` | [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md) | `values`, `params`, `ai` (function), `seed`, `distribution` |
| `ageint_quantiles` | [`ageint_quantiles()`](https://poduval.github.io/ageint/reference/ageint_quantiles.md) | `values`, `probs` |
| `ageint_fit` | [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md) | `ln`, `lk`, `ai`, `t`, `bw`, `nq`, `params`, `seed`, `distribution` |
| `ageint_study` | [`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md) | `performance`, `residuals` |

``` r

fit <- ageint_fit(n = 60, shape = 2, scale = 2, seed = 5)
fit@bw
#> [1] 0.418936
fit@seed
#> [1] 5
fit@lk
#> [1] 1.576506 1.620632 1.684520 1.830826 2.038789 2.197630 2.225550 2.610816
#> [9] 3.041872
```

Methods are provided for [`print()`](https://rdrr.io/r/base/print.html),
[`format()`](https://rdrr.io/r/base/format.html),
[`summary()`](https://rdrr.io/r/base/summary.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html),
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) and, for
vector-like classes, [`length()`](https://rdrr.io/r/base/length.html),
`[` and [`as.numeric()`](https://rdrr.io/r/base/numeric.html). Because
vector-like results keep their data in a `values` property, use
`as.numeric(q)` or `q@values` to obtain a plain vector.

``` r

head(as.data.frame(fit))
#>           t       Ln       Lk Ai
#> 1 0.5672836 6.197942 1.576506  2
#> 2 0.8957333 1.723645 1.620632  2
#> 3 1.2183382 2.344429 1.684520  2
#> 4 1.5308413 2.106568 1.830826  2
#> 5 1.7048484 2.023055 2.038789  2
#> 6 1.9504099 2.314450 2.197630  2
```

## Reproducibility

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
takes a `seed`. If it is `NULL` a random seed is drawn and stored in the
result, so any run can be reproduced from `fit@seed`. The draw is made
with the seed set and the **session’s own random-number stream is
restored afterwards**, so simulating does not disturb the user’s
[`set.seed()`](https://rdrr.io/r/base/Random.html) sequence.

``` r

set.seed(10); a <- runif(1)
set.seed(10); invisible(ageint_simulate(n = 5, shape = 2, seed = 99)); b <- runif(1)
identical(a, b)
#> [1] TRUE

identical(ageint_simulate(n = 5, shape = 2, seed = 99)@values,
          ageint_simulate(n = 5, shape = 2, seed = 99)@values)
#> [1] TRUE
```

## Monte Carlo studies

[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
takes a list of simulated `ageint_fit` objects with the same `nq` and
returns bias and MSE per estimator and position, plus the residuals
$`L_X - \hat L`$ and the bandwidth of every run. Evaluation positions
are named `P1, P2, ...`.

``` r

runs <- lapply(1:20, function(s) ageint_fit(n = 50, shape = 2, scale = 2,
                                            nq = 3, seed = s))
st <- ageint_study(runs)
st@performance
#>   estimator position         bias        mse
#> 1        Ln       P1 -1.317801313 5.91868007
#> 2        Ln       P2 -0.427269601 0.63820035
#> 3        Ln       P3 -0.316070529 0.35690041
#> 4        Lk       P1  0.131780551 0.07509570
#> 5        Lk       P2  0.009447378 0.05707580
#> 6        Lk       P3 -0.174287445 0.09971825
summary(st)
#>   position              empirical                 kernel       RE
#> 1       P1 -1.318e+00 (5.919e+00)  1.318e-01 (7.510e-02) 7.88e+01
#> 2       P2 -4.273e-01 (6.382e-01)  9.447e-03 (5.708e-02) 1.12e+01
#> 3       P3 -3.161e-01 (3.569e-01) -1.743e-01 (9.972e-02) 3.58e+00
```

Real-data fits cannot be used here because the truth is needed.

## Practical guidance

- Start with the default bandwidth rule and Gaussian kernel; compare
  `bw_method = 2` when the data are skewed or have outliers.
- Expect `NA` (empirical) or unstable values (kernel) at the largest
  quantiles, where almost no observations remain at risk. They are not
  dropped silently; inspect them with
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).
- For simulation studies use a fixed `seed` per run (for example
  `seed = s` in a loop) and keep the number of replications small while
  developing.
- Small samples (below about 30) give noisy estimates; compare against
  `fit@ai` to calibrate expectations.

## Package internals at a glance

| file | content |
|:---|:---|
| `R/distributions.R` | [`rinvlomax()`](https://poduval.github.io/ageint/reference/rinvlomax.md), [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md) with the true $`L_X`$ |
| `R/kernel-univariate.R` | [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md), [`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md), [`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md), [`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md) |
| `R/class-*.R`, `R/methods-*.R` | S7 classes and their methods |
| `R/onload.R` | [`S7::methods_register()`](https://rconsortium.github.io/S7/reference/S7_on_load.html) and the `as.double` registration |
| `data/bearings.rda` | 23 ball-bearing lifetimes |

Bivariate estimators are not part of the package.
