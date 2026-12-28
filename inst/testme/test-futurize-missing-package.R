library(futurize)

message("*** futurize() with add-on package not installed")

## Register a factory function for the 'tools' package that requires a
## non-existing package, which mimics, e.g., futurizing base::lapply()
## when 'future.apply' is not installed (or not declared as a dependency
## when running 'R CMD check')
futurize:::transpilers_for_package("futurize::add-on", package = "tools", function() {
  loadNamespace("futurize.nonexisting.pkg")
  c("futurize.nonexisting.pkg")
})

res <- tryCatch({
  tools::file_ext("foo.txt") |> futurize()
}, error = identity)
print(res)
stopifnot(
  inherits(res, "error"),
  grepl("Please install", conditionMessage(res)),
  grepl("futurize.nonexisting.pkg", conditionMessage(res)),
  grepl("tools::file_ext()", conditionMessage(res), fixed = TRUE)
)

message("*** futurize() with add-on package not installed ... done")


message("*** futurize() of a function in a package not installed")

res <- tryCatch({
  futurize.nonexisting.pkg::foo(1:3) |> futurize()
}, error = identity)
print(res)
stopifnot(
  inherits(res, "error"),
  grepl("Please install", conditionMessage(res), fixed = TRUE),
  grepl("in order to futurize futurize.nonexisting.pkg::foo()", conditionMessage(res), fixed = TRUE)
)

res <- tryCatch({
  (futurize.nonexisting.pkg::`%foo%`(1, 2)) |> futurize()
}, error = identity)
print(res)
stopifnot(
  inherits(res, "error"),
  grepl("in order to futurize futurize.nonexisting.pkg::`%foo%`", conditionMessage(res), fixed = TRUE)
)

message("*** futurize() of a function in a package not installed ... done")


message("*** futurize() with an add-on that fails to be set up")

## Mimics, e.g., futurizing 'tm' functions in R (< 4.4.0)
futurize:::transpilers_for_package("futurize::add-on", package = "compiler", function() {
  stop("futurization of 'compiler' functions requires a newer version of R")
})

res <- tryCatch({
  compiler::cmpfun(identity) |> futurize()
}, error = identity)
print(res)
stopifnot(
  inherits(res, "error"),
  grepl("requires a newer version of R", conditionMessage(res), fixed = TRUE)
)

message("*** futurize() with an add-on that fails to be set up ... done")
