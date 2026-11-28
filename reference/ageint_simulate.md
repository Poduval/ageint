# Simulate lifetimes and attach the true ageing intensity function

Draws a random sample from one of the supported lifetime distributions
and returns it together with the **true** ageing intensity function
\\L_X(t)\\ of that distribution, the parameters used and the random
seed. The result is the input of
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
and is what makes simulation studies reproducible.

## Usage

``` r
ageint_simulate(..., distribution = "weibull", seed = NULL)
```

## Arguments

- ...:

  Named parameters of the chosen distribution, plus the sample size `n`
  (see the table in Details). Unknown names are dropped with a message.
  Parameters that have a default in the generator (such as `scale`) may
  be omitted; `n` (and `shape` for the Weibull and Makeham laws) has no
  default and is required, otherwise an error is raised. At least one
  valid name is required.

- distribution:

  One of `"weibull"` (default), `"gompertz"`, `"makeham"` or
  `"invlomax"`.

- seed:

  Integer seed. If `NULL` (default) a random seed is drawn and stored in
  the result, so any run can be reproduced afterwards.

## Value

An
[ageint_sample](https://poduval.github.io/ageint/reference/ageint_sample.md)
object: the numeric sample (`@values`) with the parameters used
(`@params`), the true ageing intensity function (`@ai`, a function of
`t`), the `@seed` and the `@distribution`.

## Details

Supported distributions and the arguments passed through `...`:

|  |  |  |  |
|----|----|----|----|
| `distribution` | generator | parameters | true \\L_X(t)\\ |
| `"weibull"` | [`stats::rweibull()`](https://rdrr.io/r/stats/Weibull.html) | `shape`, `scale` | `shape` (constant) |
| `"gompertz"` | [`flexsurv::rgompertz()`](https://chjackson.github.io/flexsurv/reference/Gompertz.html) | `shape`, `rate` | \\t a e^{at} / (e^{at} - 1)\\, `a = shape` |
| `"makeham"` | [`VGAM::rmakeham()`](https://rdrr.io/pkg/VGAM/man/makehamUC.html) | `shape`, `scale`, `epsilon` | see below |
| `"invlomax"` | [`rinvlomax()`](https://poduval.github.io/ageint/reference/rinvlomax.md) | `shape`, `scale` | see below |

For the Gompertz law the true function does not depend on `rate`.

For the Makeham law in the parameterisation of VGAM the hazard is \\h(t)
= \epsilon + a e^{bt}\\ (with `a = shape`, `b = scale`), so \\L_X(t) = b
t (\epsilon + a e^{bt}) / (b \epsilon t + a (e^{bt} - 1))\\.

For the inverse Lomax law with \\F(x) = (1 + \sigma/x)^{-\alpha}\\,
\\L_X(t) = -\sigma\alpha (1 + \sigma/t)^{-\alpha-1} / (t\\ S(t) \log
S(t))\\ with \\S(t) = 1 - F(t)\\.

The generator is seeded with `seed` but the global random number stream
of your session is left untouched.

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

[ageint_sample](https://poduval.github.io/ageint/reference/ageint_sample.md)
for the result,
[`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md)
to estimate from it.

## Examples

``` r
x <- ageint_simulate(n = 30, shape = 2, seed = 500)
#> Following parameters are missing, set to default --> scale
x
#> <ageint_sample> 30 lifetimes from the weibull distribution
#>   parameters: n = 30, shape = 2
#>   seed: 500
#>  [1] 0.4266 0.5671 0.1581 0.8719 0.4560 1.2580 0.8180 0.2783 0.4333 0.5833
#> [11] 1.1250 0.3367 0.5179 1.3440 0.5585 1.1720 0.8225 0.6940 0.7051 1.1720
#> [21] 1.5970 0.4600 1.8130 0.7851 1.1480 0.4536 0.6038 0.3337 1.7950 1.4270
x@ai(c(0.5, 1, 2)) # true L_X(t): constant for the Weibull law
#> [1] 2 2 2

g <- ageint_simulate(n = 30, shape = 1.5, rate = 0.5, distribution = "gompertz")
g@ai(c(0.5, 1, 2))
#> [1] 1.421441 1.930825 3.157187
```
