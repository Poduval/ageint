# TRUE if print(x) returns visibly (it should not), without printing to output
print_visible <- function(x) {
  v <- NULL
  utils::capture.output(v <- withVisible(print(x)))
  v$visible
}
