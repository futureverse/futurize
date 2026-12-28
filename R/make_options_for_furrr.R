#' @noRd
make_options_for_furrr <- local({
  defaults_base <- NULL
  
  function(options, fcn, defaults = NULL) {
    if (is.null(defaults_base)) {
      defaults_base <<- setdiff(names(formals(furrr::furrr_options)), "...")
    }

    ## futurize() option 'label' is called 'prefix' in 'furrr'. The latter is
    ## not a futurize() option, so ignore it, like other unknown options
    options[["prefix"]] <- NULL
    names(options)[names(options) == "label"] <- "prefix"
    names <- names(options)
    
    ## Set default 'prefix'?
    if (!"prefix" %in% names && "prefix" %in% names(defaults)) {
      options[["prefix"]] <- defaults[["prefix"]]
    }

    ## Silently drop unknown future options
    keep <- intersect(defaults_base, names(options))
    options <- options[keep]

    options <- do.call(furrr::furrr_options, args = options)
    options <- list(.options = options)
    
    options
  }
})
