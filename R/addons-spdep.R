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

  ## localmoran.sad() and LOSH.mc() require spdep (>= 1.4-4)
  ## - localmoran.sad() had a bug in R/mtlocalmoran.R that called
  ##   assign("m", , envir = env) (missing 'value') when parallel == "snow".
  ##   See https://github.com/r-spatial/spdep/issues/189
  ## - LOSH.mc() ignored get.ClusterOption() and hardcoded
  ##   parallel::makeCluster().
  ##   See https://github.com/r-spatial/spdep/pull/190
  has_fixes <- (get_namespace_version("spdep") >= "1.4-4")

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
  if (has_fixes) rng_fcns <- c(rng_fcns, "LOSH.mc")

  ## Deterministic functions (clusterApply() / parLapply())
  det_fcns <- c(
    "localmoran.exact",
    "localmoran.exact.alt",
    "nbcosts",
    "prunecost"
  )
  if (has_fixes) det_fcns <- c(det_fcns, "localmoran.sad")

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
