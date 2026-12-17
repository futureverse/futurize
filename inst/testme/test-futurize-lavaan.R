#' @tags skip_on_cran  ## to limit total check time
#' @tags pkg-lavaan
if (requireNamespace("lavaan") && getRversion() >= "4.4.0") {
library(futurize)
library(lavaan)
fcns <- tryCatch({
  futurize::futurize_supported_functions("lavaan")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

HS.model <- " visual  =~ x1 + x2 + x3
              textual =~ x4 + x5 + x6
              speed   =~ x7 + x8 + x9 "

fit <- cfa(HS.model, data = HolzingerSwineford1939)

## -------------------------------------------------------------------
## bootstrapLavaan()
## -------------------------------------------------------------------
message("bootstrapLavaan() ...")

set.seed(42)
b_truth <- bootstrapLavaan(fit, R = 6L)
print(dim(b_truth))

set.seed(42)
b <- bootstrapLavaan(fit, R = 6L) |> futurize_and_verify()
print(dim(b))

stopifnot(
  identical(class(b), class(b_truth)),
  identical(dim(b), dim(b_truth)),
  identical(colnames(b), colnames(b_truth))
)

message("bootstrapLavaan() ... done")

## -------------------------------------------------------------------
## lavBootstrap()
## -------------------------------------------------------------------
message("lavBootstrap() ...")

set.seed(42)
lb_truth <- lavBootstrap(fit, R = 6L)

set.seed(42)
lb <- lavBootstrap(fit, R = 6L) |> futurize_and_verify()

stopifnot(
  identical(class(lb), class(lb_truth)),
  identical(dim(lb), dim(lb_truth)),
  identical(colnames(lb), colnames(lb_truth))
)

message("lavBootstrap() ... done")

## -------------------------------------------------------------------
## cfaList(), semList(), lavaanList()
## -------------------------------------------------------------------
message("cfaList() ...")

dlist <- list(
  HolzingerSwineford1939[1:150, ],
  HolzingerSwineford1939[151:301, ]
)

fl_truth <- cfaList(HS.model, dataList = dlist)
fl <- cfaList(HS.model, dataList = dlist) |> futurize_and_verify()

stopifnot(
  identical(class(fl), class(fl_truth)),
  all.equal(fl@ParTable$est, fl_truth@ParTable$est)
)

message("cfaList() ... done")

message("semList() ...")

sl_truth <- semList(HS.model, dataList = dlist)
sl <- semList(HS.model, dataList = dlist) |> futurize_and_verify()

stopifnot(
  identical(class(sl), class(sl_truth)),
  all.equal(sl@ParTable$est, sl_truth@ParTable$est)
)

message("semList() ... done")

message("lavaanList() ...")

ll_truth <- lavaanList(HS.model, dataList = dlist,
                       auto.var = TRUE, auto.fix.first = TRUE,
                       auto.cov.lv.x = TRUE)
ll <- lavaanList(HS.model, dataList = dlist,
                 auto.var = TRUE, auto.fix.first = TRUE,
                 auto.cov.lv.x = TRUE) |> futurize_and_verify()

stopifnot(
  identical(class(ll), class(ll_truth)),
  all.equal(ll@ParTable$est, ll_truth@ParTable$est)
)

message("lavaanList() ... done")

## -------------------------------------------------------------------
## lavSimulate()
## -------------------------------------------------------------------
message("lavSimulate() ...")

pop.model <- " visual  =~ 0.8*x1 + 0.7*x2 + 0.6*x3
               textual =~ 0.8*x4 + 0.7*x5 + 0.6*x6
               speed   =~ 0.8*x7 + 0.7*x8 + 0.6*x9 "

set.seed(42)
sim_truth <- lavSimulate(model = HS.model,
                         dataFunction.args = list(model = pop.model, sample.nobs = 100L),
                         ndat = 4L)

set.seed(42)
sim <- lavSimulate(model = HS.model,
                   dataFunction.args = list(model = pop.model, sample.nobs = 100L),
                   ndat = 4L) |> futurize_and_verify()

stopifnot(
  identical(class(sim), class(sim_truth)),
  identical(sim@meta$ndat, sim_truth@meta$ndat)
)

message("lavSimulate() ... done")

## -------------------------------------------------------------------
## lavPredict()
## -------------------------------------------------------------------
message("lavPredict() ...")

dat_ord <- HolzingerSwineford1939
dat_ord$x1 <- ordered(cut(dat_ord$x1, 3))
dat_ord$x2 <- ordered(cut(dat_ord$x2, 3))
dat_ord$x3 <- ordered(cut(dat_ord$x3, 3))
fit_ord <- cfa("visual =~ x1 + x2 + x3", data = dat_ord, estimator = "WLSMV")

pred_truth <- lavPredict(fit_ord, method = "EBM")
pred <- lavPredict(fit_ord, method = "EBM") |> futurize_and_verify()

stopifnot(
  identical(class(pred), class(pred_truth)),
  all.equal(pred, pred_truth)
)

message("lavPredict() ... done")

plan(sequential)
} ## if (requireNamespace("lavaan") && getRversion() >= "4.4.0")
