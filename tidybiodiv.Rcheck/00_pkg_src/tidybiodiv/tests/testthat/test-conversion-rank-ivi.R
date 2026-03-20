test_that("community_matrix and community_tibble roundtrip tidy biodiversity data", {
  mat <- community_matrix(bats_jalcomulco, site, species, abundance)
  tidy <- community_tibble(mat)

  expected <- bats_jalcomulco |>
    dplyr::group_by(site, species) |>
    dplyr::summarise(abundance = sum(abundance), .groups = "drop") |>
    dplyr::arrange(site, species)

  expect_equal(
    dplyr::arrange(tidy, site, species),
    expected
  )
})

test_that("rank_abundance returns coherent pooled and site-level profiles", {
  pooled <- rank_abundance(bats_jalcomulco, site, species, abundance)
  by_site <- rank_abundance(bats_jalcomulco, site, species, abundance, level = "site")

  expect_equal(pooled$rank, seq_len(nrow(pooled)))
  expect_equal(sum(pooled$relative_abundance), 1, tolerance = 1e-8)
  expect_equal(pooled$species[[1]], "Sturnira ludovici")

  site_summary <- by_site |>
    dplyr::group_by(site) |>
    dplyr::summarise(
      max_rank = max(rank),
      richness = dplyr::first(species_richness),
      total_relative = dplyr::last(cumulative_relative_abundance),
      .groups = "drop"
    )

  expect_equal(site_summary$max_rank, site_summary$richness)
  expect_equal(site_summary$total_relative, c(1, 1), tolerance = 1e-8)
})

test_that("importance_value computes relative components and ordering", {
  trees <- tibble::tribble(
    ~plot, ~species, ~basal_area, ~count,
    "A", "sp1", 10, 5,
    "A", "sp2", 3, 2,
    "B", "sp1", 8, 4,
    "B", "sp3", 2, 1,
    "C", "sp2", 4, 3
  )

  ivi <- importance_value(trees, plot, species, basal_area, count)

  expect_equal(ivi$species[[1]], "sp1")
  expect_equal(ivi$sample_units_present[ivi$species == "sp2"], 2)
  expect_equal(ivi$relative_density[ivi$species == "sp1"], (9 / 15) * 100, tolerance = 1e-8)
  expect_equal(ivi$relative_dominance[ivi$species == "sp1"], (18 / 27) * 100, tolerance = 1e-8)
  expect_true(all(diff(ivi$ivi) <= 0))
})

test_that("single-sample incidence estimators remain stable", {
  one_sample <- tibble::tribble(
    ~sample, ~species, ~abundance,
    "s1", "sp1", 2,
    "s1", "sp2", 1
  )

  acc <- accumulate_species(one_sample, sample, species, abundance, permutations = 1)
  est <- estimate_incidence_richness(one_sample, sample, species, abundance)

  expect_true(all(acc$richness_sd == 0))
  expect_true(is.na(est$jackknife2))
  expect_equal(est$observed, 2)
})
