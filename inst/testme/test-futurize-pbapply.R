#' @tags detritus-files
if (requireNamespace("pbapply") && requireNamespace("future.apply")) {
library(futurize)
library(pbapply)
fcns <- tryCatch({
  futurize::futurize_supported_functions("pbapply")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

y <- pblapply(1:3, function(x) { print(x) }) |> futurize_and_verify(stdout = FALSE)
print(y)

xs <- list(aa = 1, bb = 1:2, cc = 1:10, dd = 1:5, .ee = -6:6)
FUN_no_rng <- function(x, na.rm = TRUE) {
  a <- 1:5
  add <- NULL
  if (length(x) == 2) add <- list(C = 42)
  median(c(a, x), na.rm = na.rm)
}

FUN_rng <- function(x, na.rm = TRUE) {
  dummy <- sample.int(10L)
  a <- 1:5
  add <- NULL
  if (length(x) == 2) add <- list(C = 42)
  median(c(a, x), na.rm = na.rm)
}

es <- as.environment(xs)

exprs <- list(
  pblapply = quote(pbapply::pblapply(xs, FUN) ),
  pblapply = quote(pblapply(xs, FUN) ),
  pbsapply = quote(pbsapply(xs, FUN) ),
  pbvapply = quote(pbvapply(xs, FUN, FUN.VALUE = NA_real_) ),
  pbeapply = quote(pbeapply(es, FUN) )
)

for (kk in seq_along(exprs)) {
  name <- names(exprs)[kk]
  expr <- exprs[[kk]]
  message()
  message(sprintf("=== %s ==========================", name))
  print(expr)
  message(sprintf("---------------------------------"))

  FUN <- FUN_no_rng
  truth <- eval(expr)
  expr_f <- bquote(.(expr) |> futurize_and_verify())

  res <- eval(expr_f)

  if (!identical(res, truth)) {
    str(list(truth = truth, res = res))
    stop("Not identical")
  } else {
    str(res)
  }

  out <- utils::capture.output({
    expr_f2 <- bquote(.(expr) |> futurize_and_verify(stdout = FALSE, conditions = character(0L)))
    res2 <- eval(expr_f2)
  })
  print(out)
  stopifnot(identical(out, character(0L)))
  stopifnot(identical(res2, res))

  expr_f3 <- bquote(.(expr) |> futurize_and_verify(chunk_size = 1L))
  res3 <- eval(expr_f3)
  stopifnot(identical(res3, res))

  message("Test with RNG:")
  FUN <- FUN_rng
  expr_f4 <- bquote(.(expr) |> futurize_and_verify(seed = TRUE))
  print(expr_f4)
  res4 <- local({
    opts <- options(future.rng.onMisuse = "error")
    on.exit(options(opts))
    eval(expr_f4)
  })
  stopifnot(
    identical(res4, res),
    identical(res4, truth)
  )
}

message("futurize(options = list())")
y <- pblapply(1:2, identity) |> futurize(options = list())
stopifnot(identical(y, list(1L, 2L)))

message("futurize() restores an already set option 'future.disposable'")
outer <- structure(list(label = "outer"), dispose = FALSE)
options(future.disposable = outer)
y <- pblapply(1:2, identity) |> futurize()
stopifnot(identical(getOption("future.disposable"), outer))
options(future.disposable = NULL)

message("An inner futurize() call does not affect the options of an outer one")
created <- function() plan("backend")[["counters"]][["created"]]
n0 <- created()
y <- pblapply(pblapply(1:4, identity) |> futurize(chunk_size = 4L), function(x) {
  rnorm(1)
}) |> futurize(seed = TRUE, chunk_size = 1L)
n <- created() - n0
print(n)
stopifnot(length(y) == 4L, n == 1L + 4L)

message("The options of an outer futurize() call do not affect an inner one")
rng_fcn <- function(x) rnorm(1)

## An inner call via 'future.apply', with option 'seed' specified
y <- local({
  oopts <- options(future.rng.onMisuse = "error")
  on.exit(options(oopts))
  pblapply(lapply(1:2, rng_fcn) |> futurize(seed = TRUE), identity) |> futurize()
})
stopifnot(length(y) == 2L)

## An inner call via 'future.apply', with option 'chunk_size' specified
n0 <- created()
y <- pblapply(lapply(1:4, identity) |> futurize(chunk_size = 1L), identity) |> futurize(chunk_size = 4L)
n <- created() - n0
print(n)
stopifnot(identical(y, as.list(1:4)), n == 4L + 1L)

## An inner call via makeClusterFuture(), with option 'seed' specified
if (getRversion() >= "4.4.0" && requireNamespace("boot")) {
  y <- local({
    oopts <- options(future.rng.onMisuse = "error")
    on.exit(options(oopts))
    pblapply({
      b <- boot::boot(1:10, function(data, idxs) mean(data[idxs]) + rnorm(1), R = 4L) |> futurize(seed = TRUE)
      1:2
    }, identity) |> futurize()
  })
  stopifnot(identical(y, list(1L, 2L)))
}

message("Disposable options that are not from futurize() are respected")
y <- local({
  oopts <- options(future.rng.onMisuse = "error")
  on.exit(options(oopts))
  { lapply(1:2, rng_fcn) |> futurize() } %seed% TRUE
})
stopifnot(length(y) == 2L, is.null(getOption("future.disposable")))

plan(sequential)
} ## if (requireNamespace("pbapply") && requireNamespace("future.apply"))
