# Reference numbers recorded from the pre-S7 `rs*` API (see dev/golden-values.R).
# The refactored ageint_* functions must reproduce them.
gold <- readRDS(test_path("_fixtures", "golden.rds"))
tol <- 1e-12

test_that("ageint_fit reproduces the recorded estimates for every distribution", {
  skip_if_not_installed("VGAM"); skip_if_not_installed("flexsurv")
  for (d in names(gold$config)) {
    g <- gold$fit[[d]]
    r <- suppressMessages(do.call(
      ageint_fit, c(gold$config[[d]], list(distribution = d, seed = 11))))
    expect_equal(r@ln, g$Ln, tolerance = tol, info = d)
    expect_equal(r@lk, g$Lk, tolerance = tol, info = d)
    expect_equal(r@ai, g$Ai, tolerance = tol, info = d)
    expect_equal(r@bw, g$bw, tolerance = tol, info = d)
    expect_equal(r@t, g$points, tolerance = tol, info = d)
    expect_equal(r@params, g$params, tolerance = tol, info = d)
    expect_equal(r@seed, g$seed, info = d)
  }
})

test_that("ageint_study reproduces the recorded bias and MSE", {
  runs <- lapply(1:5, function(i)
    suppressMessages(ageint_fit(n = 40, shape = 1, scale = 2, seed = i)))
  s <- ageint_study(runs)
  expect_equal(s@performance, gold$extract$performance, tolerance = tol)
  expect_equal(s@residuals, gold$extract$res, tolerance = tol)
})

test_that("the building blocks reproduce the recorded values", {
  f <- gold$fixed
  expect_equal(ageint_pdf(f$t, f$x), gold$fixed$pdf1, tolerance = tol)
  expect_equal(ageint_pdf(f$t, f$x, bw_method = 2, km_method = 2), f$pdf2,
               tolerance = tol)
  expect_equal(ageint_cdf(f$t, f$x), f$cdf, tolerance = tol)
  q <- ageint_quantiles(f$x, 4)
  expect_equal(q@values, f$q, tolerance = tol)
  expect_equal(q@probs, f$q_probs, tolerance = tol)
  k <- ageint_kernel(f$t, f$x)
  expect_equal(as.numeric(k), f$kernel, tolerance = tol)
  expect_equal(attr(k, "bw"), f$kernel_bw, tolerance = tol)
  expect_equal(as.numeric(ageint_empirical(f$t, f$x, bw_value = 0.5)),
               f$empirical, tolerance = tol)
})

test_that("ageint_fit reproduces the recorded real-data estimates", {
  b <- gold$bearings
  r <- suppressMessages(ageint_fit(input = bearings))
  expect_equal(r@ln, b$Ln, tolerance = tol)
  expect_equal(r@lk, b$Lk, tolerance = tol)
  expect_equal(r@bw, b$bw, tolerance = tol)
  expect_equal(r@t, b$points, tolerance = tol)
})
