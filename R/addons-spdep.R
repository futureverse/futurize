# spdep::localmoran_perm(...) =>
#
# local({
#   cl <- future::makeClusterFuture(<future arguments>)
#   oopts <- options(future.ClusterFuture.clusterEvalQ = "error")
#   old_cl <- spdep::get.ClusterOption()
#   old_cores <- spdep::set.coresOption(2L)
#   old_mc <- spdep::set.mcOption(FALSE)
#   on.exit({
#     options(oopts)
#     spdep::set.ClusterOption(old_cl)
#     spdep::set.coresOption(old_cores)
#     spdep::set.mcOption(old_mc)
#   })
#   spdep::set.ClusterOption(cl)
#   spdep::localmoran_perm(...)
# })
#
append_transpilers_for_spdep <- function() {
  if (getRversion() < "4.4.0") {
    stop(sprintf("You are running R %s, but futurization of 'spdep' functions requires R (>= 4.4.0)", getRversion()))
  }

  template_spdep <- bquote_compile(
    local({
      cl <- do.call(.(CALL), args = .(OPTS))
      oopts <- options(future.ClusterFuture.clusterEvalQ = "error")
      old_cl <- spdep::get.ClusterOption()
      old_cores <- spdep::set.coresOption(2L)
      old_mc <- spdep::set.mcOption(FALSE)
      on.exit({
        options(oopts)
        spdep::set.ClusterOption(old_cl)
        spdep::set.coresOption(old_cores)
        spdep::set.mcOption(old_mc)
      })
      spdep::set.ClusterOption(cl)
      .(EXPR)
    })
  )

  ## Functions using RNG (boot::boot() or spdep:::run_perm())
  rng_fcns <- c(
    "EBImoran.mc",
    "geary.mc",
    "lee.mc",
    "licd_multi",
    "local_joincount_uni",
    "localC_perm",
    "localG_perm",
    "localmoran_bv",
    "localmoran_perm",
    "moran_bv",
    "moran.mc",
    "normalized.moran.mc",
    "sp.mantel.mc"
  )

  ## Deterministic functions (clusterApply() / parLapply())
  ## NOTE:
  ## - LOSH.mc() is excluded because it ignores get.ClusterOption() and
  ##   hardcodes parallel::makeCluster(get.coresOption()).
  ## - localmoran.sad() is excluded because of an upstream bug in
  ##   spdep (<= 1.4-3) where R/mtlocalmoran.R calls
  ##   assign("m", , envir = env) (missing 'value') when parallel == "snow".
  det_fcns <- c(
    "localmoran.exact",
    "localmoran.exact.alt",
    "nbcosts",
    "prunecost"
  )

  supported <- c(rng_fcns, det_fcns)

  transpilers <- make_package_transpilers("spdep", FUN = function(fcn, name) {
    if (name %in% supported) {
      transpiler <- make_futurize_for_makeClusterFuture(
        template = template_spdep,
        defaults = list(
          seed = (name %in% rng_fcns),
          packages = "spdep",
          label = sprintf("fz:spdep::%s", name)
        )
      )

      list(
        label = sprintf("spdep::%s() ~> set.ClusterOption(cl); spdep::%s()", name, name),
        transpiler = transpiler
      )
    }
  })

  append_transpilers("futurize::add-on", transpilers)

  ## Return required packages
  c("spdep", "future")
}
