# Estimate the ageing intensity function (empirical and kernel)

Main entry point of the package. Draws (or takes) a sample of lifetimes
and evaluates both estimators of the ageing intensity function, the
empirical \\L_n\\
([`rsEmpericalDensity()`](https://poduval.github.io/r-package.rs/reference/rsEmpericalDensity.md))
and the kernel \\L_k\\
([`rsEmpericalKernal()`](https://poduval.github.io/r-package.rs/reference/rsEmpericalKernal.md)),
at `nq` equidistant sample quantiles, next to the true function \\L_X\\
when the data are simulated.

## Usage

``` r
rsKDE(
  ...,
  distribution = "weibull",
  bw_method = 1,
  bw_value = NULL,
  km_method = 1,
  nq = 9,
  input = NULL
)

# S3 method for class 'rsKDE'
print(x, digits = 4, ...)

# S3 method for class 'rsKDE'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)
```

## Arguments

- ...:

  Sample size `n` and parameters of the distribution, passed to
  [`rsCall()`](https://poduval.github.io/r-package.rs/reference/rsCall.md)
  (this includes `seed`). Ignored when `input` is given.

- distribution:

  One of `"weibull"`, `"gompertz"`, `"makeham"`, `"invlomax"`.

- bw_method:

  Bandwidth rule, see
  [`rsEmpericalKernal()`](https://poduval.github.io/r-package.rs/reference/rsEmpericalKernal.md).

- bw_value:

  Fixed bandwidth, optional; used by the empirical estimator (the kernel
  estimator always uses `bw_method`).

- km_method:

  Kernel, `1` Gaussian or `2` Epanechnikov.

- nq:

  Number of sample quantiles at which the estimators are evaluated
  (default 9). If `NULL`, every observation is used.

- input:

  Optional numeric vector of observed lifetimes (real data); then no
  true function is available and `Ai` is `NA`.

- x:

  An `rsKDE` object.

- digits:

  Number of significant digits shown.

- row.names, optional:

  Ignored; present for S3 compatibility.

## Value

An object of class `rsKDE`: a list with the vectors `Ln`, `Lk` and `Ai`
(true values, `NA` for real data). Attributes: `params`, `seed`, `bw`,
`nq`, `points` (evaluation points) and `distribution`.

## Methods (by generic)

- `print(rsKDE)`: Print method: a compact table of the estimates.

- `as.data.frame(rsKDE)`: Coerce to a data frame with columns `t`, `Ln`,
  `Lk`, `Ai` (handy for custom plots).

## References

Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

[`rsExtract()`](https://poduval.github.io/r-package.rs/reference/rsExtract.md)
to summarise many runs,
[`plot.rsKDE()`](https://poduval.github.io/r-package.rs/reference/plot.rsKDE.md),
[bearings](https://poduval.github.io/r-package.rs/reference/bearings.md)
for a real-data example.

## Examples

``` r
r <- rsKDE(n = 30, shape = 2, seed = 1)
#> Following parameters are missing, set to default --> scale
r
#> <rsKDE> ageing intensity estimates (bandwidth = 0.2465)
#>   distribution: weibull, seed: 1
#>       t    Ln    Lk Ai
#>  0.3052 2.564 1.521  2
#>  0.4761 3.999 1.607  2
#>  0.6017 3.191 1.694  2
#>  0.6702 3.554 1.863  2
#>  0.9054 2.282 1.793  2
#>  0.9817 2.475 2.097  2
#>  1.0710 1.575 2.400  2
#>  1.2480 2.484 2.451  2
#>  1.3290 2.647 3.671  2
rsKDE(n = 30, shape = 1, scale = 2, bw_value = 1)
#> <rsKDE> ageing intensity estimates (bandwidth = 0.835)
#>   distribution: weibull, seed: 303
#>       t     Ln    Lk Ai
#>  0.3272     NA 1.150  1
#>  0.3789     NA 1.282  1
#>  0.6243     NA 1.327  1
#>  0.8563     NA 1.405  1
#>  1.1350 0.3274 1.422  1
#>  1.8750 0.5410 1.235  1
#>  2.5410 1.8490 1.320  1
#>  2.9080 2.1160 1.667  1
#>  3.2140 0.3988 2.480  1
rsKDE(input = rexp(20, 2))
#> Input variable is considered
#> Parameters will not be available in the output
#> <rsKDE> ageing intensity estimates (bandwidth = 0.2153)
#>       t     Ln    Lk Ai
#>  0.1508     NA 1.393 NA
#>  0.2479 1.9350 1.495 NA
#>  0.2784 2.1740 1.661 NA
#>  0.3365 2.6270 1.733 NA
#>  0.4322 1.4480 1.688 NA
#>  0.5040 1.6890 1.788 NA
#>  0.5659 1.8960 1.937 NA
#>  0.6462 0.8662 2.190 NA
#>  1.0120 0.8264 1.147 NA
```
