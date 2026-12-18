# Parallelize 'spdep' functions

![The 'futurize' hexlogo](../reference/figures/futurize-logo.webp)=
![The 'future' logo](../reference/figures/future-logo.webp)

The **futurize** package allows you to easily turn sequential code into
parallel code by piping the sequential code to the
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md)
function. Easy!

## TL;DR

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`spdep`](https://github.com/r-spatial/spdep/)`)`\
\
[`data`](https://rdrr.io/r/utils/data.html)`(``oldcol``, package ``=`` ``"spdep"``)`\
`lw`` ``<-`` `[`nb2listw`](https://r-spatial.github.io/spdep/reference/nb2listw.html)`(``COL.nb``, style ``=`` ``"W"``)`\
\
`res`` ``<-`` `[`localmoran_perm`](https://r-spatial.github.io/spdep/reference/localmoran.html)`(``COL.OLD``$``CRIME``, ``lw``, nsim ``=`` ``999``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Introduction

This vignette demonstrates how to use this approach to parallelize
**[spdep](https://cran.r-project.org/package=spdep)** functions such as
[`localmoran_perm()`](https://r-spatial.github.io/spdep/reference/localmoran.html),
[`localG_perm()`](https://r-spatial.github.io/spdep/reference/localG.html),
[`localC_perm()`](https://r-spatial.github.io/spdep/reference/localC.html),
[`moran.mc()`](https://r-spatial.github.io/spdep/reference/moran.mc.html),
[`localmoran.exact()`](https://r-spatial.github.io/spdep/reference/localmoran.exact.html),
[`nbcosts()`](https://r-spatial.github.io/spdep/reference/nbcosts.html),
and
[`prunecost()`](https://r-spatial.github.io/spdep/reference/prunecost.html).

The **[spdep](https://cran.r-project.org/package=spdep)** package
provides tools for spatial dependence analysis, spatial autocorrelation
tests, local indicators of spatial association (LISA), and spatial
clustering. Permutation tests, Monte Carlo simulations, and exact local
Moran calculations can all benefit from parallel execution.

### Example: Local Moran’s I permutation test

The
[`localmoran_perm()`](https://r-spatial.github.io/spdep/reference/localmoran.html)
function computes local Moran’s I statistics with conditional
permutation inference. For example:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`spdep`](https://github.com/r-spatial/spdep/)`)`\
\
[`data`](https://rdrr.io/r/utils/data.html)`(``oldcol``, package ``=`` ``"spdep"``)`\
`lw`` ``<-`` `[`nb2listw`](https://r-spatial.github.io/spdep/reference/nb2listw.html)`(``COL.nb``, style ``=`` ``"W"``)`\
\
`res`` ``<-`` `[`localmoran_perm`](https://r-spatial.github.io/spdep/reference/localmoran.html)`(``COL.OLD``$``CRIME``, ``lw``, nsim ``=`` ``999``)`

Here
[`localmoran_perm()`](https://r-spatial.github.io/spdep/reference/localmoran.html)
evaluates sequentially. To run in parallel, pipe to
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`spdep`](https://github.com/r-spatial/spdep/)`)`\
\
`res`` ``<-`` `[`localmoran_perm`](https://r-spatial.github.io/spdep/reference/localmoran.html)`(``COL.OLD``$``CRIME``, ``lw``, nsim ``=`` ``999``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

This temporarily configures **spdep**’s cluster options to distribute
permutations across the available parallel workers, given that we have
set up parallel workers, e.g.

\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`

The built-in `multisession` backend parallelizes on your local computer
and works on all operating systems. There are [other parallel
backends](https://www.futureverse.org/backends.html) to choose from,
including alternatives to parallelize locally as well as distributed
across remote machines, e.g.

\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``future.mirai``::`[`mirai_multisession`](https://future.mirai.futureverse.org/reference/mirai_multisession.html)`)`

and

\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``future.batchtools``::`[`batchtools_slurm`](https://future.batchtools.futureverse.org/reference/batchtools_slurm.html)`)`

### Example: Global Monte Carlo permutation tests

Global Monte Carlo tests such as
[`moran.mc()`](https://r-spatial.github.io/spdep/reference/moran.mc.html),
[`geary.mc()`](https://r-spatial.github.io/spdep/reference/geary.mc.html),
[`lee.mc()`](https://r-spatial.github.io/spdep/reference/lee.mc.html),
[`EBImoran.mc()`](https://r-spatial.github.io/spdep/reference/EBImoran.mc.html),
[`normalized.moran.mc()`](https://r-spatial.github.io/spdep/reference/normalized.moran.mc.html),
and
[`sp.mantel.mc()`](https://r-spatial.github.io/spdep/reference/sp.mantel.mc.html)
parallelize via **boot** when `return_boot = TRUE`:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`spdep`](https://github.com/r-spatial/spdep/)`)`\
\
`res`` ``<-`` `[`moran.mc`](https://r-spatial.github.io/spdep/reference/moran.mc.html)`(``COL.OLD``$``CRIME``, ``lw``, nsim ``=`` ``999``, return_boot ``=`` ``TRUE``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Supported Functions

The following **spdep** functions are supported by
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

- [`EBImoran.mc()`](https://r-spatial.github.io/spdep/reference/EBImoran.mc.html)
  (when `return_boot = TRUE`) with `rng = TRUE` as the default
- [`geary.mc()`](https://r-spatial.github.io/spdep/reference/geary.mc.html)
  (when `return_boot = TRUE`) with `rng = TRUE` as the default
- [`lee.mc()`](https://r-spatial.github.io/spdep/reference/lee.mc.html)
  (when `return_boot = TRUE`) with `rng = TRUE` as the default
- [`licd_multi()`](https://r-spatial.github.io/spdep/reference/licd_multi.html)
  with `rng = TRUE` as the default
- [`local_joincount_uni()`](https://r-spatial.github.io/spdep/reference/local_joincount_uni.html)
  with `rng = TRUE` as the default
- [`localC_perm()`](https://r-spatial.github.io/spdep/reference/localC.html)
  with `rng = TRUE` as the default
- [`localG_perm()`](https://r-spatial.github.io/spdep/reference/localG.html)
  with `rng = TRUE` as the default
- [`localmoran_bv()`](https://r-spatial.github.io/spdep/reference/localmoran_bv.html)
  with `rng = TRUE` as the default
- [`localmoran_perm()`](https://r-spatial.github.io/spdep/reference/localmoran.html)
  with `rng = TRUE` as the default
- [`localmoran.exact()`](https://r-spatial.github.io/spdep/reference/localmoran.exact.html)
- [`localmoran.exact.alt()`](https://r-spatial.github.io/spdep/reference/localmoran.exact.html)
- [`localmoran.sad()`](https://r-spatial.github.io/spdep/reference/localmoran.sad.html)
  \[requires **spdep** (\>= 1.4-4)\]
- [`LOSH.mc()`](https://r-spatial.github.io/spdep/reference/LOSH.mc.html)
  with `rng = TRUE` as the default \[requires **spdep** (\>= 1.4-4)\]
- [`moran_bv()`](https://r-spatial.github.io/spdep/reference/moran_bv.html)
  with `rng = TRUE` as the default
- [`moran.mc()`](https://r-spatial.github.io/spdep/reference/moran.mc.html)
  (when `return_boot = TRUE`) with `rng = TRUE` as the default
- [`nbcosts()`](https://r-spatial.github.io/spdep/reference/nbcosts.html)
  (when `length(nb) >= 300`)
- [`normalized.moran.mc()`](https://r-spatial.github.io/spdep/reference/normalized.moran.mc.html)
  (when `return_boot = TRUE`) with `rng = TRUE` as the default
- [`prunecost()`](https://r-spatial.github.io/spdep/reference/prunecost.html)
  (when `nrow(edges) >= 300`)
- [`sp.mantel.mc()`](https://r-spatial.github.io/spdep/reference/sp.mantel.mc.html)
  (when `return_boot = TRUE`) with `rng = TRUE` as the default
