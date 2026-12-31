# Non metric space library

Non metric space library

## Usage

``` r
# init <- NMSlib$new(input_data, Index_Params = NULL, Time_Params = NULL,
#                           space='l1', space_params = NULL, method = 'hnsw',
#                           data_type = 'DENSE_VECTOR', dtype = 'FLOAT',
#                           index_filepath = NULL, load_data = FALSE,
#                           print_progress = FALSE)
```

## Details

*input_data* parameter : In case of numeric data the *input_data*
parameter should be either an R matrix object or a scipy sparse matrix.
Additionally, the *input_data* parameter can be a list including more
than one matrices / sparse-matrices having the same number of columns (
this is ideal for instance if the user wants to include both a train and
a test dataset in the created index ). The indices of the second matrix
continue after the last row of the first one, as if the matrices were
combined with *rbind()*

the *Knn_Query* function finds the approximate K nearest neighbours of a
vector in the index

the *knn_Query_Batch* Performs multiple queries on the index,
distributing the work over a thread pool

the *save_Index* function saves the index to disk

If the *index_filepath* parameter is not NULL then an existing index
will be loaded

*Incrementally* updating an already saved (and loaded) index is *not*
possible (see: https://github.com/nmslib/nmslib/issues/73)

## Methods

- `NMSlib$new(input_data, Index_Params = NULL, Time_Params = NULL, space='l1', space_params = NULL, method = 'hnsw', data_type = 'DENSE_VECTOR', dtype = 'FLOAT', index_filepath = NULL, load_data = FALSE, print_progress = FALSE)`:
- `--------------`:
- `Knn_Query(query_data_row, k = 5)`:
- `--------------`:
- `knn_Query_Batch(query_data, k = 5, num_threads = 1, exclude_self = NULL)`:
- `--------------`:
- `save_Index(filename, save_data = FALSE)`:

## References

https://github.com/nmslib/nmslib/blob/master/manual/latex/manual.pdf

https://github.com/nmslib/nmslib/blob/master/python_bindings/notebooks/search_vector_dense_optim.ipynb

https://github.com/nmslib/nmslib/blob/master/python_bindings/notebooks/search_vector_dense_nonoptim.ipynb

https://github.com/nmslib/nmslib/issues/356

https://github.com/nmslib/nmslib/blob/master/manual/methods.md

https://github.com/nmslib/nmslib/blob/master/manual/spaces.md

## Methods

### Public methods

- [`NMSlib$new()`](#method-NMSlib-initialize)

- [`NMSlib$Knn_Query()`](#method-NMSlib-Knn_Query)

- [`NMSlib$knn_Query_Batch()`](#method-NMSlib-knn_Query_Batch)

- [`NMSlib$save_Index()`](#method-NMSlib-save_Index)

- [`NMSlib$clone()`](#method-NMSlib-clone)

------------------------------------------------------------------------

### `NMSlib$new()`

#### Usage

    NMSlib$new(
      input_data,
      Index_Params = NULL,
      Time_Params = NULL,
      space = "l1",
      space_params = NULL,
      method = "hnsw",
      data_type = "DENSE_VECTOR",
      dtype = "FLOAT",
      index_filepath = NULL,
      load_data = FALSE,
      print_progress = FALSE
    )

#### Arguments

- `input_data`:

  the input data. See *details* for more information

- `Index_Params`:

  a list of (optional) parameters to use in indexing (when creating the
  index)

- `Time_Params`:

  a list of parameters to use in querying. Setting *Time_Params* to NULL
  will reset

- `space`:

  a character string (optional). The metric space to create for this
  index. Page 31 of the manual (see *references*) explains all available
  inputs

- `space_params`:

  a list of (optional) parameters for configuring the space. See the
  *references* manual for more details.

- `method`:

  a character string specifying the index method to use

- `data_type`:

  a character string. One of 'DENSE_UINT8_VECTOR', 'DENSE_VECTOR',
  'OBJECT_AS_STRING' or 'SPARSE_VECTOR'

- `dtype`:

  a character string. Either 'FLOAT' or 'INT'

- `index_filepath`:

  a character string specifying the path to a file, where an existing
  index is saved

- `load_data`:

  a boolean. If TRUE then besides the index also the saved data will be
  loaded. This parameter is used when the *index_filepath* parameter is
  not NULL (see the web links in the *references* section for more
  details). The user might also have to specify the
  *skip_optimized_index* parameter of the *Index_Params* in the "init"
  method

- `print_progress`:

  a boolean (either TRUE or FALSE). Whether or not to display progress
  bar

------------------------------------------------------------------------

### `NMSlib$Knn_Query()`

#### Usage

    NMSlib$Knn_Query(
      query_data_row,
      k = 5,
      include_query_data_row_index = lifecycle::deprecated()
    )

#### Arguments

- `query_data_row`:

  a vector to query for

- `k`:

  an integer. The number of neighbours to return

- `include_query_data_row_index`:

  this parameter is deprecated. The *Knn_Query* method returns the *k*
  nearest neighbours, including the *query_data_row* itself if it is
  part of the *input_data*. Setting it to FALSE excludes the first
  neighbour, as in the versions before 1.1.0

------------------------------------------------------------------------

### `NMSlib$knn_Query_Batch()`

#### Usage

    NMSlib$knn_Query_Batch(query_data, k = 5, num_threads = 1, exclude_self = NULL)

#### Arguments

- `query_data`:

  the query_data parameter should be of the same type with the
  *input_data* parameter. Queries to query for

- `k`:

  an integer. The number of neighbours to return

- `num_threads`:

  an integer. The number of threads to use

- `exclude_self`:

  either NULL, TRUE or FALSE. Whether a row should be excluded from its
  own neighbours. If NULL (the default) then each row is excluded only
  if the *query_data* is the same object as the *input_data*. If TRUE
  and the *query_data* differs from the *input_data* (for instance a
  subset of its rows) then the first neighbour of each row is excluded.
  Set it to FALSE to receive always the *k* nearest neighbours

------------------------------------------------------------------------

### `NMSlib$save_Index()`

#### Usage

    NMSlib$save_Index(filename, save_data = FALSE)

#### Arguments

- `filename`:

  a character string specifying the path. The filename to save ( in case
  of the *save_Index* method ) or the filename to load ( in case of the
  *load_Index* method )

- `save_data`:

  a boolean. If TRUE then besides the index also the data will be saved
  (see the web links in the *references* section for more details)

------------------------------------------------------------------------

### `NMSlib$clone()`

The objects of this class are cloneable with this method.

#### Usage

    NMSlib$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r

try({
  if (reticulate::py_available(initialize = FALSE)) {
    if (reticulate::py_module_available("nmslib")) {

      library(nmslibR)

      set.seed(1)
      x = matrix(runif(1000), nrow = 100, ncol = 10)

      init_nms = NMSlib$new(input_data = x)


      # returns a 1-dimensional vector (index, distance), the first is the row itself
      #------------------------------------------------------------------------------

      init_nms$Knn_Query(query_data_row = x[1, ], k = 5)


      # returns knn's for all data ( without the row itself )
      #------------------------------------------------------

      all_dat = init_nms$knn_Query_Batch(x, k = 5, num_threads = 1)


      # returns knn's for new data
      #---------------------------

      x_new = matrix(runif(100), nrow = 10, ncol = 10)

      new_dat = init_nms$knn_Query_Batch(x_new, k = 5, num_threads = 1)
    }
  }
}, silent=TRUE)
```
