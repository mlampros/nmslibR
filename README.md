
[![R-CMD-check](https://github.com/mlampros/nmslibR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/mlampros/nmslibR/actions/workflows/R-CMD-check.yaml)
[![CRAN_Status_Badge](https://www.r-pkg.org/badges/version/nmslibR)](https://CRAN.R-project.org/package=nmslibR)
[![Downloads](https://cranlogs.r-pkg.org/badges/grand-total/nmslibR?color=blue)](https://www.r-pkg.org/pkg/nmslibR)
[![status](https://tinyverse.netlify.app/badge/nmslibR)](https://CRAN.R-project.org/package=nmslibR)


## nmslibR (Non Metric Space Library in R)
<br>


The **nmslibR** package is a wrapper of the [Non-Metric Space Library (NMSLIB)](https://github.com/nmslib/nmslib) *python* package. More details on the functionality of the *nmslibR* package can be found in the [blog-post](https://mlampros.github.io/2018/02/27/the_nmslibR_package/) and in the package Documentation.

<br>


**Reference:**

https://github.com/nmslib/nmslib

https://github.com/nmslib/nmslib/blob/master/manual/latex/manual.pdf


<br>

### **System Requirements**

<br>

* Python (>= 3.8)

* [nmslib](https://github.com/nmslib/nmslib)

* [scipy](https://scipy.org/)

<br>

All of them are **installed automatically**: if no Python configuration is selected, the [reticulate](https://github.com/rstudio/reticulate) R package creates a temporary Python environment with them the first time that a function of *nmslibR* uses Python.

<br>

To use your own Python configuration, install the modules in it,

```bash
python3 -m pip install nmslib scipy
```

and select it in a new R session before the first use of *nmslibR*,

```R
reticulate::use_python("/path/to/python", required = TRUE)
```

<br>

When *nmslib* is loaded it might print that the *CPU supports instructions that this binary was not compiled to use*. This is not an error. For the maximum performance compile *nmslib* in your own Python configuration (this requires a C++ compiler),

```bash
python3 -m pip install --no-binary :all: nmslib
```

<br>

### **Installation of the nmslibR package**

<br>

To install the package from CRAN use, 

<br>

```R

install.packages('nmslibR')


```
<br>

and to download the latest version from Github use the *install_github* function of the *remotes* package,
<br><br>

```R

remotes::install_github(repo = 'mlampros/nmslibR')

```
<br>
Use the following link to report bugs/issues,
<br><br>

[https://github.com/mlampros/nmslibR/issues](https://github.com/mlampros/nmslibR/issues)

<br>

### **Citation:**

If you use the code of this repository in your paper or research please cite both **nmslibR** and the **original articles / software** [https://CRAN.R-project.org/package=nmslibR/citation.html](https://CRAN.R-project.org/package=nmslibR/citation.html):

<br>

```R
@Manual{,
  title = {{nmslibR}: Non Metric Space (Approximate) Library in R},
  author = {Lampros Mouselimis},
  year = {2026},
  note = {R package version 1.1.0},
  url = {https://CRAN.R-project.org/package=nmslibR},
}
```

<br>

