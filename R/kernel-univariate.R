# Internal: plain numeric lifetimes from a vector or an ageint_sample ------
lifetimes <- function(X) {
  if (S7_inherits(X, ageint_sample)) X@values else X
}

# Internal: validate a lifetime sample --------------------------------------
check_lifetimes <- function(X, arg = "X") {
  if (!is.numeric(X) || length(X) < 3L)
    stop("`", arg, "` must be a numeric vector with at least 3 values",
         call. = FALSE)
  if (anyNA(X) || any(!is.finite(X)))
    stop("`", arg, "` must not contain missing or infinite values",
         call. = FALSE)
  if (any(X < 0))
    stop("`", arg, "` must contain non-negative lifetimes", call. = FALSE)
  invisible(TRUE)
}

#' Kernel estimator of the ageing intensity function
#'
#' @description Computes the kernel estimator \eqn{L_k(t)} of the ageing
#' intensity function \eqn{L_X(t) = t h(t) / H(t)}, where \eqn{h} is the hazard
#' rate and \eqn{H} the cumulative hazard. The density is estimated with
#' [ageint_pdf()], the distribution function with [ageint_cdf()] and \eqn{H} is obtained
#' by numerical integration of \eqn{h}.
#'
#' @details The bandwidth is computed once from the whole sample `X`
#' (not from `t`) and returned as the `bw` attribute.
#'
#' @param t Numeric vector of points (`t > 0`) at which to evaluate the
#'   estimator.
#' @param X Numeric vector of observed lifetimes (at least 3 non-negative,
#'   finite values) or an [ageint_sample].
#' @param bw_method Bandwidth rule: `1` (default) is the normal-reference rule
#'   \eqn{1.06\, s\, n^{-1/5}}{1.06 * sd * n^(-1/5)}, `2` is Silverman's rule
#'   \eqn{0.9 \min(s, IQR/1.34)\, n^{-1/5}}{0.9 * min(sd, IQR/1.34) * n^(-1/5)}.
#' @param km_method Kernel: `1` Gaussian (default), `2` Epanechnikov.
#' @return A numeric vector of estimates (same length as `t`) with attribute
#'   `bw`, the bandwidth used.
#' @references
#' Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @seealso [ageint_empirical()] for the empirical estimator,
#'   [ageint_fit()] for the full pipeline.
#' @examples
#' set.seed(1)
#' x <- rexp(30, 1)
#' ageint_kernel(0.5, x)
#' ageint_kernel(seq(0.1, 1, 0.1), x)
#' @export
#' @importFrom stats integrate
ageint_kernel <- function(t, X, bw_method = 1, km_method = 1) {
  X <- lifetimes(X)
  check_lifetimes(X)

  # probability density function
  fnt <- function(t) {
    out <- ageint_pdf(t, X, bw_method = bw_method, km_method = km_method)
    return(out$values)
  }

  # cumulative distribution function
  Fnt <- function(t) ageint_cdf(t, X)

  # hazard rate and cumulative hazard
  hnt <- function(t) fnt(t) / (1 - Fnt(t))
  Hnt <- function(t) {
    vapply(t, function(u) {
      integrate(hnt, 0, u, stop.on.error = FALSE)$value}, numeric(1))
  }

  # Ai function
  bw <- ageint_pdf(t[1], X, bw_method = bw_method, km_method = km_method)$bw
  structure(t * hnt(t) / Hnt(t), bw = bw)
}

#' Empirical estimator of the ageing intensity function
#'
#' @description Computes the empirical (histogram-interval) estimator
#' \eqn{L_n(t)} of the ageing intensity function. The lifetime axis is cut into
#' intervals of width `h` (the bandwidth) and
#' \eqn{L_n(t) = -t (N_1 - N_2) / (N_1 h \log(N_1 / n))}, where \eqn{N_1} and
#' \eqn{N_2} count the observations beyond the interval start of `t` and
#' `t + h`.
#'
#' @inheritParams ageint_kernel
#' @param bw_value Fixed bandwidth, a single positive number (the interval width
#'   `h`). If `NULL` (default) the bandwidth of `bw_method` is used.
#' @return A numeric vector of estimates (same length as `t`; `NA` where the
#'   estimator is undefined) with attribute `bw`.
#' @references
#' Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @seealso [ageint_kernel()]
#' @examples
#' set.seed(1)
#' x <- rexp(30, 1)
#' ageint_empirical(1.1, x)
#' ageint_empirical(seq(0.1, 1, 0.1), x)
#' ageint_empirical(seq(0.1, 1, 0.1), x, bw_value = 0.5)
#' @export
ageint_empirical <- function(t, X, bw_method = 1, bw_value = NULL) {
  X <- lifetimes(X)
  check_lifetimes(X)
  if (!is.null(bw_value) && (!is.numeric(bw_value) || length(bw_value) != 1L ||
                             !is.finite(bw_value) || bw_value <= 0))
    stop("`bw_value` must be a single positive number", call. = FALSE)

  n <- length(X)
  h <- if (is.null(bw_value)) {
    # bw can be obtained for one single entry
    ageint_pdf(X[1], X, bw_method = bw_method)$bw
  } else bw_value

  # prepare the intervals
  h_intervals <- seq(0, max(X) + h, h)
  names(h_intervals) <- 0:(length(h_intervals) - 1)

  # function used for calculation
  Lxt <- function(t) {
    if (is.na(t)) return(NA_real_)
    Ht1 <- sum(t > h_intervals) - 1
    Ht2 <- sum(t + h > h_intervals) - 1
    Ns1 <- sum(h_intervals[names(h_intervals) == Ht1] <= X)
    Ns2 <- sum(h_intervals[names(h_intervals) == Ht2] <= X)
    out <- -t * (Ns1 - Ns2) / (Ns1 * h * log(Ns1 / n))
    ifelse(is.finite(out), out, NA_real_)
  }
  structure(vapply(t, Lxt, numeric(1)), bw = h)
}

#' Kernel density estimate
#'
#' @description Gaussian or Epanechnikov kernel density estimate evaluated at
#' the points `t`.
#'
#' @param t Numeric vector of points at which to evaluate the density.
#' @param X Numeric vector, the sample, or an [ageint_sample].
#' @param bw_method Bandwidth rule: `1` (default) normal-reference or `2`
#'   Silverman; see [ageint_kernel()].
#' @param km_method Kernel, `1` Gaussian (default) or `2` Epanechnikov.
#' @return A list with the density `values` at `t` and the bandwidth `bw`.
#' @seealso [ageint_cdf()], [ageint_kernel()]
#' @examples
#' set.seed(1)
#' x <- rexp(30, 1)
#' ageint_pdf(0.3, x)
#' ageint_pdf(seq(0, 1, 0.1), x, km_method = 2)
#' @export
#' @importFrom stats IQR sd dnorm
ageint_pdf <- function(t, X, bw_method = 1, km_method = 1) {
  X <- lifetimes(X)

  stopifnot(length(bw_method) == 1L, bw_method %in% 1:2,
            length(km_method) == 1L, km_method %in% 1:2)
  n <- length(X)

  # calculating band width
  h <- (bw_method == 1) * (1.06 * sd(X) * n^(-1 / 5)) +
    (bw_method == 2) * (0.9 * min(sd(X), IQR(X) / 1.34) * n^(-1 / 5))

  Ku <- dnorm
  if (km_method == 2) Ku <- function(u) (abs(u) <= 1) * 0.75 * (1 - u^2)

  # vectorised over t, in blocks of rows so the (block x n) matrix of scaled
  # distances stays small even when every observation is an evaluation point
  values <- numeric(length(t))
  block <- max(1L, 1e6 %/% n)
  for (i in seq_len(ceiling(length(t) / block)) * block - block + 1L) {
    j <- i:min(i + block - 1L, length(t))
    values[j] <- rowSums(Ku(outer(t[j], X, "-") / h)) / (n * h)
  }
  structure(list(values = values, bw = h))
}

#' Empirical distribution function
#'
#' @description Empirical cumulative distribution function of a sample,
#' evaluated at the points `t`.
#'
#' @param t Numeric vector of points at which to evaluate the function.
#' @param X Numeric vector, the sample, or an [ageint_sample].
#' @return A numeric vector with \eqn{F_n(t)} for each `t`.
#' @seealso [ageint_pdf()], [ageint_kernel()]
#' @examples
#' ageint_cdf(1, seq(0, 10, 1))
#' ageint_cdf(c(1, 3), seq(0, 10, 1))
#' @export
ageint_cdf <- function(t, X) {
  X <- lifetimes(X)
  if (anyNA(X)) return(rep(NA_real_, length(t)))
  # number of observations <= t, via binary search on the sorted sample
  findInterval(t, sort(X)) / length(X)
}
