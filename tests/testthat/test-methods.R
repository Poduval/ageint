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

# ---- ageint_fit methods ---------------------------------------------------
test_that("print.ageint_fit honours digits, shows real-data fits without distribution", {
  r <- fit()
  expect_output(print(r, digits = 2), "bandwidth = ")
  real <- suppressMessages(ageint_fit(input = c(1, 2, 3, 5, 8, 13), nq = 2))
  out <- capture.output(print(real))
  expect_false(any(grepl("distribution:", out)))
  expect_false(print_visible(real))
})

test_that("as.data.frame.ageint_fit mirrors the slots and ignores row.names/optional", {
  r <- fit()
  d <- as.data.frame(r, row.names = "x", optional = TRUE)
  expect_equal(d$t, r@t); expect_equal(d$Ln, r@ln)
  expect_equal(d$Lk, r@lk); expect_equal(d$Ai, r@ai)
  expect_s3_class(d, "data.frame")
})

test_that("format.ageint_fit includes the bandwidth at the requested digits", {
  r <- fit()
  expect_match(format(r, digits = 2), as.character(signif(r@bw, 2)), fixed = TRUE)
  expect_type(format(r), "character")
  expect_length(format(r), 1)
})

test_that("plot.ageint_fit covers single point, all-NA, custom ylim, and returns x invisibly", {
  pdf(NULL); on.exit(dev.off())
  one <- suppressMessages(ageint_fit(n = 20, shape = 1, nq = 1, seed = 1))
  expect_silent(plot(one))
  expect_silent(plot(fit(), ylim = c(0, 5), xlab = "time"))
  all_na <- fit()
  all_na <- set_prop(set_prop(set_prop(all_na, "ln", rep(NA_real_, 9)),
                              "lk", rep(NA_real_, 9)), "ai", rep(NA_real_, 9))
  expect_silent(plot(all_na))
  v <- withVisible(plot(fit()))
  expect_false(v$visible)
  expect_true(S7::S7_inherits(v$value, ageint_fit))
})

test_that("plot.ageint_fit tolerates infinite estimates (nq = NULL)", {
  pdf(NULL); on.exit(dev.off())
  r <- suppressMessages(ageint_fit(n = 12, shape = 2, nq = NULL, seed = 1))
  expect_silent(plot(r))
})

# ---- ageint_study ---------------------------------------------------------
test_that("ageint_study works with a single run and keeps NaN where nothing is estimable", {
  r <- ageint_study(list(suppressMessages(ageint_fit(n = 20, shape = 1, nq = 2, seed = 1))))
  expect_equal(nrow(r@performance), 4)
  expect_equal(nrow(r@residuals), 2)
  expect_s3_class(summary(r), "data.frame")
})

test_that("ageint_study residuals hold true minus estimate, bandwidth and run index", {
  f <- lapply(1:3, function(s) suppressMessages(ageint_fit(n = 30, shape = 2, nq = 3, seed = s)))
  r <- ageint_study(f)
  res <- r@residuals
  expect_named(res, c("estimator", "sample", "bw", "P1", "P2", "P3"))
  expect_equal(res$sample, rep(1:3, 2))
  expect_equal(res$bw[1:3], vapply(f, function(e) e@bw, 1))
  ln1 <- res[res$estimator == "Ln" & res$sample == 2, c("P1", "P2", "P3")]
  expect_equal(as.numeric(ln1), f[[2]]@ai - f[[2]]@ln)
})

test_that("ageint_study drops NA estimates when averaging", {
  f <- suppressMessages(lapply(1:3, function(s) ageint_fit(n = 30, shape = 2, nq = 3, seed = s, bw_value = 0.2)))
  r <- ageint_study(f)
  p <- r@performance[r@performance$estimator == "Ln", ]
  expect_false(any(is.na(p$mse) & !is.nan(p$mse)))
})

test_that("ageint_study rejects empty, NULL, non-list, single-fit and real-data input", {
  expect_error(ageint_study(list()), "ageint_fit")
  expect_error(ageint_study(NULL), "ageint_fit")
  expect_error(ageint_study(fit()), "ageint_fit")
  expect_error(ageint_study("a"), "ageint_fit")
  real <- suppressMessages(ageint_fit(input = c(1, 2, 3, 5, 8, 13), nq = 2))
  expect_error(ageint_study(list(real)), "simulated")
  expect_error(ageint_study(list(fit(), real)), "simulated")
})

test_that("ageint_study accepts a named list and the order of runs does not change bias/MSE", {
  f <- lapply(1:3, function(s) suppressMessages(ageint_fit(n = 30, shape = 2, nq = 3, seed = s)))
  a <- ageint_study(f)
  b <- ageint_study(rev(f))
  expect_equal(a@performance, b@performance)
  expect_s3_class(ageint_study(setNames(f, c("a", "b", "c")))@performance, "data.frame")
})

test_that("ageint_study handles more than nine positions in order", {
  f <- lapply(1:2, function(s) suppressMessages(ageint_fit(n = 40, shape = 2, nq = 12, seed = s)))
  p <- ageint_study(f)@performance
  expect_equal(p$position[p$estimator == "Ln"], paste0("P", 1:12))
})

test_that("summary.ageint_study formats bias (MSE) and shows NaN RE when Ln is undefined", {
  f <- suppressMessages(lapply(1:2, function(s)
    ageint_fit(n = 20, shape = 1, nq = 2, seed = s, bw_value = 1000)))
  s <- summary(ageint_study(f))
  expect_match(s$kernel[1], "^-?[0-9.]+e[+-][0-9]+ \\(")
  expect_match(s$empirical[1], "NaN")
  expect_equal(s$RE[1], "NaN")
})

test_that("print.ageint_study passes ... and plot.ageint_study restores par and returns x", {
  f <- lapply(1:3, function(s) suppressMessages(ageint_fit(n = 30, shape = 2, nq = 3, seed = s)))
  r <- ageint_study(f)
  expect_output(print(r, digits = 2), "Ln")
  pdf(NULL); on.exit(dev.off())
  op <- par("mfrow")
  v <- withVisible(plot(r, main = "x"))
  expect_false(v$visible)
  expect_equal(par("mfrow"), op)
})

# ---- ageint_quantiles methods --------------------------------------------
test_that("ageint_quantiles methods: indexing, print digits, validation on assignment", {
  q <- ageint_quantiles(c(1.2345678, 2, 3, 4, 5.5), 3)
  expect_equal(q[-1], q@values[-1])
  expect_equal(q[c(TRUE, FALSE, TRUE)], q@values[c(1, 3)])
  expect_equal(q[], q@values)
  expect_output(print(q, digits = 2), "25%")
  expect_error(set_prop(q, "values", 1:2), "same length")
  expect_equal(as.double(q), q@values)
})

test_that("plot.ageint_fit widens a flat y range (all estimates identical)", {
  pdf(NULL); on.exit(dev.off())
  flat <- fit()
  for (nm in c("ln", "lk", "ai")) flat <- set_prop(flat, nm, rep(2, 9))
  expect_silent(plot(flat))
})
