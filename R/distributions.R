#' Inverse Lomax random numbers
#'
#' @description Random number generator for the inverse Lomax distribution with
#' distribution function \eqn{F(x) = (1 + \sigma / x)^{-\alpha}}{F(x) = (1 + scale / x)^(-shape)}.
#'
#' @param n Sample size (a positive integer).
#' @param shape Shape parameter \eqn{\alpha > 0}{shape > 0}.
#' @param scale Scale parameter \eqn{\sigma > 0}{scale > 0}.
#' @return A numeric vector of `n` random variates.
#' @seealso [ageint_simulate()], which uses it for `distribution = "invlomax"`.
#' @examples
#' set.seed(1)
#' rinvlomax(5, shape = 2, scale = 1)
#' @export
#' @importFrom stats runif
rinvlomax <- function(n, shape = 1, scale = 1) {
  stopifnot(shape > 0, scale > 0)
  scale * (runif(n)^(-1 / shape) - 1)^(-1)
}

#' Simulate lifetimes and attach the true ageing intensity function
#'
#' @description Draws a random sample from one of the supported lifetime
#' distributions and returns it together with the **true** ageing intensity
#' function \eqn{L_X(t)} of that distribution, the parameters used and the
#' random seed. The result is the input of [ageint_fit()] and is what makes
#' simulation studies reproducible.
#'
#' @details Supported distributions and the arguments passed through `...`:
#'
#' | `distribution` | generator | parameters | true \eqn{L_X(t)} |
#' |:--|:--|:--|:--|
#' | `"weibull"` | [stats::rweibull()] | `shape`, `scale` | `shape` (constant) |
#' | `"gompertz"` | [flexsurv::rgompertz()] | `shape`, `rate` | \eqn{t a e^{at} / (e^{at} - 1)}, `a = shape` |
#' | `"makeham"` | [VGAM::rmakeham()] | `shape`, `scale`, `epsilon` | see below |
#' | `"invlomax"` | [rinvlomax()] | `shape`, `scale` | see below |
#'
#' For the Gompertz law the true function does not depend on `rate`.
#'
#' For the Makeham law in the parameterisation of VGAM the hazard is
#' \eqn{h(t) = \epsilon + a e^{bt}}{h(t) = epsilon + shape * exp(scale * t)}
#' (with `a = shape`, `b = scale`), so
#' \eqn{L_X(t) = b t (\epsilon + a e^{bt}) / (b \epsilon t + a (e^{bt} - 1))}.
#'
#' For the inverse Lomax law with \eqn{F(x) = (1 + \sigma/x)^{-\alpha}},
#' \eqn{L_X(t) = -\sigma\alpha (1 + \sigma/t)^{-\alpha-1} /
#' (t\, S(t) \log S(t))} with \eqn{S(t) = 1 - F(t)}.
#'
#' The generator is seeded with `seed` but the global random number stream of
#' your session is left untouched.
#'
#' @param ... Named parameters of the chosen distribution, plus the sample size
#'   `n` (see the table in Details). Unknown names are dropped with a message.
#'   Parameters that have a default in the generator (such as `scale`) may be
#'   omitted; `n` (and `shape` for the Weibull and Makeham laws) has no default and
#'   is required, otherwise an error is raised. At least one valid name is required.
#' @param distribution One of `"weibull"` (default), `"gompertz"`, `"makeham"`
#'   or `"invlomax"`.
#' @param seed Integer seed. If `NULL` (default) a random seed is drawn and
#'   stored in the result, so any run can be reproduced afterwards.
#' @return An [ageint_sample] object: the numeric sample (`@values`) with the
#'   parameters used (`@params`), the true ageing intensity function
#'   (`@ai`, a function of `t`), the `@seed` and the `@distribution`.
#' @references
#' Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @seealso [ageint_sample] for the result, [ageint_fit()] to estimate from it.
#' @examples
#' x <- ageint_simulate(n = 30, shape = 2, seed = 500)
#' x
#' x@ai(c(0.5, 1, 2)) # true L_X(t): constant for the Weibull law
#'
#' g <- ageint_simulate(n = 30, shape = 1.5, rate = 0.5, distribution = "gompertz")
#' g@ai(c(0.5, 1, 2))
#' @export
#' @importFrom stats rweibull
#' @importFrom flexsurv rgompertz
#' @importFrom VGAM rmakeham
ageint_simulate <- function(..., distribution = "weibull", seed = NULL) {

  check_distribution(distribution)

  distribution_fn <- switch(
    distribution,
    weibull = rweibull,
    gompertz = flexsurv::rgompertz,
    makeham = VGAM::rmakeham,
    invlomax = rinvlomax)

  # Parameter bookkeeping
  p <- list(...)
  # Resolve positional arguments (e.g. `ageint_fit(40, shape = 2)`) to names
  if (length(p) && (is.null(names(p)) || any(!nzchar(names(p))))) {
    mc <- tryCatch(
      match.call(distribution_fn, as.call(c(list(quote(f)), p))),
      error = function(e) NULL)
    if (!is.null(mc)) p <- as.list(mc)[-1L]
  }
  p_nms <- names(p)
  d_nms <- names(formals(distribution_fn))
  d_nms <- d_nms[nchar(d_nms) > 0]

  input_param <- intersect(d_nms, p_nms)
  missing_params <- setdiff(d_nms, p_nms)
  unused_params <- setdiff(p_nms, d_nms)

  if (!length(input_param))
    stop("No valid parameters provided; `", distribution,
         "` accepts: ", paste(d_nms, collapse = ", "), call. = FALSE)

  # Parameters without a default in the generator (e.g. `n`, `shape`) are required
  fm <- formals(distribution_fn)
  required <- names(fm)[vapply(fm, function(a) identical(a, quote(expr = )), logical(1))]
  required_missing <- intersect(missing_params, required)
  if (length(required_missing))
    stop("Required parameter(s) missing for `", distribution, "`: ",
         paste(required_missing, collapse = ", "), call. = FALSE)

  if (length(missing_params))
    message("Following parameters are missing, set to default --> ",
            paste0(missing_params, collapse = ", "))

  if (length(unused_params)) {
    message("Following parameters are not usable, removing them --> ",
            paste0(unused_params, collapse = ", "))
    p[unused_params] <- NULL
  }

  # True ageing intensity function L_X(t) = t h(t) / H(t)
  pp <- unlist(p)
  par <- function(nm, default) if (nm %in% names(pp)) pp[[nm]] else default
  Ai <- switch(
    distribution,
    weibull = {
      shape <- par("shape", 1)
      function(x) rep(shape, length(x))
    },
    gompertz = {
      shape <- par("shape", 1)
      function(x) x * shape * exp(x * shape) / (exp(x * shape) - 1)
    },
    makeham = {
      shape <- par("shape", NA_real_)
      scale <- par("scale", 1)
      epsilon <- par("epsilon", 0)
      function(x) {
        scale * x * (epsilon + shape * exp(scale * x)) /
          (scale * epsilon * x + shape * (exp(scale * x) - 1))
      }
    },
    invlomax = {
      shape <- par("shape", 1)
      scale <- par("scale", 1)
      function(x) {
        Sx <- 1 - (1 + scale / x)^(-shape)
        -scale * shape * (1 + scale / x)^(-shape - 1) / (x * Sx * log(Sx))
      }
    })

  # Seeded draw that leaves the user's RNG stream untouched
  if (is.null(seed)) seed <- sample(-1000:1000, 1)
  if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
    old_seed <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
    on.exit(assign(".Random.seed", old_seed, envir = globalenv()), add = TRUE)
  } else {
    on.exit(if (exists(".Random.seed", envir = globalenv(), inherits = FALSE))
      rm(".Random.seed", envir = globalenv()), add = TRUE)
  }
  set.seed(seed)

  X <- do.call(distribution_fn, p)

  ageint_sample(values = as.numeric(X), params = pp, ai = Ai, seed = seed,
                distribution = distribution)
}

# Internal: validate the `distribution` argument --------------------------
check_distribution <- function(distribution) {
  if (!is.character(distribution) || length(distribution) != 1L ||
      !distribution %in% .distributions)
    stop("`distribution` must be one of: ",
         paste(.distributions, collapse = ", "), call. = FALSE)
  invisible(TRUE)
}
