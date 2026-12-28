# BiocParallel::bplapply(xs, fcn) =>
#
# with(doFuture::registerDoFuture(flavor = "%dofuture%"), {
#   options(future.disposable = <future arguments>)
#   BiocParallel::bplapply(xs, fcn, BPPARAM = BiocParallel::DoparParam())
# })
#
append_transpilers_for_BiocParallel <- function() {
  template_stdout <- bquote_compile(
    with(doFuture::registerDoFuture(flavor = "%dofuture%"), local({
      ## Keep for all %dofuture% stages; always reset on exit
      ...future_oopts <- options(future.disposable = structure(.(OPTS), dispose = FALSE))
      on.exit(options(...future_oopts))
      .(EXPR)
    }))
  )

  ## WORKAROUNDS for BiocParallel
  ## https://github.com/Bioconductor/BiocParallel/issues/276
  ## https://github.com/Bioconductor/BiocParallel/issues/277
  template_no_stdout <- bquote_compile(
    with(doFuture::registerDoFuture(flavor = "%dofuture%"), local({
      ## Keep for all %dofuture% stages; always reset on exit
      ...future_oopts <- options(future.disposable = structure(.(OPTS), dispose = FALSE))
      on.exit(options(...future_oopts))
      ...futurize.result <- tryCatch({
        ...futurize.nullcon <- file(nullfile(), open = "w")
        sink(file = ...futurize.nullcon, type = "output")
        sink(file = ...futurize.nullcon, type = "message")
        withVisible(.(EXPR))
      }, finally = {
        sink(NULL, type = "message")
        sink(NULL, type = "output")
        close(...futurize.nullcon)
      })
      if (...futurize.result[["visible"]]) {
        ...futurize.result[["value"]]
      } else {
        invisible(...futurize.result[["value"]])
      }
    }))
  )

  template2 <- bquote_compile(function(expr, options = NULL) {
    stdout <- options[["stdout"]]
    template <- if (isFALSE(stdout)) template_no_stdout else template_stdout
    expr <- append_call_arguments(expr,
      BPPARAM = quote(BiocParallel::DoparParam())
    )
    defaults <- list(label = sprintf("fz:BiocParallel::%s-%%d", .(NAME)))
    opts <- make_options_for_doFuture(options, defaults = defaults, wrap = FALSE)
    ## Update 'OPTS'
    bquote_apply(template,
      OPTS = opts,
      EXPR = expr
    )
  })

  transpilers <- make_package_transpilers("BiocParallel", FUN = function(fcn, name) {
    ## Skip some BiocParallel functions
    if (name %in% c("bpvectorize", "register")) return(NULL)
    if ("BPPARAM" %in% names(formals(fcn))) {
      transpiler <- eval(bquote_apply(template2, NAME = name))
      list(
        label = sprintf("BiocParallel::%s() ~> BiocParallel::%s(..., BPPARAM = BiocParallel::DoparParam())", name, name),
        transpiler = transpiler
      )
    }
  })

  append_transpilers("futurize::add-on", transpilers)

  ## Return required packages
  c("BiocParallel", "doFuture")
}
