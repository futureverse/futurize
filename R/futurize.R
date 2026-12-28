#' Turn common R function calls into concurrent calls for parallel evaluation
#'
#' \if{html}{\figure{futurize-logo.png}{options: style='float: right;' alt='logo' width='120'}}
#'
#' @inheritParams future::future
#'
#' @param expr An \R expression, typically a function call to futurize.
#' If FALSE, then futurization is disabled, and if TRUE, it is
#' re-enabled.
#'
#' @param options,\ldots Named options, passed to [futurize_options()],
#' controlling how futures are resolved.
#' Specify either `options` or individual options via `...`, but not both.
#' 
#' @param when If TRUE (default), the expression is futurized, otherwise not.
#'
#' @param eval If TRUE (default), the futurized expression is evaluated,
#' otherwise it is returned.
#'
#' @returns
#' Returns the value of the evaluated expression `expr`.
#'
#' If `expr` is TRUE or FALSE, then a logical is returned indicating 
#' whether futurization was previously enabled or disabled.
#'
#'
#' @section Expression unwrapping:
#' The transpilation mechanism includes logic to "unwrap" expressions
#' enclosed in constructs such as `!`, `{ }`, `( )`, `local()`, `I()`,
#' `identity()`, `invisible()`, `suppressMessages()`, `suppressWarnings()`,
#' `suppressPackageStartupMessages()`, `withCallingHandlers()`, and
#' `with()`. The transpiler descends through wrapping
#' constructs until it finds a transpilable expression, avoiding the
#' need to place `futurize()` inside such constructs. This allows for
#' patterns like:
#'
#' ```r
#' y <- {
#'   lapply(xs, fcn)
#' } |> suppressMessages() |> futurize()
#' ```
#'
#' avoiding having to write:
#'
#' ```r
#' y <- {
#'   lapply(xs, fcn) |> futurize()
#' } |> suppressMessages()
#' ```
#'
#'
#' @section Generic functions:
#' Some functions can be futurized only via their S3 or S4 methods, e.g.
#' `influence()` of the \pkg{stats} package dispatches to the
#' `influence.merMod()` method of the \pkg{lme4} package. To identify
#' which method is called, `futurize()` has to evaluate the first argument
#' of the generic function. If the first argument is a variable, a
#' formula, or a `list()` or `c()` of variables, it is evaluated
#' directly. Otherwise, `futurize()` makes sure it is evaluated only once,
#' by first assigning it to a temporary variable. For example,
#'
#' ```r
#' inf <- influence(lmer(...)) |> futurize()
#' ```
#'
#' is evaluated as:
#'
#' ```r
#' inf <- local({
#'   ...futurize.x <- lmer(...)
#'   influence(...futurize.x) |> futurize()
#' })
#' ```
#'
#' Because of this, methods that use `substitute()` or `match.call()` on
#' the first argument, e.g. for labeling, see `...futurize.x`. To avoid
#' this, assign the first argument to a variable yourself, e.g.
#'
#' ```r
#' fit <- lmer(Reaction ~ Days + (Days | Subject), data = sleepstudy)
#' inf <- influence(fit) |> futurize()
#' ```
#'
#'
#' @section Conditional futurization:
#' It is possible to control whether futurization should take place at
#' run-time. For example,
#'
#' ```r
#' y <- lapply(xs, fun) |> futurize(when = { length(xs) >= 10 })
#' ```
#'
#' will be futurized, unless `length(xs)` is less than ten, in which case it is
#' evaluated as:
#'
#' ```r
#' y <- lapply(xs, fun)
#' ```
#'
#'
#' @section Disable and re-enable all futurization:
#' It is possible to globally disable the effect of all `futurize()` calls
#' by calling `futurize(FALSE)`. The effect is as if `futurize()` was never
#' applied. For example,
#'
#' ```r
#' futurize(FALSE)
#' y <- lapply(xs, fun) |> futurize()
#' ```
#'
#' evaluates as:
#'
#' ```r
#' y <- lapply(xs, fun)
#' ```
#'
#' To re-enable futurization, call `futurize(TRUE)`.
#' Please note that it is only the end-user that may control whether
#' futurization should be disabled and enabled. A package must _never_
#' disable or enable futurization.
#'
#'
#' @section Required packages:
#' Futurization of a function call is in some cases done via a package
#' that implements the corresponding future-based alternative. For
#' example, `lapply(xs, fcn) |> futurize()` is futurized via
#' `future.apply::future_lapply()`, and `purrr::map(xs, fcn) |> futurize()`
#' via `furrr::future_map()`. These packages must be installed for
#' `futurize()` to work.
#'
#' If you use `futurize()` in a package, the package must (1) declare
#' these required packages as dependencies too, e.g.
#'
#' ```
#' Imports:
#'     futurize,
#'     future.apply
#' ```
#'
#' in the package `DESCRIPTION` file. It must also (2) import one of its
#' functions in the package `NAMESPACE` file, e.g.
#' `importFrom(future.apply, future_lapply)`.
#'
#'
#' @section Future labels:
#' Futures created by `futurize()` are labeled automatically, so that
#' each future identifies the package and function that created it, e.g.
#' in error messages, event logs, and tools that inspect futures. The
#' default labels follow the convention:
#'
#'  * `fz:<package>::<function>-%d` if the call is evaluated by several
#'    futures, e.g. one per chunk, where `%d` is replaced by the index of
#'    the future
#'  * `fz:<package>::<function>` if the call is evaluated by a single
#'    future
#'
#' For example, `lapply(xs, fcn) |> futurize()` labels its futures
#' `fz:base::lapply-1`, `fz:base::lapply-2`, and so on, and
#' `boot::boot()` is labeled `fz:boot::boot`. The `fz:` prefix
#' identifies futures that were created by `futurize()`.
#'
#' To use a different label, specify argument `label`, which takes
#' precedence over the default label. For example,
#'
#' ```r
#' y <- lapply(xs, fcn) |> futurize(label = "my-analysis-%d")
#' ```
#'
#' labels the futures `my-analysis-1`, `my-analysis-2`, and so on.
#'
#'
#' @example incl/futurize.R
#'
#' @seealso
#' To see which CRAN and Bioconductor packages are supported, use
#' [futurize_supported_packages()].
#' To see which functions a specific package supports, use
#' [futurize_supported_functions()].
#'
#' @aliases fz
#' @export
futurize <- function(expr, substitute = TRUE, options = futurize_options(...), ..., when = TRUE, eval = TRUE, envir = parent.frame()) {
  if (substitute) expr <- substitute(expr)

  if (!missing(options) && ...length() > 0L) {
    stop(sprintf("futurize() argument 'options' must not be specified together with other options (%s); specify them all via futurize_options() instead", commaq(...names())), call. = FALSE)
  }

  debug <- isDebugEnabled()
  if (debug) {
    mdebug_push("futurize() ...")
    on.exit(mdebug_pop())
  }

  disable <- !isTRUE(getOption("futurize.enable", TRUE))
  
  ## Not futurizing, e.g. futurize(when = FALSE), futurize(FALSE), or
  ## options(futurize.enable = FALSE)?
  if (disable || !isTRUE(when) || !isTRUE(transpile(NA, type = "futurize::add-on"))) {
    return(transpile(expr, substitute = FALSE, options = options, when = when, eval = eval, disable = disable, type = "futurize::add-on", envir = envir, what = "futurize", debug = debug))
  }

  ## If called while evaluating an outer futurize() call, e.g. as part of
  ## its arguments, then make sure the options of the outer call do not
  ## override the options of this call. Disposable options set by others,
  ## e.g. %seed%, are left as-is.
  if (identical(attr(getOption("future.disposable"), "dispose"), FALSE)) {
    outer_oopts <- options(future.disposable = NULL)
    on.exit(options(outer_oopts), add = TRUE)
  }

  ## Adjust RNG-misuse warnings and errors to suggest futurize() options
  rng_warned <- FALSE
  withCallingHandlers({
    transpile(expr, substitute = FALSE, options = options, when = when, eval = eval, disable = disable, type = "futurize::add-on", envir = envir, what = "futurize", debug = debug)
  }, RngFutureCondition = function(cond) {
    if (inherits(cond, "warning")) {
      if (rng_warned) {
        invokeRestart("muffleWarning")
      }
      rng_warned <<- TRUE
    }
    cond2 <- futurize_rng_condition(cond)
    if (is.null(cond2)) return()
    if (inherits(cond2, "warning")) {
      warning(cond2)
      invokeRestart("muffleWarning")
    } else if (inherits(cond2, "error")) {
      stop(cond2)
    }
  })
} ## futurize()
class(futurize) <- c("transpiler", class(futurize))


#' @export
fz <- futurize


#' Rewrite an RNG-misuse condition to suggest futurize() options
#'
#' @param cond An `RngFutureCondition`.
#'
#' @return
#' A modified copy of `cond`, where the instructions on how to fix or
#' disable the RNG check refer to `futurize(rng = TRUE)` and
#' `futurize(rng = NA)`. If `cond` has already been rewritten, e.g. by
#' a nested futurize() call, then NULL is returned.
#'
#' @details
#' We cannot rely on future labels to identify futures created by
#' futurize(), because the user may override the default `fz:` labels
#' via `futurize(label = ...)`.
#'
#' @noRd
futurize_rng_condition <- function(cond) {
  msg <- conditionMessage(cond)
  if (grepl("futurize(rng = TRUE)", msg, fixed = TRUE)) return(NULL)

  ## Hide backend implementation details in the leading description
  msg <- sub(
    "^UNRELIABLE VALUE: .*? unexpectedly generated random numbers",
    "UNRELIABLE VALUE: A futurized call unexpectedly generated random numbers",
    msg
  )

  ## future's default message refers to future() argument 'seed'
  msg <- sub(" without specifying argument 'seed'", " without declaring so", msg, fixed = TRUE)

  advice <- "To fix this, use 'futurize(rng = TRUE)'. This ensures that proper, parallel-safe random numbers are produced. To disable this check, use 'futurize(rng = NA)'."
  pattern <- "To fix this,.*$"
  if (grepl(pattern, msg)) {
    msg <- sub(pattern, advice, msg)
  } else {
    msg <- paste(msg, advice)
  }
  cond[["message"]] <- msg
  cond
}
