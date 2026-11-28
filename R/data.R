#' Endurance of deep-groove ball bearings
#'
#' @description Number of millions of revolutions before failure for each of 23
#' deep-groove ball bearings in a life test. A classic reliability data set
#' that is well described by a Weibull law with shape close to 2, i.e. a
#' roughly constant ageing intensity function \eqn{L_X(t) \approx 2}.
#'
#' @format A numeric vector of length 23 (millions of revolutions to failure).
#' @seealso [ageint_fit()], which accepts it through `input`.
#' @source Lieblein, J. and Zelen, M. (1956). Statistical investigation of the
#'   fatigue life of deep-groove ball bearings. *Journal of Research of the
#'   National Bureau of Standards*, 57(5), 273-316.
#' @examples
#' summary(bearings)
#' r <- ageint_fit(input = bearings, nq = NULL, bw_value = 21)
#' plot(r, ylim = c(0, 8))
"bearings"
