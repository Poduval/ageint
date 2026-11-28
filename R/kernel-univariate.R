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

#' Equidistant sample quantiles
#'
#' @description Returns `nq` equidistant interior quantiles of a sample. These
#' are the default evaluation points of [rsKDE()].
#'
#' @param x Numeric vector (the sample).
#' @param nq Number of quantiles, default 9 (the deciles).
#' @return An object of class `rsQuantiles`: a numeric vector of quantiles
#'   with attribute `probs` holding the corresponding probabilities.
#' @examples
#' rsQuantiles(iris$Sepal.Length, 4)
#' @export
#' @importFrom stats quantile
rsQuantiles <- function(x, nq = 9) {
  stopifnot(is.numeric(x), length(nq) == 1L, nq >= 1)
  q <- seq(0, 1, length.out = nq + 2)
  structure(as.numeric(quantile(x, probs = q))[2:(nq + 1)],
            probs = round(q[2:(nq + 1)], 2),
            class = "rsQuantiles")
}

#' Kernel estimator of the ageing intensity function
#'
#' @description Computes the kernel estimator \eqn{L_k(t)} of the ageing
#' intensity function \eqn{L_X(t) = t h(t) / H(t)}, where \eqn{h} is the hazard
#' rate and \eqn{H} the cumulative hazard. The density is estimated with
#' [rsPDF()], the distribution function with [rsCDF()] and \eqn{H} is obtained
#' by numerical integration of \eqn{h}.
#'
#' @param t Numeric vector of points at which to evaluate the estimator.
#' @param X Numeric vector of observed lifetimes.
#' @param bw_method Bandwidth rule: `1` is the normal-reference rule
#'   \eqn{1.06\, s\, n^{-1/5}}{1.06 * sd * n^(-1/5)}, `2` is Silverman's rule
#'   \eqn{0.9 \min(s, IQR/1.34)\, n^{-1/5}}{0.9 * min(sd, IQR/1.34) * n^(-1/5)}.
#' @param km_method Kernel: `1` Gaussian, `2` Epanechnikov.
#' @return A numeric vector of estimates (same length as `t`) with attribute
#'   `bw`, the bandwidth used.
#' @references
#' Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @seealso [rsEmpericalDensity()] for the empirical estimator,
#'   [rsKDE()] for the full pipeline.
#' @examples
#' set.seed(1)
#' x <- rexp(30, 1)
#' rsEmpericalKernal(0.5, x)
#' rsEmpericalKernal(seq(0.1, 1, 0.1), x)
#' @export
#' @importFrom stats integrate
rsEmpericalKernal <- function(t, X, bw_method = 1, km_method = 1) {
  check_lifetimes(X)

  # probability density function
  fnt <- function(t) {
    out <- rsPDF(t, X, bw_method = bw_method, km_method = km_method)
    return(out$values)
  }

  # cumulative distribution function
  Fnt <- function(t) rsCDF(t, X)

  # hazard rate and cumulative hazard
  hnt <- function(t) fnt(t) / (1 - Fnt(t))
  Hnt <- function(t) {
    unlist(lapply(t, function(u) {
      integrate(hnt, 0, u, stop.on.error = FALSE)$value}))
  }

  # Ai function
  bw <- rsPDF(t[1], X, bw_method = bw_method, km_method = km_method)$bw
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
#' @inheritParams rsEmpericalKernal
#' @param bw_value Fixed bandwidth. If `NULL` the bandwidth of `bw_method` is
#'   used.
#' @return A numeric vector of estimates (same length as `t`; `NA` where the
#'   estimator is undefined) with attribute `bw`.
#' @references
#' Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @seealso [rsEmpericalKernal()]
#' @examples
#' set.seed(1)
#' x <- rexp(30, 1)
#' rsEmpericalDensity(1.1, x)
#' rsEmpericalDensity(seq(0.1, 1, 0.1), x)
#' rsEmpericalDensity(seq(0.1, 1, 0.1), x, bw_value = 0.5)
#' @export
rsEmpericalDensity <- function(t, X, bw_method = 1, bw_value = NULL) {
  check_lifetimes(X)
  if (!is.null(bw_value) && (!is.numeric(bw_value) || length(bw_value) != 1L ||
                             !is.finite(bw_value) || bw_value <= 0))
    stop("`bw_value` must be a single positive number", call. = FALSE)

  n <- length(X)
  h <- if (is.null(bw_value)) {
    # bw can be obtained for one single entry
    rsPDF(X[1], X, bw_method = bw_method)$bw
  } else bw_value

  # prepare the intervals
  h_intervals <- seq(0, max(X) + h, h)
  names(h_intervals) <- 0:(length(h_intervals) - 1)

  # function used for calculation
  Lxt <- function(t) {
    Ht1 <- sum(t > h_intervals) - 1
    Ht2 <- sum(t + h > h_intervals) - 1
    Ns1 <- sum(h_intervals[names(h_intervals) == Ht1] <= X)
    Ns2 <- sum(h_intervals[names(h_intervals) == Ht2] <= X)
    out <- -t * (Ns1 - Ns2) / (Ns1 * h * log(Ns1 / n))
    ifelse(is.finite(out), out, NA_real_)
  }
  structure(unlist(lapply(t, Lxt)), bw = h)
}

#' Estimate the ageing intensity function (empirical and kernel)
#'
#' @description Main entry point of the package. Draws (or takes) a sample of
#' lifetimes and evaluates both estimators of the ageing intensity function,
#' the empirical \eqn{L_n} ([rsEmpericalDensity()]) and the kernel \eqn{L_k}
#' ([rsEmpericalKernal()]), at `nq` equidistant sample quantiles, next to the
#' true function \eqn{L_X} when the data are simulated.
#'
#' @param ... Sample size `n` and parameters of the distribution, passed to
#'   [rsCall()] (this includes `seed`). Ignored when `input` is given.
#' @param distribution One of `"weibull"`, `"gompertz"`, `"makeham"`,
#'   `"invlomax"`.
#' @param bw_method Bandwidth rule, see [rsEmpericalKernal()].
#' @param bw_value Fixed bandwidth, optional; used by the empirical estimator
#'   (the kernel estimator always uses `bw_method`).
#' @param km_method Kernel, `1` Gaussian or `2` Epanechnikov.
#' @param nq Number of sample quantiles at which the estimators are
#'   evaluated (default 9). If `NULL`, every observation is used.
#' @param input Optional numeric vector of observed lifetimes (real data);
#'   then no true function is available and `Ai` is `NA`.
#' @return An object of class `rsKDE`: a list with the vectors `Ln`, `Lk`
#'   and `Ai` (true values, `NA` for real data). Attributes: `params`, `seed`,
#'   `bw`, `nq`, `points` (evaluation points) and `distribution`.
#' @references
#' Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @seealso [rsExtract()] to summarise many runs, [plot.rsKDE()],
#'   [bearings] for a real-data example.
#' @examples
#' r <- rsKDE(n = 30, shape = 2, seed = 1)
#' r
#' rsKDE(n = 30, shape = 1, scale = 2, bw_value = 1)
#' rsKDE(input = rexp(20, 2))
#' @export
rsKDE <- function(..., distribution = "weibull",
                  bw_method = 1, bw_value = NULL, km_method = 1, nq = 9,
                  input = NULL) {

  if (!is.character(distribution) || length(distribution) != 1L ||
      !distribution %in% c("weibull", "gompertz", "makeham", "invlomax"))
    stop("`distribution` must be one of: weibull, gompertz, makeham, invlomax",
         call. = FALSE)
  if (!is.null(nq) && (length(nq) != 1L || !is.numeric(nq) || nq < 1))
    stop("`nq` must be NULL or a single positive integer", call. = FALSE)

  # Prepare random variable
  if (is.null(input)) {
    X <- rsCall(..., distribution = distribution)
  } else {
    message("Input variable is considered")
    message("Parameters will not be available in the output")
    check_lifetimes(input, "input")
    X <- input
  }

  # Prepare point of interests
  if (is.null(nq)) q <- as.numeric(X) else {
    q <- rsQuantiles(X, nq); attributes(q) <- NULL
  }

  # Kernel (Lk) and empirical (Ln) estimators
  Lk <- rsEmpericalKernal(q, X, bw_method, km_method)
  Ln <- rsEmpericalDensity(q, X, bw_method, bw_value = bw_value)
  if (all(is.na(Ln)))
    message("CAUTION --> Please re-check the band width value provided...\n")

  # Prepare Ai (actual values)
  Ai <- if (is.null(input)) attr(X, "Ai")(q) else rep(NA_real_, length(q))

  # quick validation checks
  if (is.null(bw_value)) stopifnot(attr(Lk, "bw") == attr(Ln, "bw"))
  stopifnot(length(Ln) == length(Lk))

  # Assigning bandwidth from kernel estimation
  bw <- attr(Lk, "bw")
  attributes(Lk) <- attributes(Ln) <- NULL

  structure(list(Ln = Ln, Lk = Lk, Ai = Ai),
            params = attr(X, "params"),
            seed = attr(X, "seed"),
            bw = bw, nq = nq, points = q,
            distribution = if (is.null(input)) distribution else NA_character_,
            class = "rsKDE")
}

#' @describeIn rsKDE Print method: a compact table of the estimates.
#' @param x An `rsKDE` object.
#' @param digits Number of significant digits shown.
#' @export
print.rsKDE <- function(x, digits = 4, ...) {
  d <- as.data.frame(x)
  cat("<rsKDE> ageing intensity estimates (bandwidth = ",
      signif(attr(x, "bw"), digits), ")\n", sep = "")
  if (!is.na(attr(x, "distribution")))
    cat("  distribution: ", attr(x, "distribution"),
        ", seed: ", attr(x, "seed"), "\n", sep = "")
  d[] <- lapply(d, signif, digits)
  print(d, row.names = FALSE, ...)
  invisible(x)
}

#' @describeIn rsKDE Coerce to a data frame with columns `t`, `Ln`, `Lk`, `Ai`
#'   (handy for custom plots).
#' @param row.names,optional Ignored; present for S3 compatibility.
#' @export
as.data.frame.rsKDE <- function(x, row.names = NULL, optional = FALSE, ...) {
  data.frame(t = attr(x, "points"), Ln = x$Ln, Lk = x$Lk, Ai = x$Ai)
}

#' Plot ageing intensity estimates
#'
#' @description Plots the empirical (\eqn{L_n}) and kernel (\eqn{L_k})
#' estimates against `t`, together with the true ageing intensity function when
#' it is known.
#'
#' @param x An [rsKDE()] object.
#' @param ylim Optional y-axis limits; by default chosen robustly from the
#'   finite estimates.
#' @param legend Logical; draw a legend?
#' @param ... Further arguments passed to [graphics::plot()].
#' @return `x`, invisibly.
#' @examples
#' plot(rsKDE(n = 50, shape = 2, seed = 3))
#' @export
#' @importFrom graphics plot lines points legend
plot.rsKDE <- function(x, ylim = NULL, legend = TRUE, ...) {
  d <- as.data.frame(x)
  vals <- unlist(d[c("Ln", "Lk", "Ai")])
  vals <- vals[is.finite(vals)]
  if (is.null(ylim)) {
    ylim <- if (length(vals)) range(vals) else c(0, 1)
    ylim <- ylim + c(-1, 1) * 0.05 * diff(ylim)
    if (diff(ylim) == 0) ylim <- ylim + c(-1, 1)
  }
  args <- list(x = d$t, y = d$Lk, type = "n", ylim = ylim,
               xlab = "t", ylab = expression(L[X](t)))
  args[names(list(...))] <- NULL
  do.call(plot, c(args, list(...)))
  if (!all(is.na(d$Ai))) lines(d$t, d$Ai, lwd = 2, col = "grey30", lty = 2)
  lines(d$t, d$Ln, col = "#1f77b4", lwd = 2, type = "o", pch = 16)
  lines(d$t, d$Lk, col = "#d62728", lwd = 2, type = "o", pch = 17)
  if (legend) {
    labs <- c(expression(L[n]~"(empirical)"), expression(L[k]~"(kernel)"))
    cols <- c("#1f77b4", "#d62728")
    ltys <- c(1, 1)
    pchs <- c(16, 17)
    if (!all(is.na(d$Ai))) {
      labs <- c(labs, expression(L[X]~"(true)"))
      cols <- c(cols, "grey30"); ltys <- c(ltys, 2); pchs <- c(pchs, NA)
    }
    legend("topright", legend = labs, col = cols, lty = ltys, pch = pchs,
           lwd = 2, bty = "n")
  }
  invisible(x)
}

#' Kernel density estimate
#'
#' @description Gaussian or Epanechnikov kernel density estimate evaluated at
#' the points `t`.
#'
#' @param t Numeric vector of points of interest.
#' @param X Numeric vector, the sample.
#' @param bw_method Bandwidth rule, see [rsEmpericalKernal()].
#' @param km_method Kernel, `1` Gaussian or `2` Epanechnikov.
#' @return A list with the density `values` at `t` and the bandwidth `bw`.
#' @examples
#' set.seed(1)
#' x <- rexp(30, 1)
#' rsPDF(0.3, x)
#' rsPDF(seq(0, 1, 0.1), x, km_method = 2)
#' @export
#' @importFrom stats IQR sd dnorm
rsPDF <- function(t, X, bw_method = 1, km_method = 1) {

  stopifnot(bw_method %in% 1:2, km_method %in% 1:2)
  n <- length(X)

  # calculating band width
  h <- (bw_method == 1) * (1.06 * sd(X) * n^(-1 / 5)) +
    (bw_method == 2) * (0.9 * min(sd(X), IQR(X) / 1.34) * n^(-1 / 5))

  # internal function for single entry of t
  fn_ <- function(t, X, n, h, km_method = 1) {
    Ku <- function(u) dnorm(u)
    if (km_method == 2)
      Ku <- function(u) (abs(u) <= 1) * 0.75 * (1 - u^2)

    (1 / (n * h)) * sum(Ku((t - X) / h))
  }
  structure(list(
    values = unlist(lapply(t, fn_, X, n, h, km_method)),
    bw = h))
}

#' Empirical distribution function
#'
#' @description Empirical cumulative distribution function of a sample,
#' evaluated at the points `t`.
#'
#' @param t Numeric vector of points of interest.
#' @param X Numeric vector, the sample.
#' @return A numeric vector with \eqn{F_n(t)} for each `t`.
#' @examples
#' rsCDF(1, seq(0, 10, 1))
#' rsCDF(c(1, 3), seq(0, 10, 1))
#' @export
rsCDF <- function(t, X) {
  Fn_ <- function(t, X) 1 / length(X) * sum(X <= t)
  unlist(lapply(t, Fn_, X))
}
