# True ageing intensity L(t) = -t f(t) / (S(t) log S(t)), computed from a
# density f and a cdf F, independent of the closed forms inside ageint_simulate().
true_L <- function(f, F, t) {
  S <- 1 - F(t)
  -t * f(t) / (S * log(S))
}
tt <- c(0.3, 1, 2)
Ai_of <- function(...) suppressMessages(ageint_simulate(..., seed = 1))@ai

test_that("true L matches the numerical definition (weibull)", {
  expect_equal(Ai_of(n = 5, shape = 2, scale = 3)(tt),
               true_L(function(t) dweibull(t, 2, 3), function(t) pweibull(t, 2, 3), tt))
})

test_that("true L matches the numerical definition (gompertz)", {
  skip_if_not_installed("flexsurv")
  expect_equal(
    Ai_of(n = 5, shape = 1.5, rate = 0.5, distribution = "gompertz")(tt),
    true_L(function(t) flexsurv::dgompertz(t, 1.5, 0.5),
           function(t) flexsurv::pgompertz(t, 1.5, 0.5), tt))
})

test_that("true L matches the numerical definition (makeham)", {
  skip_if_not_installed("VGAM")
  expect_equal(
    Ai_of(n = 5, shape = 1.5, scale = 0.5, epsilon = 0.2,
          distribution = "makeham")(tt),
    true_L(function(t) VGAM::dmakeham(t, scale = 0.5, shape = 1.5, epsilon = 0.2),
           function(t) VGAM::pmakeham(t, scale = 0.5, shape = 1.5, epsilon = 0.2), tt))
})

test_that("true L is positive and matches the definition (invlomax)", {
  f <- function(t) 2 * 3 * t^-2 * (1 + 3 / t)^-3
  F <- function(t) (1 + 3 / t)^-2
  Ai <- Ai_of(n = 5, shape = 2, scale = 3, distribution = "invlomax")(tt)
  expect_true(all(Ai > 0))
  expect_equal(Ai, true_L(f, F, tt))
})

test_that("rinvlomax follows F(x) = (1 + scale/x)^(-shape)", {
  set.seed(10)
  x <- rinvlomax(20000, shape = 2, scale = 3)
  expect_true(all(x > 0))
  expect_equal(mean(x <= 3), (1 + 3 / 3)^-2, tolerance = 0.03)
  expect_error(rinvlomax(5, shape = -1))
})

test_that("ageint_simulate is reproducible and stores metadata", {
  a <- suppressMessages(ageint_simulate(n = 20, shape = 2, seed = 42))
  b <- suppressMessages(ageint_simulate(n = 20, shape = 2, seed = 42))
  expect_equal(as.numeric(a), as.numeric(b))
  expect_equal(a@seed, 42)
  expect_equal(a@distribution, "weibull")
  expect_true(S7_inherits(a, ageint_sample))
  expect_true(is.function(a@ai))
  expect_named(a@params, c("n", "shape"))
})

test_that("ageint_simulate draws and stores a seed when none is given", {
  a <- suppressMessages(ageint_simulate(n = 10, shape = 2))
  s <- a@seed
  expect_true(is.numeric(s))
  b <- suppressMessages(ageint_simulate(n = 10, shape = 2, seed = s))
  expect_equal(as.numeric(a), as.numeric(b))
})

test_that("ageint_simulate leaves the global RNG stream untouched", {
  set.seed(123); ref <- runif(3)
  set.seed(123)
  suppressMessages(ageint_simulate(n = 10, shape = 2, seed = 5))
  expect_equal(runif(3), ref)
})

test_that("ageint_simulate works for every distribution", {
  skip_if_not_installed("VGAM"); skip_if_not_installed("flexsurv")
  specs <- list(
    weibull = list(shape = 2, scale = 1),
    gompertz = list(shape = 1, rate = 0.5),
    makeham = list(shape = 1, scale = 1, epsilon = 0.1),
    invlomax = list(shape = 2, scale = 1))
  for (d in names(specs)) {
    x <- suppressMessages(do.call(ageint_simulate, c(list(n = 15, distribution = d, seed = 1), specs[[d]])))
    expect_length(x, 15)
    expect_true(all(is.finite(x@values)) && all(x@values >= 0), info = d)
    expect_true(all(is.finite(x@ai(1))), info = d)
  }
})

test_that("ageint_simulate validates input and reports ignored parameters", {
  expect_error(ageint_simulate(n = 5, shape = 1, distribution = "nope"), "distribution")
  expect_error(ageint_simulate(n = 5, distribution = c("weibull", "gompertz")))
  expect_error(ageint_simulate(foo = 1), "valid parameters")
  expect_message(ageint_simulate(n = 5, shape = 1, foo = 2), "not usable")
  suppressMessages(expect_message(ageint_simulate(n = 5, shape = 1), "missing"))
})

test_that("print.ageint_simulate summarises the draw", {
  x <- suppressMessages(ageint_simulate(n = 5, shape = 2, seed = 9))
  expect_output(print(x), "ageint_sample.*weibull")
  expect_output(print(x), "seed: 9")
  expect_false(print_visible(x))
})

test_that("ageint_sample behaves like a numeric vector where it matters", {
  x <- suppressMessages(ageint_simulate(n = 12, shape = 2, seed = 4))
  expect_length(x, 12)
  expect_equal(x[2:4], x@values[2:4])
  expect_true(is.numeric(x[1]))
  expect_equal(as.numeric(x), x@values)
  expect_match(format(x), "12 lifetimes")
  # estimators accept a sample directly
  expect_equal(ageint_cdf(1, x), ageint_cdf(1, x@values))
  expect_equal(ageint_pdf(1, x), ageint_pdf(1, x@values))
})

test_that("ageint_sample validates its properties", {
  ai <- function(t) t
  expect_error(ageint_sample(values = 1:3, params = c(a = 1), ai = ai,
                             seed = 1:2, distribution = "weibull"), "seed")
  expect_error(ageint_sample(values = 1:3, params = c(a = 1), ai = ai,
                             seed = 1, distribution = "nope"), "distribution")
  expect_error(ageint_sample(values = 1:3, params = 1, ai = ai,
                             seed = 1, distribution = "weibull"), "named")
  expect_error(ageint_sample(values = "a", params = c(a = 1), ai = ai,
                             seed = 1, distribution = "weibull"))
  expect_error(ageint_sample(values = 1:3, params = c(a = 1), ai = 1,
                             seed = 1, distribution = "weibull"))
})
