#' @tags skip_on_cran  ## (35s) to limit total check time
if (requireNamespace("scater") && requireNamespace("doFuture")) {
library(futurize)
library(scater)
fcns <- tryCatch({
  futurize::futurize_supported_functions("scater")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
stopifnot("runPCA" %in% fcns)
options(future.rng.onMisuse = "error")

plan(multisession)

## Create a simple SingleCellExperiment
set.seed(42)
n_cells <- 100L
sce <- scuttle::mockSCE(ncells = n_cells, ngenes = 200L)
sce <- scuttle::logNormCounts(sce)

## Standardize PCA sign so that the first loading of each
## component is positive.  This makes results comparable
## regardless of the arbitrary sign chosen by the SVD solver.
standardize_pca_sign <- function(pca) {
  rotation <- attr(pca, "rotation")
  signs <- sign(rotation[1L, ])
  signs[signs == 0] <- 1
  pca[] <- sweep(pca, 2L, signs, FUN = `*`)
  attr(pca, "rotation") <- sweep(rotation, 2L, signs, FUN = `*`)
  pca
}

## ---------------------------------------------------------
## runPCA()
## ---------------------------------------------------------
set.seed(42)
result_truth <- runPCA(sce)
result_truth <- reducedDim(result_truth, "PCA")
result_truth <- standardize_pca_sign(result_truth)
str(result_truth)

set.seed(42)
result <- runPCA(sce) |> futurize::futurize() ## FIXME: futurize_and_verify()
result <- reducedDim(result, "PCA")
result <- standardize_pca_sign(result)
str(result)
stopifnot(isTRUE(all.equal(result, result_truth, tolerance = 1e-6)))

set.seed(42)
result2 <- scater::runPCA(sce) |> futurize::futurize() ## FIXME: futurize_and_verify()
result2 <- reducedDim(result2, "PCA")
result2 <- standardize_pca_sign(result2)
str(result2)
stopifnot(all.equal(result2, result_truth, tolerance = 1e-6))


## ---------------------------------------------------------
## getVarianceExplained()
## ---------------------------------------------------------
sce2 <- sce
sce2$group <- factor(rep(c("A", "B"), each = n_cells / 2L))

result_truth <- getVarianceExplained(sce2, variables = "group")

result <- getVarianceExplained(sce2, variables = "group") |> futurize_and_verify()
stopifnot(isTRUE(all.equal(result, result_truth, tolerance = 1e-6)))

plan(sequential)
} ## if (requireNamespace("scater") && ...)
