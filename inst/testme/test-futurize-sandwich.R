#' @tags pkg-sandwich
if (requireNamespace("sandwich") && requireNamespace("future.apply")) {
library(futurize)
library(sandwich)
fcns <- tryCatch({
  futurize::futurize_supported_functions("sandwich")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession, workers = 2L)

RNGkind("L'Ecuyer-CMRG")

fm <- lm(dist ~ speed, data = cars)

## Truth (sequential lapply)
## Since the non-parallel version uses a different set of RNG seeds
## than the parallel versions, we will not get numerically identical
## results
#set.seed(42)
#vcov_truth <- sandwich::vcovBS(fm, R = 5L)

## futurize()
set.seed(42)
vcov <- sandwich::vcovBS(fm, R = 5L) |> futurize()

stopifnot(
  is.matrix(vcov),
  all(dim(vcov) == c(2, 2))
)

## vcovJK()
set.seed(42)
vcov_jk <- sandwich::vcovJK(fm) |> futurize()
stopifnot(
  is.matrix(vcov_jk),
  all(dim(vcov_jk) == c(2, 2))
)

message("The transpiled call does not embed a closure")
call <- sandwich::vcovBS(fm, R = 5L) |> futurize(eval = FALSE)
applyfun <- local({
  findfun <- function(x) {
    if (is.call(x) && "applyfun" %in% names(x)) return(x[["applyfun"]])
    if (is.call(x) || is.expression(x)) for (e in as.list(x)) {
      res <- findfun(e)
      if (!is.null(res)) return(res)
    }
    NULL
  }
  findfun(call)
})
stopifnot(is.call(applyfun), !is.function(applyfun))

plan(sequential)
}
