test_that("rsQuantiles returns nq interior quantiles with probs", {
  q <- rsQuantiles(1:100, 4)
  expect_length(q, 4)
  expect_equal(attr(q, "probs"), c(0.2, 0.4, 0.6, 0.8))
  expect_s3_class(q, "rsQuantiles")
  expect_length(rsQuantiles(rexp(50)), 9)
  expect_error(rsQuantiles("a"))
  expect_error(rsQuantiles(1:10, 0))
})

test_that("rsCDF is the empirical CDF", {
  expect_equal(rsCDF(1, seq(0, 10, 1)), 2 / 11)
  expect_equal(rsCDF(c(1, 3), seq(0, 10, 1)), c(2, 4) / 11)
  expect_equal(rsCDF(c(-1, 100), 1:5), c(0, 1))
})

test_that("rsPDF matches hand computed Gaussian kernel values", {
  X <- c(1, 2, 4, 7)
  h <- 1.06 * sd(X) * 4^(-1 / 5)
  out <- rsPDF(3, X)
  expect_equal(out$bw, h)
  expect_equal(out$values, sum(dnorm((3 - X) / h)) / (4 * h))
})

test_that("rsPDF supports Silverman bandwidth and Epanechnikov kernel", {
  X <- c(1, 2, 4, 7, 8, 11)
  n <- length(X)
  h2 <- 0.9 * min(sd(X), IQR(X) / 1.34) * n^(-1 / 5)
  expect_equal(rsPDF(3, X, bw_method = 2)$bw, h2)
  u <- (3 - X) / h2
  expect_equal(rsPDF(3, X, bw_method = 2, km_method = 2)$values,
               sum((abs(u) <= 1) * 0.75 * (1 - u^2)) / (n * h2))
})

test_that("rsPDF integrates to about one and validates methods", {
  set.seed(1)
  X <- rexp(40)
  d <- integrate(function(t) rsPDF(t, X)$values, -10, 20)$value
  expect_equal(d, 1, tolerance = 1e-3)
  expect_error(rsPDF(0.2, X, bw_method = 3))
  expect_error(rsPDF(0.2, X, km_method = 3))
})

test_that("Lk recovers the Weibull intensity for a large sample", {
  skip_on_cran()
  x <- suppressMessages(rsCall(n = 300, shape = 2, seed = 11))
  t <- as.numeric(quantile(x, c(0.3, 0.5, 0.7)))
  Lk <- rsEmpericalKernal(t, as.numeric(x))
  expect_equal(as.numeric(Lk), c(2, 2, 2), tolerance = 0.5)
  expect_gt(attr(Lk, "bw"), 0)
})

test_that("estimators are vectorised and carry the bandwidth", {
  set.seed(2)
  X <- rexp(40)
  t <- c(0.2, 0.5, 1)
  expect_length(rsEmpericalKernal(t, X), 3)
  Ln <- rsEmpericalDensity(t, X, bw_value = 0.3)
  expect_length(Ln, 3)
  expect_equal(attr(Ln, "bw"), 0.3)
  expect_equal(attr(rsEmpericalDensity(t, X), "bw"), rsPDF(X[1], X)$bw)
})

test_that("estimators reject invalid samples and bandwidths", {
  expect_error(rsEmpericalKernal(1, c(1, NA, 3)), "missing")
  expect_error(rsEmpericalKernal(1, c(1, 2)), "at least 3")
  expect_error(rsEmpericalKernal(1, c(-1, 2, 3)), "non-negative")
  expect_error(rsEmpericalDensity(1, "a"))
  expect_error(rsEmpericalDensity(1, c(1, 2, 3), bw_value = -1), "positive")
})

test_that("the empirical estimator is NA (not an error) where undefined", {
  X <- c(1, 2, 3, 4)
  expect_true(is.na(rsEmpericalDensity(100, X, bw_value = 1)))
})

test_that("rsKDE returns Ln, Lk, Ai with metadata", {
  r <- suppressMessages(rsKDE(n = 40, shape = 2, scale = 2, bw_value = 1.5, seed = 7))
  expect_s3_class(r, "rsKDE")
  expect_named(r, c("Ln", "Lk", "Ai"))
  expect_length(r$Lk, 9)
  expect_equal(r$Ai, rep(2, 9))
  expect_equal(attr(r, "seed"), 7)
  expect_gt(attr(r, "bw"), 0)
  expect_length(attr(r, "points"), 9)
  expect_equal(attr(r, "distribution"), "weibull")
})

test_that("rsKDE is reproducible through the seed", {
  a <- suppressMessages(rsKDE(n = 30, shape = 2, seed = 3))
  b <- suppressMessages(rsKDE(n = 30, shape = 2, seed = 3))
  expect_equal(unclass(a), unclass(b), ignore_attr = TRUE)
})

test_that("rsKDE honours nq, bandwidth rule, kernel and distribution", {
  skip_if_not_installed("VGAM"); skip_if_not_installed("flexsurv")
  r <- suppressMessages(rsKDE(n = 30, shape = 1, scale = 1, nq = 4, bw_method = 2, km_method = 2, seed = 1))
  expect_length(r$Lk, 4)
  for (d in c("gompertz", "invlomax")) {
    r <- suppressMessages(rsKDE(n = 30, shape = 1, rate = 1, scale = 1, nq = 3,
                                distribution = d, seed = 1))
    expect_equal(attr(r, "distribution"), d)
  }
  r <- suppressMessages(rsKDE(n = 30, shape = 1, scale = 1, epsilon = 0.1, nq = 3,
                              distribution = "makeham", seed = 1))
  expect_length(r$Ai, 3)
})

test_that("rsKDE with nq = NULL uses every observation", {
  r <- suppressMessages(rsKDE(n = 15, shape = 2, nq = NULL, seed = 1))
  expect_length(r$Ln, 15)
})

test_that("rsKDE works on real data without a true function", {
  x <- c(5, 8, 12, 15, 21, 25, 33, 40, 52, 70)
  r <- suppressMessages(rsKDE(input = x, nq = 3))
  expect_true(all(is.na(r$Ai)))
  expect_length(r$Ai, 3)
  expect_true(is.na(attr(r, "distribution")))
  suppressMessages(expect_message(rsKDE(input = x, nq = 3), "Input variable"))
})

test_that("rsKDE validates arguments", {
  expect_error(rsKDE(n = 10, shape = 1, distribution = "nope"), "distribution")
  expect_error(rsKDE(n = 10, shape = 1, nq = 0), "nq")
  expect_error(suppressMessages(rsKDE(input = c(1, NA, 3))), "missing")
})

test_that("rsKDE warns when the bandwidth leaves nothing to estimate", {
  expect_message(
    rsKDE(input = c(1, 2, 3, 4, 5), nq = 2, bw_value = 1000), "CAUTION")
})

test_that("bearings data set is available and sensible", {
  expect_length(bearings, 23)
  expect_true(all(bearings > 0))
  expect_equal(sum(bearings), 1661.16)
  r <- suppressMessages(rsKDE(input = bearings, nq = NULL, bw_value = 21))
  expect_length(r$Lk, 23)
})
