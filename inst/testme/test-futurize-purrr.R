#' @tags pkg-purrr
if (requireNamespace("purrr") && requireNamespace("furrr")) {
library(futurize)
library(purrr)
fcns <- tryCatch({
  futurize::futurize_supported_functions("purrr")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

y <- map(1:3, function(x) { print(x) }) |> futurize_and_verify(stdout = FALSE)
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
      map = quote(map(xs, FUN) ),
  map_dbl = quote(map_dbl(xs, FUN) )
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
  stopifnot(
    identical(out, character(0L)),
    identical(res2, res),
    identical(res2, truth)
  )

  expr_f3 <- bquote(.(expr) |> futurize_and_verify(chunk_size = 1L))
  res3 <- eval(expr_f3)
  stopifnot(
    identical(res3, res),
    identical(res3, truth)
  )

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

message("Special case: Zero futurize() options")
y <- map(1, identity) |> futurize_and_verify(options = list())

message("Option 'label' is supported, but furrr-specific option 'prefix' is ignored")
prefix_of <- function(expr) {
  ## purrr::map(...) => furrr::future_map(..., .options = <furrr_options>)
  eval(as.list(expr)[[".options"]])[["prefix"]]
}
stopifnot(
  identical(prefix_of(purrr::map(1:2, identity) |> futurize(label = "L", eval = FALSE)), "L"),
  identical(prefix_of(purrr::map(1:2, identity) |> futurize(prefix = "P", eval = FALSE)), "fz:purrr::map"),
  identical(prefix_of(purrr::map(1:2, identity) |> futurize(label = "L", prefix = "P", eval = FALSE)), "L"),
  identical(prefix_of(purrr::map(1:2, identity) |> futurize(prefix = "P", label = "L", eval = FALSE)), "L")
)

plan(sequential)
} ## if (requireNamespace("purrr") && requireNamespace("furrr"))
