#' @tags pkg-fwb
if (requireNamespace("fwb") && requireNamespace("boot")) {
  library(futurize)
  library(fwb)
  fcns <- tryCatch({
    futurize::futurize_supported_functions("fwb")
  }, error = identity)
  print(fcns)
  stopifnot(is.character(fcns), length(fcns) > 0L)
  city <- boot::city
  options(future.rng.onMisuse = "error")

  all_equal <- function(a, b, ...) {
    a$call <- b$call <- NULL
    all.equal(a, b, ...)
  }

  plan(multisession)

  ## Adopted from example("boot", package = "boot")
  ratio <- function(d, w) {
    sum(d$x * w)/sum(d$u * w)
  }

  set.seed(42)
  b_truth <- fwb(city, ratio, R = 19L, verbose = FALSE, simple = FALSE)
  print(b_truth)

  set.seed(42)
  b <- fwb(city, ratio, R = 19L, verbose = FALSE, simple = FALSE) |> futurize_and_verify()
  print(b)

  set.seed(42)
  RNGkind("L'Ecuyer-CMRG")
  b2 <- fwb(city, ratio, R = 19L, verbose = FALSE, simple = FALSE, cl = "future")
  print(b2)

  stopifnot(all_equal(b, b2, check.attributes = FALSE))

  #vcovFWB
  fit <- lm(u ~ x, data = city)

  set.seed(42)
  v_truth <- vcovFWB(fit, R = 19L)
  print(v_truth)

  set.seed(42)
  v <- vcovFWB(fit, R = 19L) |> futurize_and_verify()
  print(v)

  #v and v_truth should differ if parallelization is done
  stopifnot(!isTRUE(all.equal(v_truth, v)))

  set.seed(42)
  RNGkind("L'Ecuyer-CMRG")
  v2 <- vcovFWB(fit, R = 19L, cl = "future")
  print(v2)

  #v and v2 should not differ if futurize_and_verify() engages cl = "future"
  stopifnot(all.equal(v, v2))

  message("futurize() restores an already set option 'future.disposable'")
  outer <- structure(list(label = "outer"), dispose = FALSE)
  options(future.disposable = outer)
  y <- fwb::fwb(city, function(data, w) sum(data$x * w), R = 5L) |> futurize()
  stopifnot(identical(getOption("future.disposable"), outer))
  options(future.disposable = NULL)

  plan(sequential)
} ## if (requireNamespace("fwb") && requireNamespace("boot"))
