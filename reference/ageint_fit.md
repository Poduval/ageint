# Estimate the ageing intensity function (empirical and kernel)

Main entry point of the package. Draws (or takes) a sample of lifetimes
and evaluates both estimators of the ageing intensity function, the
empirical \\L_n\\
([`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md))
and the kernel \\L_k\\
([`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md)),
at `nq` equidistant sample quantiles, next to the true function \\L_X\\
when the data are simulated.

## Usage

``` r
ageint_fit(
  ...,
  distribution = "weibull",
  bw_method = 1,
  bw_value = NULL,
  km_method = 1,
  nq = 9,
  input = NULL
)
```

## Arguments

- ...:

  Sample size `n`, the parameters of the distribution and, optionally,
  `seed`, all passed to
  [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md).
  Ignored when `input` is given.

- distribution:

  Distribution to simulate from: `"weibull"` (default), `"gompertz"`,
  `"makeham"` or `"invlomax"`. Ignored (and stored as `NA`) when `input`
  is given.

- bw_method:

  Bandwidth rule shared by both estimators: `1` (normal-reference,
  default) or `2` (Silverman); see
  [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md).

- bw_value:

  Optional fixed bandwidth (a single positive number) for the empirical
  estimator; the kernel estimator always uses `bw_method`. If `NULL`
  (default) both estimators share the bandwidth given by `bw_method`.

- km_method:

  Kernel of the kernel estimator: `1` Gaussian (default) or `2`
  Epanechnikov.

- nq:

  Number of equidistant sample quantiles at which the estimators are
  evaluated (default 9, the deciles); see
  [`ageint_quantiles()`](https://poduval.github.io/ageint/reference/ageint_quantiles.md).
  If `NULL`, every observation is used as an evaluation point.

- input:

  Optional numeric vector of observed lifetimes (real data, at least 3
  non-negative finite values). No true function is then available and
  `ai` is `NA`.

## Value

An object of class `ageint_fit`; see Details for its properties.

## Details

`ageint_fit` is an S7 class whose constructor runs the estimation.
Properties, read with `@`:

- `ln`, `lk`, `ai`: empirical estimate, kernel estimate and true values
  (`NA` for real data), all of the same length.

- `t`: the evaluation points.

- `bw`: the bandwidth (a positive number).

- `nq`: the number of quantiles (`NULL` if every observation was used).

- `params`, `seed`, `distribution`: the simulation settings (empty, `NA`
  and `NA` for real data).

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

[`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md)
for the simulation step,
[`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md)
to summarise many runs,
[bearings](https://poduval.github.io/ageint/reference/bearings.md) for a
real-data example, and
[ageint_fit-methods](https://poduval.github.io/ageint/reference/ageint_fit-methods.md)
for [`print()`](https://rdrr.io/r/base/print.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).

## Examples

``` r
r <- ageint_fit(n = 30, shape = 2, seed = 1)
#> Following parameters are missing, set to default --> scale
r
#> <ageint_fit> ageing intensity estimates (bandwidth = 0.2465)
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
r@lk
#> [1] 1.520909 1.606745 1.694382 1.863113 1.792715 2.097489 2.399917 2.450561
#> [9] 3.670638
ageint_fit(n = 30, shape = 1, scale = 2, bw_value = 1)
#> <ageint_fit> ageing intensity estimates (bandwidth = 0.9052)
#>   distribution: weibull, seed: 707
#>       t     Ln    Lk Ai
#>  0.1502     NA 1.095  1
#>  0.2796     NA 1.205  1
#>  0.7739     NA 1.220  1
#>  1.0480 0.5701 1.280  1
#>  1.6630 0.9041 1.194  1
#>  2.3130 0.8512 1.162  1
#>  2.9660 1.0910 1.327  1
#>  3.6330 1.3410 1.683  1
#>  4.3160 1.9270 2.493  1
ageint_fit(input = rexp(20, 2))
#> Input variable is considered
#> Parameters will not be available in the output
#> <ageint_fit> ageing intensity estimates (bandwidth = 0.1937)
#>       t     Ln    Lk Ai
#>  0.1159     NA 1.226 NA
#>  0.1508     NA 1.364 NA
#>  0.2427 0.7527 1.414 NA
#>  0.3705 1.1490 1.514 NA
#>  0.4882 1.9160 1.591 NA
#>  0.5125 2.0110 1.905 NA
#>  0.5659 2.2210 2.156 NA
#>  0.6462 1.8470 2.443 NA
#>  0.7047 2.0140 3.256 NA
plot(ageint_fit(n = 50, shape = 2, seed = 3))
#> Following parameters are missing, set to default --> scale
```
