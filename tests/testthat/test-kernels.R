test_that("ageint_quantiles returns nq interior quantiles with probs", {
  q <- ageint_quantiles(1:100, 4)
  expect_length(q, 4)
  expect_equal(q@probs, c(0.2, 0.4, 0.6, 0.8))
  expect_true(S7_inherits(q, ageint_quantiles))
  expect_length(ageint_quantiles(rexp(50)), 9)
  expect_error(ageint_quantiles("a"))
  expect_error(ageint_quantiles(1:10, 0))
})

test_that("ageint_cdf is the empirical CDF", {
  expect_equal(ageint_cdf(1, seq(0, 10, 1)), 2 / 11)
  expect_equal(ageint_cdf(c(1, 3), seq(0, 10, 1)), c(2, 4) / 11)
  expect_equal(ageint_cdf(c(-1, 100), 1:5), c(0, 1))
})

test_that("ageint_pdf matches hand computed Gaussian kernel values", {
  X <- c(1, 2, 4, 7)
  h <- 1.06 * sd(X) * 4^(-1 / 5)
  out <- ageint_pdf(3, X)
  expect_equal(out$bw, h)
  expect_equal(out$values, sum(dnorm((3 - X) / h)) / (4 * h))
})

test_that("ageint_pdf supports Silverman bandwidth and Epanechnikov kernel", {
  X <- c(1, 2, 4, 7, 8, 11)
  n <- length(X)
  h2 <- 0.9 * min(sd(X), IQR(X) / 1.34) * n^(-1 / 5)
  expect_equal(ageint_pdf(3, X, bw_method = 2)$bw, h2)
  u <- (3 - X) / h2
  expect_equal(ageint_pdf(3, X, bw_method = 2, km_method = 2)$values,
               sum((abs(u) <= 1) * 0.75 * (1 - u^2)) / (n * h2))
})

test_that("ageint_pdf integrates to about one and validates methods", {
  set.seed(1)
  X <- rexp(40)
  d <- integrate(function(t) ageint_pdf(t, X)$values, -10, 20)$value
  expect_equal(d, 1, tolerance = 1e-3)
  expect_error(ageint_pdf(0.2, X, bw_method = 3))
  expect_error(ageint_pdf(0.2, X, km_method = 3))
})

test_that("Lk recovers the Weibull intensity for a large sample", {
  skip_on_cran()
  x <- suppressMessages(ageint_simulate(n = 300, shape = 2, seed = 11))
  t <- as.numeric(quantile(x@values, c(0.3, 0.5, 0.7)))
  Lk <- ageint_kernel(t, x)
  expect_equal(as.numeric(Lk), c(2, 2, 2), tolerance = 0.5)
  expect_gt(attr(Lk, "bw"), 0)
})

test_that("estimators are vectorised and carry the bandwidth", {
  set.seed(2)
  X <- rexp(40)
  t <- c(0.2, 0.5, 1)
  expect_length(ageint_kernel(t, X), 3)
  Ln <- ageint_empirical(t, X, bw_value = 0.3)
  expect_length(Ln, 3)
  expect_equal(attr(Ln, "bw"), 0.3)
  expect_equal(attr(ageint_empirical(t, X), "bw"), ageint_pdf(X[1], X)$bw)
})

test_that("estimators reject invalid samples and bandwidths", {
  expect_error(ageint_kernel(1, c(1, NA, 3)), "missing")
  expect_error(ageint_kernel(1, c(1, 2)), "at least 3")
  expect_error(ageint_kernel(1, c(-1, 2, 3)), "non-negative")
  expect_error(ageint_empirical(1, "a"))
  expect_error(ageint_empirical(1, c(1, 2, 3), bw_value = -1), "positive")
})

test_that("the empirical estimator is NA (not an error) where undefined", {
  X <- c(1, 2, 3, 4)
  expect_true(is.na(ageint_empirical(100, X, bw_value = 1)))
})

test_that("ageint_fit returns Ln, Lk, Ai with metadata", {
  r <- suppressMessages(ageint_fit(n = 40, shape = 2, scale = 2, bw_value = 1.5, seed = 7))
  expect_true(S7_inherits(r, ageint_fit))
  expect_length(r@lk, 9)
  expect_equal(r@ai, rep(2, 9))
  expect_equal(r@seed, 7)
  expect_gt(r@bw, 0)
  expect_length(r@t, 9)
  expect_equal(r@distribution, "weibull")
})

test_that("ageint_fit is reproducible through the seed", {
  a <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 3))
  b <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 3))
  expect_equal(a, b)
})

test_that("ageint_fit honours nq, bandwidth rule, kernel and distribution", {
  skip_if_not_installed("VGAM"); skip_if_not_installed("flexsurv")
  r <- suppressMessages(ageint_fit(n = 30, shape = 1, scale = 1, nq = 4, bw_method = 2, km_method = 2, seed = 1))
  expect_length(r@lk, 4)
  for (d in c("gompertz", "invlomax")) {
    r <- suppressMessages(ageint_fit(n = 30, shape = 1, rate = 1, scale = 1, nq = 3,
                                distribution = d, seed = 1))
    expect_equal(r@distribution, d)
  }
  r <- suppressMessages(ageint_fit(n = 30, shape = 1, scale = 1, epsilon = 0.1, nq = 3,
                              distribution = "makeham", seed = 1))
  expect_length(r@ai, 3)
})

test_that("ageint_fit with nq = NULL uses every observation", {
  r <- suppressMessages(ageint_fit(n = 15, shape = 2, nq = NULL, seed = 1))
  expect_length(r@ln, 15)
})

test_that("ageint_fit works on real data without a true function", {
  x <- c(5, 8, 12, 15, 21, 25, 33, 40, 52, 70)
  r <- suppressMessages(ageint_fit(input = x, nq = 3))
  expect_true(all(is.na(r@ai)))
  expect_length(r@ai, 3)
  expect_true(is.na(r@distribution))
  expect_equal(length(r@params), 0)
  suppressMessages(expect_message(ageint_fit(input = x, nq = 3), "Input variable"))
})

test_that("ageint_fit validates arguments", {
  expect_error(ageint_fit(n = 10, shape = 1, distribution = "nope"), "distribution")
  expect_error(ageint_fit(n = 10, shape = 1, nq = 0), "nq")
  expect_error(suppressMessages(ageint_fit(input = c(1, NA, 3))), "missing")
})

test_that("ageint_fit warns when the bandwidth leaves nothing to estimate", {
  expect_message(
    ageint_fit(input = c(1, 2, 3, 4, 5), nq = 2, bw_value = 1000), "CAUTION")
})

test_that("bearings data set is available and sensible", {
  expect_length(bearings, 23)
  expect_true(all(bearings > 0))
  expect_equal(sum(bearings), 1661.16)
  r <- suppressMessages(ageint_fit(input = bearings, nq = NULL, bw_value = 21))
  expect_length(r@lk, 23)
})

test_that("ageint_pdf and ageint_cdf are vectorised and handle edge cases", {
  x <- c(0.4, 0.9, 1.3, 2.2, 3.1, 0.7)
  one <- vapply(c(0.5, 1, 2), function(t) ageint_pdf(t, x)$values, numeric(1))
  expect_equal(ageint_pdf(c(0.5, 1, 2), x)$values, one)
  expect_equal(ageint_pdf(numeric(0), x)$values, numeric(0))
  expect_equal(ageint_cdf(c(0, 1, 5), x), c(0, 3, 6) / 6)
  expect_equal(ageint_cdf(numeric(0), x), numeric(0))
})

# ---- ageint_cdf -----------------------------------------------------------
test_that("ageint_cdf handles ties, unsorted data, NA and infinite values", {
  expect_equal(ageint_cdf(2, c(2, 2, 2, 3)), 0.75)
  expect_equal(ageint_cdf(2, c(3, 2, 1)), 2 / 3)          # unsorted sample
  expect_equal(ageint_cdf(c(1, 2), c(1, 2, 3, Inf)), c(0.25, 0.5))
  expect_equal(ageint_cdf(1:2, c(1, NA)), c(NA_real_, NA_real_))
  expect_true(is.na(ageint_cdf(NA_real_, 1:3)))
  expect_equal(ageint_cdf(3, 3), 1)                        # single observation
})

test_that("ageint_cdf is non-decreasing, in [0, 1] and right-continuous at jumps", {
  set.seed(1)
  x <- rexp(30)
  t <- sort(runif(50, -1, 6))
  F <- ageint_cdf(t, x)
  expect_true(all(diff(F) >= 0))
  expect_true(all(F >= 0 & F <= 1))
  expect_equal(ageint_cdf(max(x), x), 1)
  expect_equal(ageint_cdf(min(x), x), 1 / 30)
})

# ---- ageint_pdf -----------------------------------------------------------
test_that("ageint_pdf rejects non-scalar or unknown method codes", {
  X <- c(1, 2, 4, 7, 8, 11)
  expect_error(ageint_pdf(1, X, bw_method = c(1, 2)))
  expect_error(ageint_pdf(1, X, km_method = c(1, 2)))
  expect_error(ageint_pdf(1, X, bw_method = 1.5))
  expect_error(ageint_pdf(1, X, bw_method = 0))
  expect_error(ageint_pdf(1, X, km_method = NA))
})

test_that("ageint_pdf is non-negative, symmetric for symmetric data, and NA-propagating in t", {
  X <- c(-2, -1, 0, 1, 2)
  d <- ageint_pdf(c(-1.5, 1.5), X)$values
  expect_equal(d[1], d[2])
  expect_true(all(ageint_pdf(seq(-10, 10, 0.5), X)$values >= 0))
  expect_true(is.na(ageint_pdf(NA_real_, X)$values))
})

test_that("Epanechnikov kernel has bounded support", {
  X <- c(1, 2, 3, 4)
  h <- ageint_pdf(1, X, km_method = 2)$bw
  expect_equal(ageint_pdf(100, X, km_method = 2)$values, 0)
  expect_gt(ageint_pdf(2.5, X, km_method = 2)$values, 0)
  expect_equal(ageint_pdf(1 + h + 1e-9 - 10, X, km_method = 2)$values, 0)
})

test_that("ageint_pdf bandwidth: both rules, scaling and degenerate samples", {
  set.seed(4)
  X <- rexp(50)
  expect_equal(ageint_pdf(1, 10 * X)$bw, 10 * ageint_pdf(1, X)$bw)
  expect_lte(ageint_pdf(1, X, bw_method = 2)$bw, ageint_pdf(1, X, bw_method = 1)$bw * 0.9 / 1.06 + 1e-12)
  expect_equal(ageint_pdf(1, c(2, 2, 2))$bw, 0)            # degenerate, documented only via kernel checks
})

test_that("ageint_pdf blocked evaluation matches the unblocked result", {
  set.seed(5)
  X <- rexp(20)
  t <- seq(0, 3, length.out = 120)
  one <- vapply(t, function(u) ageint_pdf(u, X)$values, numeric(1))
  expect_equal(ageint_pdf(t, X)$values, one)
})

# ---- ageint_empirical -----------------------------------------------------
test_that("ageint_empirical returns numeric(0) for empty t and NA (silently) for NA t", {
  X <- c(1, 2, 4, 7, 8, 11)
  e <- expect_silent(ageint_empirical(numeric(0), X))
  expect_type(e, "double")
  expect_length(e, 0)
  expect_gt(attr(e, "bw"), 0)
  r <- expect_silent(ageint_empirical(c(2, NA, 3), X, bw_value = 1))
  expect_true(is.na(r[2]))
  expect_length(r, 3)
})

test_that("ageint_empirical returns NA for t outside the usable range", {
  X <- c(1, 2, 4, 7, 8, 11)
  expect_true(is.na(ageint_empirical(0, X)))
  expect_true(is.na(ageint_empirical(-1, X)))
  expect_true(is.na(ageint_empirical(1e6, X, bw_value = 1)))
})

test_that("ageint_empirical validates bw_value and bw_method", {
  X <- c(1, 2, 4, 7, 8, 11)
  for (bad in list("a", Inf, NA_real_, c(1, 2), 0, -1, NULL + 0))
    if (!length(bad)) next else
      expect_error(ageint_empirical(1, X, bw_value = bad), "positive", info = deparse(bad))
  expect_error(ageint_empirical(1, X, bw_method = 5))
})

test_that("ageint_empirical matches a hand computation", {
  X <- c(1, 2, 4, 7, 8, 11)
  h <- 2; t <- 3; n <- 6
  # interval starts 0, 2, 4, ...: t = 3 -> start 2; t + h = 5 -> start 4
  N1 <- sum(X >= 2); N2 <- sum(X >= 4)
  expect_equal(as.numeric(ageint_empirical(t, X, bw_value = h)),
               -t * (N1 - N2) / (N1 * h * log(N1 / n)))
})

test_that("ageint_empirical bw_method 2 uses the Silverman bandwidth and accepts a sample", {
  X <- c(1, 2, 4, 7, 8, 11)
  expect_equal(attr(ageint_empirical(3, X, bw_method = 2), "bw"),
               ageint_pdf(X[1], X, bw_method = 2)$bw)
  s <- suppressMessages(ageint_simulate(n = 20, shape = 2, seed = 1))
  expect_equal(ageint_empirical(0.5, s), ageint_empirical(0.5, s@values))
})

test_that("ageint_empirical does not depend on the order of the sample", {
  set.seed(8)
  X <- rexp(30)
  expect_equal(ageint_empirical(c(0.3, 1), X, bw_value = 0.4),
               ageint_empirical(c(0.3, 1), rev(X), bw_value = 0.4))
})

# ---- ageint_kernel --------------------------------------------------------
test_that("ageint_kernel validates samples and method codes", {
  X <- c(1, 2, 4, 7, 8, 11)
  expect_error(ageint_kernel(2, X, bw_method = 3))
  expect_error(ageint_kernel(2, X, km_method = 3))
  expect_error(ageint_kernel(2, X, bw_method = c(1, 2)))
  expect_error(ageint_kernel(2, c(1, 2, Inf)), "infinite")
  expect_error(ageint_kernel(2, "a"), "numeric")
  expect_error(ageint_kernel(2, numeric(0)), "at least 3")
  expect_error(ageint_kernel(2, NULL))
})

test_that("ageint_kernel edge cases for t", {
  X <- c(1, 2, 4, 7, 8, 11)
  e <- ageint_kernel(numeric(0), X)
  expect_length(e, 0)
  expect_gt(attr(e, "bw"), 0)
  expect_true(is.nan(as.numeric(ageint_kernel(0, X))))      # t = 0 is outside t > 0
  expect_error(ageint_kernel(NA_real_, X))
  # t order does not matter
  expect_equal(as.numeric(ageint_kernel(c(5, 2), X)),
               rev(as.numeric(ageint_kernel(c(2, 5), X))))
})

test_that("ageint_kernel: estimate is finite and positive inside the data range", {
  set.seed(6)
  X <- rweibull(40, 2, 1)
  L <- ageint_kernel(quantile(X, c(.1, .5, .9)), X)
  expect_true(all(is.finite(L) & L > 0))
})

test_that("ageint_kernel supports both bandwidth rules and kernels and accepts a sample", {
  s <- suppressMessages(ageint_simulate(n = 30, shape = 2, seed = 2))
  t <- c(0.4, 0.8)
  for (b in 1:2) for (k in 1:2) {
    r <- ageint_kernel(t, s, b, k)
    expect_true(all(is.finite(r)), info = paste(b, k))
    expect_equal(attr(r, "bw"), ageint_pdf(t[1], s, b, k)$bw)
  }
  expect_equal(ageint_kernel(t, s), ageint_kernel(t, s@values))
})

test_that("ageint_kernel is invariant to the order of the sample", {
  set.seed(9)
  X <- rexp(25)
  expect_equal(ageint_kernel(c(.3, 1), X), ageint_kernel(c(.3, 1), rev(X)))
})

test_that("ageint_kernel is scale-equivariant: L(c t; c X) = L(t; X)", {
  set.seed(10)
  X <- rexp(30)
  t <- c(0.3, 0.9)
  expect_equal(as.numeric(ageint_kernel(5 * t, 5 * X)),
               as.numeric(ageint_kernel(t, X)), tolerance = 1e-4)
})

# ---- ageint_quantiles -----------------------------------------------------
test_that("ageint_quantiles edge cases: nq = 1, large nq, sample input, ties", {
  expect_equal(ageint_quantiles(1:10, 1)@values, 5.5)
  expect_equal(ageint_quantiles(1:10, 1)@probs, 0.5)
  q <- ageint_quantiles(1:3, 20)
  expect_length(q, 20)
  expect_true(all(diff(q@values) >= 0))
  s <- suppressMessages(ageint_simulate(n = 10, shape = 2, seed = 1))
  expect_equal(ageint_quantiles(s, 3)@values, ageint_quantiles(s@values, 3)@values)
  expect_equal(ageint_quantiles(rep(2, 6), 3)@values, rep(2, 3))
})

test_that("ageint_quantiles rejects invalid nq and non-numeric / missing data", {
  expect_error(ageint_quantiles(1:10, NA))
  expect_error(ageint_quantiles(1:10, c(1, 2)))
  expect_error(ageint_quantiles(1:10, -2))
  expect_error(ageint_quantiles(1:10, 2.5))
  expect_error(ageint_quantiles(1:10, "3"))
  expect_error(ageint_quantiles(c(1, NA, 3), 2))
  expect_error(ageint_quantiles(NULL))
})

test_that("ageint_quantiles values lie within the data range and are increasing", {
  set.seed(2)
  x <- rnorm(40)
  q <- ageint_quantiles(x, 9)
  expect_true(all(q@values > min(x) & q@values < max(x)))
  expect_false(is.unsorted(q@values))
  expect_equal(q@probs, seq(0.1, 0.9, 0.1))
})

# ---- ageint_fit -----------------------------------------------------------
test_that("ageint_fit rejects every malformed nq / method / bandwidth argument", {
  f <- function(...) suppressMessages(ageint_fit(n = 20, shape = 1, seed = 1, ...))
  for (bad in list(NA_real_, "a", c(1, 2), 0, -3, 2.5))
    expect_error(f(nq = bad), "nq", info = deparse(bad))
  expect_error(f(bw_method = 3))
  expect_error(f(km_method = 3))
  expect_error(f(bw_value = 0), "positive")
  expect_error(f(bw_value = -1), "positive")
  expect_error(f(bw_value = "a"), "positive")
})

test_that("ageint_fit rejects invalid real-data input", {
  for (bad in list(c(1, 2), c("a", "b", "c"), c(-1, 2, 3), c(1, 2, Inf),
                   c(1, NA, 3), numeric(0)))
    expect_error(suppressMessages(ageint_fit(input = bad)), info = deparse(bad))
})

test_that("ageint_fit without any distribution parameters fails clearly", {
  expect_error(ageint_fit(), "valid parameters")
  expect_error(suppressMessages(ageint_fit(n = 1, shape = 1)), "at least 3")
  expect_error(ageint_fit(n = 10, shape = 1, distribution = "nope"), "distribution")
})

test_that("ageint_fit with input ignores simulation arguments", {
  x <- c(1, 2, 3, 5, 8, 13)
  r <- suppressMessages(ageint_fit(input = x, n = 99, shape = 9, nq = 2))
  expect_true(is.na(r@distribution))
  expect_true(is.na(r@seed))
  expect_length(r@params, 0)
})

test_that("ageint_fit: bw_value only affects the empirical estimator", {
  a <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1, bw_value = 0.5))
  b <- suppressMessages(ageint_fit(n = 30, shape = 2, seed = 1))
  expect_equal(a@lk, b@lk)
  expect_equal(a@bw, b@bw)
  expect_false(isTRUE(all.equal(a@ln, b@ln)))
})

test_that("ageint_fit: evaluation points are sample quantiles and increasing", {
  r <- suppressMessages(ageint_fit(n = 40, shape = 2, seed = 1, nq = 5))
  x <- suppressMessages(ageint_simulate(n = 40, shape = 2, seed = 1))
  expect_equal(r@t, ageint_quantiles(x, 5)@values)
  expect_equal(r@nq, 5)
  expect_false(is.unsorted(r@t))
})

test_that("ageint_fit nq = NULL stores NULL and is Inf for Lk at the sample maximum", {
  r <- suppressMessages(ageint_fit(n = 12, shape = 2, nq = NULL, seed = 1))
  expect_null(r@nq)
  expect_identical(r@lk[which.max(r@t)], Inf)   # hazard is infinite at max(X)
  expect_true(all(is.finite(r@lk[-which.max(r@t)])))
})

test_that("ageint_fit nq larger than n and the smallest legal sample work", {
  r <- suppressMessages(ageint_fit(n = 5, shape = 1, nq = 20, seed = 1))
  expect_length(r@t, 20)
  r3 <- suppressMessages(ageint_fit(n = 3, shape = 1, nq = 2, seed = 1))
  expect_length(r3@t, 2)
})

test_that("ageint_fit works with ties and rejects constant samples cleanly", {
  r <- suppressMessages(ageint_fit(input = c(1, 1, 1, 2, 2, 3), nq = 2))
  expect_length(r@lk, 2)
  expect_error(suppressMessages(ageint_fit(input = c(2, 2, 2, 2), nq = 2)))
})

test_that("ageint_fit accepts zero lifetimes", {
  r <- suppressMessages(ageint_fit(input = c(0, 1, 2, 3, 5, 8), nq = 2))
  expect_length(r@lk, 2)
})

test_that("ageint_fit is scale-equivariant for real data", {
  x <- c(1, 2, 3, 5, 8, 13, 21)
  a <- suppressMessages(ageint_fit(input = x, nq = 3))
  b <- suppressMessages(ageint_fit(input = 10 * x, nq = 3))
  expect_equal(a@lk, b@lk, tolerance = 1e-4)
  expect_equal(10 * a@bw, b@bw)
})

test_that("ageint_fit seed/params/distribution round trip for every distribution", {
  skip_if_not_installed("VGAM"); skip_if_not_installed("flexsurv")
  specs <- list(weibull = list(shape = 2), gompertz = list(shape = 1, rate = 1),
                makeham = list(shape = 1, scale = 1, epsilon = .1),
                invlomax = list(shape = 2, scale = 1))
  for (d in names(specs)) {
    r <- suppressMessages(do.call(ageint_fit,
          c(list(n = 25, distribution = d, nq = 3, seed = 4), specs[[d]])))
    expect_equal(r@distribution, d)
    expect_equal(r@seed, 4)
    expect_equal(unname(r@params["n"]), 25)
    expect_length(r@ai, 3)
    expect_true(all(is.finite(r@ai)), info = d)
  }
})

test_that("ageint_fit validates its properties on assignment", {
  r <- suppressMessages(ageint_fit(n = 20, shape = 2, nq = 3, seed = 1))
  expect_error(set_prop(r, "bw", c(1, 2)), "bw")
  expect_error(set_prop(r, "bw", NA_real_), "bw")
  expect_error(set_prop(r, "bw", 0), "bw")
  expect_error(set_prop(r, "seed", c(1, 2)), "seed")
  expect_error(set_prop(r, "ln", 1), "same length")
  expect_error(set_prop(r, "t", 1:2), "same length")
  expect_error(set_prop(r, "nq", "a"))
  expect_equal(set_prop(r, "distribution", NA_character_)@distribution, NA_character_)
})
