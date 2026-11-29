#' Methods for ageint_sample and ageint_quantiles objects
#'
#' @description Both classes behave like numeric vectors: `length()`, `[`
#' (returns a plain numeric vector) and `as.numeric()` use the `@values`
#' property. `print()` shows the sample together with its settings and
#' `format()` returns a one-line description.
#'
#' @section Arguments:
#' \describe{
#'   \item{`x`}{An [ageint_sample] or [ageint_quantiles] object.}
#'   \item{`i`}{Index: positive, negative or logical subscript, as for a vector.}
#'   \item{`digits`}{Number of significant digits shown (default 4).}
#'   \item{`...`}{Further arguments passed to [print()] for `print()`; ignored
#'     by the others.}
#' }
#'
#' @return `print()` returns `x` invisibly, `format()` a character string,
#'   `length()` an integer, `[` and `as.numeric()` numeric vectors.
#' @seealso [ageint_simulate()], [ageint_quantiles()]
#' @examples
#' x <- ageint_simulate(n = 8, shape = 2, seed = 9)
#' x
#' length(x)
#' x[1:3]
#' as.numeric(x)
#' format(x)
#' @name ageint_sample-methods
NULL

method(length, ageint_sample) <- function(x) length(x@values)
method(`[`, ageint_sample) <- function(x, i, ...) x@values[i]
method(length, ageint_quantiles) <- function(x) length(x@values)
method(`[`, ageint_quantiles) <- function(x, i, ...) x@values[i]

# `as.numeric()` is an internal generic that S7 cannot register, so the S3
# methods are registered in .onLoad() (see onload.R) under the qualified class name.
as_double_values <- function(x, ...) x@values

method(format, ageint_sample) <- function(x, digits = 4, ...) {
  paste0("<ageint_sample> ", length(x), " lifetimes from the ",
         x@distribution, " distribution (seed ", x@seed, ")")
}

method(print, ageint_sample) <- function(x, digits = 4, ...) {
  pars <- x@params
  cat("<ageint_sample> ", length(x), " lifetimes from the ",
      x@distribution, " distribution\n", sep = "")
  cat("  parameters: ",
      paste(names(pars), signif(pars, digits), sep = " = ", collapse = ", "),
      "\n", sep = "")
  cat("  seed: ", x@seed, "\n", sep = "")
  print(signif(x@values, digits), ...)
  invisible(x)
}

method(format, ageint_quantiles) <- function(x, digits = 4, ...) {
  paste0("<ageint_quantiles> ", length(x), " quantiles")
}

method(print, ageint_quantiles) <- function(x, digits = 4, ...) {
  cat("<ageint_quantiles>\n")
  q <- signif(x@values, digits)
  names(q) <- paste0(100 * x@probs, "%")
  print(q, ...)
  invisible(x)
}
