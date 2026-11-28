#' Run many ageing intensity simulations, optionally in parallel
#'
#' @description Repeats [ageint_fit()] on freshly simulated samples and
#' returns the runs, or directly their [ageint_study()] summary (bias, mean
#' squared error and relative efficiency). The runs are independent, so they
#' can be spread over several processes with `cores`. Results do not depend on
#' the number of cores: every run gets its own seed, derived from `seed`.
#'
#' @details The kernel estimator dominates the run time, so the speed-up is
#' close to linear in `cores` for studies with many replications. With
#' `cores > 1` the work is forked on macOS and Linux (`parallel::mclapply()`)
#' and sent to a socket cluster on Windows; the package must be installed there.
#' With `backend = "future"` the runs are dispatched with
#' `future.apply::future_lapply()` and follow the user's `future::plan()`;
#' `cores` is then ignored.
#'
#' Messages of the individual runs are suppressed, except those of the first run
#' (for example about distribution parameters set to their defaults).
#'
#' @param n Sample size(s). A vector runs `reps` replications for each size and
#'   returns a named list (`"n=30"`, ...).
#' @param reps Number of replications per sample size (default 100).
#' @param ... Distribution parameters and arguments of [ageint_fit()]
#'   (`distribution`, `bw_method`, `bw_value`, `km_method`, `nq`). `seed` and
#'   `input` are not allowed here (use `seed` below; real data has no true
#'   function to summarise).
#' @param cores Number of processes (default 1, sequential). Capped at the
#'   number of available cores and at the number of runs.
#' @param seed Optional master seed making the whole study reproducible; the
#'   RNG state of the session is then left untouched. If `NULL` (default) the
#'   master seed is drawn from the session's RNG.
#' @param study If `TRUE`, return [ageint_study()] objects instead of the lists
#'   of fits.
#' @param backend `"parallel"` (default, base R) or `"future"` (needs the
#'   suggested package `future.apply`).
#' @return A list of [ageint_fit] objects (or an [ageint_study] if
#'   `study = TRUE`); for several sample sizes a named list of these.
#' @seealso [ageint_fit()], [ageint_study()]
#' @examples
#' runs <- ageint_replicate(n = 30, reps = 5, shape = 2, seed = 1)
#' length(runs)
#' summary(ageint_study(runs))
#'
#' # Straight to the summary, one study per sample size
#' res <- ageint_replicate(n = c(20, 40), reps = 4, shape = 2, seed = 1,
#'                         study = TRUE)
#' names(res)
#' @export
ageint_replicate <- function(n, reps = 100, ..., cores = 1L, seed = NULL,
                             study = FALSE,
                             backend = c("parallel", "future")) {
  backend <- match.arg(backend)
  dots <- list(...)
  if (!is.numeric(n) || !length(n) || anyNA(n) || any(n < 3))
    stop("`n` must be numeric with all values at least 3", call. = FALSE)
  if (length(reps) != 1L || !is.numeric(reps) || is.na(reps) || reps < 1)
    stop("`reps` must be a single positive integer", call. = FALSE)
  if (length(cores) != 1L || !is.numeric(cores) || is.na(cores) || cores < 1)
    stop("`cores` must be a single positive integer", call. = FALSE)
  bad_seed <- length(seed) != 1L || !is.numeric(seed) || is.na(seed)
  if (!is.null(seed) && bad_seed)
    stop("`seed` must be NULL or a single number", call. = FALSE)
  if (any(c("seed", "input") %in% names(dots)))
    stop("`seed` and `input` cannot be passed through `...`; use the ",
         "`seed` argument of ageint_replicate()", call. = FALSE)
  need_future <- backend == "future"
  if (need_future && !requireNamespace("future.apply", quietly = TRUE))
    stop("`backend = \"future\"` needs the 'future.apply' package",
         call. = FALSE)
  reps <- as.integer(reps)

  # one seed per run, from a master seed; the user's RNG stream is restored
  seeds <- with_seed(seed, sample.int(.Machine$integer.max, reps * length(n)))
  sizes <- rep(n, each = reps)
  jobs <- Map(function(ni, si) list(n = ni, seed = si), sizes, seeds)

  one <- function(job) {
    suppressMessages(do.call(ageint_fit, c(job["n"], dots, job["seed"])))
  }

  # first run is done here with its messages visible; it also fails fast on
  # invalid arguments before any worker is started
  first <- do.call(ageint_fit, c(jobs[[1]]["n"], dots, jobs[[1]]["seed"]))
  rest <- jobs[-1]
  fits <- c(list(first), run_jobs(rest, one, cores, backend))

  grp <- factor(paste0("n=", sizes), levels = paste0("n=", unique(n)))
  out <- split(fits, grp)
  if (study) out <- lapply(out, ageint_study)
  if (length(n) == 1L) out[[1L]] else out
}

# Internal: map `fun` over `jobs`, sequentially or in parallel -------------
run_jobs <- function(jobs, fun, cores, backend) {
  if (!length(jobs)) return(list())
  if (backend == "future")
    return(future.apply::future_lapply(jobs, fun, future.seed = NULL))

  cores <- min(as.integer(cores), length(jobs),
               max(1L, parallel::detectCores(logical = TRUE), na.rm = TRUE))
  if (cores <= 1L) return(lapply(jobs, fun))

  if (.Platform$OS.type == "windows") {
    cl <- parallel::makeCluster(cores)
    on.exit(parallel::stopCluster(cl), add = TRUE)
    parallel::clusterEvalQ(cl, requireNamespace("ageint", quietly = TRUE))
    return(parallel::parLapplyLB(cl, jobs, fun))
  }
  res <- parallel::mclapply(jobs, fun, mc.cores = cores, mc.preschedule = TRUE,
                            mc.set.seed = FALSE)
  bad <- vapply(res, inherits, logical(1), "try-error")
  if (any(bad)) {
    first_bad <- res[[which(bad)[1]]]
    msg <- conditionMessage(attr(first_bad, "condition"))
    stop("A parallel run failed: ", msg, call. = FALSE)
  }
  res
}

# Internal: evaluate `expr` under a seed and restore the RNG state ---------
with_seed <- function(seed, expr) {
  if (is.null(seed)) return(expr)
  had <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  if (had) old <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
  on.exit({
    if (had) {
      assign(".Random.seed", old, envir = globalenv())
    } else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
      rm(".Random.seed", envir = globalenv())
    }
  }, add = TRUE)
  set.seed(seed)
  expr
}
