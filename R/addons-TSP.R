# TSP::solve_TSP(...) =>
#
# with(doFuture::registerDoFuture(flavor = "%dofuture%"), local({
#   ...future_oopts <- options(future.disposable = structure(OPTS, dispose = FALSE))
#   on.exit(options(...future_oopts))
#   TSP::solve_TSP(...)
# }))
#
append_transpilers_for_TSP <- function() {
  transpilers <- make_package_transpilers("TSP", FUN = function(fcn, name) {
    if (name %in% c("solve_TSP")) {
      defaults <- list(
        seed = TRUE,
        label = sprintf("fz:TSP::%s-%%d", name)
      )
      list(
        label = sprintf("TSP::%s() ~> TSP::%s()", name, name),
        transpiler = make_futurize_for_doFuture(defaults = defaults)
      )
    }
  })

  append_transpilers("futurize::add-on", transpilers)

  ## Return required packages
  c("TSP", "doFuture")
}
