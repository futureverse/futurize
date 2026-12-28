# terra::focal(x, w, fun, ..., cores = 1) =>
# terra::tile_apply(x, fun, cores = 1, ...) =>
#
# local({
#   ...future_oopts <- options(future.disposable = structure(OPTS, dispose = FALSE))
#   on.exit(options(...future_oopts))
#   terra::focal(x, w, fun, ..., cores = "future")
# })
#
# terra::app(x, fun, ...) =>
# terra::lapp(x, fun, ...) =>
# terra::predict(object, model, ...) =>
#
# local({
#   cl <- future::makeClusterFuture(<future arguments>)
#   terra::app(x, fun, ..., cores = cl)
# })
#
append_transpilers_for_terra <- function() {
  transpilers <- make_package_transpilers("terra", FUN = function(fcn, name) {
    ## focal() and tile_apply() support cores = "future"
    if (name %in% c("focal", "tile_apply")) {
      defaults <- list(
        future.seed = TRUE,
        future.label = sprintf("fz:terra::%s-%%d", name)
      )
      inner <- make_futurize_for_future.apply(
        defaults = defaults,
        args = list(cores = "future")
      )
      transpiler <- function(expr, options = NULL) {
        if (get_namespace_version("terra") < "1.9.25") {
          stop(sprintf("You are running terra %s, but futurization of 'terra' functions requires terra (>= 1.9-25)", get_namespace_version("terra")))
        }
        inner(expr, options = options)
      }

      list(
        label = sprintf("terra::%s() ~> terra::%s(..., cores = \"future\")", name, name),
        transpiler = transpiler
      )
    } else if (name %in% c("app", "lapp", "predict")) {
      ## app(), lapp(), and predict() accept argument 'cores', which
      ## takes any parallel 'cluster' object.
      inner <- make_futurize_for_makeClusterFuture(
        args = list(cores = quote(cl)),
        defaults = list(
          seed = TRUE,
          label = sprintf("fz:terra::%s", name)
        )
      )
      transpiler <- function(expr, options = NULL) {
        if (getRversion() < "4.4.0") {
          stop(sprintf("You are running R %s, but futurization of 'terra' function %s() requires R (>= 4.4.0)", getRversion(), name))
        }
        inner(expr, options = options)
      }
      list(
        label = sprintf("terra::%s() ~> terra::%s(..., cores = cl)", name, name),
        transpiler = transpiler
      )
    }
  })

  append_transpilers("futurize::add-on", transpilers)

  ## Return required packages
  c("terra", "future", "future.apply")
}
