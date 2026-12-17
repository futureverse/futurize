#' @tags skip_on_cran  ## to limit total check time
#' @tags pkg-scran
if (requireNamespace("scran") && requireNamespace("doFuture")) {
library(futurize)
library(scran)
library(scuttle)
fcns <- tryCatch({
  futurize::futurize_supported_functions("scran")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

set.seed(42)
sce <- suppressWarnings(mockSCE(ncells = 100, ngenes = 200))
sce <- suppressWarnings(logNormCounts(sce))
groups <- rep(c("A", "B", "C", "D"), length.out = ncol(sce))

## -------------------------------------------------------------------
## Marker detection: findMarkers(), scoreMarkers(), pairwise*(), combineMarkers()
## -------------------------------------------------------------------
message("findMarkers() ...")
fm_truth <- suppressWarnings(findMarkers(sce, groups = groups))
fm <- suppressWarnings(findMarkers(sce, groups = groups) |> futurize_and_verify())
stopifnot(identical(names(fm), names(fm_truth)), all.equal(as.data.frame(fm[[1]]), as.data.frame(fm_truth[[1]])))
message("findMarkers() ... done")

message("scoreMarkers() ...")
sm_truth <- suppressWarnings(scoreMarkers(sce, groups = groups))
sm <- suppressWarnings(scoreMarkers(sce, groups = groups) |> futurize_and_verify())
stopifnot(identical(names(sm), names(sm_truth)), all.equal(as.data.frame(sm[[1]]), as.data.frame(sm_truth[[1]])))
message("scoreMarkers() ... done")

message("pairwiseTTests() ...")
pt_truth <- suppressWarnings(pairwiseTTests(sce, groups = groups))
pt <- suppressWarnings(pairwiseTTests(sce, groups = groups) |> futurize_and_verify())
stopifnot(all.equal(as.data.frame(pt$statistics[[1]]), as.data.frame(pt_truth$statistics[[1]])))
message("pairwiseTTests() ... done")

message("pairwiseWilcox() ...")
pw_truth <- suppressWarnings(pairwiseWilcox(sce, groups = groups))
pw <- suppressWarnings(pairwiseWilcox(sce, groups = groups) |> futurize_and_verify())
stopifnot(all.equal(as.data.frame(pw$statistics[[1]]), as.data.frame(pw_truth$statistics[[1]])))
message("pairwiseWilcox() ... done")

message("pairwiseBinom() ...")
pb_truth <- suppressWarnings(pairwiseBinom(sce, groups = groups))
pb <- suppressWarnings(pairwiseBinom(sce, groups = groups) |> futurize_and_verify())
stopifnot(all.equal(as.data.frame(pb$statistics[[1]]), as.data.frame(pb_truth$statistics[[1]])))
message("pairwiseBinom() ... done")

message("combineMarkers() ...")
cm_truth <- suppressWarnings(combineMarkers(pt_truth$statistics, pt_truth$pairs))
cm <- suppressWarnings(combineMarkers(pt_truth$statistics, pt_truth$pairs) |> futurize_and_verify())
stopifnot(identical(names(cm), names(cm_truth)), all.equal(as.data.frame(cm[[1]]), as.data.frame(cm_truth[[1]])))
message("combineMarkers() ... done")

## -------------------------------------------------------------------
## Variance modeling
## -------------------------------------------------------------------
message("modelGeneVar() ...")
mv_truth <- suppressWarnings(modelGeneVar(sce))
mv <- suppressWarnings(modelGeneVar(sce) |> futurize_and_verify())
stopifnot(all.equal(as.data.frame(mv), as.data.frame(mv_truth)))
message("modelGeneVar() ... done")

message("modelGeneVarByPoisson() ...")
mvp_truth <- suppressWarnings(modelGeneVarByPoisson(sce))
mvp <- suppressWarnings(modelGeneVarByPoisson(sce) |> futurize_and_verify())
stopifnot(
  identical(rownames(mvp), rownames(mvp_truth)),
  all.equal(mvp$mean, mvp_truth$mean),
  all.equal(mvp$total, mvp_truth$total)
)
message("modelGeneVarByPoisson() ... done")

message("modelGeneCV2() ...")
mc_truth <- suppressWarnings(modelGeneCV2(sce))
mc <- suppressWarnings(modelGeneCV2(sce) |> futurize_and_verify())
stopifnot(all.equal(as.data.frame(mc), as.data.frame(mc_truth)))
message("modelGeneCV2() ... done")

message("modelGeneVarWithSpikes() ...")
mvs_truth <- suppressWarnings(modelGeneVarWithSpikes(sce, spikes = "Spikes"))
mvs <- suppressWarnings(modelGeneVarWithSpikes(sce, spikes = "Spikes") |> futurize_and_verify())
stopifnot(all.equal(as.data.frame(mvs), as.data.frame(mvs_truth)))
message("modelGeneVarWithSpikes() ... done")

message("modelGeneCV2WithSpikes() ...")
mcs_truth <- suppressWarnings(modelGeneCV2WithSpikes(sce, spikes = "Spikes"))
mcs <- suppressWarnings(modelGeneCV2WithSpikes(sce, spikes = "Spikes") |> futurize_and_verify())
stopifnot(all.equal(as.data.frame(mcs), as.data.frame(mcs_truth)))
message("modelGeneCV2WithSpikes() ... done")

message("fitTrendPoisson() ...")
ftp_truth <- suppressWarnings(fitTrendPoisson(rowMeans(counts(sce)), sizeFactors(sce), npts = 100))
ftp <- suppressWarnings(fitTrendPoisson(rowMeans(counts(sce)), sizeFactors(sce), npts = 100) |> futurize_and_verify())
stopifnot(all.equal(ftp$mean, ftp_truth$mean), identical(length(ftp$var), length(ftp_truth$var)))
message("fitTrendPoisson() ... done")

## -------------------------------------------------------------------
## Correlation & cell cycle
## -------------------------------------------------------------------
message("correlateNull() ...")
cn_truth <- suppressWarnings(correlateNull(50, iters = 1e4))
cn <- suppressWarnings(correlateNull(50, iters = 1e4) |> futurize_and_verify())
stopifnot(identical(length(cn), length(cn_truth)))
message("correlateNull() ... done")

message("correlatePairs() ...")
cp_truth <- suppressWarnings(correlatePairs(sce[1:20, ], iters = 1e3))
cp <- suppressWarnings(correlatePairs(sce[1:20, ], iters = 1e3) |> futurize_and_verify())
stopifnot(identical(nrow(cp), nrow(cp_truth)), all.equal(cp$rho, cp_truth$rho))
message("correlatePairs() ... done")

message("cyclone() ...")
pairs <- list(
  G1  = data.frame(first = rownames(sce)[1:10],  second = rownames(sce)[11:20]),
  S   = data.frame(first = rownames(sce)[21:30], second = rownames(sce)[31:40]),
  G2M = data.frame(first = rownames(sce)[41:50], second = rownames(sce)[51:60])
)
cyc_truth <- cyclone(sce[, 1:40], pairs = pairs, iter = 50)
cyc <- cyclone(sce[, 1:40], pairs = pairs, iter = 50) |> futurize_and_verify()
stopifnot(identical(names(cyc), names(cyc_truth)), identical(length(cyc$phases), length(cyc_truth$phases)))
message("cyclone() ... done")

## -------------------------------------------------------------------
## Clustering & denoised PCA
## -------------------------------------------------------------------
message("quickCluster() ...")
block <- rep(c("b1", "b2"), each = 50)
qc_truth <- suppressWarnings(quickCluster(sce, min.size = 20, block = block))
qc <- suppressWarnings(quickCluster(sce, min.size = 20, block = block) |> futurize_and_verify())
stopifnot(identical(length(qc), length(qc_truth)))
message("quickCluster() ... done")

message("denoisePCA() & getDenoisedPCs() ...")
dp_truth <- suppressWarnings(denoisePCA(sce, technical = mv_truth))
dp <- suppressWarnings(denoisePCA(sce, technical = mv_truth) |> futurize_and_verify())
stopifnot(identical(dim(reducedDim(dp, "PCA")), dim(reducedDim(dp_truth, "PCA"))))

gdp_truth <- suppressWarnings(getDenoisedPCs(sce, technical = mv_truth))
gdp <- suppressWarnings(getDenoisedPCs(sce, technical = mv_truth) |> futurize_and_verify())
stopifnot(identical(dim(gdp$components), dim(gdp_truth$components)))
message("denoisePCA() & getDenoisedPCs() ... done")

plan(sequential)
} ## if (requireNamespace("scran") ...)
