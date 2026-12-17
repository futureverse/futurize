# Parallelize 'SingleCellExperiment' functions

![The 'SingleCellExperiment'
logo](../reference/figures/SingleCellExperiment-logo.webp)+ ![The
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
[`library`](https://rdrr.io/r/base/library.html)`(`[`SingleCellExperiment`](https://github.com/drisso/SingleCellExperiment)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scuttle`](https://github.com/LTLA/scuttle)`)`\
\
`result`` ``<-`` `[`applySCE`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)`(``sce``, ``perFeatureQCMetrics``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Introduction

This vignette demonstrates how to use this approach to parallelize the
**[SingleCellExperiment](https://bioconductor.org/packages/SingleCellExperiment/)**
functions.

The
**[SingleCellExperiment](https://bioconductor.org/packages/SingleCellExperiment/)**
Bioconductor package defines the `SingleCellExperiment` class for
storing single-cell genomics data, including alternative experiments
(e.g. spike-in transcripts, antibody tags). The
[`applySCE()`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)
function applies a given function to the main experiment and each
alternative experiment, passing additional arguments such as `BPPARAM`
via `...` to enable parallelization of the applied function.

### Example: Computing per-feature QC metrics in parallel

The
[`applySCE()`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)
function applies a function across the main experiment and its
alternative experiments:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`SingleCellExperiment`](https://github.com/drisso/SingleCellExperiment)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scuttle`](https://github.com/LTLA/scuttle)`)`\
\
`# Simulate data`\
`sce`` ``<-`` `[`mockSCE`](https://rdrr.io/pkg/scuttle/man/mockSCE.html)`(``)`\
\
`result`` ``<-`` `[`applySCE`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)`(``sce``, ``perFeatureQCMetrics``)`

Here
[`applySCE()`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)
runs
[`perFeatureQCMetrics()`](https://rdrr.io/pkg/scuttle/man/perFeatureQCMetrics.html)
from the **[scuttle](https://bioconductor.org/packages/scuttle/)**
package sequentially on each experiment, but we can easily make it run
in parallel by piping to
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
\
`result`` ``<-`` `[`applySCE`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)`(``sce``, ``perFeatureQCMetrics``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

It is actually not
[`SingleCellExperiment::applySCE()`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)
that orchestrates the parallelization, but
[`scuttle::perFeatureQCMetrics()`](https://rdrr.io/pkg/scuttle/man/perFeatureQCMetrics.html),
which hands of the parallelization to
**[BiocParallel](https://bioconductor.org/packages/BiocParallel/)**
which in turn hands it of to futureverse.

The above will distribute the work across the available parallel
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

The following **SingleCellExperiment** functions are supported by
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md):

- [`applySCE()`](https://rdrr.io/pkg/SingleCellExperiment/man/applySCE.html)
