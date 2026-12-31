

# These tests don't require Python, therefore they run also on CRAN, with the sanitizers and with valgrind. They cover the
# C++ code and the internal functions of the KernelKnn package that 'nmslibR' uses


# output of 'knnQueryBatch' for 3 rows [ the indices of Python begin from 0 ]
#----------------------------------------------------------------------------

knn_lst = list(list(c(0, 2, 1), c(0.0, 0.1, 0.4)),
               list(c(2, 1, 0), c(0.0, 0.0, 0.4)),                    # row 2 is a duplicate of row 3
               list(c(1, 0), c(0.2, 0.3)))                            # row 3 is not among its neighbours, which are only 2


testthat::test_that("'nmslib_idx_dist' keeps all neighbours by default", {

  res = nmslib_idx_dist(knn_lst, k = 3)

  testthat::expect_equal(res$knn_idx, rbind(c(1, 3, 2), c(3, 2, 1), c(2, 1, NA)))
  testthat::expect_equal(res$knn_dist, rbind(c(0.0, 0.1, 0.4), c(0.0, 0.0, 0.4), c(0.2, 0.3, NA)))
})


testthat::test_that("'nmslib_idx_dist' excludes the first neighbour", {

  res = nmslib_idx_dist(knn_lst, k = 2, exclude = 1)

  testthat::expect_equal(res$knn_idx, rbind(c(3, 2), c(2, 1), c(1, NA)))
  testthat::expect_equal(res$knn_dist, rbind(c(0.1, 0.4), c(0.0, 0.4), c(0.3, NA)))
})


testthat::test_that("'nmslib_idx_dist' excludes the row itself, also if it is not the first neighbour", {

  res = nmslib_idx_dist(knn_lst, k = 2, exclude = 2)

  testthat::expect_equal(res$knn_idx, rbind(c(3, 2), c(3, 1), c(2, 1)))
  testthat::expect_equal(res$knn_dist, rbind(c(0.1, 0.4), c(0.0, 0.4), c(0.2, 0.3)))
})


testthat::test_that("'nmslib_idx_dist' returns the same output for one and two threads, and works without neighbours", {

  set.seed(1)
  lst = lapply(1:200, function(i) list(sample(0:199, 6), sort(runif(6))))

  for (exclude in 0:2) {
    testthat::expect_identical(nmslib_idx_dist(lst, k = 5, threads = 1, exclude = exclude), nmslib_idx_dist(lst, k = 5, threads = 2, exclude = exclude))
  }

  res = nmslib_idx_dist(list(list(numeric(0), numeric(0))), k = 2, exclude = 2)

  testthat::expect_true(all(is.na(res$knn_idx)) && identical(dim(res$knn_idx), c(1L, 2L)))
})


testthat::test_that("'y_idxs' returns the response of the neighbours and 'check_NaN_Inf' finds missing values", {

  idx = rbind(c(3, 2), c(1, NA))

  res = y_idxs(idx, y = c(10, 20, 30))

  testthat::expect_equal(res, rbind(c(30, 20), c(10, NA)))
  testthat::expect_false(check_NaN_Inf(res))
  testthat::expect_true(check_NaN_Inf(res[1, , drop = FALSE]))
})


testthat::test_that("the internal functions of the KernelKnn package exist and return the same predictions as 'KernelKnn'", {

  kernels = list(NULL, 'gaussian', 'tricube_gaussian_MULT', function(x) { x = 1 / (x + 0.1); x / rowSums(x) })

  knn = KernelKnn::knn.index.dist(x, TEST_data = NULL, k = 5, method = 'euclidean')

  for (kern in kernels) {

    out_reg = inner_kernel_function(y_idxs(knn$train_knn_idx, y_reg), knn$train_knn_dist, Levels = NULL, weights_function = kern, h = 1.0)
    exp_reg = KernelKnn::KernelKnn(x, y = y_reg, k = 5, h = 1.0, method = 'euclidean', weights_function = kern, regression = TRUE)

    testthat::expect_equal(as.vector(out_reg), as.vector(exp_reg))

    out_class = inner_kernel_function(y_idxs(knn$train_knn_idx, y_MULTIclass), knn$train_knn_dist, Levels = 1:3, weights_function = kern, h = 1.0)
    exp_class = KernelKnn::KernelKnn(x, y = y_MULTIclass, k = 5, h = 1.0, method = 'euclidean', weights_function = kern, regression = FALSE, Levels = 1:3)

    testthat::expect_equal(unname(as.matrix(out_class)), unname(as.matrix(exp_class)))
  }

  testthat::expect_true(all(vapply(c('class_folds', 'regr_folds'), function(f) is.function(import_internal(f)), logical(1))))
})


testthat::test_that("'number_of_rows' works for a matrix, a sparse matrix and a vector", {

  testthat::expect_identical(as.integer(number_of_rows(x)), 100L)
  testthat::expect_identical(as.integer(number_of_rows(Matrix::Matrix(diag(4), sparse = TRUE))), 4L)
  testthat::expect_identical(number_of_rows(c("a", "b", "c")), 3L)
})
