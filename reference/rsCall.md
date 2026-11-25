# Simulate lifetimes and attach the true ageing intensity function

Draws a random sample from one of the supported lifetime distributions
and returns it together with the **true** ageing intensity function
\\L_X(t)\\ of that distribution, the parameters used and the random
seed. The result is the input of
[`rsKDE()`](https://poduval.github.io/r-package.rs/reference/rsKDE.md)
and is what makes simulation studies reproducible.

## Usage

``` r
rsCall(..., distribution = "weibull", seed = NULL)

# S3 method for class 'rsCall'
print(x, digits = 4, ...)
```

## Arguments

- ...:

  Parameters of the chosen distribution, plus the sample size `n`.
  Unknown names are dropped with a message, missing ones fall back to
  the generator's defaults.

- distribution:

  One of `"weibull"` (default), `"gompertz"`, `"makeham"` or
  `"invlomax"`.

- seed:

  Integer seed. If `NULL` a random seed is drawn and stored, so any run
  can be reproduced afterwards.

- x:

  An `rsCall` object.

- digits:

  Number of significant digits shown.

## Value

An object of class `rsCall`: the numeric sample with attributes `params`
(parameters used), `Ai` (the true ageing intensity function, a function
of `x`), `seed` and `distribution`.

## Details

Supported distributions and the arguments passed through `...`:

|  |  |  |  |
|----|----|----|----|
| `distribution` | generator | parameters | true \\L_X(t)\\ |
| `"weibull"` | [`stats::rweibull()`](https://rdrr.io/r/stats/Weibull.html) | `shape`, `scale` | `shape` (constant) |
| `"gompertz"` | [`flexsurv::rgompertz()`](https://chjackson.github.io/flexsurv/reference/Gompertz.html) | `shape`, `rate` | \\t a e^{at} / (e^{at} - 1)\\ |
| `"makeham"` | [`VGAM::rmakeham()`](https://rdrr.io/pkg/VGAM/man/makehamUC.html) | `shape`, `scale`, `epsilon` | see below |
| `"invlomax"` | [`rinvlomax()`](https://poduval.github.io/r-package.rs/reference/rinvlomax.md) | `shape`, `scale` | see below |

For the Makeham law in the parameterisation of VGAM the hazard is \\h(t)
= \epsilon + a e^{bt}\\ (with `a = shape`, `b = scale`), so \\L_X(t) = b
t (\epsilon + a e^{bt}) / (b \epsilon t + a (e^{bt} - 1))\\.

The generator is seeded with `seed` but the global random number stream
of your session is left untouched.

## Methods (by generic)

- `print(rsCall)`: Print method: shows the sample size, distribution,
  parameters and seed instead of the raw attributes.

## References

Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## Examples

``` r
x <- rsCall(n = 30, shape = 2, seed = 500)
#> Following parameters are missing, set to default --> scale
x
#> <rsCall> 30 lifetimes from the weibull distribution
#>   parameters: n = 30, shape = 2
#>   seed: 500
#>  [1] 0.4266 0.5671 0.1581 0.8719 0.4560 1.2580 0.8180 0.2783 0.4333 0.5833
#> [11] 1.1250 0.3367 0.5179 1.3440 0.5585 1.1720 0.8225 0.6940 0.7051 1.1720
#> [21] 1.5970 0.4600 1.8130 0.7851 1.1480 0.4536 0.6038 0.3337 1.7950 1.4270
attr(x, "Ai")(c(0.5, 1, 2)) # true L_X(t): constant for the Weibull law
#> [1] 2 2 2

g <- rsCall(n = 30, shape = 1.5, rate = 0.5, distribution = "gompertz")
attr(g, "Ai")(c(0.5, 1, 2))
#> [1] 1.421441 1.930825 3.157187
```
