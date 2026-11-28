set_prop <- function(x, name, value) {
  S7::prop(x, name) <- value
  x
}

fit <- function() suppressMessages(ageint_fit(n = 40, shape = 2, seed = 5))

test_that("print and as.data.frame work for ageint_fit", {
  r <- fit()
  expect_output(print(r), "ageint_fit")
  expect_false(print_visible(r))
  d <- as.data.frame(r)
  expect_named(d, c("t", "Ln", "Lk", "Ai"))
  expect_equal(nrow(d), 9)
})

test_that("plot draws for ageint_fit for simulated and real data", {
  pdf(NULL); on.exit(dev.off())
  expect_silent(plot(fit()))
  expect_silent(plot(fit(), legend = FALSE, main = "x"))
  real <- suppressMessages(ageint_fit(input = c(5, 8, 12, 15, 21, 25, 33, 40, 52, 70), nq = 3))
  expect_silent(plot(real))
})

test_that("ageint_study summarises a list of ageint_fit results", {
  x <- suppressMessages(lapply(rep(40, 3), ageint_fit, shape = 2, scale = 2, bw_value = 1.5))
  r <- ageint_study(x)
  expect_true(S7_inherits(r, ageint_study))
  expect_equal(nrow(r@performance), 18)
  expect_named(r@performance, c("estimator", "position", "bias", "mse"))
  expect_equal(nrow(r@residuals), 6)
  expect_true(all(r@performance$mse >= 0, na.rm = TRUE))
})

test_that("ageint_study bias and MSE follow the documented definition", {
  x <- suppressMessages(lapply(c(1, 2, 3), function(s) ageint_fit(n = 40, shape = 2, nq = 3, seed = s)))
  r <- ageint_study(x)
  res <- sapply(x, function(e) e@ai - e@lk)
  p <- r@performance[r@performance$estimator == "Lk", ]
  expect_equal(p$bias, rowMeans(res, na.rm = TRUE), ignore_attr = TRUE)
  expect_equal(p$mse, rowMeans(res^2, na.rm = TRUE), ignore_attr = TRUE)
})

test_that("ageint_study validates its input", {
  expect_error(ageint_study(list(1, 2)), "ageint_fit")
  expect_error(ageint_study(1:3))
  a <- suppressMessages(ageint_fit(n = 30, shape = 2, nq = 3, seed = 1))
  b <- suppressMessages(ageint_fit(n = 30, shape = 2, nq = 4, seed = 1))
  expect_error(ageint_study(list(a, b)), "same number")
})

test_that("summary.ageint_study reports RE = MSE(Ln)/MSE(Lk) in position order", {
  x <- suppressMessages(lapply(1:3, function(s) ageint_fit(n = 50, shape = 2, nq = 11, seed = s)))
  r <- ageint_study(x)
  s <- summary(r)
  expect_named(s, c("position", "empirical", "kernel", "RE"))
  expect_equal(s$position, paste0("P", 1:11))
  p <- r@performance
  re <- p$mse[p$estimator == "Ln"] / p$mse[p$estimator == "Lk"]
  expect_equal(as.numeric(s$RE), re, tolerance = 1e-2)
})

test_that("print and plot methods for ageint_study work", {
  x <- suppressMessages(lapply(1:3, function(s) ageint_fit(n = 40, shape = 2, nq = 4, seed = s)))
  r <- ageint_study(x)
  expect_output(print(r), "estimator")
  expect_false(print_visible(r))
  pdf(NULL); on.exit(dev.off())
  expect_silent(plot(r))
})

test_that("ageint_fit validates its properties", {
  r <- fit()
  expect_error(set_prop(r, "bw", -1), "bw")
  expect_error(set_prop(r, "lk", 1:3), "same length")
  expect_error(ageint_fit(n = 20, shape = 1, nq = 0), "nq")
  expect_error(set_prop(r, "ai", "a"))
  expect_error(set_prop(r, "distribution", "nope"), "distribution")
})

test_that("ageint_study validates its properties", {
  x <- suppressMessages(lapply(1:2, function(s) ageint_fit(n = 30, shape = 2, nq = 3, seed = s)))
  r <- ageint_study(x)
  expect_error(set_prop(r, "performance", data.frame(a = 1)), "performance")
  expect_error(ageint_study(list(x[[1]], 1)), "ageint_fit")
})

test_that("ageint_quantiles behaves like a numeric vector", {
  q <- ageint_quantiles(1:100, 4)
  expect_equal(as.numeric(q), q@values)
  expect_equal(q[2], q@values[2])
  expect_output(print(q), "40%")
  expect_false(print_visible(q))
  expect_match(format(q), "4 quantiles")
  expect_error(set_prop(q, "probs", 1), "same length")
})

test_that("format.ageint_fit and print are consistent", {
  r <- fit()
  expect_match(format(r), "bandwidth")
  expect_output(print(r), "distribution: weibull, seed: 5")
})
