<!--
%\VignetteIndexEntry{Parallelize 'spdep' functions}
%\VignetteAuthor{Henrik Bengtsson}
%\VignetteKeyword{R}
%\VignetteKeyword{package}
%\VignetteKeyword{spdep}
%\VignetteKeyword{vignette}
%\VignetteKeyword{futurize}
%\VignetteEngine{futurize::selfonly}
-->

<div class="logos">
<img src="../man/figures/futurize-logo.webp" alt="The 'futurize' hexlogo">
<span>=</span>
<img src="../man/figures/future-logo.webp" alt="The 'future' logo">
</div>

The **futurize** package allows you to easily turn sequential code
into parallel code by piping the sequential code to the `futurize()`
function. Easy!

# TL;DR

```r
library(futurize)
plan(multisession)
library(spdep)

data(oldcol, package = "spdep")
lw <- nb2listw(COL.nb, style = "W")

res <- localmoran_perm(COL.OLD$CRIME, lw, nsim = 999) |> futurize()
```

# Introduction

This vignette demonstrates how to use this approach to parallelize
**[spdep]** functions such as `localmoran_perm()`, `localG_perm()`,
`localC_perm()`, `moran.mc()`, `localmoran.exact()`, `nbcosts()`, and
`prunecost()`.

The **[spdep]** package provides tools for spatial dependence analysis,
spatial autocorrelation tests, local indicators of spatial association
(LISA), and spatial clustering. Permutation tests, Monte Carlo
simulations, and exact local Moran calculations can all benefit from
parallel execution.

## Example: Local Moran's I permutation test

The `localmoran_perm()` function computes local Moran's I statistics
with conditional permutation inference. For example:

```r
library(spdep)

data(oldcol, package = "spdep")
lw <- nb2listw(COL.nb, style = "W")

res <- localmoran_perm(COL.OLD$CRIME, lw, nsim = 999)
```

Here `localmoran_perm()` evaluates sequentially. To run in parallel,
pipe to `futurize()`:

```r
library(futurize)
library(spdep)

res <- localmoran_perm(COL.OLD$CRIME, lw, nsim = 999) |> futurize()
```

This temporarily configures **spdep**'s cluster options to distribute
permutations across the available parallel workers, given that we have
set up parallel workers, e.g.

```r
plan(multisession)
```

The built-in `multisession` backend parallelizes on your local
computer and works on all operating systems. There are [other parallel
backends] to choose from, including alternatives to parallelize
locally as well as distributed across remote machines, e.g.

```r
plan(future.mirai::mirai_multisession)
```

and

```r
plan(future.batchtools::batchtools_slurm)
```

## Example: Global Monte Carlo permutation tests

Global Monte Carlo tests such as `moran.mc()`, `geary.mc()`,
`lee.mc()`, `EBImoran.mc()`, `normalized.moran.mc()`, and
`sp.mantel.mc()` parallelize via **boot** when `return_boot = TRUE`:

```r
library(futurize)
plan(multisession)
library(spdep)

res <- moran.mc(COL.OLD$CRIME, lw, nsim = 999, return_boot = TRUE) |> futurize()
```

# Supported Functions

The following **spdep** functions are supported by `futurize()`:

* `EBImoran.mc()` (when `return_boot = TRUE`) with `rng = TRUE` as the default
* `geary.mc()` (when `return_boot = TRUE`) with `rng = TRUE` as the default
* `lee.mc()` (when `return_boot = TRUE`) with `rng = TRUE` as the default
* `licd_multi()` with `rng = TRUE` as the default
* `local_joincount_uni()` with `rng = TRUE` as the default
* `localC_perm()` with `rng = TRUE` as the default
* `localG_perm()` with `rng = TRUE` as the default
* `localmoran_bv()` with `rng = TRUE` as the default
* `localmoran_perm()` with `rng = TRUE` as the default
* `localmoran.exact()`
* `localmoran.exact.alt()`
* `localmoran.sad()` [requires **spdep** (>= 1.4-4)]
* `LOSH.mc()` with `rng = TRUE` as the default [requires **spdep** (>= 1.4-4)]
* `moran_bv()` with `rng = TRUE` as the default
* `moran.mc()` (when `return_boot = TRUE`) with `rng = TRUE` as the default
* `nbcosts()` (when `length(nb) >= 300`)
* `normalized.moran.mc()` (when `return_boot = TRUE`) with `rng = TRUE` as the default
* `prunecost()` (when `nrow(edges) >= 300`)
* `sp.mantel.mc()` (when `return_boot = TRUE`) with `rng = TRUE` as the default

[spdep]: https://cran.r-project.org/package=spdep
[other parallel backends]: https://www.futureverse.org/backends.html
