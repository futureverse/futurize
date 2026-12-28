#' @tags pkg-stars
if (requireNamespace("stars")) {
  library(futurize)
  fcns <- tryCatch({
    futurize::futurize_supported_functions("stars")
  }, error = identity)
  print(fcns)
  stopifnot(is.character(fcns), length(fcns) > 0L)

  plan(multisession)

  ## Create a small stars object for testing
  m <- matrix(1:20, nrow = 5, ncol = 4)
  s <- stars::st_as_stars(m)

  ## -------------------------------------------------------
  ## st_apply()
  ## -------------------------------------------------------
  result_truth <- stars::st_apply(s, MARGIN = 1, FUN = mean)
  print(result_truth)

  ## Futurized via stars::st_apply() without attaching 'stars'
  stopifnot(!"package:stars" %in% search())
  result2 <- stars::st_apply(s, MARGIN = 1, FUN = mean) |> futurize_and_verify()
  print(result2)
  stopifnot(all.equal(result2, result_truth))

  ## Futurized via st_apply() with 'stars' attached
  library(stars)
  result <- st_apply(s, MARGIN = 1, FUN = mean) |> futurize_and_verify()
  print(result)

  stopifnot(all.equal(result, result_truth))

  ## Assert that future.globals.maxSize is restored
  oopts <- getOption("future.globals.maxSize")
  result3 <- stars::st_apply(s, MARGIN = 1, FUN = mean) |> futurize_and_verify()
  stopifnot(identical(getOption("future.globals.maxSize"), oopts))

  message("futurize() restores an already set option 'future.disposable'")
  outer <- structure(list(label = "outer"), dispose = FALSE)
  options(future.disposable = outer)
  y <- stars::st_apply(s, MARGIN = 1, FUN = mean) |> futurize()
  stopifnot(identical(getOption("future.disposable"), outer))
  options(future.disposable = NULL)

  plan(sequential)
} ## if (requireNamespace("stars"))
