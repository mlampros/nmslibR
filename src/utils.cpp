# include <RcppArmadillo.h>
// [[Rcpp::depends("RcppArmadillo")]]
// [[Rcpp::plugins(openmp)]]
// [[Rcpp::plugins(cpp17)]]

#include <algorithm>

#ifdef _OPENMP
#include <omp.h>
#endif



// return a named Rcpp list for the output list [ NA's if length of knn's not equal for all cases ]
// exclude = 0 : keep all neighbours
// exclude = 1 : exclude the first (nearest) neighbour of each row
// exclude = 2 : exclude the row itself. The queries must be the data of the index, in the same order. If a row is not
//               among its own neighbours (approximate search or duplicated rows) then its last neighbour is excluded
//

// [[Rcpp::export]]
Rcpp::List nmslib_idx_dist(std::vector<std::vector<std::vector<double> > >& input_list, unsigned int k, int threads = 1, int exclude = 0) {

  #ifdef _OPENMP
  omp_set_num_threads(threads);
  #endif

  unsigned int ROWS = input_list.size();

  arma::mat indices(ROWS, k), distances(ROWS, k);

  indices.fill(arma::datum::nan);

  distances.fill(arma::datum::nan);

  unsigned int i;

  #ifdef _OPENMP
  #pragma omp parallel for schedule(static) shared(ROWS, k, exclude, input_list, indices, distances) private(i)
  #endif
  for (i = 0; i < ROWS; i++) {                                           // each thread writes only in its own rows

    const std::vector<double>& inner_idx = input_list[i][0];

    const std::vector<double>& inner_dist = input_list[i][1];            // it is possible that the length of a vector differs [ not equal to k -- in that case it takes the value of NA ]

    unsigned int size = std::min(inner_idx.size(), inner_dist.size());

    unsigned int skip = size;                                            // position of the neighbour to exclude [ 'size' means none ]

    if (exclude == 1) {

      skip = 0;
    }

    if (exclude == 2) {

      skip = std::find(inner_idx.begin(), inner_idx.begin() + size, (double) i) - inner_idx.begin();
    }

    unsigned int col = 0;

    for (unsigned int j = 0; j < size && col < k; j++) {

      if (j != skip) {

        indices(i, col) = inner_idx[j] + 1;                              // add 1 ( + 1) to account for the difference in indexing between C++ and R

        distances(i, col) = inner_dist[j];

        col++;
      }
    }
  }

  return Rcpp::List::create(Rcpp::Named("knn_idx") = indices, Rcpp::Named("knn_dist") = distances);
}



// build matrix from response (y) and output-knn-indices  [ account for the case where an index is NA ]
//

// [[Rcpp::export]]
arma::mat y_idxs(arma::mat& idxs, std::vector<double>& y, int threads = 1) {

  #ifdef _OPENMP
  omp_set_num_threads(threads);
  #endif

  unsigned int NROWS = idxs.n_rows;
  unsigned int NCOLS = idxs.n_cols;
  arma::mat out(NROWS, NCOLS);
  unsigned int i,j;

  #ifdef _OPENMP
  #pragma omp parallel for schedule(static) shared(NROWS, idxs, NCOLS, out, y) private(i,j)
  #endif
  for (i = 0; i < NROWS; i++) {

    for (j = 0; j < NCOLS; j++) {

      if (idxs(i,j) != idxs(i,j)) {                  // if NA append nan-value

        #ifdef _OPENMP
        #pragma omp atomic write
        #endif
        out(i,j) = arma::datum::nan;
      }
      else {

        #ifdef _OPENMP
        #pragma omp atomic write
        #endif
        out(i,j) = y[idxs(i,j) - 1];                 // account for the difference in indexing betw. R and C++
      }
    }
  }

  return out;
}


// it returns TRUE if the matrix does not include NaN's or +/- Inf
// it returns FALSE if at least one value is NaN or +/- Inf
//

// [[Rcpp::export]]
bool check_NaN_Inf(arma::mat x) {
  return x.is_finite();
}

