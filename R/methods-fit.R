#' Methods for ageint_fit objects
#'
#' @description `print()` shows a compact table of the estimates, `format()`
#' returns a one-line description, and
#' `as.data.frame()` coerces to a data frame with columns `t`, `Ln`, `Lk`, `Ai`
#' (handy for custom plots). `plot()` draws the empirical (\eqn{L_n}) and kernel
#' (\eqn{L_k}) estimates against `t`, together with the true ageing intensity
#' function when it is known.
#'
#' @section Arguments:
#' \describe{
#'   \item{`x`}{An [ageint_fit] object.}
#'   \item{`digits`}{Number of significant digits shown (default 4).}
#'   \item{`ylim`}{Optional y-axis limits; by default chosen robustly from the
#'     finite estimates.}
#'   \item{`legend`}{Logical; draw a legend? Default `TRUE`.}
#'   \item{`row.names`, `optional`}{Ignored; present for compatibility with the
#'     `as.data.frame()` generic.}
#'   \item{`...`}{Further arguments passed to [print()] (`print`) or
#'     [graphics::plot()] (`plot`, which overrides the default axis labels and
#'     limits); ignored by the others.}
#' }
#'
#' @return `print()` and `plot()` return `x` invisibly, `format()` a character
#'   string and `as.data.frame()` a data frame.
#' @seealso [ageint_fit()]
#' @examples
#' r <- ageint_fit(n = 50, shape = 2, seed = 3)
#' r
#' head(as.data.frame(r))
#' plot(r)
#' @name ageint_fit-methods
NULL

method(as.data.frame, ageint_fit) <- function(x, row.names = NULL,
                                              optional = FALSE, ...) {
  data.frame(t = x@t, Ln = x@ln, Lk = x@lk, Ai = x@ai)
}

method(format, ageint_fit) <- function(x, digits = 4, ...) {
  paste0("<ageint_fit> ageing intensity estimates (bandwidth = ",
         signif(x@bw, digits), ")")
}

method(print, ageint_fit) <- function(x, digits = 4, ...) {
  d <- as.data.frame(x)
  cat(format(x, digits = digits), "\n", sep = "")
  if (!is.na(x@distribution))
    cat("  distribution: ", x@distribution,
        ", seed: ", x@seed, "\n", sep = "")
  d[] <- lapply(d, signif, digits)
  print(d, row.names = FALSE, ...)
  invisible(x)
}

#' @importFrom graphics plot lines points legend
method(plot, ageint_fit) <- function(x, ylim = NULL, legend = TRUE, ...) {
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
