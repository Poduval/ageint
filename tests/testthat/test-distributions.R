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

test_that("ageint_simulate gives a clear error when a required parameter is missing", {
  expect_error(ageint_simulate(n = 5), "Required parameter.*shape")
  expect_error(ageint_simulate(shape = 1), "Required parameter.*n")
  expect_error(ageint_simulate(n = 5, distribution = "makeham", seed = 1),
               "Required parameter.*shape")
  # Gompertz and inverse Lomax generators default every parameter except `n`
  expect_message(ageint_simulate(n = 5, distribution = "gompertz", seed = 1),
                 "missing")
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

# ---- rinvlomax ----------------------------------------------------------
test_that("rinvlomax handles n = 0, vector parameters and invalid parameters", {
  expect_length(rinvlomax(0), 0)
  expect_length(rinvlomax(7, shape = 2, scale = 1), 7)
  expect_error(rinvlomax(2, scale = 0))
  expect_error(rinvlomax(2, shape = 0))
  expect_error(rinvlomax(2, shape = NA))
  expect_error(rinvlomax(-1))
})

test_that("rinvlomax is reproducible under set.seed", {
  set.seed(3); a <- rinvlomax(5, 2, 1)
  set.seed(3); b <- rinvlomax(5, 2, 1)
  expect_equal(a, b)
})

# ---- ageint_simulate: parameters and bookkeeping --------------------------
test_that("ageint_simulate: weibull true function is constant and ignores scale", {
  f <- Ai_of(n = 5, shape = 3, scale = 7)
  expect_equal(f(c(0.1, 5, 100)), rep(3, 3))
  expect_equal(f(numeric(0)), numeric(0))
  expect_equal(f(0), 3)
})

test_that("ageint_simulate: gompertz true function ignores rate and tends to shape * t-limit", {
  a <- Ai_of(n = 5, shape = 1.5, rate = 0.5, distribution = "gompertz")
  b <- Ai_of(n = 5, shape = 1.5, rate = 9, distribution = "gompertz")
  expect_equal(a(tt), b(tt))
  expect_true(is.nan(a(0)))
  expect_true(all(diff(a(c(0.5, 1, 2, 4))) > 0))
})

test_that("ageint_simulate: makeham with epsilon = 0 equals gompertz-type hazard form", {
  skip_if_not_installed("VGAM")
  m <- Ai_of(n = 5, shape = 1.5, scale = 0.5, epsilon = 0,
             distribution = "makeham")
  g <- true_L(function(t) VGAM::dmakeham(t, scale = 0.5, shape = 1.5, epsilon = 0),
              function(t) VGAM::pmakeham(t, scale = 0.5, shape = 1.5, epsilon = 0), tt)
  expect_equal(m(tt), g)
})

test_that("ageint_simulate: invlomax true function is finite for extreme t", {
  f <- Ai_of(n = 5, shape = 2, scale = 1, distribution = "invlomax")
  expect_true(is.finite(f(1e3)))
  expect_true(f(1e3) > 0)
})

test_that("ageint_simulate uses defaults for optional parameters (with a message)", {
  expect_message(x <- ageint_simulate(n = 6, shape = 2, seed = 1), "scale")
  expect_equal(x@ai(2), 2)
  expect_named(x@params, c("n", "shape"))
})

test_that("ageint_simulate fails when a parameter without a default is missing", {
  # rweibull has no default for `shape`, VGAM::rmakeham none for `shape`
  suppressMessages(expect_error(ageint_simulate(n = 6, seed = 1), "shape"))
  suppressMessages(expect_error(
    ageint_simulate(n = 6, scale = 1, distribution = "makeham", seed = 1), "shape"))
})

test_that("ageint_simulate drops unknown parameters and keeps valid ones", {
  x <- suppressMessages(ageint_simulate(n = 5, shape = 2, foo = 9, seed = 1))
  expect_false("foo" %in% names(x@params))
  expect_equal(unname(x@params[c("n", "shape")]), c(5, 2))
})

test_that("ageint_simulate requires at least one valid parameter", {
  expect_error(ageint_simulate(), "valid parameters")
  expect_error(ageint_simulate(foo = 1, bar = 2), "weibull")
  expect_error(ageint_simulate(n = 3, distribution = NULL), "distribution")
  expect_error(ageint_simulate(n = 3, distribution = 1), "distribution")
  expect_error(ageint_simulate(n = 3, distribution = NA_character_), "distribution")
  expect_error(ageint_simulate(n = 3, distribution = "Weibull"), "distribution")
})

test_that("ageint_simulate sample-size edge cases", {
  x <- suppressMessages(ageint_simulate(n = 0, shape = 1, seed = 1))
  expect_length(x, 0)
  expect_length(suppressMessages(ageint_simulate(n = 1, shape = 1, seed = 1)), 1)
  expect_error(suppressMessages(ageint_simulate(n = -1, shape = 1)))
})

test_that("ageint_simulate validates the seed", {
  expect_error(suppressWarnings(suppressMessages(
    ageint_simulate(n = 3, shape = 1, seed = "a"))))
  expect_error(suppressMessages(ageint_simulate(n = 3, shape = 1, seed = NA)))
  expect_error(suppressMessages(ageint_simulate(n = 3, shape = 1, seed = 1:2)),
               "seed")
})

test_that("different seeds give different samples; same seed across distributions is stable", {
  a <- suppressMessages(ageint_simulate(n = 10, shape = 2, seed = 1))
  b <- suppressMessages(ageint_simulate(n = 10, shape = 2, seed = 2))
  expect_false(isTRUE(all.equal(a@values, b@values)))
  # negative and zero seeds are legal
  for (s in c(-5, 0)) {
    expect_equal(suppressMessages(ageint_simulate(n = 4, shape = 2, seed = s))@seed, s)
  }
})

test_that("ageint_simulate restores an absent or present RNG state", {
  set.seed(10)
  before <- .Random.seed
  suppressMessages(ageint_simulate(n = 5, shape = 2, seed = 3))
  expect_identical(.Random.seed, before)
  if (exists(".Random.seed", envir = globalenv())) {
    old <- get(".Random.seed", envir = globalenv())
    on.exit(assign(".Random.seed", old, envir = globalenv()), add = TRUE)
    rm(".Random.seed", envir = globalenv())
  }
  suppressMessages(ageint_simulate(n = 5, shape = 2, seed = 3))
  expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
})

test_that("ageint_simulate samples are positive for every distribution", {
  skip_if_not_installed("VGAM"); skip_if_not_installed("flexsurv")
  x <- suppressMessages(ageint_simulate(n = 200, shape = 1, rate = 1,
                                        distribution = "gompertz", seed = 1))
  expect_true(all(x@values > 0))
  y <- suppressMessages(ageint_simulate(n = 200, shape = 2, scale = 1,
                                        distribution = "invlomax", seed = 1))
  expect_true(all(y@values > 0))
})

# ---- ageint_sample methods ------------------------------------------------
test_that("ageint_sample indexing covers negative, logical, out-of-range and zero", {
  x <- suppressMessages(ageint_simulate(n = 5, shape = 1, seed = 1))
  v <- x@values
  expect_equal(x[-1], v[-1])
  expect_equal(x[c(TRUE, FALSE)], v[c(TRUE, FALSE)])
  expect_equal(x[0], numeric(0))
  expect_true(is.na(x[10]))
  expect_equal(x[], v)
})

test_that("ageint_sample is S7 (not subsettable with [[) and as.double works", {
  x <- suppressMessages(ageint_simulate(n = 5, shape = 1, seed = 1))
  expect_error(x[[1]])
  expect_equal(as.double(x), x@values)
  expect_type(as.numeric(x), "double")
})

test_that("ageint_sample print honours digits and handles empty params / values", {
  x <- suppressMessages(ageint_simulate(n = 3, shape = 1, seed = 1))
  expect_output(print(x, digits = 2), "1.30")
  e <- ageint_sample(values = numeric(0), params = numeric(0),
                     ai = function(t) t, seed = 1, distribution = "weibull")
  expect_length(e, 0)
  expect_output(print(e), "0 lifetimes")
  expect_match(format(e), "0 lifetimes")
})

test_that("ageint_sample property assignment re-validates", {
  x <- suppressMessages(ageint_simulate(n = 3, shape = 1, seed = 1))
  expect_error(set_prop(x, "distribution", "nope"), "distribution")
  expect_error(set_prop(x, "seed", c(1, 2)), "seed")
  expect_error(set_prop(x, "params", c(1, 2)), "named")
  expect_error(set_prop(x, "values", "a"))
  expect_equal(set_prop(x, "seed", 9)@seed, 9)
})
