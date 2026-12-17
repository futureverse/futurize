# Parallelize 'scran' functions

![The 'scran' logo](../reference/figures/scran-logo.webp)+ ![The
'futurize' hexlogo](../reference/figures/futurize-logo.webp)= ![The
'future' logo](../reference/figures/future-logo.webp)

The **futurize** package allows you to easily turn sequential code into
parallel code by piping the sequential code to the
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md)
function. Easy!

## TL;DR

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scran`](https://github.com/MarioniLab/scran/)`)`\
\
`sce`` ``<-`` ``scuttle``::`[`logNormCounts`](https://rdrr.io/pkg/scuttle/man/logNormCounts.html)`(``sce``)`\
`dec`` ``<-`` `[`modelGeneVar`](https://rdrr.io/pkg/scran/man/modelGeneVar.html)`(``sce``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`\
`markers`` ``<-`` `[`scoreMarkers`](https://rdrr.io/pkg/scran/man/scoreMarkers.html)`(``sce``, groups ``=`` ``clusters``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Introduction

This vignette demonstrates how to use this approach to parallelize
**[scran](https://bioconductor.org/packages/scran/)** functions such as
[`scoreMarkers()`](https://rdrr.io/pkg/scran/man/scoreMarkers.html),
[`findMarkers()`](https://rdrr.io/pkg/scran/man/findMarkers.html),
[`modelGeneVar()`](https://rdrr.io/pkg/scran/man/modelGeneVar.html),
[`cyclone()`](https://rdrr.io/pkg/scran/man/cyclone.html),
[`correlatePairs()`](https://rdrr.io/pkg/scran/man/correlatePairs.html),
and [`quickCluster()`](https://rdrr.io/pkg/scran/man/quickCluster.html).

The **[scran](https://bioconductor.org/packages/scran/)** package
provides methods for low-level analysis of single-cell RNA-seq data in
Bioconductor, including variance modeling, marker gene detection,
cell-cycle phase assignment, gene-pair correlation testing, and
clustering.

### Example: Variance modeling and marker detection

Consider variance modeling with
[`modelGeneVar()`](https://rdrr.io/pkg/scran/man/modelGeneVar.html) and
marker detection with
[`scoreMarkers()`](https://rdrr.io/pkg/scran/man/scoreMarkers.html):

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scran`](https://github.com/MarioniLab/scran/)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scuttle`](https://github.com/LTLA/scuttle)`)`\
\
`sce`` ``<-`` `[`mockSCE`](https://rdrr.io/pkg/scuttle/man/mockSCE.html)`(``)`\
`sce`` ``<-`` `[`logNormCounts`](https://rdrr.io/pkg/scuttle/man/logNormCounts.html)`(``sce``)`\
`groups`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``, ``"D"``)``, length.out ``=`` `[`ncol`](https://rdrr.io/pkg/BiocGenerics/man/nrow.html)`(``sce``)``)`\
\
`dec`` ``<-`` `[`modelGeneVar`](https://rdrr.io/pkg/scran/man/modelGeneVar.html)`(``sce``)`\
`markers`` ``<-`` `[`scoreMarkers`](https://rdrr.io/pkg/scran/man/scoreMarkers.html)`(``sce``, groups ``=`` ``groups``)`

Here both functions evaluate sequentially. To run them in parallel, pipe
to
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scran`](https://github.com/MarioniLab/scran/)`)`\
\
`dec`` ``<-`` `[`modelGeneVar`](https://rdrr.io/pkg/scran/man/modelGeneVar.html)`(``sce``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`\
`markers`` ``<-`` `[`scoreMarkers`](https://rdrr.io/pkg/scran/man/scoreMarkers.html)`(``sce``, groups ``=`` ``groups``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

This will distribute the computations across the available parallel
workers, given that we have set up parallel workers, e.g.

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

The following **scran** functions are supported by
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

- [`combineMarkers()`](https://rdrr.io/pkg/scran/man/combineMarkers.html)
- [`correlateNull()`](https://rdrr.io/pkg/scran/man/correlateNull.html)
- [`correlatePairs()`](https://rdrr.io/pkg/scran/man/correlatePairs.html)
- [`cyclone()`](https://rdrr.io/pkg/scran/man/cyclone.html)
- [`denoisePCA()`](https://rdrr.io/pkg/scran/man/denoisePCA.html)
- [`findMarkers()`](https://rdrr.io/pkg/scran/man/findMarkers.html)
- [`fitTrendPoisson()`](https://rdrr.io/pkg/scran/man/fitTrendPoisson.html)
- [`getDenoisedPCs()`](https://rdrr.io/pkg/scran/man/denoisePCA.html)
- [`modelGeneCV2()`](https://rdrr.io/pkg/scran/man/modelGeneCV2.html)
- [`modelGeneCV2WithSpikes()`](https://rdrr.io/pkg/scran/man/modelGeneCV2WithSpikes.html)
- [`modelGeneVar()`](https://rdrr.io/pkg/scran/man/modelGeneVar.html)
- [`modelGeneVarByPoisson()`](https://rdrr.io/pkg/scran/man/modelGeneVarByPoisson.html)
- [`modelGeneVarWithSpikes()`](https://rdrr.io/pkg/scran/man/modelGeneVarWithSpikes.html)
- [`pairwiseBinom()`](https://rdrr.io/pkg/scran/man/pairwiseBinom.html)
- [`pairwiseTTests()`](https://rdrr.io/pkg/scran/man/pairwiseTTests.html)
- [`pairwiseWilcox()`](https://rdrr.io/pkg/scran/man/pairwiseWilcox.html)
- [`quickCluster()`](https://rdrr.io/pkg/scran/man/quickCluster.html)
- [`scoreMarkers()`](https://rdrr.io/pkg/scran/man/scoreMarkers.html)
