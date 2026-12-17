# Parallelize 'lavaan' functions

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
[`library`](https://rdrr.io/r/base/library.html)`(`[`lavaan`](https://lavaan.ugent.be)`)`\
\
`HS.model`` ``<-`` ``' visual  =~ x1 + x2 + x3`\
`              textual =~ x4 + x5 + x6`\
`              speed   =~ x7 + x8 + x9 '`\
`fit`` ``<-`` `[`cfa`](https://rdrr.io/pkg/lavaan/man/cfa.html)`(``HS.model``, data ``=`` ``HolzingerSwineford1939``)`\
\
`boot`` ``<-`` `[`bootstrapLavaan`](https://rdrr.io/pkg/lavaan/man/bootstrap.html)`(``fit``, R ``=`` ``100``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Introduction

This vignette demonstrates how to use this approach to parallelize
**[lavaan](https://cran.r-project.org/package=lavaan)** functions such
as [`bootstrapLavaan()`](https://rdrr.io/pkg/lavaan/man/bootstrap.html),
[`lavBootstrap()`](https://rdrr.io/pkg/lavaan/man/bootstrap.html),
[`cfaList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html),
[`semList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html),
[`lavaanList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html),
[`lavSimulate()`](https://rdrr.io/pkg/lavaan/man/lavSimulate.html), and
[`lavPredict()`](https://rdrr.io/pkg/lavaan/man/lavPredict.html).

The **[lavaan](https://cran.r-project.org/package=lavaan)** package
provides tools for latent variable modeling, including confirmatory
factor analysis (CFA), structural equation modeling (SEM), and latent
growth curve models. Bootstrapping, multi-dataset fitting, Monte Carlo
simulation, and ordinal factor score prediction can all be
computationally intensive and benefit from parallel execution.

### Example: Bootstrapping a CFA model

The [`bootstrapLavaan()`](https://rdrr.io/pkg/lavaan/man/bootstrap.html)
function (and its alias
[`lavBootstrap()`](https://rdrr.io/pkg/lavaan/man/bootstrap.html))
performs bootstrapping for a fitted **lavaan** model. For example:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lavaan`](https://lavaan.ugent.be)`)`\
\
`HS.model`` ``<-`` ``' visual  =~ x1 + x2 + x3`\
`              textual =~ x4 + x5 + x6`\
`              speed   =~ x7 + x8 + x9 '`\
`fit`` ``<-`` `[`cfa`](https://rdrr.io/pkg/lavaan/man/cfa.html)`(``HS.model``, data ``=`` ``HolzingerSwineford1939``)`\
\
`boot`` ``<-`` `[`bootstrapLavaan`](https://rdrr.io/pkg/lavaan/man/bootstrap.html)`(``fit``, R ``=`` ``100``)`

Here
[`bootstrapLavaan()`](https://rdrr.io/pkg/lavaan/man/bootstrap.html)
evaluates sequentially. To run in parallel, pipe to
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lavaan`](https://lavaan.ugent.be)`)`\
\
`boot`` ``<-`` `[`bootstrapLavaan`](https://rdrr.io/pkg/lavaan/man/bootstrap.html)`(``fit``, R ``=`` ``100``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

This will distribute the bootstrap replicates across the available
parallel workers, given that we have set up parallel workers, e.g.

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

### Example: Fitting models across multiple datasets

The [`cfaList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html),
[`semList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html), and
[`lavaanList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html)
functions fit a model across a list of datasets (for example, multiply
imputed datasets):

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lavaan`](https://lavaan.ugent.be)`)`\
\
`dlist`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  ``HolzingerSwineford1939``[``1``:``150``, ``]``,`\
`  ``HolzingerSwineford1939``[``151``:``301``, ``]`\
`)`\
`fit_list`` ``<-`` `[`cfaList`](https://rdrr.io/pkg/lavaan/man/lavaanList.html)`(``HS.model``, dataList ``=`` ``dlist``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Supported Functions

The following **lavaan** functions are supported by
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

- [`bootstrapLavaan()`](https://rdrr.io/pkg/lavaan/man/bootstrap.html)
  with `rng = TRUE` as the default
- [`cfa()`](https://rdrr.io/pkg/lavaan/man/cfa.html) (e.g. with
  `se = "bootstrap"`) with `rng = TRUE` as the default \[requires
  **lavaan** (\>= 0.7-4.3505)\]
- [`cfaList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html) with
  `rng = TRUE` as the default
- [`growth()`](https://rdrr.io/pkg/lavaan/man/growth.html) (e.g. with
  `se = "bootstrap"`) with `rng = TRUE` as the default \[requires
  **lavaan** (\>= 0.7-4.3505)\]
- [`lavaan()`](https://rdrr.io/pkg/lavaan/man/lavaan.html) (e.g. with
  `se = "bootstrap"`) with `rng = TRUE` as the default \[requires
  **lavaan** (\>= 0.7-4.3505)\]
- [`lavaanList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html) with
  `rng = TRUE` as the default
- [`lavBootstrap()`](https://rdrr.io/pkg/lavaan/man/bootstrap.html) with
  `rng = TRUE` as the default
- [`lavPredict()`](https://rdrr.io/pkg/lavaan/man/lavPredict.html)
- [`lavSimulate()`](https://rdrr.io/pkg/lavaan/man/lavSimulate.html)
  with `rng = TRUE` as the default
- [`sem()`](https://rdrr.io/pkg/lavaan/man/sem.html) (e.g. with
  `se = "bootstrap"`) with `rng = TRUE` as the default \[requires
  **lavaan** (\>= 0.7-4.3505)\]
- [`semList()`](https://rdrr.io/pkg/lavaan/man/lavaanList.html) with
  `rng = TRUE` as the default
