test_that("alpha metrics reproduce basic richness values", {
  alpha <- alpha_metrics(bats_jalcomulco, site, species, abundance)

  expect_equal(alpha$richness[alpha$site == "selva"], 11)
  expect_equal(alpha$richness[alpha$site == "cultivo"], 7)
  expect_equal(alpha$individuals[alpha$site == "selva"], 493)
  expect_equal(alpha$individuals[alpha$site == "cultivo"], 230)
  expect_equal(alpha$margalef[alpha$site == "selva"], (11 - 1) / log(493), tolerance = 1e-6)
  expect_equal(alpha$margalef[alpha$site == "cultivo"], (7 - 1) / log(230), tolerance = 1e-6)
})

test_that("pairwise beta metrics match the Moreno example", {
  beta <- beta_pairwise(
    bats_jalcomulco,
    site,
    species,
    abundance,
    methods = c("jaccard", "sorensen")
  )

  expect_equal(beta$similarity[beta$method == "jaccard"], 7 / 11, tolerance = 1e-6)
  expect_equal(beta$similarity[beta$method == "sorensen"], 14 / 18, tolerance = 1e-6)
})

test_that("beta partition separates nestedness and turnover patterns", {
  nested <- beta_partition(bats_jalcomulco, site, species, abundance)

  expect_equal(nested$sorensen_dissimilarity, 4 / 18, tolerance = 1e-6)
  expect_equal(nested$turnover_baselga, 0, tolerance = 1e-6)
  expect_equal(nested$nestedness_baselga, 4 / 18, tolerance = 1e-6)
  expect_equal(nested$replacement_legendre, 0, tolerance = 1e-6)
  expect_equal(nested$richness_difference_legendre, 4 / 18, tolerance = 1e-6)

  turnover_example <- tibble::tribble(
    ~site, ~species, ~abundance,
    "A", "sp1", 1,
    "A", "sp2", 1,
    "B", "sp2", 1,
    "B", "sp3", 1
  )

  turnover <- beta_partition(turnover_example, site, species, abundance)

  expect_equal(turnover$sorensen_dissimilarity, 0.5, tolerance = 1e-6)
  expect_equal(turnover$turnover_baselga, 0.5, tolerance = 1e-6)
  expect_equal(turnover$nestedness_baselga, 0, tolerance = 1e-6)
  expect_equal(turnover$replacement_legendre, 0.5, tolerance = 1e-6)
  expect_equal(turnover$richness_difference_legendre, 0, tolerance = 1e-6)
})

test_that("complementarity and gamma are coherent", {
  comp <- complementarity(bats_jalcomulco, site, species, abundance)
  gamma <- gamma_metrics(bats_jalcomulco, site, species, abundance)

  expect_equal(comp$complementarity, 4 / 11, tolerance = 1e-6)
  expect_equal(gamma$gamma_richness, 11)
  expect_equal(gamma$mean_alpha_richness, 9)
  expect_equal(gamma$beta_whittaker, 11 / 9, tolerance = 1e-6)
})

test_that("rarefaction returns the documented standardised richness", {
  rare <- rarefy_sites(bats_jalcomulco, site, species, abundance, sample_sizes = 35)

  expect_equal(rare$expected_richness[rare$site == "selva"], 7.055699, tolerance = 1e-5)
  expect_equal(rare$expected_richness[rare$site == "cultivo"], 4.825793, tolerance = 1e-5)
})

test_that("incidence-based estimators run on sample-level data", {
  acc <- accumulate_species(
    bats_cultivo_samples,
    sample,
    species,
    abundance,
    permutations = 10,
    seed = 123
  )
  est <- estimate_incidence_richness(bats_cultivo_samples, sample, species, abundance)

  expect_true(all(diff(acc$richness_mean) >= 0))
  expect_equal(max(acc$richness_mean), est$observed)
  expect_true(est$chao2 >= est$observed)
})
