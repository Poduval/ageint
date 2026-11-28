
<!-- README.md is generated from README.Rmd. Edit README.Rmd, then run
     rmarkdown::render("README.Rmd") (after installing the package). -->

<img src="man/figures/logo.png" align="right" height="139" alt="ageint logo" />

# ageint: ageing intensity estimation 📈⏳

<!-- badges: start -->

[![R-CMD-check](https://github.com/Poduval/ageint/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Poduval/ageint/actions/workflows/R-CMD-check.yaml)
[![Codecov](https://codecov.io/gh/Poduval/ageint/graph/badge.svg)](https://app.codecov.io/gh/Poduval/ageint)
[![License: GPL
v2](https://img.shields.io/badge/License-GPL%20v2-blue.svg)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html)
<!-- badges: end -->

> **How fast does something age?** `ageint` estimates the **ageing
> intensity function** of a lifetime distribution with a classic
> *empirical* estimator and a *kernel* estimator, and ships everything
> needed to simulate, compare and reproduce them. 🔬

It implements the methods of the paper [*Kernel-based Estimation of
Ageing Intensity Function: Properties and
Applications*](https://doi.org/10.17713/ajs.v52i5.1497), *Austrian
Journal of Statistics* 52(5), 16-33. 📄

## ✨ Why the ageing intensity function?

For a lifetime $X$ with hazard $h$ and cumulative hazard $H$,

$$L_X(t)=\frac{t\,h(t)}{H(t)}=-\frac{t\,f(t)}{S(t)\log S(t)}$$

is the hazard at time $t$ relative to the average hazard so far. It is
**scale free**, so ageing of very different devices or populations can
be compared on one axis:

| $L_X(t)$ | Interpretation                              |
|:---------|:--------------------------------------------|
| $>1$     | 🔴 ageing: failure risk is rising           |
| $=1$     | 🟡 no ageing (exponential lifetime)         |
| $<1$     | 🟢 negative ageing: failure risk is falling |

For a Weibull lifetime it is simply the **shape parameter**, at every
$t$.

## 📦 Installation

``` r
# from CRAN (once released)
install.packages("ageint")

# development version
# install.packages("remotes")
remotes::install_github("Poduval/ageint")
```

## 🚀 Quick start

``` r
library(ageint)

fit <- ageint_fit(n = 100, shape = 2, scale = 2, seed = 11)   # Weibull: true L = 2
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

<img src="man/figures/README-quick-plot-1.png" alt="" width="100%" style="display: block; margin: auto;" />

Both estimators are compared with the true function (dashed). The kernel
estimator $L_k$ is visibly steadier than the empirical estimator $L_n$
✅.

## 🧭 How it works

``` mermaid
flowchart LR
    A["🎲 ageint_simulate()<br/>simulate lifetimes<br/>+ true L(t)"] --> C
    B["📋 your data<br/>ageint_fit(input = ...)"] --> C
    C{{"ageint_fit()"}} --> D["Ln: empirical<br/>ageint_empirical()"]
    C --> E["Lk: kernel<br/>ageint_kernel()<br/>ageint_pdf() + ageint_cdf()"]
    D --> F["📊 plot() / print()"]
    E --> F
    F --> G["🔁 ageint_study()<br/>bias · MSE · RE"]
```

| Step | Function | What it does |
|:---|:---|:---|
| 🎲 simulate | `ageint_simulate()` | Weibull, Gompertz, Makeham, inverse Lomax, with the **true** $L_X$ and a stored seed |
| 📐 estimate | `ageint_fit()` | $L_n$ and $L_k$ at sample quantiles (or at every observation) |
| 🧱 building blocks | `ageint_pdf()`, `ageint_cdf()`, `ageint_quantiles()`, `ageint_kernel()`, `ageint_empirical()` | kernel density, empirical cdf, evaluation grid, the two estimators |
| ⚡ replicate | `ageint_replicate()` | many runs, optionally in parallel (`cores`) |
| 🔁 summarise | `ageint_study()` | bias, MSE and relative efficiency over Monte Carlo runs |
| 🗃️ data | `bearings` | 23 ball-bearing lifetimes |

## 🎯 Supported lifetime laws

<img src="man/figures/distributions.png" alt="" width="100%" />

## 🧪 Monte Carlo comparison

``` r
runs <- lapply(1:100, function(s) ageint_fit(n = 50, shape = 2, scale = 2, nq = 5, seed = s))
summary(ageint_study(runs))
#>   position              empirical                 kernel       RE
#> 1       P1 -2.537e+00 (1.799e+01)  1.421e-01 (7.886e-02) 2.28e+02
#> 2       P2 -9.234e-01 (2.583e+00)  9.341e-03 (6.112e-02) 4.23e+01
#> 3       P3 -5.220e-01 (9.697e-01) -5.286e-02 (7.925e-02) 1.22e+01
#> 4       P4 -2.996e-01 (6.017e-01) -1.204e-01 (1.245e-01) 4.83e+00
#> 5       P5 -9.475e-02 (5.407e-01) -2.556e-01 (2.973e-01) 1.82e+00
```

`RE = MSE(Ln) / MSE(Lk)`: values above 1 mean the kernel estimator wins
🏆.

<img src="man/figures/montecarlo.png" alt="" width="100%" />

## ⚙️ Real data: ball bearings 🔩

``` r
rb <- ageint_fit(input = bearings, nq = NULL, bw_value = 21)
#> Input variable is considered
#> Parameters will not be available in the output
```

<img src="man/figures/bearings.png" alt="" width="80%" style="display: block; margin: auto;" />

Away from the tails the kernel estimate hovers around 2, in line with
the well-known Weibull fit (shape ≈ 2) of this data set.

## 🔁 Reproducibility

Every `ageint_simulate()`/`ageint_fit()` run stores its `seed`, and your
own random number stream is never disturbed:

``` r
a <- ageint_fit(n = 30, shape = 2, seed = 3)
#> Following parameters are missing, set to default --> scale
b <- ageint_fit(n = 30, shape = 2, seed = a@seed)
#> Following parameters are missing, set to default --> scale
identical(a@lk, b@lk)
#> [1] TRUE
```

## 📚 Learn more

- Vignette: `vignette("ageing-intensity", package = "ageint")`
- Function reference: `?ageint`
- Changes:
  [NEWS.md](https://github.com/Poduval/ageint/blob/main/NEWS.md)

## 📝 Citation

``` r
citation("ageint")
```

## 👥 Authors

- **R S Rasin**: author of the research paper and the concept behind the
  package; co-author of the package
  ([LinkedIn](https://www.linkedin.com/in/rasin-r-s-82196a32/)).
- **S M Sunoj**: co-author of the research paper and the package
  ([LinkedIn](https://www.linkedin.com/in/sunoj-s-m-78b816a)).
- **Rakesh Poduval**: package engineer and maintainer
  ([LinkedIn](https://www.linkedin.com/in/poduvalrakesh/)).

## 🤝 Contributing

Issues and pull requests are welcome; see
[CONTRIBUTING.md](https://github.com/Poduval/ageint/blob/main/CONTRIBUTING.md).
