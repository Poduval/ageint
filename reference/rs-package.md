# rs: Kernel and Empirical Estimation of the Ageing Intensity Function

Estimators of the **ageing intensity function** \\L_X(t) = t\\h(t)/H(t)
= -t f(t) / (S(t) \log S(t))\\, a scale-free summary of how a lifetime
distribution ages, where \\h\\ is the hazard rate, \\H\\ the cumulative
hazard, \\f\\ the density and \\S\\ the survival function.

## Main functions

- [`rsKDE()`](https://poduval.github.io/r-package.rs/reference/rsKDE.md):
  empirical (\\L_n\\) and kernel (\\L_k\\) estimates, with the truth for
  simulated data.

- [`rsCall()`](https://poduval.github.io/r-package.rs/reference/rsCall.md):
  reproducible simulation from Weibull, Gompertz, Makeham and inverse
  Lomax lifetimes, with their true \\L_X\\.

- [`rsExtract()`](https://poduval.github.io/r-package.rs/reference/rsExtract.md):
  bias, MSE and relative efficiency over many runs.

- [`rsEmpericalKernal()`](https://poduval.github.io/r-package.rs/reference/rsEmpericalKernal.md),
  [`rsEmpericalDensity()`](https://poduval.github.io/r-package.rs/reference/rsEmpericalDensity.md),
  [`rsPDF()`](https://poduval.github.io/r-package.rs/reference/rsPDF.md),
  [`rsCDF()`](https://poduval.github.io/r-package.rs/reference/rsCDF.md),
  [`rsQuantiles()`](https://poduval.github.io/r-package.rs/reference/rsQuantiles.md):
  the building blocks.

- [bearings](https://poduval.github.io/r-package.rs/reference/bearings.md):
  real lifetime data.

## Naming

The spellings `Emperical` and `Kernal` in function names are historical
and kept for backward compatibility.

## References

Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
Ageing Intensity Function: Properties and Applications. *Austrian
Journal of Statistics*, 52(5), 16-33.
[doi:10.17713/ajs.v52i5.1497](https://doi.org/10.17713/ajs.v52i5.1497)

## See also

Useful links:

- <https://github.com/Poduval/r-package.rs>

- <https://poduval.github.io/r-package.rs/>

- Report bugs at <https://github.com/Poduval/r-package.rs/issues>

## Author

**Maintainer**: Rakesh Poduval <poduval.rakesh@icloud.com>

Authors:

- Rakesh Poduval <poduval.rakesh@icloud.com>

- Rasin R S <rasinrs@gmail.com>

- S. M. Sunoj
