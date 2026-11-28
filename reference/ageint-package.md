# ageint: Kernel and Empirical Estimation of the Ageing Intensity Function

Estimators of the **ageing intensity function** \\L_X(t) = t\\h(t)/H(t)
= -t f(t) / (S(t) \log S(t))\\, a scale-free summary of how a lifetime
distribution ages, where \\h\\ is the hazard rate, \\H\\ the cumulative
hazard, \\f\\ the density and \\S\\ the survival function.

## Main functions

- [`ageint_fit()`](https://poduval.github.io/ageint/reference/ageint_fit.md):
  empirical (\\L_n\\) and kernel (\\L_k\\) estimates, with the truth for
  simulated data.

- [`ageint_simulate()`](https://poduval.github.io/ageint/reference/ageint_simulate.md):
  reproducible simulation from Weibull, Gompertz, Makeham and inverse
  Lomax lifetimes, with their true \\L_X\\.

- [`ageint_study()`](https://poduval.github.io/ageint/reference/ageint_study.md):
  bias, MSE and relative efficiency over many runs.

- [`ageint_kernel()`](https://poduval.github.io/ageint/reference/ageint_kernel.md),
  [`ageint_empirical()`](https://poduval.github.io/ageint/reference/ageint_empirical.md),
  [`ageint_pdf()`](https://poduval.github.io/ageint/reference/ageint_pdf.md),
  [`ageint_cdf()`](https://poduval.github.io/ageint/reference/ageint_cdf.md),
  [`ageint_quantiles()`](https://poduval.github.io/ageint/reference/ageint_quantiles.md):
  the building blocks.

- [`rinvlomax()`](https://poduval.github.io/ageint/reference/rinvlomax.md):
  inverse Lomax random numbers.

- [bearings](https://poduval.github.io/ageint/reference/bearings.md):
  real lifetime data.

## Classes

Results are S7 objects with validated properties, read with `@` (for
example `fit@lk`): `ageint_sample`, `ageint_quantiles`, `ageint_fit` and
`ageint_study`. The usual
[`print()`](https://rdrr.io/r/base/print.html),
[`summary()`](https://rdrr.io/r/base/summary.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) methods
are provided.

## References

Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

Useful links:

- <https://github.com/Poduval/ageint>

- <https://poduval.github.io/ageint/>

- Report bugs at <https://github.com/Poduval/ageint/issues>

## Author

**Maintainer**: Rakesh Poduval <poduval.rakesh@icloud.com> \[copyright
holder\]

Authors:

- Rakesh Poduval <poduval.rakesh@icloud.com> \[copyright holder\]

- R S Rasin <rasinrs@gmail.com> \[copyright holder\]

- S M Sunoj \[copyright holder\]
