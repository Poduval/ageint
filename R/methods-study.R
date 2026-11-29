#' Methods for ageint_study objects
#'
#' @description `print()` shows the bias/MSE table, `summary()` a compact table
#' with bias (MSE) of each estimator and the relative efficiency
#' \eqn{RE = MSE(L_n)/MSE(L_k)}, and `plot()` draws bias and MSE per position.
#'
#' @section Arguments:
#' \describe{
#'   \item{`x`, `object`}{An [ageint_study] object (`x` for `print()` and
#'     `plot()`, `object` for `summary()`).}
#'   \item{`...`}{Further arguments: passed to [print()] for `print()`, to
#'     [graphics::matplot()] for `plot()`, ignored by `summary()`.}
#' }
#'
#' @return `print()` and `plot()` return `x` invisibly. `summary()` returns a
#'   data frame with columns `position`, `empirical` and `kernel` (bias (MSE),
#'   formatted) and `RE`, the relative efficiency.
#' @seealso [ageint_study()]
#' @examples
#' x <- lapply(rep(40, 5), ageint_fit, shape = 1, scale = 2, distribution = "weibull")
#' r <- ageint_study(x)
#' print(r)
#' summary(r)
#' plot(r)
#' @name ageint_study-methods
NULL

method(print, ageint_study) <- function(x, ...) {
  print(x@performance, ...)
  invisible(x)
}

method(summary, ageint_study) <- function(object, ...) {
  xx <- object@performance
  Ln <- xx[xx$estimator == "Ln", -1]
  Lk <- xx[xx$estimator == "Lk", -1]

  data.frame(
    position = Ln$position,
    empirical = sprintf("%.3e (%.3e)", Ln$bias, Ln$mse),
    kernel =sprintf("%.3e (%.3e)", Lk$bias, Lk$mse),
    RE = formatC(Ln$mse / Lk$mse, format = "e", digits = 2),
    stringsAsFactors = FALSE)
}

#' @importFrom graphics matplot legend par axis
method(plot, ageint_study) <- function(x, ...) {
  p <- x@performance
  Ln <- p[p$estimator == "Ln", ]
  Lk <- p[p$estimator == "Lk", ]
  op <- par(mfrow = c(1, 2)); on.exit(par(op))
  i <- seq_len(nrow(Ln))
  for (m in c("bias", "mse")) {
    args <- list(x = i, y = cbind(Ln[[m]], Lk[[m]]), type = "o",
                 pch = c(16, 17), lty = 1, col = c("#1f77b4", "#d62728"),
                 lwd = 2, xaxt = "n", xlab = "evaluation point",
                 ylab = toupper(m),
                 main = if (m == "bias") "Bias" else "Mean squared error")
    args[names(list(...))] <- NULL
    do.call(matplot, c(args, list(...)))
    graphics::axis(1, at = i, labels = Ln$position)
    if (m == "mse") legend("topright", c("Ln", "Lk"), pch = c(16, 17),
                           col = c("#1f77b4", "#d62728"), lty = 1, bty = "n")
  }
  invisible(x)
}
