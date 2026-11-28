#' Equidistant sample quantiles (S7 class)
#'
#' @description Returns `nq` equidistant interior quantiles of a sample. These
#' are the default evaluation points of [ageint_fit()].
#'
#' @details Properties, read with `@`: `values` (the quantiles) and `probs`
#' (the corresponding probabilities). `length()`, `[`, `as.numeric()`,
#' `print()` and `format()` work as for a numeric vector.
#'
#' @param x Numeric vector (the sample), or an [ageint_sample].
#' @param nq Number of quantiles (a single whole number, at least 1), default 9
#'   (the deciles). The probabilities are `1/(nq + 1), ..., nq/(nq + 1)`.
#' @return An object of class `ageint_quantiles`.
#' @seealso [ageint_fit()], [ageint_sample-methods]
#' @examples
#' q <- ageint_quantiles(iris$Sepal.Length, 4)
#' q
#' q@probs
#' @export
#' @importFrom stats quantile
ageint_quantiles <- new_class(
  "ageint_quantiles",
  properties = list(values = class_numeric, probs = class_numeric),
  constructor = function(x, nq = 9) {
    x <- lifetimes(x)
    stopifnot(is.numeric(x), length(nq) == 1L, is.numeric(nq), nq >= 1,
              nq == round(nq))
    q <- seq(0, 1, length.out = nq + 2)
    new_object(S7_object(),
               values = as.numeric(quantile(x, probs = q))[2:(nq + 1)],
               probs = round(q[2:(nq + 1)], 2))
  },
  validator = function(self) {
    if (length(self@values) != length(self@probs))
      "@values and @probs must have the same length"
  })
