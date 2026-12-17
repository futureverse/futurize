# Parallelize 'semTools' functions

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
[`library`](https://rdrr.io/r/base/library.html)`(`[`semTools`](https://github.com/simsem/semTools/wiki)`)`\
\
`HS.model`` ``<-`` ``' visual  =~ x1 + x2 + x3`\
`              textual =~ x4 + x5 + x6`\
`              speed   =~ x7 + x8 + x9 '`\
`fit.config`` ``<-`` `[`cfa`](https://rdrr.io/pkg/lavaan/man/cfa.html)`(``HS.model``, data ``=`` ``HolzingerSwineford1939``, group ``=`` ``"school"``)`\
`fit.metric`` ``<-`` `[`cfa`](https://rdrr.io/pkg/lavaan/man/cfa.html)`(``HS.model``, data ``=`` ``HolzingerSwineford1939``, group ``=`` ``"school"``,`\
`                  group.equal ``=`` ``"loadings"``)`\
\
`res`` ``<-`` `[`permuteMeasEq`](https://rdrr.io/pkg/semTools/man/permuteMeasEq.html)`(``nPermute ``=`` ``100``, con ``=`` ``fit.metric``, uncon ``=`` ``fit.config``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Introduction

This vignette demonstrates how to use this approach to parallelize
**[semTools](https://cran.r-project.org/package=semTools)** functions
such as
[`permuteMeasEq()`](https://rdrr.io/pkg/semTools/man/permuteMeasEq.html)
and
[`parcelAllocation()`](https://rdrr.io/pkg/semTools/man/parcelAllocation.html).

The **[semTools](https://cran.r-project.org/package=semTools)** package
provides useful tools for structural equation modeling (SEM) built on
top of **[lavaan](https://cran.r-project.org/package=lavaan)**,
including permutation randomization tests of measurement equivalence and
random item-to-parcel allocation. Because these procedures refit SEM
models hundreds or thousands of times, running them in parallel can
substantially reduce execution time.

### Example: Permutation randomization test of measurement equivalence

The
[`permuteMeasEq()`](https://rdrr.io/pkg/semTools/man/permuteMeasEq.html)
function performs permutation randomization tests of measurement
equivalence across groups. For example:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`semTools`](https://github.com/simsem/semTools/wiki)`)`\
\
`HS.model`` ``<-`` ``' visual  =~ x1 + x2 + x3`\
`              textual =~ x4 + x5 + x6`\
`              speed   =~ x7 + x8 + x9 '`\
`fit.config`` ``<-`` `[`cfa`](https://rdrr.io/pkg/lavaan/man/cfa.html)`(``HS.model``, data ``=`` ``HolzingerSwineford1939``, group ``=`` ``"school"``)`\
`fit.metric`` ``<-`` `[`cfa`](https://rdrr.io/pkg/lavaan/man/cfa.html)`(``HS.model``, data ``=`` ``HolzingerSwineford1939``, group ``=`` ``"school"``,`\
`                  group.equal ``=`` ``"loadings"``)`\
\
`res`` ``<-`` `[`permuteMeasEq`](https://rdrr.io/pkg/semTools/man/permuteMeasEq.html)`(``nPermute ``=`` ``100``, con ``=`` ``fit.metric``, uncon ``=`` ``fit.config``)`

Here
[`permuteMeasEq()`](https://rdrr.io/pkg/semTools/man/permuteMeasEq.html)
evaluates sequentially. To run in parallel, pipe to
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`semTools`](https://github.com/simsem/semTools/wiki)`)`\
\
`res`` ``<-`` `[`permuteMeasEq`](https://rdrr.io/pkg/semTools/man/permuteMeasEq.html)`(``nPermute ``=`` ``100``, con ``=`` ``fit.metric``, uncon ``=`` ``fit.config``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

This will distribute the permutation replications across the available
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

## Supported Functions

The following **semTools** functions are supported by
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

- [`parcelAllocation()`](https://rdrr.io/pkg/semTools/man/parcelAllocation.html)
  with `rng = TRUE` as the default \[requires **lavaan** (\>=
  0.7-4.3505)\]
- [`permuteMeasEq()`](https://rdrr.io/pkg/semTools/man/permuteMeasEq.html)
  with `rng = TRUE` as the default
