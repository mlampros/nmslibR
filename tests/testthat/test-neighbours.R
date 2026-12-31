

# exact search ( brute force ), to compare the neighbours with the ones of the KernelKnn package
#-----------------------------------------------------------------------------------------------

set.seed(10)
x_new = matrix(runif(200), nrow = 20, ncol = 10)

exact_index = function(input_data) NMSlib$new(input_data = input_data, space = 'l2', method = 'brute_force')


testthat::test_that("'knn_Query_Batch' returns the nearest neighbour of new data", {

  skip_test_if_no_python()
  skip_test_if_no_module('nmslib')

  res = exact_index(x)$knn_Query_Batch(x_new, k = 5)
  true_knn = KernelKnn::knn.index.dist(x, TEST_data = x_new, k = 5, method = 'euclidean')

  testthat::expect_equal(res$knn_idx, true_knn$test_knn_idx)
  testthat::expect_equal(res$knn_dist, true_knn$test_knn_dist, tolerance = 1e-4)
})


testthat::test_that("'knn_Query_Batch' excludes the row itself for the data of the index, and only then", {

  skip_test_if_no_python()
  skip_test_if_no_module('nmslib')

  init = exact_index(x)
  true_knn = KernelKnn::knn.index.dist(x, TEST_data = NULL, k = 5, method = 'euclidean')

  testthat::expect_equal(init$knn_Query_Batch(x, k = 5)$knn_idx, true_knn$train_knn_idx)
  testthat::expect_equal(init$knn_Query_Batch(x, k = 5, exclude_self = FALSE)$knn_idx[, 1], 1:100)
  testthat::expect_equal(init$knn_Query_Batch(x[1:10, ], k = 5)$knn_idx[, 1], 1:10)
  testthat::expect_equal(init$knn_Query_Batch(x[1:10, ], k = 5, exclude_self = TRUE)$knn_idx, true_knn$train_knn_idx[1:10, ])
  testthat::expect_error(init$knn_Query_Batch(x, k = 5, exclude_self = 'yes'))
})


testthat::test_that("'knn_Query_Batch' excludes the row itself and not its duplicate", {

  skip_test_if_no_python()
  skip_test_if_no_module('nmslib')

  res = exact_index(rbind(x, x))$knn_Query_Batch(rbind(x, x), k = 1)

  testthat::expect_equal(res$knn_idx[, 1], c(101:200, 1:100))
})


testthat::test_that("the indices of a list of matrices are the ones of the combined matrix", {

  skip_test_if_no_python()
  skip_test_if_no_module(c('nmslib', 'scipy'))

  one_matrix = exact_index(rbind(x, x_new))$knn_Query_Batch(x_new, k = 3, exclude_self = FALSE)
  matrices = exact_index(list(x, x_new))$knn_Query_Batch(x_new, k = 3)

  testthat::expect_equal(matrices, one_matrix)
  testthat::expect_equal(matrices$knn_idx[, 1], 101:120)

  sparse = lapply(list(x, x_new), mat_2scipy_sparse)
  init = NMSlib$new(input_data = sparse, space = 'l2_sparse', method = 'brute_force', data_type = 'SPARSE_VECTOR')

  testthat::expect_equal(init$knn_Query_Batch(sparse[[2]], k = 3)$knn_idx, one_matrix$knn_idx)
})


testthat::test_that("'Knn_Query' includes the row itself and warns only if the deprecated parameter is used", {

  skip_test_if_no_python()
  skip_test_if_no_module('nmslib')

  init = exact_index(x)

  testthat::expect_silent(res <- init$Knn_Query(x[7, ], k = 3))
  testthat::expect_true(res[[1]][1] == 7 && all(lengths(res) == 3))

  old_options = options(lifecycle_verbosity = 'warning')
  on.exit(options(old_options))

  testthat::expect_warning(old <- init$Knn_Query(x[7, ], k = 2, include_query_data_row_index = FALSE), "deprecated")
  testthat::expect_equal(old[[1]], res[[1]][2:3])
})


testthat::test_that("'KernelKnn_nmslib' and 'KernelKnnCV_nmslib' return the same predictions as the KernelKnn package", {

  skip_test_if_no_python()
  skip_test_if_no_module('nmslib')

  out_train = KernelKnn_nmslib(x, y_reg, k = 5, weights_function = 'gaussian', space = 'l1', method = 'brute_force')
  exp_train = KernelKnn::KernelKnn(x, y = y_reg, k = 5, weights_function = 'gaussian', method = 'manhattan', regression = TRUE)

  testthat::expect_equal(as.vector(out_train), as.vector(exp_train), tolerance = 1e-4)

  for (K in c(1, 5)) {
    out_test = KernelKnn_nmslib(x, y_reg, TEST_data = x_new, k = K, space = 'l1', method = 'brute_force')
    exp_test = KernelKnn::KernelKnn(x, TEST_data = x_new, y = y_reg, k = K, method = 'manhattan', regression = TRUE)

    testthat::expect_equal(as.vector(out_test), as.vector(exp_test), tolerance = 1e-4)
  }

  utils::capture.output({
    out_cv = KernelKnnCV_nmslib(x, y_BINclass, k = 5, folds = 4, Levels = 1:2, space = 'l1', method = 'brute_force', seed_num = 1)
    exp_cv = KernelKnn::KernelKnnCV(x, y_BINclass, k = 5, folds = 4, Levels = 1:2, method = 'manhattan', regression = FALSE, seed_num = 1)
  })

  testthat::expect_equal(out_cv$folds, exp_cv$folds)
  testthat::expect_equal(lapply(out_cv$preds, function(i) unname(as.matrix(i))), lapply(exp_cv$preds, function(i) unname(as.matrix(i))), tolerance = 1e-4)
})


testthat::test_that("a saved index returns the same neighbours", {

  skip_test_if_no_python()
  skip_test_if_no_module('nmslib')

  path = tempfile()
  on.exit(unlink(c(path, paste0(path, ".dat"))))

  init = NMSlib$new(input_data = x, space = 'l2', method = 'hnsw')
  init$save_Index(path)

  loaded = NMSlib$new(input_data = x, space = 'l2', method = 'hnsw', index_filepath = path)

  testthat::expect_equal(loaded$knn_Query_Batch(x_new, k = 3), init$knn_Query_Batch(x_new, k = 3))
})
