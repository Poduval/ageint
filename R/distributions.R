#' Inverse Lomax random numbers
#'
#' @description Random number generator for the inverse Lomax distribution with
#' distribution function \eqn{F(x) = (1 + \sigma / x)^{-\alpha}}{F(x) = (1 + scale / x)^(-shape)}.
#'
#' @param n Sample size (a positive integer).
#' @param shape Shape parameter \eqn{\alpha > 0}{shape > 0}.
#' @param scale Scale parameter \eqn{\sigma > 0}{scale > 0}.
#' @return A numeric vector of `n` random variates.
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
#' random seed. The result is the input of [rsKDE()] and is what makes
#' simulation studies reproducible.
#'
#' @details Supported distributions and the arguments passed through `...`:
#'
#' | `distribution` | generator | parameters | true \eqn{L_X(t)} |
#' |:--|:--|:--|:--|
#' | `"weibull"` | [stats::rweibull()] | `shape`, `scale` | `shape` (constant) |
#' | `"gompertz"` | [flexsurv::rgompertz()] | `shape`, `rate` | \eqn{t a e^{at} / (e^{at} - 1)} |
#' | `"makeham"` | [VGAM::rmakeham()] | `shape`, `scale`, `epsilon` | see below |
#' | `"invlomax"` | [rinvlomax()] | `shape`, `scale` | see below |
#'
#' For the Makeham law in the parameterisation of VGAM the hazard is
#' \eqn{h(t) = \epsilon + a e^{bt}}{h(t) = epsilon + shape * exp(scale * t)}
#' (with `a = shape`, `b = scale`), so
#' \eqn{L_X(t) = b t (\epsilon + a e^{bt}) / (b \epsilon t + a (e^{bt} - 1))}.
#'
#' The generator is seeded with `seed` but the global random number stream of
#' your session is left untouched.
#'
#' @param ... Parameters of the chosen distribution, plus the sample size `n`.
#'   Unknown names are dropped with a message, missing ones fall back to the
#'   generator's defaults.
#' @param distribution One of `"weibull"` (default), `"gompertz"`, `"makeham"`
#'   or `"invlomax"`.
#' @param seed Integer seed. If `NULL` a random seed is drawn and stored, so any
#'   run can be reproduced afterwards.
#' @return An object of class `rsCall`: the numeric sample with attributes
#'   `params` (parameters used), `Ai` (the true ageing intensity function, a
#'   function of `x`), `seed` and `distribution`.
#' @references
#' Rasin R.S., Sunoj S.M. and Poduval R. (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @examples
#' x <- rsCall(n = 30, shape = 2, seed = 500)
#' x
#' attr(x, "Ai")(c(0.5, 1, 2)) # true L_X(t): constant for the Weibull law
#'
#' g <- rsCall(n = 30, shape = 1.5, rate = 0.5, distribution = "gompertz")
#' attr(g, "Ai")(c(0.5, 1, 2))
#' @export
#' @importFrom stats rweibull
#' @importFrom flexsurv rgompertz
#' @importFrom VGAM rmakeham
rsCall <- function(..., distribution = "weibull", seed = NULL) {

  dist_list <- c("weibull", "gompertz", "makeham", "invlomax")
  if (!is.character(distribution) || length(distribution) != 1L ||
      !distribution %in% dist_list)
    stop("`distribution` must be one of: ",
         paste(dist_list, collapse = ", "), call. = FALSE)

  distribution_fn <- switch(
    distribution,
    weibull = rweibull,
    gompertz = flexsurv::rgompertz,
    makeham = VGAM::rmakeham,
    invlomax = rinvlomax)

  # Parameter bookkeeping
  p <- list(...)
  p_nms <- names(p)
  d_nms <- names(formals(distribution_fn))
  d_nms <- d_nms[nchar(d_nms) > 0]

  input_param <- intersect(d_nms, p_nms)
  missing_params <- setdiff(d_nms, p_nms)
  unused_params <- setdiff(p_nms, d_nms)

  if (!length(input_param))
    stop("No valid parameters provided; `", distribution,
         "` accepts: ", paste(d_nms, collapse = ", "), call. = FALSE)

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

  structure(X, params = pp, Ai = Ai, seed = seed,
            distribution = distribution, class = "rsCall")
}

#' @describeIn rsCall Print method: shows the sample size, distribution,
#'   parameters and seed instead of the raw attributes.
#' @param x An `rsCall` object.
#' @param digits Number of significant digits shown.
#' @export
print.rsCall <- function(x, digits = 4, ...) {
  pars <- attr(x, "params")
  cat("<rsCall> ", length(x), " lifetimes from the ",
      attr(x, "distribution"), " distribution\n", sep = "")
  cat("  parameters: ",
      paste(names(pars), signif(pars, digits), sep = " = ", collapse = ", "),
      "\n", sep = "")
  cat("  seed: ", attr(x, "seed"), "\n", sep = "")
  print(signif(as.numeric(x), digits), ...)
  invisible(x)
}
