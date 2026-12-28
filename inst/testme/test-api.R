library(futurize)

# --------------------------------------------------------------------
# futurize()
# --------------------------------------------------------------------
message("futurize(NA):")
res <- futurize(NA)
print(res)
stopifnot(isTRUE(res))

message("futurize(FALSE):")
res <- futurize(FALSE)
print(res)
stopifnot(isTRUE(res))

message("futurize(TRUE):")
res <- futurize(TRUE)
print(res)
stopifnot(isFALSE(res))

if (requireNamespace("future.apply", quietly = TRUE)) {
  message("futurize(when = FALSE):")
  y_truth <- lapply(1:3, identity)
  y <- lapply(1:3, identity) |> futurize(when = FALSE)
  stopifnot(identical(y, y_truth))
  y <- lapply(1:3, identity) |> futurize(when = TRUE)
  stopifnot(identical(y, y_truth))
  expr <- lapply(1:3, identity) |> futurize(when = FALSE, eval = FALSE)
  print(expr)

  message("print() futurized call with NULL argument:")
  expr <- lapply(1:3, identity) |> futurize(seed = NULL, eval = FALSE)
  stopifnot("future.seed" %in% names(expr), is.null(expr[["future.seed"]]))
  print(expr)

  message("print() futurized calls wrapped in { ... } and ( ... ):")
  expr_brace <- { lapply(1:3, identity) } |> futurize(eval = FALSE)
  res <- print(expr_brace)
  stopifnot(identical(res, expr_brace))

  expr_paren <- ( lapply(1:3, identity) ) |> futurize(eval = FALSE)
  res <- print(expr_paren)
  stopifnot(identical(res, expr_paren))
}

## Cannot futurize non-calls
res <- tryCatch(base::pi |> futurize::futurize(), error = identity)
print(res)
stopifnot(inherits(res, "error"))

## Cannot futurize non-calls
res <- tryCatch(quote(1 + 2) |> futurize::futurize(), error = identity)
print(res)
stopifnot(inherits(res, "error"))

## Cannot futurize non-existing functions
res <- tryCatch(futurize:::unknown |> futurize::futurize(), error = identity)
print(res)
stopifnot(inherits(res, "error"))

## Cannot futurize non-existing infix operators
res <- tryCatch(futurize:::`%unknown%` |> futurize::futurize(), error = identity)
print(res)
stopifnot(inherits(res, "error"))

## Cannot futurize non-supported functions
res <- tryCatch(futurize:::futurize_supported_packages() |> futurize::futurize(), error = identity)
print(res)
stopifnot(inherits(res, "error"))

## Cannot futurize private functions
res <- tryCatch(futurize:::import_future() |> futurize::futurize(), error = identity)
print(res)
stopifnot(inherits(res, "error"))

## Cannot futurize functions that are not part of a package
my_fcn <- function(x) x
res <- tryCatch(my_fcn(1) |> futurize::futurize(), error = identity)
print(res)
stopifnot(
  inherits(res, "error"),
  !grepl("Please install", conditionMessage(res)),
  grepl("not part of a package", conditionMessage(res))
)

res <- local({
  my_local_fcn <- function(x) x
  tryCatch(my_local_fcn(1) |> futurize::futurize(), error = identity)
})
print(res)
stopifnot(
  inherits(res, "error"),
  !grepl("Please install", conditionMessage(res)),
  grepl("not part of a package", conditionMessage(res))
)

## Cannot futurize S3 methods that are not supported, which should
## give an informative error naming the method and its package
if (requireNamespace("future.apply", quietly = TRUE)) {
  fit <- lm(dist ~ speed, data = cars)
  res <- tryCatch(summary(fit) |> futurize::futurize(), error = identity)
  print(res)
  stopifnot(
    inherits(res, "error"),
    grepl("summary.lm()", conditionMessage(res), fixed = TRUE),
    grepl("stats", conditionMessage(res), fixed = TRUE)
  )
}

## Cannot futurize expressions that are not function calls
x <- 1:3
exprs <- list(
  quote(x),
  quote(42),
  quote({ x }),
  quote({}),
  quote(( x )),
  quote(identity(x)),
  quote(local(x)),
  quote(suppressWarnings({ x }))
)
for (expr in exprs) {
  res <- tryCatch(futurize::futurize(expr, substitute = FALSE), error = identity)
  print(res)
  stopifnot(
    inherits(res, "error"),
    grepl("not a function call", conditionMessage(res), fixed = TRUE)
  )
}


# --------------------------------------------------------------------
# futurize_options()
# --------------------------------------------------------------------
message("*** futurize_options() - specified tracking")
opts <- futurize_options(seed = TRUE)
stopifnot("seed" %in% attr(opts, "specified"))
stopifnot(!("globals" %in% attr(opts, "specified")))

opts <- futurize_options(seed = TRUE, globals = FALSE, packages = "foo",
                         stdout = FALSE, conditions = "warning",
                         scheduling = 2.0, chunk_size = 10L)
specified <- attr(opts, "specified")
stopifnot(all(c("seed", "globals", "packages", "stdout", "conditions",
                "scheduling", "chunk_size") %in% specified))

opts <- futurize_options(extra_opt = 42)
stopifnot("extra_opt" %in% attr(opts, "specified"))


# --------------------------------------------------------------------
# futurize() options must be specified either via 'options' or '...'
# --------------------------------------------------------------------
exprs <- list(
  quote(futurize(lapply(1:2, identity), options = futurize_options(rng = TRUE), rng = FALSE)),
  quote(futurize(lapply(1:2, identity), options = futurize_options(rng = TRUE), rng = FALSE, eval = FALSE)),
  quote(futurize(lapply(1:2, identity), options = list(), label = "abc", rng = FALSE))
)
for (expr in exprs) {
  print(expr)
  res <- tryCatch(eval(expr), error = identity)
  print(res)
  stopifnot(
    inherits(res, "error"),
    grepl("'options'", conditionMessage(res), fixed = TRUE),
    grepl("rng", conditionMessage(res), fixed = TRUE)
  )
}

## Arguments that are not future options may be combined with 'options'
y <- futurize(lapply(1:2, identity), options = futurize_options(rng = TRUE), when = FALSE)
stopifnot(identical(y, list(1L, 2L)))


# --------------------------------------------------------------------
# futurize_supported_packages() and futurize_supported_functions()
# --------------------------------------------------------------------
pkgs <- futurize_supported_packages()
print(pkgs)

## Assert that there are not clashes between supported packages
pkgs <- futurize_supported_packages()
stopifnot(all(c("base", "stats") %in% pkgs))

if (requireNamespace("future.apply", quietly = TRUE)) {
  for (pkg in rep(c("base", "stats"), times = 2L)) {
    cat(sprintf("Package %s:\n", pkg))
    fcns <- tryCatch({
      futurize::futurize_supported_functions(pkg)
    }, error = identity)
    print(fcns)
    stopifnot(is.character(fcns), length(fcns) > 0L)
  }
}

