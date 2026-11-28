#' rs: Kernel and Empirical Estimation of the Ageing Intensity Function
#'
#' @description
#' Estimators of the **ageing intensity function**
#' \eqn{L_X(t) = t\,h(t)/H(t) = -t f(t) / (S(t) \log S(t))}, a
#' scale-free summary of how a lifetime distribution ages, where \eqn{h} is
#' the hazard rate, \eqn{H} the cumulative hazard, \eqn{f} the density and
#' \eqn{S} the survival function.
#'
#' @section Main functions:
#' * [rsKDE()]: empirical (\eqn{L_n}) and kernel (\eqn{L_k}) estimates, with the
#'   truth for simulated data.
#' * [rsCall()]: reproducible simulation from Weibull, Gompertz, Makeham and
#'   inverse Lomax lifetimes, with their true \eqn{L_X}.
#' * [rsExtract()]: bias, MSE and relative efficiency over many runs.
#' * [rsEmpericalKernal()], [rsEmpericalDensity()], [rsPDF()], [rsCDF()],
#'   [rsQuantiles()]: the building blocks.
#' * [bearings]: real lifetime data.
#'
#' @section Naming:
#' The spellings `Emperical` and `Kernal` in function names are historical and
#' kept for backward compatibility.
#'
#' @references
#' Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#'
#' @keywords internal
"_PACKAGE"

#' @importFrom stats rweibull
NULL
