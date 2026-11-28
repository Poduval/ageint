#' Simulated lifetime sample (S7 class)
#'
#' @description `ageint_sample` is the result of [ageint_simulate()]: a sample
#' of lifetimes together with everything needed to reproduce it and the
#' **true** ageing intensity function of the distribution it was drawn from.
#' Create objects with [ageint_simulate()] rather than calling the class
#' directly.
#'
#' @details Properties, read with `@`:
#' * `values`: the numeric sample.
#' * `params`: named numeric vector of the parameters used (including `n`).
#' * `ai`: the true ageing intensity function, a function of `t`.
#' * `seed`: the seed of the draw.
#' * `distribution`: one of `"weibull"`, `"gompertz"`, `"makeham"`,
#'   `"invlomax"`.
#'
#' `length()`, `[`, `as.numeric()`, `print()` and `format()` work on the
#' sample as on a plain numeric vector (subsetting returns a plain numeric
#' vector).
#'
#' @param values Numeric vector, the sampled lifetimes.
#' @param params Named numeric vector of the distribution parameters used.
#' @param ai Function of `t` returning the true ageing intensity \eqn{L_X(t)}.
#' @param seed Single number, the seed of the draw.
#' @param distribution Name of the distribution, one of `"weibull"`,
#'   `"gompertz"`, `"makeham"`, `"invlomax"`.
#' @return An object of class `ageint_sample`.
#' @seealso [ageint_simulate()], [ageint_sample-methods]
#' @examples
#' x <- ageint_simulate(n = 10, shape = 2, seed = 1)
#' length(x)
#' x[1:3]
#' x@seed
#' @export
ageint_sample <- new_class(
  "ageint_sample",
  properties = list(
    values = class_numeric,
    params = class_numeric,
    ai = class_function,
    seed = class_numeric,
    distribution = class_character),
  validator = function(self) {
    if (length(self@seed) != 1L) return("@seed must be a single number")
    if (length(self@distribution) != 1L ||
        !self@distribution %in% .distributions)
      return(paste0("@distribution must be one of: ",
                    paste(.distributions, collapse = ", ")))
    if (length(self@params) && is.null(names(self@params)))
      return("@params must be a named numeric vector")
    NULL
  })

.distributions <- c("weibull", "gompertz", "makeham", "invlomax")
