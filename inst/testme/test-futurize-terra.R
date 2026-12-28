#' @tags pkg-terra
if (requireNamespace("terra") && requireNamespace("future.apply")) {
  library(futurize)
  library(terra)
  fcns <- tryCatch({
    futurize::futurize_supported_functions("terra")
  }, error = identity)
  print(fcns)
  stopifnot(is.character(fcns), length(fcns) > 0L)

  plan(multisession, workers = 2)

  ## We need a raster large enough for focal() to run in parallel, which
  ## happens at nrow(v) >= max(256L, 64L * nworkers), where nrow(v) is
  ## the number of cells in the block, i.e. >= 256 for nworkers = 2
  set.seed(42)
  r <- rast(nrows = 20L, ncols = 20L, vals = runif(20 * 20))
  myfun <- function(v) mean(v, na.rm = TRUE)

  ## -------------------------------------------------------
  ## focal()
  ## -------------------------------------------------------
  result_truth <- focal(r, w = 3, fun = myfun)

  result <- focal(r, w = 3, fun = myfun) |> futurize_and_verify()

  stopifnot(all.equal(result, result_truth))

  ## Also test with a fully-qualified call
  result_qualified <- terra::focal(r, w = 3, fun = myfun) |> futurize_and_verify()

  stopifnot(all.equal(result_qualified, result_truth))

  ## -------------------------------------------------------
  ## tile_apply()
  ## -------------------------------------------------------
  r2 <- rast(nrows = 10L, ncols = 10L, vals = 1:100)

  result_truth2 <- tile_apply(r2, function(x) x * 2, tiles = 2L)

  result2 <- tile_apply(r2, function(x) x * 2, tiles = 2L) |> futurize_and_verify()

  stopifnot(all.equal(result2, result_truth2))

  ## Assert R option 'future.disposable' is undone
  oopts <- getOption("future.disposable")
  result3 <- tile_apply(r2, function(x) x * 2, tiles = 2L) |> futurize_and_verify()
  stopifnot(identical(getOption("future.disposable"), oopts))

  message("futurize() restores an already set option 'future.disposable'")
  outer <- structure(list(label = "outer"), dispose = FALSE)
  options(future.disposable = outer)
  y <- tile_apply(r2, function(x) x * 2, tiles = 2L) |> futurize()
  stopifnot(identical(getOption("future.disposable"), outer))
  options(future.disposable = NULL)

  ## Argument 'cores' must not be specified when using futurize()
  res <- tryCatch({
    tile_apply(r2, function(x) x * 2, cores = 2L) |> futurize()
    NULL
  }, error = identity)
  stopifnot(inherits(res, "error"))

  ## -------------------------------------------------------
  ## app(), lapp(), and predict()
  ## -------------------------------------------------------
  r3 <- rast(nrows = 10L, ncols = 10L, nlyr = 2L, vals = 1:200)
  names(r3) <- c("x1", "x2")

  result_truth4 <- app(r3, fun = function(v) sum(v))
  result4 <- app(r3, fun = function(v) sum(v)) |> futurize_and_verify()

  ## The future label must not contain an unexpanded '%d'
  code <- paste(deparse(app(r3, fun = function(v) sum(v)) |> futurize(eval = FALSE)), collapse = " ")
  stopifnot(grepl("fz:terra::app", code, fixed = TRUE), !grepl("%d", code, fixed = TRUE))
  stopifnot(all.equal(result4, result_truth4))

  result_truth5 <- lapp(r3, fun = function(a, b) a + b)
  result5 <- lapp(r3, fun = function(a, b) a + b) |> futurize_and_verify()
  stopifnot(all.equal(result5, result_truth5))

  set.seed(42)
  df <- data.frame(y = 1:20, x1 = rnorm(20), x2 = rnorm(20))
  model <- lm(y ~ x1 + x2, data = df)
  result_truth6 <- predict(r3, model)
  result6 <- predict(r3, model) |> futurize_and_verify()
  stopifnot(all.equal(result6, result_truth6))

  ## Argument 'cores' must not be specified when using futurize()
  res2 <- tryCatch({
    app(r3, fun = sum, cores = 2L) |> futurize()
    NULL
  }, error = identity)
  stopifnot(inherits(res2, "error"))

  plan(sequential)
} ## if (requireNamespace("terra") ...)
