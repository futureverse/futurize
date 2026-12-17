# lavaan::bootstrapLavaan(...) =>
#
# local({
#   cl <- future::makeClusterFuture(<future arguments>)
#   lavaan::bootstrapLavaan(..., parallel = "snow", ncpus = 2L, cl = cl)
# })
#
append_transpilers_for_lavaan <- function() {
  if (getRversion() < "4.4.0") {
    stop(sprintf("You are running R %s, but futurization of 'lavaan' functions requires R (>= 4.4.0)", getRversion()))
  }

  ## NOTE: cfa(), sem(), growth(), and lavaan() are not yet supported due to a bug.
  ## See https://github.com/yrosseel/lavaan/issues/666
  transpilers <- make_package_transpilers("lavaan", FUN = function(fcn, name) {
    fmls <- names(formals(fcn))
    if (all(c("parallel", "ncpus", "cl") %in% fmls)) {
      transpiler <- make_futurize_for_makeClusterFuture(
        defaults = list(
          seed = ("iseed" %in% fmls),
          packages = "lavaan",
          label = sprintf("fz:lavaan::%s", name)
        ),
        args = list(
          parallel = "snow",
          ncpus = 2L,   ## only used for test ncpus > 1
          cl = quote(cl)
        )
      )

      list(
        label = sprintf("lavaan::%s() ~> lavaan::%s(..., parallel = \"snow\", ncpus = 2L, cl = cl)", name, name),
        transpiler = transpiler
      )
    }
  })

  append_transpilers("futurize::add-on", transpilers)

  ## Return required packages
  c("lavaan", "future")
}
