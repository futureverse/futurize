#' @tags pkg-foreach
if (requireNamespace("foreach") && requireNamespace("doFuture")) {
library(futurize)
library(foreach)
fcns <- tryCatch({
  futurize::futurize_supported_functions("foreach")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
stopifnot("%do%" %in% fcns, !"%dopar%" %in% fcns, !"%dofuture%" %in% fcns)
options(future.rng.onMisuse = "error")

plan(multisession)

message("%do%")
if (! "covr" %in% loadedNamespaces()) {
  ## NOTE: This basic foreach() call produces "Error in frameTypes(env) :
  ## namespace found within global environments" when checked with 'covr'
  y_truth <- foreach(x = 1:3, .combine = c) %do% sqrt(x)
  y_truth_2 <- foreach(x = 1:2) %:% foreach(y = 3L) %do% c(x,y)
} else {
  y_truth <- sqrt(1:3)
  y_truth_2 <- list(list(c(1L, 3L)), list(2:3))
}
str(list(y_truth = y_truth, y_truth_2 = y_truth_2))

message("foreach(...) %do% |> futurize()")
y <- foreach(x = 1:3, .combine = c) %do% {
  print(x)
  sqrt(x)
} |> futurize_and_verify()
print(y)
stopifnot(identical(y, y_truth))

message("foreach(...) %:% foreach(...) %do% |> futurize()")
y_2 <- foreach(x = 1:2) %:% foreach(y = 3L) %do% c(x,y) |> futurize_and_verify()
str(y_2)
stopifnot(identical(y_2, y_truth_2))

message("foreach(...) %:% when(...) %do% |> futurize()")
y_3 <- foreach(x = 1:3) %:% when(x != 2L) %do% x |> futurize_and_verify()
stopifnot(identical(y_3, list(1L, 3L)))

out <- utils::capture.output({
  y <- foreach(x = 1:3, .combine = c) %do% {
    print(x)
    sqrt(x)
  } |> futurize_and_verify(stdout = FALSE)
})
print(out)
stopifnot(
  identical(out, character(0L)),
  identical(y, y_truth)
)

message("Test with RNG:")
y <- local({
  opts <- options(future.rng.onMisuse = "error")
  on.exit(options(opts))
  foreach(x = 1:3, .combine = c) %do% {
    dummy <- sample.int(2L)
    sqrt(x)
  } |> futurize_and_verify(seed = TRUE)
})
print(y)
stopifnot(identical(y, y_truth))

message("times(...) %do% |> futurize()")
y <- times(1L) %do% { 42L } |> futurize_and_verify()
print(y)
stopifnot(identical(y, 42L))

message("times(...) %do% |> futurize(chunk_size = 2L)")
y <- times(4L) %do% { 42L } |> futurize_and_verify(chunk_size = 2L)
print(y)
stopifnot(identical(y, rep(42L, times = 4L)))

message("(foreach(...)) %do% |> futurize()")
y <- (foreach(x = 1:3, .combine = c)) %do% sqrt(x) |> futurize_and_verify()
print(y)
stopifnot(identical(y, y_truth))

y <- ((foreach::foreach(x = 1:3, .combine = c))) %do% sqrt(x) |> futurize_and_verify()
print(y)
stopifnot(identical(y, y_truth))

message("(foreach(...) %:% foreach(...)) %do% |> futurize()")
y_2 <- (foreach(x = 1:2) %:% foreach(y = 3L)) %do% c(x,y) |> futurize_and_verify()
str(y_2)
stopifnot(identical(y_2, y_truth_2))

message("(times(...)) %do% |> futurize()")
y <- (times(3L)) %do% { 42L } |> futurize_and_verify()
print(y)
stopifnot(identical(y, rep(42L, times = 3L)))

message("Parentheses do not change how the call is futurized")
stopifnot(
  identical(
    futurize((foreach(x = 1:3)) %do% x, eval = FALSE),
    futurize(foreach(x = 1:3) %do% x, eval = FALSE)
  ),
  identical(
    futurize((foreach(x = 1:2) %:% foreach(y = 3L)) %do% c(x,y), eval = FALSE),
    futurize(foreach(x = 1:2) %:% foreach(y = 3L) %do% c(x,y), eval = FALSE)
  ),
  identical(
    futurize((times(3L)) %do% 42L, eval = FALSE),
    futurize(times(3L) %do% 42L, eval = FALSE)
  )
)

message("(foreach(..., .options.future = ...)) %do% |> futurize() is an error")
res <- tryCatch({
  (foreach(x = 1, .options.future = list(seed = TRUE))) %do% x |> futurize()
}, error = identity)
print(res)
stopifnot(
  inherits(res, "error"),
  grepl("Cannot futurize foreach(..., .options.future = ...)", conditionMessage(res), fixed = TRUE)
)

message("Non-supported %dopar% and %dofuture%")
res <- tryCatch({ foreach(x = 1) %dopar% x |> futurize_and_verify() }, FuturizeTestAssertionError = stop, error = identity)
print(res)
stopifnot(inherits(res, "error"))

res <- tryCatch({ foreach(x = 1) %dofuture% x |> futurize_and_verify() }, FuturizeTestAssertionError = stop, error = identity)
print(res)
stopifnot(inherits(res, "error"))

message("Special case: Zero futurize() options")
y <- foreach(x = 1) %do% identity(x) |> futurize_and_verify(options = list())

plan(sequential)

message("Special case: Zero futurize() options")
y <- times(1L) %do% { 42L } |> futurize_and_verify(options = list())
print(y)
stopifnot(identical(y, 42L))

message("Internals")
opts <- futurize:::make_options_for_doFuture(options = list(), defaults = list(stdout = TRUE))
str(opts)

} ## if (requireNamespace("foreach") && requireNamespace("doFuture"))
