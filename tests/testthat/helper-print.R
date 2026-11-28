# TRUE if print(x) returns visibly (it should not), without printing to output
print_visible <- function(x) {
  v <- NULL
  utils::capture.output(v <- withVisible(print(x)))
  v$visible
}

# Assign an S7 property (triggers the validator) and return the object
set_prop <- function(x, name, value) {
  S7::prop(x, name) <- value
  x
}
