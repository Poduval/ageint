test_that("ageint_replicate returns reps ageint_fit runs", {
  r <- suppressMessages(ageint_replicate(n = 20, reps = 3, shape = 2, seed = 1))
  expect_length(r, 3)
  expect_true(all(vapply(r, S7::S7_inherits, logical(1), ageint_fit)))
})

test_that("results are reproducible and independent of the number of cores", {
  skip_on_os("windows")
  skip_on_cran()
  a <- suppressMessages(ageint_replicate(n = 20, reps = 4, shape = 2, seed = 7))
  b <- suppressMessages(ageint_replicate(n = 20, reps = 4, shape = 2, seed = 7))
  p <- suppressMessages(
    ageint_replicate(n = 20, reps = 4, shape = 2, seed = 7, cores = 2)
  )
  for (i in 1:4) {
    expect_equal(a[[i]]@lk, b[[i]]@lk)
    expect_equal(a[[i]]@lk, p[[i]]@lk)
    expect_equal(a[[i]]@ln, p[[i]]@ln)
    expect_equal(a[[i]]@seed, p[[i]]@seed)
  }
})

test_that("a run matches ageint_fit with its stored seed", {
  r <- suppressMessages(ageint_replicate(n = 20, reps = 2, shape = 2, seed = 3))
  f <- suppressMessages(ageint_fit(n = 20, shape = 2, seed = r[[2]]@seed))
  expect_equal(r[[2]]@lk, f@lk)
})

test_that("several sample sizes give a named list; study = TRUE summarises", {
  s <- suppressMessages(
    ageint_replicate(n = c(20, 30), reps = 2, shape = 2, seed = 1, study = TRUE)
  )
  expect_named(s, c("n=20", "n=30"))
  expect_true(S7::S7_inherits(s[[1]], ageint_study))
})

test_that("the session RNG stream is left untouched", {
  set.seed(5)
  x <- runif(1)
  set.seed(5)
  suppressMessages(ageint_replicate(n = 20, reps = 2, shape = 2, seed = 1))
  expect_equal(runif(1), x)
})

test_that("invalid input is rejected", {
  expect_error(ageint_replicate(n = 2, reps = 2), "at least 3")
  expect_error(ageint_replicate(n = 20, reps = 0), "reps")
  expect_error(ageint_replicate(n = 20, reps = 2, cores = 0), "cores")
  expect_error(ageint_replicate(n = 20, reps = 2, seed = c(1, 2)), "seed")
  expect_error(
    ageint_replicate(n = 20, reps = 2, input = 1:5),
    "cannot be passed"
  )
})

# ---- argument validation (every branch) ----------------------------------
test_that("n is validated: type, NA, empty, below 3", {
  for (bad in list(NA_real_, "a", numeric(0), c(20, NA), c(20, 2), NULL))
    expect_error(ageint_replicate(n = bad, reps = 2), "`n`", info = deparse(bad))
})

test_that("reps and cores are validated: type, length, NA, non-positive", {
  for (bad in list("a", c(1, 2), NA_real_, 0, -1, numeric(0))) {
    expect_error(ageint_replicate(n = 20, reps = bad), "reps", info = deparse(bad))
    expect_error(ageint_replicate(n = 20, reps = 2, cores = bad), "cores", info = deparse(bad))
  }
})

test_that("seed is validated: NULL or a single number", {
  expect_error(ageint_replicate(n = 20, reps = 2, seed = "a"), "seed")
  expect_error(ageint_replicate(n = 20, reps = 2, seed = NA), "seed")
  expect_error(ageint_replicate(n = 20, reps = 2, seed = numeric(0)), "seed")
  expect_error(ageint_replicate(n = 20, reps = 2, seed = c(1, 2)), "seed")
})

test_that("seed and input in ... are refused separately", {
  expect_error(ageint_replicate(n = 20, reps = 2, seed = 1, input = 1:5), "cannot be passed")
  expect_error(ageint_replicate(n = 20, reps = 2, input = 1:5), "cannot be passed")
})

test_that("backend is matched and the future backend needs future.apply", {
  expect_error(ageint_replicate(n = 20, reps = 2, backend = "foo"), "arg")
  if (!requireNamespace("future.apply", quietly = TRUE))
    expect_error(ageint_replicate(n = 20, reps = 2, backend = "future"), "future.apply")
})

test_that("invalid fit arguments fail fast, before any worker starts", {
  expect_error(ageint_replicate(n = 20, reps = 3, shape = 1, distribution = "nope"), "distribution")
  expect_error(ageint_replicate(n = 20, reps = 3, shape = 1, nq = 0), "nq")
  expect_error(ageint_replicate(n = 20, reps = 3, shape = 1, bw_method = 9))
  suppressMessages(expect_error(ageint_replicate(n = 20, reps = 3), "shape"))
})

# ---- behaviour -----------------------------------------------------------
test_that("reps is coerced to an integer and a single run works", {
  expect_length(suppressMessages(ageint_replicate(n = 10, reps = 1, shape = 1, seed = 1)), 1)
  expect_length(suppressMessages(ageint_replicate(n = 10, reps = 2.7, shape = 1, seed = 1)), 2)
})

test_that("every run gets a distinct seed and the requested size", {
  r <- suppressMessages(ageint_replicate(n = 12, reps = 4, shape = 2, seed = 1))
  seeds <- vapply(r, function(f) f@seed, numeric(1))
  expect_equal(anyDuplicated(seeds), 0L)
  expect_true(all(vapply(r, function(f) unname(f@params["n"]), numeric(1)) == 12))
})

test_that("different master seeds give different studies; NULL seed still works", {
  a <- suppressMessages(ageint_replicate(n = 12, reps = 2, shape = 2, seed = 1))
  b <- suppressMessages(ageint_replicate(n = 12, reps = 2, shape = 2, seed = 2))
  expect_false(isTRUE(all.equal(a[[1]]@lk, b[[1]]@lk)))
  expect_length(suppressMessages(ageint_replicate(n = 12, reps = 2, shape = 2)), 2)
})

test_that("a NULL seed consumes the session RNG; a fixed seed does not", {
  set.seed(1); suppressMessages(ageint_replicate(n = 10, reps = 2, shape = 1))
  after_null <- runif(1)
  set.seed(1); ref <- runif(1)
  expect_false(isTRUE(all.equal(after_null, ref)))
})

test_that("with a fixed seed, a missing session RNG stays missing", {
  keep <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  if (keep) {
    old <- get(".Random.seed", envir = globalenv())
    on.exit(assign(".Random.seed", old, envir = globalenv()), add = TRUE)
    rm(".Random.seed", envir = globalenv())
  }
  suppressMessages(ageint_replicate(n = 10, reps = 2, shape = 1, seed = 1))
  expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
})

test_that("sample sizes keep their order and duplicates collapse into one group", {
  s <- suppressMessages(ageint_replicate(n = c(20, 10), reps = 2, shape = 1, seed = 1))
  expect_named(s, c("n=20", "n=10"))
  d <- suppressMessages(ageint_replicate(n = c(10, 10), reps = 2, shape = 1, seed = 1))
  expect_named(d, "n=10")
  expect_length(d[[1]], 4)
})

test_that("a size vector of length one returns a bare list, study = TRUE a bare study", {
  s <- suppressMessages(ageint_replicate(n = 10, reps = 3, shape = 1, seed = 1, study = TRUE))
  expect_true(S7::S7_inherits(s, ageint_study))
  expect_equal(nrow(s@residuals), 6)
})

test_that("study = TRUE equals ageint_study() of the runs", {
  runs <- suppressMessages(ageint_replicate(n = 15, reps = 3, shape = 2, seed = 4))
  s <- suppressMessages(ageint_replicate(n = 15, reps = 3, shape = 2, seed = 4, study = TRUE))
  expect_equal(s@performance, ageint_study(runs)@performance)
})

test_that("fit arguments are passed through to every run", {
  skip_if_not_installed("flexsurv")
  r <- suppressMessages(ageint_replicate(n = 15, reps = 2, shape = 1, rate = 1, seed = 1,
                                         distribution = "gompertz", nq = 3,
                                         bw_method = 2, km_method = 2))
  expect_true(all(vapply(r, function(f) f@distribution == "gompertz" && length(f@t) == 3, logical(1))))
  d <- suppressMessages(ageint_replicate(n = 15, reps = 2, shape = 1, seed = 1))
  b <- suppressMessages(ageint_replicate(n = 15, reps = 2, shape = 1, seed = 1, bw_value = 0.7))
  expect_equal(d[[1]]@lk, b[[1]]@lk)                 # same samples, same Lk
  expect_false(isTRUE(all.equal(d[[1]]@ln, b[[1]]@ln)))  # Ln uses bw_value
})

test_that("messages of the first run are shown, later runs are silent", {
  msgs <- character()
  withCallingHandlers(
    ageint_replicate(n = 10, reps = 3, shape = 1, seed = 1),
    message = function(m) { msgs <<- c(msgs, conditionMessage(m)); invokeRestart("muffleMessage") })
  expect_equal(sum(grepl("missing", msgs)), 1)
})

test_that("cores larger than the number of runs, or than the machine, is capped", {
  skip_on_os("windows"); skip_on_cran()
  r <- suppressMessages(ageint_replicate(n = 10, reps = 2, shape = 1, seed = 1, cores = 64))
  seq1 <- suppressMessages(ageint_replicate(n = 10, reps = 2, shape = 1, seed = 1))
  expect_equal(r[[2]]@lk, seq1[[2]]@lk)
})

# ---- internal helpers ----------------------------------------------------
test_that("run_jobs: empty input, sequential and parallel agree, errors are surfaced", {
  expect_equal(ageint:::run_jobs(list(), identity, 1, "parallel"), list())
  jobs <- as.list(1:4)
  expect_equal(ageint:::run_jobs(jobs, function(j) j^2, 1, "parallel"), lapply(jobs, function(j) j^2))
  skip_on_os("windows"); skip_on_cran()
  expect_equal(ageint:::run_jobs(jobs, function(j) j^2, 2, "parallel"), lapply(jobs, function(j) j^2))
  expect_error(suppressWarnings(ageint:::run_jobs(jobs, function(j) stop("boom"), 2, "parallel")),
               "parallel run failed: boom")
})

test_that("with_seed: NULL evaluates plainly; a seed restores the stream", {
  expect_equal(ageint:::with_seed(NULL, 5), 5)
  set.seed(2); ref <- .Random.seed
  a <- ageint:::with_seed(7, runif(1))
  expect_identical(.Random.seed, ref)
  expect_equal(a, ageint:::with_seed(7, runif(1)))
})

test_that("the future backend gives the same runs as the sequential one", {
  skip_if_not_installed("future.apply")
  a <- suppressMessages(ageint_replicate(n = 10, reps = 3, shape = 1, seed = 2))
  b <- suppressMessages(ageint_replicate(n = 10, reps = 3, shape = 1, seed = 2,
                                         backend = "future"))
  for (i in 1:3) expect_equal(a[[i]]@lk, b[[i]]@lk)
})
