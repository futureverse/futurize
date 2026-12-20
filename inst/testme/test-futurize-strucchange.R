#' @tags pkg-strucchange
if (requireNamespace("strucchange") && requireNamespace("doFuture")) {
library(futurize)
fcns <- tryCatch({
  futurize::futurize_supported_functions("strucchange")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

data("Nile")

bp_truth <- strucchange::breakpoints(Nile ~ 1)
print(bp_truth)

## Namespace-qualified call without attaching 'strucchange'
stopifnot(!"package:strucchange" %in% search())
bp_ns <- strucchange::breakpoints(Nile ~ 1) |> futurize_and_verify()

library(strucchange)
bp <- breakpoints(Nile ~ 1) |> futurize_and_verify()
print(bp)

common <- setdiff(names(bp), c("RSS", "extract.breaks", "extend.RSS.table", "nobs", "call", "datatsp"))
stopifnot(
  all.equal(bp_ns[common], bp_truth[common]),
  all.equal(bp[common], bp_truth[common])
)

plan(sequential)
} ## if (requireNamespace("strucchange"))
