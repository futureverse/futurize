#' @tags skip_on_cran  ## (20s) to limit total check time
if (requireNamespace("riskRegression") && requireNamespace("survival") && requireNamespace("doFuture")) {
library(futurize)
library(riskRegression)
fcns <- tryCatch({
  futurize::futurize_supported_functions("riskRegression")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
library(survival)
options(future.rng.onMisuse = "error")

plan(multisession)

## -------------------------------------------------------------------
## Score() - bootstrap cross-validation
## -------------------------------------------------------------------
set.seed(42)
d <- sampleData(200, outcome = "competing.risks")
fit <- CSC(Hist(time, event) ~ X1 + X2 + X7 + X8, data = d)

set.seed(42)
sc_truth <- Score(list("CSC" = fit), data = d,
                  formula = Hist(time, event) ~ 1,
                  times = 5, B = 10, split.method = "bootcv",
                  seed = 42)
print(sc_truth)

set.seed(42)
sc <- Score(list("CSC" = fit), data = d,
            formula = Hist(time, event) ~ 1,
            times = 5, B = 10, split.method = "bootcv",
            seed = 42) |> futurize_and_verify()
print(sc)

## The S3 dispatch argument must be evaluated only once, also when
## list(...) comprises function calls
n_fits <- 0L
fit_model <- function() {
  n_fits <<- n_fits + 1L
  fit
}
set.seed(42)
sc2 <- Score(list("CSC" = fit_model()), data = d,
             formula = Hist(time, event) ~ 1,
             times = 5, B = 10, split.method = "bootcv",
             seed = 42) |> futurize_and_verify()
print(sc2)
stopifnot(n_fits == 1L)

message("Score(..., progress.bar = ) is controlled by futurize()")
res <- tryCatch({
  Score(list("CSC" = fit_model()), data = d,
        formula = Hist(time, event) ~ 1,
        times = 5, progress.bar = "text") |> futurize()
}, error = identity)
stopifnot(inherits(res, "error"), grepl("progress.bar", conditionMessage(res)))

message("futurize() restores an already set option 'future.disposable'")
outer <- structure(list(label = "outer"), dispose = FALSE)
options(future.disposable = outer)
y <- Score(list("CSC" = fit), data = d,
           formula = Hist(time, event) ~ 1,
           times = 5, B = 10, split.method = "bootcv",
           seed = 42) |> futurize()
stopifnot(identical(getOption("future.disposable"), outer))
options(future.disposable = NULL)

plan(sequential)
} ## if (requireNamespace("riskRegression"))
