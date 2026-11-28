fit <- function() suppressMessages(rsKDE(n = 40, shape = 2, seed = 5))

test_that("print.rsKDE and as.data.frame.rsKDE work", {
  r <- fit()
  expect_output(print(r), "rsKDE")
  expect_false(print_visible(r))
  d <- as.data.frame(r)
  expect_named(d, c("t", "Ln", "Lk", "Ai"))
  expect_equal(nrow(d), 9)
})

test_that("plot.rsKDE draws for simulated and real data", {
  pdf(NULL); on.exit(dev.off())
  expect_silent(plot(fit()))
  expect_silent(plot(fit(), legend = FALSE, main = "x"))
  real <- suppressMessages(rsKDE(input = c(5, 8, 12, 15, 21, 25, 33, 40, 52, 70), nq = 3))
  expect_silent(plot(real))
})

test_that("rsExtract summarises a list of rsKDE results", {
  x <- suppressMessages(lapply(rep(40, 3), rsKDE, shape = 2, scale = 2, bw_value = 1.5))
  r <- rsExtract(x)
  expect_s3_class(r, "rsExtract")
  expect_equal(nrow(r$performance), 18)
  expect_named(r$performance, c("estimator", "position", "bias", "mse"))
  expect_equal(nrow(r$res), 6)
  expect_true(all(r$performance$mse >= 0, na.rm = TRUE))
})

test_that("rsExtract bias and MSE follow the documented definition", {
  x <- suppressMessages(lapply(c(1, 2, 3), function(s) rsKDE(n = 40, shape = 2, nq = 3, seed = s)))
  r <- rsExtract(x)
  res <- sapply(x, function(e) e$Ai - e$Lk)
  p <- r$performance[r$performance$estimator == "Lk", ]
  expect_equal(p$bias, rowMeans(res, na.rm = TRUE), ignore_attr = TRUE)
  expect_equal(p$mse, rowMeans(res^2, na.rm = TRUE), ignore_attr = TRUE)
})

test_that("rsExtract validates its input", {
  expect_error(rsExtract(list(1, 2)), "rsKDE")
  expect_error(rsExtract(1:3))
  a <- suppressMessages(rsKDE(n = 30, shape = 2, nq = 3, seed = 1))
  b <- suppressMessages(rsKDE(n = 30, shape = 2, nq = 4, seed = 1))
  expect_error(rsExtract(list(a, b)), "same number")
})

test_that("summary.rsExtract reports RE = MSE(Ln)/MSE(Lk) in position order", {
  x <- suppressMessages(lapply(1:3, function(s) rsKDE(n = 50, shape = 2, nq = 11, seed = s)))
  r <- rsExtract(x)
  s <- summary(r)
  expect_named(s, c("position", "emperical", "kernal", "RE"))
  expect_equal(s$position, paste0("P", 1:11))
  p <- r$performance
  re <- p$mse[p$estimator == "Ln"] / p$mse[p$estimator == "Lk"]
  expect_equal(as.numeric(s$RE), re, tolerance = 1e-2)
})

test_that("print and plot methods for rsExtract work", {
  x <- suppressMessages(lapply(1:3, function(s) rsKDE(n = 40, shape = 2, nq = 4, seed = s)))
  r <- rsExtract(x)
  expect_output(print(r), "estimator")
  expect_false(print_visible(r))
  pdf(NULL); on.exit(dev.off())
  expect_silent(plot(r))
})
