
#.......................................
# skip a test if python is not available      [ see: https://github.com/rstudio/reticulate/tree/master/tests/testthat ]
#.......................................

skip_test_if_no_python <- function() {

  testthat::skip_on_cran()             # the first use of Python can download Python and its modules

  if (!isTRUE(try(reticulate::py_available(initialize = TRUE), silent = TRUE)))
    testthat::skip("Python bindings not available for testing")
}


#................................................................
# helper function to skip tests if we don't have the 'foo' module
#................................................................

skip_test_if_no_module <- function(MODULE) {                        # MODULE is of type character string ( length(MODULE) >= 1 )

  module_exists <- vapply(MODULE, function(x) isTRUE(try(reticulate::py_module_available(x), silent = TRUE)), logical(1))

  if (!all(module_exists)) {

    testthat::skip(paste0(paste(MODULE[!module_exists], collapse = ", "), " is not available for testthat-testing"))
  }
}
