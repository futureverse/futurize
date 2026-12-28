#' @tags pkg-caret
if (requireNamespace("caret") && requireNamespace("randomForest") && requireNamespace("doFuture")) {
library(futurize)
library(caret)
fcns <- tryCatch({
  futurize::futurize_supported_functions("caret")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

d_truth <- nearZeroVar(iris[, -5], saveMetrics = TRUE)
print(d_truth)

d <- nearZeroVar(iris[, -5], saveMetrics = TRUE) |> futurize_and_verify()
print(d)
stopifnot(all.equal(d, d_truth))

# Define training control
ctrl <- trainControl(method = "cv", number = 2L)

set.seed(1011)
model_truth <- train(Species ~ ., data = iris, method = "rf", trControl = ctrl, tuneLength = 1L, ntree = 3L)
print(model_truth)

set.seed(1011)
model <- train(Species ~ ., data = iris, method = "rf", trControl = ctrl, tuneLength = 1L, ntree = 3L) |> futurize_and_verify()
print(model)

## Cannot really compare results, because of different RNGs

message("futurize() restores an already set option 'future.disposable'")
outer <- structure(list(label = "outer"), dispose = FALSE)
options(future.disposable = outer)
y <- nearZeroVar(iris[, -5], saveMetrics = TRUE) |> futurize()
stopifnot(identical(getOption("future.disposable"), outer))
options(future.disposable = NULL)

plan(sequential)
} ## if (requireNamespace("caret") && requireNamespace("randomForest"))
