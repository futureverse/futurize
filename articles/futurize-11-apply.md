# Parallelize base-R apply functions

![The base-R logo](../reference/figures/r-base-logo.webp)+ ![The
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
\
`slow_fcn`` ``<-`` ``function``(``x``)`` ``{`\
`  `[`message`](https://rdrr.io/r/base/message.html)`(``"x = "``, ``x``)`\
`  `[`Sys.sleep`](https://rdrr.io/r/base/Sys.sleep.html)`(``0.1``)``  ``# emulate work`\
`  ``x``^``2`\
`}`\
\
`xs`` ``<-`` ``1``:``10`\
`ys`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``xs``, ``slow_fcn``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Introduction

This vignette demonstrates how to use this approach to parallelize
functions such as
[`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html),
[`tapply()`](https://rdrr.io/pkg/BiocGenerics/man/tapply.html),
[`apply()`](https://rdrr.io/r/base/apply.html), and
[`replicate()`](https://rdrr.io/r/base/lapply.html) in the **base**
package, and [`kernapply()`](https://rdrr.io/r/stats/kernapply.html) in
the **stats** package. For example, consider the base R
[`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html) function,
which is commonly used to apply a function to the elements of a vector
or a list, as in:

\
`xs`` ``<-`` ``1``:``1000`\
`ys`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``xs``, ``slow_fcn``)`

Here [`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html)
evaluates sequentially, but we can easily make it evaluate in parallel,
by using:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`` ``## parallelize on local machine`\
\
`ys`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``xs``, ``slow_fcn``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`\
`#> x = 1`\
`#> x = 2`\
`#> x = 3`\
`#> ...`\
`#> x = 10`

Note how messages produced on parallel workers are relayed as-is back to
the main R session as they complete. Not only messages, but also
warnings and other types of conditions are relayed back as-is. Likewise,
standard output produced by [`cat()`](https://rdrr.io/r/base/cat.html),
[`print()`](https://rdrr.io/r/base/print.html),
[`str()`](https://rdrr.io/r/utils/str.html), and so on is relayed in the
same way. This is a unique feature of Futureverse - other parallel
frameworks in R, such as **parallel**, **foreach** with **doParallel**,
and **BiocParallel**, silently drop standard output, messages, and
warnings produced on workers. With **futurize**, your code behaves the
same whether it runs sequentially or in parallel: nothing is lost in
translation.

The built-in `multisession` backend parallelizes on your local computer
and it works on all operating systems. There are [other parallel
backends](https://www.futureverse.org/backends.html) to choose from,
including alternatives to parallelize locally as well as distributed
across remote machines, e.g.

\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``future.mirai``::`[`mirai_multisession`](https://future.mirai.futureverse.org/reference/mirai_multisession.html)`)`

and

\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``future.batchtools``::`[`batchtools_slurm`](https://future.batchtools.futureverse.org/reference/batchtools_slurm.html)`)`

### Kernel smoothing

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`\
\
[`library`](https://rdrr.io/r/base/library.html)`(``stats``)`\
\
`xs`` ``<-`` ``datasets``::`[`EuStockMarkets`](https://rdrr.io/r/datasets/EuStockMarkets.html)\
`k50`` ``<-`` `[`kernel`](https://rdrr.io/r/stats/kernel.html)`(``"daniell"``, ``50``)`\
`xs_smooth`` ``<-`` `[`kernapply`](https://rdrr.io/r/stats/kernapply.html)`(``xs``, k ``=`` ``k50``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

## Supported Functions

The
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md)
function supports parallelization of the common base R functions. The
following **base** package functions are supported:

- [`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html),
  [`vapply()`](https://rdrr.io/r/base/lapply.html),
  [`sapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html),
  [`tapply()`](https://rdrr.io/pkg/BiocGenerics/man/tapply.html)
- [`mapply()`](https://rdrr.io/pkg/BiocGenerics/man/mapply.html),
  [`.mapply()`](https://rdrr.io/r/base/mapply.html),
  [`Map()`](https://rdrr.io/pkg/BiocGenerics/man/funprog.html)
- [`eapply()`](https://rdrr.io/r/base/eapply.html)
- [`apply()`](https://rdrr.io/r/base/apply.html)
- [`replicate()`](https://rdrr.io/r/base/lapply.html) with `rng = TRUE`
  as the default
- [`by()`](https://rdrr.io/r/base/by.html)
- [`Filter()`](https://rdrr.io/pkg/BiocGenerics/man/funprog.html)

The [`rapply()`](https://rdrr.io/r/base/rapply.html) function is not
supported by
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md).

The following **stats** package function is also supported:

- [`kernapply()`](https://rdrr.io/r/stats/kernapply.html)

These functions are futurized via the
**[future.apply](https://future.apply.futureverse.org/)** package,
e.g. `lapply(xs, fcn) |> futurize()` is evaluated as
`future.apply::future_lapply(xs, fcn, ...)`. Because of this, the
**future.apply** package must be installed for
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md)
to work.

If you use
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md)
in a package, the package must (1) declare **future.apply** as a
dependency too, e.g.

    Imports:
        futurize,
        future.apply

in the package `DESCRIPTION` file. It must also (2) import one of its
functions in the package `NAMESPACE` file, e.g.
`importFrom(future.apply, future_lapply)`.

## Progress Reporting via progressify

The **[progressify](https://progressify.futureverse.org/)** package is
specially designed to work with the Futureverse ecosystem. With
**progressify**, progress can be reported from parallelized computations
in a near-live fashion. Progress updates are propagated from the workers
back to the main process, where they are relayed to provide feedback
during long-running computations. This works because progress is
signaled as R conditions that the **future** package and most future
backends relay instantly. What is unique about **progressify** is that
it adds progress reporting to your existing code without you having to
change your code.

For example:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`futurize`](https://futurize.futureverse.org)`)`\
[`plan`](https://future.futureverse.org/reference/plan.html)`(``multisession``)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`progressify`](https://progressify.futureverse.org)`)`\
\
`xs`` ``<-`` ``1``:``100`\
`ys`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``xs``, ``slow_fcn``)`` ``|>`` `[`progressify`](https://progressify.futureverse.org/reference/progressify.html)`(``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

Note how
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md)
unwraps the expression - it descends through
[`progressify()`](https://progressify.futureverse.org/reference/progressify.html)
to identify the
[`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html) call to
be futurized. Using the default progress handler, the above output and
progress reporting will appear as:

```plain
x = 1
x = 2
...
x = 20
  |=====                    |  20%
```

## Known issues

The
**[BiocGenerics](https://www.bioconductor.org/packages/BiocGenerics/)**
package defines generic functions
[`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html),
[`sapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html),
[`mapply()`](https://rdrr.io/pkg/BiocGenerics/man/mapply.html), and
[`tapply()`](https://rdrr.io/pkg/BiocGenerics/man/tapply.html). These S4
generic functions override the non-generic, counterpart functions in the
**base** package, which are only used as a fallback if there is no
matching method. For example, in a vanilla R session we have that both
of the following calls are identical:

\
`y_0`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``3``, ``sqrt``)`\
`y_1`` ``<-`` ``base``::`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``1``:``3``, ``sqrt``)`

However, if we attach the **BiocGenerics** package, we have that the
following two calls are identical:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`BiocGenerics`](https://bioconductor.org/packages/BiocGenerics)`)`\
`y_2`` ``<-`` `[`lapply`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html)`(``1``:``3``, ``sqrt``)`\
`y_3`` ``<-`` ``BiocGenerics``::`[`lapply`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html)`(``1``:``3``, ``sqrt``)`

The reason is that
[`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html) here is
no longer [`base::lapply()`](https://rdrr.io/r/base/lapply.html), but
the one defined by **BiocGenerics**, which masks the one in **base**. We
can see this with:

\
[`find`](https://rdrr.io/r/utils/apropos.html)`(``"lapply"``)`\
`#> [1] "package:BiocGenerics" "package:base" `

This matters in the context of **futurize**. With **BiocGenerics**
attached,
[`futurize()`](https://futurize.futureverse.org/reference/futurize.md)
identifies which method
[`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html)
dispatches to. If it is the **base** fallback, as for `1:3`, then

\
`y`` ``<-`` `[`lapply`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html)`(``1``:``3``, ``sqrt``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

is futurized as if we had called `base::lapply(1:3, sqrt)`. However, if
the object has its own
[`lapply()`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html) method,
such as a `List` of the **S4Vectors** package, then that method cannot
be futurized, e.g.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`S4Vectors`](https://bioconductor.org/packages/S4Vectors)`)`\
`x`` ``<-`` `[`List`](https://rdrr.io/pkg/S4Vectors/man/List-class.html)`(``a ``=`` ``1``:``3``, b ``=`` ``4``:``6``)`\
`y`` ``<-`` `[`lapply`](https://rdrr.io/pkg/BiocGenerics/man/lapply.html)`(``x``, ``sum``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`

results in:

    Error: Do not know how to futurize lapply(), because it dispatches to
    the S4 method of package 'S4Vectors' for class 'SimpleList', which is
    not supported. If you meant base::lapply(), call it explicitly, e.g.
    'base::lapply(...) |> futurize()', possibly after coercing the first
    argument to a basic R object

The solution is to coerce the object to a regular list and specify that
it is the **base** version we wish to futurize, i.e.

\
`y`` ``<-`` ``base``::`[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`as.list`](https://rdrr.io/pkg/BiocGenerics/man/as.list.html)`(``x``)``, ``sum``)`` ``|>`` `[`futurize`](https://futurize.futureverse.org/reference/futurize.md)`(``)`
