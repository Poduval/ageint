.onLoad <- function(libname, pkgname) {
  S7::methods_register()
  # as.numeric() / as.double() dispatch on the S3 class vector, which S7 qualifies
  # with the package name ("ageint::ageint_sample").
  registerS3method("as.double", "ageint::ageint_sample", as_double_values)
  registerS3method("as.double", "ageint::ageint_quantiles", as_double_values)
}

# `method(generic, class) <- fn` expands to `generic <- `method<-`(generic, ...)`, so
# with S7 >= 1.0 it leaves an S7 placeholder named after each base generic in the
# namespace. That placeholder is not a function, so using it as a value (e.g.
# `do.call(plot, ...)`) fails. Drop the placeholders; the methods stay registered.
rm(list = intersect(
  c("plot", "print", "format", "summary", "length", "[", "as.data.frame"),
  ls(topenv(), all.names = TRUE)
), envir = topenv())
