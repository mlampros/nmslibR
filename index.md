## nmslibR (Non Metric Space Library in R)

  

The **nmslibR** package is a wrapper of the [Non-Metric Space Library
(NMSLIB)](https://github.com/nmslib/nmslib) *python* package. More
details on the functionality of the *nmslibR* package can be found in
the
[blog-post](https://mlampros.github.io/2018/02/27/the_nmslibR_package/)
and in the package Documentation.

  

**Reference:**

<https://github.com/nmslib/nmslib>

<https://github.com/nmslib/nmslib/blob/master/manual/latex/manual.pdf>

  

### **System Requirements**

  

- Python (\>= 3.8)

- [nmslib](https://github.com/nmslib/nmslib)

- [scipy](https://scipy.org/)

  

All of them are **installed automatically**: if no Python configuration
is selected, the [reticulate](https://github.com/rstudio/reticulate) R
package creates a temporary Python environment with them the first time
that a function of *nmslibR* uses Python.

  

To use your own Python configuration, install the modules in it,

``` bash
python3 -m pip install nmslib scipy
```

and select it in a new R session before the first use of *nmslibR*,

``` r

reticulate::use_python("/path/to/python", required = TRUE)
```

  

When *nmslib* is loaded it might print that the *CPU supports
instructions that this binary was not compiled to use*. This is not an
error. For the maximum performance compile *nmslib* in your own Python
configuration (this requires a C++ compiler),

``` bash
python3 -m pip install --no-binary :all: nmslib
```

  

### **Installation of the nmslibR package**

  

To install the package from CRAN use,

  

``` r


install.packages('nmslibR')
```

  

and to download the latest version from Github use the *install_github*
function of the *remotes* package,  
  

``` r


remotes::install_github(repo = 'mlampros/nmslibR')
```

  
Use the following link to report bugs/issues,  
  

<https://github.com/mlampros/nmslibR/issues>

  

### **Citation:**

If you use the code of this repository in your paper or research please
cite both **nmslibR** and the **original articles / software**
<https://CRAN.R-project.org/package=nmslibR/citation.html>:

  

``` r
@Manual{,
  title = {{nmslibR}: Non Metric Space (Approximate) Library in R},
  author = {Lampros Mouselimis},
  year = {2026},
  note = {R package version 1.1.0},
  url = {https://CRAN.R-project.org/package=nmslibR},
}
```

  
