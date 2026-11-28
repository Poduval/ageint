.onLoad <- function(libname, pkgname) {
  S7::methods_register()
  # as.numeric() / as.double() dispatch on the S3 class vector, which S7 qualifies
  # with the package name ("ageint::ageint_sample").
  registerS3method("as.double", "ageint::ageint_sample", as_double_values)
  registerS3method("as.double", "ageint::ageint_quantiles", as_double_values)
}
