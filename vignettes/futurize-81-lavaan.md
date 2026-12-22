<!--
%\VignetteIndexEntry{Parallelize 'lavaan' functions}
%\VignetteAuthor{Henrik Bengtsson}
%\VignetteKeyword{R}
%\VignetteKeyword{package}
%\VignetteKeyword{lavaan}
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
library(lavaan)

HS.model <- ' visual  =~ x1 + x2 + x3
              textual =~ x4 + x5 + x6
              speed   =~ x7 + x8 + x9 '
fit <- cfa(HS.model, data = HolzingerSwineford1939)

boot <- bootstrapLavaan(fit, R = 100) |> futurize()
```

# Introduction

This vignette demonstrates how to use this approach to parallelize
**[lavaan]** functions such as `bootstrapLavaan()`, `lavBootstrap()`,
`cfaList()`, `semList()`, `lavaanList()`, `lavSimulate()`, and
`lavPredict()`.

The **[lavaan]** package provides tools for latent variable modeling,
including confirmatory factor analysis (CFA), structural equation
modeling (SEM), and latent growth curve models. Bootstrapping,
multi-dataset fitting, Monte Carlo simulation, and ordinal factor
score prediction can all be computationally intensive and benefit from
parallel execution.

## Example: Bootstrapping a CFA model

The `bootstrapLavaan()` function (and its alias `lavBootstrap()`)
performs bootstrapping for a fitted **lavaan** model. For example:

```r
library(lavaan)

HS.model <- ' visual  =~ x1 + x2 + x3
              textual =~ x4 + x5 + x6
              speed   =~ x7 + x8 + x9 '
fit <- cfa(HS.model, data = HolzingerSwineford1939)

boot <- bootstrapLavaan(fit, R = 100)
```

Here `bootstrapLavaan()` evaluates sequentially. To run in parallel,
pipe to `futurize()`:

```r
library(futurize)
library(lavaan)

boot <- bootstrapLavaan(fit, R = 100) |> futurize()
```

This will distribute the bootstrap replicates across the available
parallel workers, given that we have set up parallel workers, e.g.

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

## Example: Fitting models across multiple datasets

The `cfaList()`, `semList()`, and `lavaanList()` functions fit a model
across a list of datasets (for example, multiply imputed datasets):

```r
library(futurize)
plan(multisession)
library(lavaan)

dlist <- list(
  HolzingerSwineford1939[1:150, ],
  HolzingerSwineford1939[151:301, ]
)
fit_list <- cfaList(HS.model, dataList = dlist) |> futurize()
```

# Supported Functions

The following **lavaan** functions are supported by `futurize()`:

* `bootstrapLavaan()` with `rng = TRUE` as the default
* `cfa()` (e.g. with `se = "bootstrap"`) with `rng = TRUE` as the default [requires **lavaan** (>= 0.7-4.3505)]
* `cfaList()` with `rng = TRUE` as the default
* `growth()` (e.g. with `se = "bootstrap"`) with `rng = TRUE` as the default [requires **lavaan** (>= 0.7-4.3505)]
* `lavaan()` (e.g. with `se = "bootstrap"`) with `rng = TRUE` as the default [requires **lavaan** (>= 0.7-4.3505)]
* `lavaanList()` with `rng = TRUE` as the default
* `lavBootstrap()` with `rng = TRUE` as the default
* `lavPredict()`
* `lavSimulate()` with `rng = TRUE` as the default
* `sem()` (e.g. with `se = "bootstrap"`) with `rng = TRUE` as the default [requires **lavaan** (>= 0.7-4.3505)]
* `semList()` with `rng = TRUE` as the default

[lavaan]: https://cran.r-project.org/package=lavaan
[other parallel backends]: https://www.futureverse.org/backends.html
