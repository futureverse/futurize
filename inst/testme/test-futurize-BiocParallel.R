#' @tags pkg-BiocParallel
if (requireNamespace("BiocParallel") && requireNamespace("doFuture")) {
library(futurize)
library(BiocParallel)
fcns <- tryCatch({
  futurize::futurize_supported_functions("BiocParallel")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

y <- bplapply(1:3, function(x) { print(x) }) |> futurize_and_verify(stdout = FALSE)
print(y)

message("futurize() options are passed on to the futures")
y <- bplapply(1:2, function(x) "package:tools" %in% search()) |> futurize_and_verify(packages = "tools")
print(y)
stopifnot(all(unlist(y)))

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
  invisible(median(c(a, x), na.rm = na.rm))
}

es <- as.environment(xs)

exprs <- list(
  bplapply = quote(bplapply(xs, FUN) ),
  bplapply = quote(BiocParallel::bplapply(xs, FUN) ),
  bpmapply = quote(bpmapply(FUN, xs) ),
  bpmapply = quote(BiocParallel::bpmapply(FUN, xs) )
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

message("futurize() does not leak option 'future.disposable'")
options(future.disposable = NULL)
y <- BiocParallel::bplapply(1:2, identity) |> futurize()
stopifnot(identical(y, list(1L, 2L)), is.null(getOption("future.disposable")))
res <- try(BiocParallel::bplapply(1:2, function(x) stop("boom")) |> futurize(), silent = TRUE)
stopifnot(inherits(res, "try-error"), is.null(getOption("future.disposable")))

message("futurize() restores an already set option 'future.disposable'")
outer <- structure(list(label = "outer"), dispose = FALSE)
options(future.disposable = outer)
y <- BiocParallel::bplapply(1:2, identity) |> futurize()
stopifnot(identical(getOption("future.disposable"), outer))
options(future.disposable = NULL)

options(future.disposable = outer)
y <- BiocParallel::bplapply(1:2, identity) |> futurize(stdout = FALSE)
stopifnot(identical(getOption("future.disposable"), outer))
options(future.disposable = NULL)

plan(sequential)
} ## if (requireNamespace("BiocParallel"))
