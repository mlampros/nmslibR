# https://github.com/rstudio/reticulate


NMSLIB <- NULL; SCP <- NULL;


.onLoad <- function(libname, pkgname) {

  # the python packages that 'reticulate' installs in a temporary environment, if the user has not selected a python configuration
  reticulate::py_require(c("nmslib", "scipy"))

  # delay load the modules ( python will only be started when they are accessed via $ )
  NMSLIB <<- reticulate::import("nmslib", delay_load = TRUE)

  SCP <<- reticulate::import("scipy.sparse", delay_load = TRUE, convert = FALSE)
}
