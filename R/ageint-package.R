#' ageint: Kernel and Empirical Estimation of the Ageing Intensity Function
#'
#' @description
#' Estimators of the **ageing intensity function**
#' \eqn{L_X(t) = t\,h(t)/H(t) = -t f(t) / (S(t) \log S(t))}, a
#' scale-free summary of how a lifetime distribution ages, where \eqn{h} is
#' the hazard rate, \eqn{H} the cumulative hazard, \eqn{f} the density and
#' \eqn{S} the survival function.
#'
#' @section Main functions:
#' * [ageint_fit()]: empirical (\eqn{L_n}) and kernel (\eqn{L_k}) estimates, with
#'   the truth for simulated data.
#' * [ageint_simulate()]: reproducible simulation from Weibull, Gompertz,
#'   Makeham and inverse Lomax lifetimes, with their true \eqn{L_X}.
#' * [ageint_study()]: bias, MSE and relative efficiency over many runs.
#' * [ageint_kernel()], [ageint_empirical()], [ageint_pdf()], [ageint_cdf()],
#'   [ageint_quantiles()]: the building blocks.
#' * [rinvlomax()]: inverse Lomax random numbers.
#' * [bearings]: real lifetime data.
#'
#' @section Classes:
#' Results are S7 objects with validated properties, read
#' with `@` (for example `fit@lk`): `ageint_sample`, `ageint_quantiles`,
#' `ageint_fit` and `ageint_study`. The usual `print()`, `summary()`, `plot()`
#' and `as.data.frame()` methods are provided.
#'
#' @references
#' Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#'
#' @keywords internal
"_PACKAGE"

#' @import S7
NULL
