#' Summarise many ageing intensity runs
#'
#' @description Aggregates a list of [rsKDE()] results (a Monte Carlo study)
#' into the bias and mean squared error of both estimators at each evaluation
#' position. With bias \eqn{= \mathrm{mean}(L_X - \hat L)} and
#' MSE \eqn{= \mathrm{mean}((L_X - \hat L)^2)}; the relative efficiency of the
#' kernel estimator is \eqn{RE = MSE(L_n) / MSE(L_k)} (see [summary.rsExtract()]).
#'
#' @param x A list of `rsKDE` objects, all evaluated at the same number of
#'   quantiles.
#' @return An object of class `rsExtract`: a list with `performance` (bias and
#'   MSE per estimator and position) and `res` (the residuals of every run).
#' @references
#' Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @examples
#' x <- lapply(rep(40, 5), rsKDE, shape = 1, scale = 2, distribution = "weibull")
#' r <- rsExtract(x)
#' r
#' summary(r)
#' @export
rsExtract <- function(x) {

  if (!is.list(x) || !length(x) || !all(vapply(x, inherits, logical(1), "rsKDE")))
    stop("`x` must be a list of rsKDE objects", call. = FALSE)

  nc <- unique(vapply(x, function(x) length(x[["Ln"]]), numeric(1)))
  if (length(nc) != 1L)
    stop("All rsKDE results must have the same number of evaluation points",
         call. = FALSE)
  ns <- length(x)
  ps <- paste0("P", seq_len(nc))

  r_ <- function(c, r, estimator = "Ln") {
    r[[c]][["Ai"]] - r[[c]][[estimator]]
  }
  b_ <- function(c, r) attr(r[[c]], "bw")

  # extract residuals and bandwidth
  bw <- do.call(rbind, lapply(seq_len(ns), b_, x))
  r_Ln <- cbind.data.frame(
    "Ln", seq_len(ns), bw,
    do.call(rbind, lapply(seq_len(ns), r_, x, "Ln")))
  r_Lk <- cbind.data.frame(
    "Lk", seq_len(ns), bw,
    do.call(rbind, lapply(seq_len(ns), r_, x, "Lk")))

  names(r_Ln) <- names(r_Lk) <- c("estimator", "sample", "bw", ps)

  r <- rbind(r_Ln, r_Lk)

  # bias and mse
  perf <- function(est, d) {
    out <- cbind.data.frame(
      est, ps,
      apply(d[-c(1:3)], 2, function(x) mean(x, na.rm = TRUE)),
      apply(d[-c(1:3)], 2, function(x) mean(x^2, na.rm = TRUE)))
    names(out) <- c("estimator", "position", "bias", "mse")
    rownames(out) <- seq_len(nc)
    out
  }
  p <- rbind(perf("Ln", r_Ln), perf("Lk", r_Lk))

  structure(list(performance = p, res = r), class = "rsExtract")
}

#' Methods for rsExtract objects
#'
#' @description `print()` shows the bias/MSE table, `summary()` a compact table
#' with bias (MSE) of each estimator and the relative efficiency
#' \eqn{RE = MSE(L_n)/MSE(L_k)}, and `plot()` draws bias and MSE per position.
#'
#' @param x,object An [rsExtract()] object.
#' @param ... Further arguments (ignored for `print` and `summary`; passed to
#'   [graphics::matplot()] for `plot`).
#' @return `print()` returns `x` invisibly, `summary()` a data frame, `plot()`
#'   `x` invisibly.
#' @examples
#' x <- lapply(rep(40, 5), rsKDE, shape = 1, scale = 2, distribution = "weibull")
#' r <- rsExtract(x)
#' print(r)
#' summary(r)
#' plot(r)
#' @name rsExtract-methods
NULL

#' @rdname rsExtract-methods
#' @export
print.rsExtract <- function(x, ...) {
  print(x$performance, ...)
  invisible(x)
}

#' @rdname rsExtract-methods
#' @export
summary.rsExtract <- function(object, ...) {
  xx <- object$performance
  Ln <- xx[xx$estimator == "Ln", -1]
  Lk <- xx[xx$estimator == "Lk", -1]

  data.frame(
    position = Ln$position,
    emperical = sprintf("%.3e (%.3e)", Ln$bias, Ln$mse),
    kernal = sprintf("%.3e (%.3e)", Lk$bias, Lk$mse),
    RE = formatC(Ln$mse / Lk$mse, format = "e", digits = 2),
    stringsAsFactors = FALSE)
}

#' @rdname rsExtract-methods
#' @importFrom graphics matplot legend par
#' @export
plot.rsExtract <- function(x, ...) {
  p <- x$performance
  Ln <- p[p$estimator == "Ln", ]
  Lk <- p[p$estimator == "Lk", ]
  op <- par(mfrow = c(1, 2)); on.exit(par(op))
  i <- seq_len(nrow(Ln))
  for (m in c("bias", "mse")) {
    matplot(i, cbind(Ln[[m]], Lk[[m]]), type = "o", pch = c(16, 17), lty = 1,
            col = c("#1f77b4", "#d62728"), lwd = 2, xaxt = "n",
            xlab = "evaluation point", ylab = toupper(m),
            main = if (m == "bias") "Bias" else "Mean squared error", ...)
    graphics::axis(1, at = i, labels = Ln$position)
    if (m == "mse") legend("topright", c("Ln", "Lk"), pch = c(16, 17),
                           col = c("#1f77b4", "#d62728"), lty = 1, bty = "n")
  }
  invisible(x)
}
