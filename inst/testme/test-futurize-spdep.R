#' @tags skip_on_cran  ## to limit total check time
#' @tags pkg-spdep
if (requireNamespace("spdep") && getRversion() >= "4.4.0") {
library(futurize)
library(spdep)
fcns <- tryCatch({
  futurize::futurize_supported_functions("spdep")
}, error = identity)
print(fcns)
stopifnot(is.character(fcns), length(fcns) > 0L)
options(future.rng.onMisuse = "error")

plan(multisession)

data(oldcol, package = "spdep")
lw <- nb2listw(COL.nb, style = "W")
lwB <- nb2listw(COL.nb, style = "B")
x <- COL.OLD$CRIME
y <- COL.OLD$INC

## -------------------------------------------------------------------
## boot-based Monte Carlo tests (parallelized when return_boot = TRUE)
## -------------------------------------------------------------------
message("moran.mc() ...")
set.seed(42)
m_truth <- moran.mc(x, lw, nsim = 19, return_boot = TRUE)
set.seed(42)
m <- moran.mc(x, lw, nsim = 19, return_boot = TRUE) |> futurize_and_verify()
stopifnot(identical(class(m), class(m_truth)), all.equal(m$t0, m_truth$t0))
message("moran.mc() ... done")

message("geary.mc() ...")
set.seed(42)
g_truth <- geary.mc(x, lw, nsim = 19, return_boot = TRUE)
set.seed(42)
g <- geary.mc(x, lw, nsim = 19, return_boot = TRUE) |> futurize_and_verify()
stopifnot(identical(class(g), class(g_truth)), all.equal(g$t0, g_truth$t0))
message("geary.mc() ... done")

message("lee.mc() ...")
set.seed(42)
l_truth <- lee.mc(x, y, lw, nsim = 19, return_boot = TRUE)
set.seed(42)
l <- lee.mc(x, y, lw, nsim = 19, return_boot = TRUE) |> futurize_and_verify()
stopifnot(identical(class(l), class(l_truth)), all.equal(l$t0, l_truth$t0))
message("lee.mc() ... done")

message("moran_bv() ...")
set.seed(42)
mbv_truth <- moran_bv(x, y, lw, nsim = 19)
set.seed(42)
mbv <- moran_bv(x, y, lw, nsim = 19) |> futurize_and_verify()
stopifnot(identical(class(mbv), class(mbv_truth)), all.equal(mbv$t0, mbv_truth$t0))
message("moran_bv() ... done")

message("normalized.moran.mc() ...")
set.seed(42)
nm_truth <- normalized.moran.mc(x, lw, nsim = 19, return_boot = TRUE)
set.seed(42)
nm <- normalized.moran.mc(x, lw, nsim = 19, return_boot = TRUE) |> futurize_and_verify()
stopifnot(identical(class(nm), class(nm_truth)), all.equal(nm$t0, nm_truth$t0))
message("normalized.moran.mc() ... done")

message("sp.mantel.mc() ...")
set.seed(42)
sm_truth <- sp.mantel.mc(x, lw, nsim = 19, return_boot = TRUE)
set.seed(42)
sm <- sp.mantel.mc(x, lw, nsim = 19, return_boot = TRUE) |> futurize_and_verify()
stopifnot(identical(class(sm), class(sm_truth)), all.equal(sm$t0, sm_truth$t0))
message("sp.mantel.mc() ... done")

message("EBImoran.mc() ...")
set.seed(42)
ebi_truth <- EBImoran.mc(round(x), round(y) + 10, lw, nsim = 19, return_boot = TRUE)
set.seed(42)
ebi <- EBImoran.mc(round(x), round(y) + 10, lw, nsim = 19, return_boot = TRUE) |> futurize_and_verify()
stopifnot(identical(class(ebi), class(ebi_truth)), all.equal(ebi$t0, ebi_truth$t0))
message("EBImoran.mc() ... done")

## -------------------------------------------------------------------
## LISA permutation tests (run_perm)
## -------------------------------------------------------------------
message("localmoran_perm() ...")
set.seed(42)
lm_truth <- localmoran_perm(x, lw, nsim = 19)
set.seed(42)
lm_res <- localmoran_perm(x, lw, nsim = 19) |> futurize_and_verify()
stopifnot(identical(class(lm_res), class(lm_truth)), all.equal(lm_res[, 1], lm_truth[, 1]))
message("localmoran_perm() ... done")

message("localG_perm() ...")
set.seed(42)
lg_truth <- localG_perm(x, lw, nsim = 19)
set.seed(42)
lg_res <- localG_perm(x, lw, nsim = 19) |> futurize_and_verify()
stopifnot(identical(class(lg_res), class(lg_truth)), all.equal(as.numeric(lg_res), as.numeric(lg_truth)))
message("localG_perm() ... done")

message("localC_perm() ...")
set.seed(42)
lc_truth <- localC_perm(x, lw, nsim = 19)
set.seed(42)
lc_res <- localC_perm(x, lw, nsim = 19) |> futurize_and_verify()
stopifnot(identical(class(lc_res), class(lc_truth)), all.equal(as.numeric(lc_res), as.numeric(lc_truth)))
message("localC_perm() ... done")

message("localmoran_bv() ...")
set.seed(42)
lmbv_truth <- localmoran_bv(x, y, lw, nsim = 19)
set.seed(42)
lmbv_res <- localmoran_bv(x, y, lw, nsim = 19) |> futurize_and_verify()
stopifnot(identical(class(lmbv_res), class(lmbv_truth)), all.equal(lmbv_res[, 1], lmbv_truth[, 1]))
message("localmoran_bv() ... done")

message("local_joincount_uni() ...")
fx <- factor(ifelse(x > median(x), "H", "L"))
set.seed(42)
ljc_truth <- local_joincount_uni(fx, "H", lwB, nsim = 19)
set.seed(42)
ljc_res <- local_joincount_uni(fx, "H", lwB, nsim = 19) |> futurize_and_verify()
stopifnot(identical(class(ljc_res), class(ljc_truth)), all.equal(ljc_res$BB, ljc_truth$BB))
message("local_joincount_uni() ... done")

message("licd_multi() ...")
set.seed(42)
licd_truth <- suppressWarnings(licd_multi(fx, lw, nsim = 19))
set.seed(42)
licd_res <- suppressWarnings(licd_multi(fx, lw, nsim = 19) |> futurize_and_verify())
stopifnot(identical(class(licd_res), class(licd_truth)), identical(names(licd_res), names(licd_truth)))
message("licd_multi() ... done")

## -------------------------------------------------------------------
## Deterministic clusterApply / parLapply functions
## -------------------------------------------------------------------
lm.obj <- lm(CRIME ~ INC + HOVAL, data = COL.OLD)

message("localmoran.exact() ...")
lme_truth <- localmoran.exact(lm.obj, nb = COL.nb)
lme_res <- localmoran.exact(lm.obj, nb = COL.nb) |> futurize_and_verify()
stopifnot(identical(class(lme_res), class(lme_truth)), all.equal(lme_res, lme_truth))
message("localmoran.exact() ... done")

message("localmoran.exact.alt() ...")
lmea_truth <- localmoran.exact.alt(lm.obj, nb = COL.nb)
lmea_res <- localmoran.exact.alt(lm.obj, nb = COL.nb) |> futurize_and_verify()
stopifnot(identical(class(lmea_res), class(lmea_truth)), all.equal(lmea_res, lmea_truth))
message("localmoran.exact.alt() ... done")

message("nbcosts() and prunecost() ...")
set.seed(42)
nb_big <- cell2nb(18, 18)
dat_big <- data.frame(x = rnorm(324), y = rnorm(324))

nbc_truth <- nbcosts(nb_big, dat_big)
nbc_res <- nbcosts(nb_big, dat_big) |> futurize_and_verify()
stopifnot(identical(class(nbc_res), class(nbc_truth)), all.equal(nbc_res, nbc_truth))

mst_big <- mstree(nb2listw(nb_big, style = "B", glist = nbc_truth))
pc_truth <- prunecost(mst_big[, 1:2], dat_big)
pc_res <- prunecost(mst_big[, 1:2], dat_big) |> futurize_and_verify()
stopifnot(identical(class(pc_res), class(pc_truth)), all.equal(pc_res, pc_truth))
message("nbcosts() and prunecost() ... done")

## -------------------------------------------------------------------
## localmoran.sad(): requires spdep (>= 1.4-4)
## See https://github.com/r-spatial/spdep/issues/189
## -------------------------------------------------------------------
spdep_version <- package_version(getNamespaceVersion("spdep"))
if (spdep_version >= "1.4-4") {
  stopifnot("localmoran.sad" %in% fcns)

  message("localmoran.sad() ...")
  lms_truth <- localmoran.sad(lm.obj, nb = COL.nb)
  lms_res <- localmoran.sad(lm.obj, nb = COL.nb) |> futurize_and_verify()
  stopifnot(identical(class(lms_res), class(lms_truth)), all.equal(lms_res, lms_truth))
  message("localmoran.sad() ... done")
} else {
  stopifnot(!"localmoran.sad" %in% fcns)
}

## -------------------------------------------------------------------
## LOSH.mc(): requires spdep (>= 1.4-4)
## See https://github.com/r-spatial/spdep/pull/190
## -------------------------------------------------------------------
if (spdep_version >= "1.4-4") {
  stopifnot("LOSH.mc" %in% fcns)

  message("LOSH.mc() ...")
  set.seed(42)
  losh_truth <- LOSH.mc(x, lw, nsim = 19)
  set.seed(42)
  losh <- LOSH.mc(x, lw, nsim = 19) |> futurize_and_verify()
  stopifnot(identical(class(losh), class(losh_truth)), all.equal(losh[, "Hi"], losh_truth[, "Hi"]))
  message("LOSH.mc() ... done")
} else {
  stopifnot(!"LOSH.mc" %in% fcns)
}

## Verify spdep global options were properly restored
stopifnot(is.null(spdep::get.ClusterOption()))
stopifnot(is.null(spdep::get.coresOption()))

plan(sequential)
} ## if (requireNamespace("spdep") && getRversion() >= "4.4.0")
