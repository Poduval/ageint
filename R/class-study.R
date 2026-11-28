#' Summarise many ageing intensity runs
#'
#' @description Aggregates a list of [ageint_fit()] results (a Monte Carlo
#' study) into the bias and mean squared error of both estimators at each
#' evaluation position. With bias \eqn{= \mathrm{mean}(L_X - \hat L)} and
#' MSE \eqn{= \mathrm{mean}((L_X - \hat L)^2)}; the relative efficiency of the
#' kernel estimator is \eqn{RE = MSE(L_n) / MSE(L_k)} (see `summary()` in
#' [ageint_study-methods]). Here \eqn{\hat L} is \eqn{L_n} or \eqn{L_k}
#' and `NA` estimates are dropped.
#'
#' @details Properties, read with `@`:
#' * `performance`: data frame with columns `estimator` (`"Ln"` or `"Lk"`),
#'   `position` (`"P1"`, `"P2"`, ...), `bias` and `mse`.
#' * `residuals`: data frame with one row per run and estimator and columns
#'   `estimator`, `sample`, `bw` (bandwidth of the run) and `P1`, `P2`, ...
#'   holding \eqn{L_X - \hat L} at each evaluation position.
#'
#' All runs must come from simulated data, since the true function is needed.
#'
#' @param x A non-empty list of [ageint_fit] objects from simulated data, all
#'   evaluated at the same number of points (`nq`).
#' @return An object of class `ageint_study`.
#' @seealso [ageint_study-methods], [ageint_fit()]
#' @references
#' Rasin R S, Sunoj S M and Poduval R (2023). Kernel-based Estimation of
#' Ageing Intensity Function: Properties and Applications. *Austrian Journal of
#' Statistics*, 52(5), 16-33. \doi{10.17713/ajs.v52i5.1497}
#' @examples
#' x <- lapply(rep(40, 5), ageint_fit, shape = 1, scale = 2, distribution = "weibull")
#' r <- ageint_study(x)
#' r
#' summary(r)
#' @export
ageint_study <- new_class(
  "ageint_study",
  properties = list(performance = class_data.frame,
                    residuals = class_data.frame),
  constructor = function(x) {

    if (!is.list(x) || !length(x) ||
        !all(vapply(x, S7_inherits, logical(1), ageint_fit)))
      stop("`x` must be a list of ageint_fit objects", call. = FALSE)

    if (any(vapply(x, function(f) all(is.na(f@ai)), logical(1))))
      stop("All ageint_fit results must come from simulated data (the true ",
           "function is needed)", call. = FALSE)

    nc <- unique(vapply(x, function(x) length(x@ln), numeric(1)))
    if (length(nc) != 1L)
      stop("All ageint_fit results must have the same number of evaluation points",
           call. = FALSE)
    ns <- length(x)
    ps <- paste0("P", seq_len(nc))

    r_ <- function(c, r, estimator = "ln") {
      prop(r[[c]], "ai") - prop(r[[c]], estimator)
    }
    b_ <- function(c, r) r[[c]]@bw

    # extract residuals and bandwidth
    bw <- do.call(rbind, lapply(seq_len(ns), b_, x))
    r_Ln <- cbind.data.frame(
      "Ln", seq_len(ns), bw,
      do.call(rbind, lapply(seq_len(ns), r_, x, "ln")))
    r_Lk <- cbind.data.frame(
      "Lk", seq_len(ns), bw,
      do.call(rbind, lapply(seq_len(ns), r_, x, "lk")))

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

    new_object(S7_object(), performance = p, residuals = r)
  },
  validator = function(self) {
    need <- c("estimator", "position", "bias", "mse")
    if (!all(need %in% names(self@performance)))
      paste0("@performance must have columns: ", paste(need, collapse = ", "))
  })
