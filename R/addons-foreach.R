# foreach(...) %do% { ... } =>
#   foreach(..., .options.future = <future arguments>) %dofuture% { ... }
#'
# times(...) %do% { ... } =>
#   local({
#     oopts <- options(future.disposable = <future arguments>)
#     on.exit(options(oopts))
#     times(...) %dofuture% { ... }
#   })
#
append_transpilers_for_doFuture <- function() {
  template <- bquote_compile(local({
    oopts <- options(future.disposable = .(OPTS))
    on.exit(options(oopts))
    .(EXPR)
  }))
  
  ## All foreach() calls in a, possibly nested, foreach() %:% foreach() chain
  is_call_to <- function(call, name) {
    is.call(call) &&
      (identical(call[[1]], as.symbol(name)) ||
       identical(call[[1]], call("::", as.symbol("foreach"), as.symbol(name))))
  }

  foreach_calls <- function(call) {
    if (is_call_to(call, "%:%")) {
      c(foreach_calls(call[[2]]), foreach_calls(call[[3]]))
    } else if (is_call_to(call, "(")) {
      foreach_calls(call[[2]])
    } else {
      list(call)
    }
  }

  ## Index path to the right-most foreach() call in a, possibly nested,
  ## foreach() %:% foreach() chain, skipping when() and `(`; NULL if not found
  find_foreach_path <- function(call) {
    if (is_call_to(call, "foreach")) {
      integer(0)
    } else if (is_call_to(call, "(")) {
      path <- find_foreach_path(call[[2]])
      if (is.null(path)) NULL else c(2L, path)
    } else if (is_call_to(call, "%:%")) {
      path <- find_foreach_path(call[[3]])
      if (!is.null(path)) return(c(3L, path))
      path <- find_foreach_path(call[[2]])
      if (!is.null(path)) c(2L, path) else NULL
    } else {
      NULL
    }
  }

  transpiler <- function(expr, options = NULL) {
    ## Replace `%do%` with doFuture::`%dofuture%`
    expr[[1]] <- quote(doFuture::`%dofuture%`)

    ## Drop any parentheses around the left-hand side,
    ## e.g. (foreach(...)) %do% { ... } and (times(...)) %do% { ... }
    while (is_call_to(expr[[2]], "(")) expr[[2]] <- expr[[2]][[2]]

    call <- expr[[2]]
    fcn <- call[[1]]
    
    ## times()?
    if (identical(fcn, as.symbol("times")) ||
        identical(fcn, quote(foreach::times))) {
      ## Default to seed = TRUE
      defaults <- list(seed = TRUE, label = "fz:foreach::times-%d")
      options <- make_options_for_doFuture(options, defaults = defaults, wrap = FALSE)
      expr <- bquote_apply(template,
        OPTS = options,
        EXPR = expr
      )
    } else {
      if (identical(fcn, as.symbol("%:%")) ||
                  identical(fcn, quote(foreach::`%:%`))) {
        name <- "%:%"
        label <- "%%:%%"
      } else {
        name <- "foreach"
        label <- "foreach"
      }
      defaults <- list(label = sprintf("fz:foreach::%s-%%d", label))
      options <- make_options_for_doFuture(options, defaults = defaults, wrap = TRUE)
      if (identical(fcn, as.symbol("%:%")) ||
               identical(fcn, quote(foreach::`%:%`))) {
        path <- find_foreach_path(expr[[2]])
        if (is.null(path)) {
          stop(sprintf("Cannot futurize foreach::`%%:%%` call without a foreach() call: %s", paste(deparse(expr[[2]]), collapse = " ")))
        }
        idx_EXPR <- c(2L, path)
      } else {
        idx_EXPR <- 2L
      }

      ## Assert that argument '.options.future' is not specified with %do%
      for (call in foreach_calls(expr[[2]])) {
        if (is.call(call) && !is.null(call[[".options.future"]])) {
          stop(sprintf("Cannot futurize foreach(..., .options.future = ...) %%do%% { ... }. Instead, pass future options to futurize(), e.g. futurize(rng = TRUE): %s", paste(deparse(call), collapse = " ")))
        }
      }

      expr[[idx_EXPR]] <- append_call_arguments(expr[[idx_EXPR]],
        .args = options
      )
    }
    expr
  }

  transpilers <- list()
  transpilers[["%do%"]] <- list(
    label = "foreach::foreach() %do% { ... } -> foreach::foreach() %dofuture% { ... }",
    transpiler = transpiler
  )

  for (name in c("%dofuture%", "%dopar%")) {
    transpilers[[name]] <- list(
      label = sprintf("foreach::foreach() %s { ... } - not supported", name),
      supported = FALSE,
      transpiler = eval(bquote(function(...) {
        stop(sprintf("Cannot futurize foreach::foreach() %s { ... } - use %%do%% instead", .(name)))
      }))
    )
  }

  transpilers <- list(transpilers)
  names(transpilers) <- "foreach"

  append_transpilers("futurize::add-on", transpilers)
  
  ## Return required packages
  c("doFuture")
}
