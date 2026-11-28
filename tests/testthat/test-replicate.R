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
