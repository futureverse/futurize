# scran::findMarkers(sce, groups = groups) =>
#
# with(doFuture::registerDoFuture(flavor = "%dofuture%"), {
#   options(future.disposable = <future arguments>)
#   scran::findMarkers(sce, groups = groups, BPPARAM = BiocParallel::DoparParam())
# })
#
append_transpilers_for_scran <- function() {
  ## These scran functions accept BPPARAM via '...' (S4 generics) or
  ## directly in their formals and parallelize via BiocParallel::bplapply(),
  ## bpmapply(), or DelayedArray::rowBlockApply() / colBlockApply().
  supported <- c(
    "combineMarkers",
    "correlateNull",
    "correlatePairs",
    "cyclone",
    "denoisePCA",
    "findMarkers",
    "fitTrendPoisson",
    "getDenoisedPCs",
    "modelGeneCV2",
    "modelGeneCV2WithSpikes",
    "modelGeneVar",
    "modelGeneVarByPoisson",
    "modelGeneVarWithSpikes",
    "pairwiseBinom",
    "pairwiseTTests",
    "pairwiseWilcox",
    "quickCluster",
    "scoreMarkers"
  )

  transpilers <- make_package_transpilers("scran", FUN = function(fcn, name) {
    if (name %in% supported) {
      if (name == "quickCluster") {
        args <- list(
          BPPARAM = quote(BiocParallel::DoparParam()),
          block.BPPARAM = quote(BiocParallel::DoparParam())
        )
        label <- "scran::quickCluster() ~> scran::quickCluster(..., BPPARAM = BiocParallel::DoparParam(), block.BPPARAM = BiocParallel::DoparParam())"
      } else {
        args <- list(BPPARAM = quote(BiocParallel::DoparParam()))
        label <- sprintf("scran::%s() ~> scran::%s(..., BPPARAM = BiocParallel::DoparParam())", name, name)
      }
      list(
        label = label,
        transpiler = make_futurize_for_doFuture(
          args = args,
          defaults = list(label = sprintf("fz:scran::%s-%%d", name))
        )
      )
    }
  })

  append_transpilers("futurize::add-on", transpilers)

  ## Return required packages
  c("scran", "BiocParallel", "doFuture")
}
