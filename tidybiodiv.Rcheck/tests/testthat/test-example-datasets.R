test_that("primary example datasets are available and structurally valid", {
  expect_true(exists("dune_tidy"))
  expect_true(exists("bci_tidy"))

  expect_true(all(c("site", "sample", "species", "abundance") %in% names(dune_tidy)))
  expect_true(all(c("site", "sample", "species", "abundance") %in% names(bci_tidy)))

  expect_gt(nrow(dune_tidy), 0)
  expect_gt(nrow(bci_tidy), nrow(dune_tidy))
  expect_true(all(dune_tidy$abundance > 0))
  expect_true(all(bci_tidy$abundance > 0))
})

test_that("primary example datasets run through core workflows", {
  dune_alpha <- alpha_metrics(dune_tidy, site, species, abundance)
  dune_acc <- accumulate_species(dune_tidy, sample, species, abundance, permutations = 5, seed = 123)
  bci_gamma <- gamma_metrics(bci_tidy, site, species, abundance)

  expect_equal(nrow(dune_alpha), dplyr::n_distinct(dune_tidy$site))
  expect_equal(max(dune_acc$richness_mean), dplyr::n_distinct(dune_tidy$species))
  expect_gt(bci_gamma$gamma_richness, 0)
})
