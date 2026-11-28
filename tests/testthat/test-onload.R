test_that("S7 methods and as.numeric() registrations are active after loading", {
  x <- suppressMessages(ageint_simulate(n = 4, shape = 1, seed = 1))
  q <- ageint_quantiles(1:10, 3)
  expect_equal(as.numeric(x), x@values)
  expect_equal(as.numeric(q), q@values)
  expect_equal(length(x), 4L)
  expect_equal(length(q), 3L)
})

test_that("base generics still work as functions (no S7 placeholders left behind)", {
  ns <- asNamespace("ageint")
  for (g in c("plot", "print", "format", "summary", "length", "as.data.frame"))
    expect_false(exists(g, envir = ns, inherits = FALSE), info = g)
  # do.call on the generic must work, as plot methods rely on it
  expect_no_error(utils::capture.output(do.call(print, list(ageint_quantiles(1:10, 2)))))
})

test_that("exported API is exactly the documented set", {
  expect_setequal(
    getNamespaceExports("ageint"),
    c("ageint_simulate", "rinvlomax", "ageint_fit", "ageint_study", "ageint_sample",
      "ageint_quantiles", "ageint_kernel", "ageint_empirical", "ageint_pdf",
      "ageint_cdf", "ageint_replicate"))
})

test_that("the bearings example data is intact", {
  expect_true(exists("bearings"))
  expect_type(bearings, "double")
  expect_length(bearings, 23)
  expect_false(anyNA(bearings))
  expect_false(is.unsorted(sort(bearings)))
  expect_equal(min(bearings), 17.88)
  expect_equal(max(bearings), 173.4)
})
