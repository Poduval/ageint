#' Estimate the ageing intensity function (empirical and kernel)
#'
#' @description Main entry point of the package. Draws (or takes) a sample of
#' lifetimes and evaluates both estimators of the ageing intensity function,
#' the empirical \eqn{L_n} ([ageint_empirical()]) and the kernel \eqn{L_k}
#' ([ageint_kernel()]), at `nq` equidistant sample quantiles, next to the
#' true function \eqn{L_X} when the data are simulated.
#'
#' @details `ageint_fit` is an S7 class whose constructor runs the estimation.
#' Properties, read with `@`:
#' * `ln`, `lk`, `ai`: empirical estimate, kernel estimate and true values
#'   (`NA` for real data), all of the same length.
#' * `t`: the evaluation points.
#' * `bw`: the bandwidth (a positive number).
#' * `nq`: the number of quantiles (`NULL` if every observation was used).
#' * `params`, `seed`, `distribution`: the simulation settings (empty, `NA`
#'   and `NA` for real data).
#'
#' @param ... Sample size `n`, the parameters of the distribution and,
#'   optionally, `seed`, all passed to [ageint_simulate()]. Ignored when
#'   `input` is given.
#' @param distribution Distribution to simulate from: `"weibull"` (default),
#'   `"gompertz"`, `"makeham"` or `"invlomax"`. Ignored (and stored as `NA`)
#'   when `input` is given.
#' @param bw_method Bandwidth rule shared by both estimators: `1`
#'   (normal-reference, default) or `2` (Silverman); see [ageint_kernel()].
#' @param bw_value Optional fixed bandwidth (a single positive number) for the
#'   empirical estimator; the kernel estimator always uses `bw_method`. If
#'   `NULL` (default) both estimators share the bandwidth given by `bw_method`.
#' @param km_method Kernel of the kernel estimator: `1` Gaussian (default) or
#'   `2` Epanechnikov.
#' @param nq Number of equidistant sample quantiles at which the estimators
#'   are evaluated (default 9, the deciles); see [ageint_quantiles()]. If
#'   `NULL`, every observation is used as an evaluation point.
#' @param input Optional numeric vector of observed lifetimes (real data, at
#'   least 3 non-negative finite values). No true function is then available
#'   and `ai` is `NA`.
#' @return An object of class `ageint_fit`; see Details for its properties.
#' @references
#' Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @seealso [ageint_simulate()] for the simulation step, [ageint_study()] to
#'   summarise many runs, [bearings] for a real-data example, and
#'   [ageint_fit-methods] for `print()`, `plot()` and `as.data.frame()`.
#' @examples
#' r <- ageint_fit(n = 30, shape = 2, seed = 1)
#' r
#' r@lk
#' ageint_fit(n = 30, shape = 1, scale = 2, bw_value = 1)
#' ageint_fit(input = rexp(20, 2))
#' plot(ageint_fit(n = 50, shape = 2, seed = 3))
#' @export
ageint_fit <- new_class(
  "ageint_fit",
  properties = list(
    ln = class_numeric,
    lk = class_numeric,
    ai = class_numeric,
    t = class_numeric,
    bw = class_numeric,
    nq = NULL | class_numeric,
    params = class_numeric,
    seed = class_numeric,
    distribution = class_character),
  constructor = function(..., distribution = "weibull",
                         bw_method = 1, bw_value = NULL, km_method = 1,
                         nq = 9, input = NULL) {

    check_distribution(distribution)
    if (!is.null(nq) && (length(nq) != 1L || !is.numeric(nq) || is.na(nq) ||
                         nq < 1 || nq != round(nq)))
      stop("`nq` must be NULL or a single positive integer", call. = FALSE)

    # Prepare random variable
    if (is.null(input)) {
      S <- ageint_simulate(..., distribution = distribution)
      X <- S@values
    } else {
      message("Input variable is considered")
      message("Parameters will not be available in the output")
      check_lifetimes(input, "input")
      X <- input
    }

    # Prepare point of interests
    q <- if (is.null(nq)) as.numeric(X) else ageint_quantiles(X, nq)@values

    # Kernel (Lk) and empirical (Ln) estimators
    Lk <- ageint_kernel(q, X, bw_method, km_method)
    Ln <- ageint_empirical(q, X, bw_method, bw_value = bw_value)
    if (all(is.na(Ln)))
      message("CAUTION --> Please re-check the band width value provided...\n")

    # Prepare Ai (actual values)
    Ai <- if (is.null(input)) S@ai(q) else rep(NA_real_, length(q))

    # quick validation checks
    if (is.null(bw_value)) stopifnot(attr(Lk, "bw") == attr(Ln, "bw"))
    stopifnot(length(Ln) == length(Lk))

    # Assigning bandwidth from kernel estimation
    bw <- attr(Lk, "bw")
    attributes(Lk) <- attributes(Ln) <- NULL

    new_object(
      S7_object(),
      ln = Ln, lk = Lk, ai = Ai, t = q, bw = bw, nq = nq,
      params = if (is.null(input)) S@params else numeric(0),
      seed = if (is.null(input)) S@seed else NA_real_,
      distribution = if (is.null(input)) distribution else NA_character_)
  },
  validator = function(self) {
    n <- length(self@t)
    if (!all(lengths(list(self@ln, self@lk, self@ai)) == n))
      return("@ln, @lk, @ai and @t must have the same length")
    if (length(self@bw) != 1L || !is.finite(self@bw) || self@bw <= 0)
      return("@bw must be a single positive number")
    if (length(self@seed) != 1L) return("@seed must be a single number")
    if (length(self@distribution) != 1L ||
        (!is.na(self@distribution) && !self@distribution %in% .distributions))
      return("@distribution must be NA or one of the supported distributions")
    NULL
  })
