<!--
%\VignetteIndexEntry{Parallelize 'scran' functions}
%\VignetteAuthor{Henrik Bengtsson}
%\VignetteKeyword{R}
%\VignetteKeyword{package}
%\VignetteKeyword{Bioconductor}
%\VignetteKeyword{scran}
%\VignetteKeyword{vignette}
%\VignetteKeyword{futurize}
%\VignetteEngine{futurize::selfonly}
-->

<div class="logos">
<img src="../man/figures/scran-logo.webp" alt="The 'scran' logo">
<span>+</span>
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
library(scran)

sce <- scuttle::logNormCounts(sce)
dec <- modelGeneVar(sce) |> futurize()
markers <- scoreMarkers(sce, groups = clusters) |> futurize()
```


# Introduction

This vignette demonstrates how to use this approach to parallelize
**[scran]** functions such as `scoreMarkers()`, `findMarkers()`,
`modelGeneVar()`, `cyclone()`, `correlatePairs()`, and `quickCluster()`.

The **[scran]** package provides methods for low-level analysis of
single-cell RNA-seq data in Bioconductor, including variance modeling,
marker gene detection, cell-cycle phase assignment, gene-pair
correlation testing, and clustering.


## Example: Variance modeling and marker detection

Consider variance modeling with `modelGeneVar()` and marker detection
with `scoreMarkers()`:

```r
library(scran)
library(scuttle)

sce <- mockSCE()
sce <- logNormCounts(sce)
groups <- rep(c("A", "B", "C", "D"), length.out = ncol(sce))

dec <- modelGeneVar(sce)
markers <- scoreMarkers(sce, groups = groups)
```

Here both functions evaluate sequentially. To run them in parallel,
pipe to `futurize()`:

```r
library(futurize)
library(scran)

dec <- modelGeneVar(sce) |> futurize()
markers <- scoreMarkers(sce, groups = groups) |> futurize()
```

This will distribute the computations across the available parallel
workers, given that we have set up parallel workers, e.g.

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


# Supported Functions

The following **scran** functions are supported by `futurize()`:

* `combineMarkers()`
* `correlateNull()`
* `correlatePairs()`
* `cyclone()`
* `denoisePCA()`
* `findMarkers()`
* `fitTrendPoisson()`
* `getDenoisedPCs()`
* `modelGeneCV2()`
* `modelGeneCV2WithSpikes()`
* `modelGeneVar()`
* `modelGeneVarByPoisson()`
* `modelGeneVarWithSpikes()`
* `pairwiseBinom()`
* `pairwiseTTests()`
* `pairwiseWilcox()`
* `quickCluster()`
* `scoreMarkers()`


[scran]: https://bioconductor.org/packages/scran/
[other parallel backends]: https://www.futureverse.org/backends.html
