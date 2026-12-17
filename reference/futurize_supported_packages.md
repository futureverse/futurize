# List packages and functions supporting futurization

List packages and functions supporting futurization

## Usage

``` r
futurize_supported_packages()

futurize_supported_functions(package)
```

## Arguments

- package:

  A package name.

## Value

A character vector of package or function names.
`futurize_supported_functions()` produces an error if packages required
by the futurize transpiler are not installed.

## Examples

``` r
pkgs <- futurize_supported_packages()
pkgs
#>  [1] "BiocParallel"         "DESeq2"               "DiceKriging"         
#>  [4] "GSVA"                 "GenomicAlignments"    "Rsamtools"           
#>  [7] "Sim.DiffProc"         "SimDesign"            "SingleCellExperiment"
#> [10] "SuperLearner"         "TSP"                  "base"                
#> [13] "boot"                 "bumphunter"           "caret"               
#> [16] "crossmap"             "ez"                   "fgsea"               
#> [19] "foreach"              "fwb"                  "gamlss"              
#> [22] "glmmTMB"              "glmnet"               "kernelshap"          
#> [25] "lavaan"               "lme4"                 "metafor"             
#> [28] "mgcv"                 "mlr3"                 "mlr3tuning"          
#> [31] "modelsummary"         "parameters"           "partykit"            
#> [34] "pbapply"              "pls"                  "plyr"                
#> [37] "purrr"                "pvclust"              "riskRegression"      
#> [40] "rugarch"              "sandwich"             "scater"              
#> [43] "scuttle"              "semTools"             "seriation"           
#> [46] "shapr"                "spdep"                "stars"               
#> [49] "stats"                "strucchange"          "sva"                 
#> [52] "terra"                "tm"                   "vegan"               

if (requireNamespace("future.apply")) {
  fcns <- futurize_supported_functions("base")
  print(fcns)
}
#>  [1] ".mapply"   "Filter"    "Map"       "apply"     "by"        "eapply"   
#>  [7] "lapply"    "mapply"    "replicate" "sapply"    "tapply"    "vapply"   

if (requireNamespace("doFuture")) {
  fcns <- futurize_supported_functions("foreach")
  print(fcns)
}
#> [1] "%do%"    "%dopar%"
```
