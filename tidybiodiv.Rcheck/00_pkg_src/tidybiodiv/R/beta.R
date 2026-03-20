#' Pairwise beta diversity metrics
#'
#' Computes pairwise similarity and dissimilarity metrics among sites.
#'
#' @param data A data frame or tibble.
#' @param site Column with site names.
#' @param species Column with species names.
#' @param abundance Optional abundance column.
#' @param methods Character vector with one or more methods: `"jaccard"`,
#'   `"sorensen"` or `"bray_curtis"`.
#'
#' @return A tibble with one row per site pair and method.
#' @export
#'
#' @examples
#' beta_pairwise(
#'   dune_tidy,
#'   site,
#'   species,
#'   abundance,
#'   methods = c("jaccard", "sorensen", "bray_curtis")
#' )
beta_pairwise <- function(data, site, species, abundance = NULL, methods = c("jaccard", "sorensen", "bray_curtis")) {
  prepared <- prepare_biodiv_data(
    data = data,
    site = {{ site }},
    species = {{ species }},
    abundance = {{ abundance }}
  )

  methods <- unique(methods)
  allowed_methods <- c("jaccard", "sorensen", "bray_curtis")
  if (!all(methods %in% allowed_methods)) {
    rlang::abort("`methods` must contain only 'jaccard', 'sorensen' or 'bray_curtis'.")
  }

  abundance_matrix <- wide_matrix(prepared, row_col = "site", presence_absence = FALSE)
  incidence_matrix <- wide_matrix(prepared, row_col = "site", presence_absence = TRUE)
  site_ids <- rownames(abundance_matrix)

  if (length(site_ids) < 2L) {
    return(tibble::tibble(
      site_1 = character(),
      site_2 = character(),
      method = character(),
      similarity = numeric(),
      dissimilarity = numeric(),
      shared_species = numeric(),
      unique_site_1 = numeric(),
      unique_site_2 = numeric()
    ))
  }

  site_pairs <- utils::combn(site_ids, 2, simplify = FALSE)

  purrr::map_dfr(
    site_pairs,
    \(pair) {
      x <- abundance_matrix[pair[1], ]
      y <- abundance_matrix[pair[2], ]
      x_inc <- incidence_matrix[pair[1], ]
      y_inc <- incidence_matrix[pair[2], ]

      shared <- sum(x_inc > 0 & y_inc > 0)
      unique_x <- sum(x_inc > 0 & y_inc == 0)
      unique_y <- sum(x_inc == 0 & y_inc > 0)

      purrr::map_dfr(
        methods,
        \(method) {
          similarity <- switch(
            method,
            jaccard = shared / (shared + unique_x + unique_y),
            sorensen = (2 * shared) / ((2 * shared) + unique_x + unique_y),
            bray_curtis = 1 - (sum(abs(x - y)) / sum(x + y))
          )

          tibble::tibble(
            site_1 = pair[1],
            site_2 = pair[2],
            method = method,
            similarity = similarity,
            dissimilarity = 1 - similarity,
            shared_species = shared,
            unique_site_1 = unique_x,
            unique_site_2 = unique_y
          )
        }
      )
    }
  )
}

#' Partition pairwise beta diversity into turnover and nestedness
#'
#' Computes a presence-absence decomposition of pairwise beta diversity for each
#' site pair. The output includes Baselga's turnover and nestedness-resultant
#' components as well as the replacement and richness-difference terms discussed
#' by Legendre.
#'
#' @param data A data frame or tibble.
#' @param site Column with site names.
#' @param species Column with species names.
#' @param abundance Optional abundance column. Abundances are converted to
#'   incidence before partitioning.
#'
#' @return A tibble with one row per site pair.
#' @export
#'
#' @references
#' Baselga, A. (2010). Partitioning the turnover and nestedness components of
#' beta diversity. *Global Ecology and Biogeography*, 19(1), 134-143.
#'
#' Legendre, P. (2014). Interpreting the replacement and richness difference
#' components of beta diversity. *Global Ecology and Biogeography*, 23(11),
#' 1324-1334.
#'
#' @examples
#' beta_partition(dune_tidy, site, species, abundance)
beta_partition <- function(data, site, species, abundance = NULL) {
  prepared <- prepare_biodiv_data(
    data = data,
    site = {{ site }},
    species = {{ species }},
    abundance = {{ abundance }}
  )

  incidence_matrix <- wide_matrix(prepared, row_col = "site", presence_absence = TRUE)
  site_ids <- rownames(incidence_matrix)

  if (length(site_ids) < 2L) {
    return(tibble::tibble(
      site_1 = character(),
      site_2 = character(),
      shared_species = numeric(),
      unique_site_1 = numeric(),
      unique_site_2 = numeric(),
      jaccard_dissimilarity = numeric(),
      sorensen_dissimilarity = numeric(),
      turnover_baselga = numeric(),
      nestedness_baselga = numeric(),
      replacement_legendre = numeric(),
      richness_difference_legendre = numeric()
    ))
  }

  site_pairs <- utils::combn(site_ids, 2, simplify = FALSE)

  purrr::map_dfr(
    site_pairs,
    \(pair) {
      x <- incidence_matrix[pair[1], ]
      y <- incidence_matrix[pair[2], ]

      shared <- sum(x > 0 & y > 0)
      unique_x <- sum(x > 0 & y == 0)
      unique_y <- sum(x == 0 & y > 0)
      min_unique <- min(unique_x, unique_y)
      total_sorensen <- (2 * shared) + unique_x + unique_y
      total_jaccard <- shared + unique_x + unique_y

      sorensen_dissimilarity <- if (total_sorensen > 0) {
        (unique_x + unique_y) / total_sorensen
      } else {
        NA_real_
      }

      turnover_baselga <- if ((shared + min_unique) > 0) {
        min_unique / (shared + min_unique)
      } else {
        NA_real_
      }

      tibble::tibble(
        site_1 = pair[1],
        site_2 = pair[2],
        shared_species = shared,
        unique_site_1 = unique_x,
        unique_site_2 = unique_y,
        jaccard_dissimilarity = if (total_jaccard > 0) (unique_x + unique_y) / total_jaccard else NA_real_,
        sorensen_dissimilarity = sorensen_dissimilarity,
        turnover_baselga = turnover_baselga,
        nestedness_baselga = sorensen_dissimilarity - turnover_baselga,
        replacement_legendre = if (total_sorensen > 0) (2 * min_unique) / total_sorensen else NA_real_,
        richness_difference_legendre = if (total_sorensen > 0) abs(unique_x - unique_y) / total_sorensen else NA_real_
      )
    }
  )
}

#' Complementarity between site pairs
#'
#' Computes pairwise complementarity as the proportion of non-shared species in the
#' union of two sites.
#'
#' @param data A data frame or tibble.
#' @param site Column with site names.
#' @param species Column with species names.
#' @param abundance Optional abundance column.
#'
#' @return A tibble with one row per site pair.
#' @export
#'
#' @examples
#' complementarity(dune_tidy, site, species, abundance)
complementarity <- function(data, site, species, abundance = NULL) {
  prepared <- prepare_biodiv_data(
    data = data,
    site = {{ site }},
    species = {{ species }},
    abundance = {{ abundance }}
  )

  incidence_matrix <- wide_matrix(prepared, row_col = "site", presence_absence = TRUE)
  site_ids <- rownames(incidence_matrix)

  if (length(site_ids) < 2L) {
    return(tibble::tibble(
      site_1 = character(),
      site_2 = character(),
      union_richness = numeric(),
      unique_richness = numeric(),
      complementarity = numeric()
    ))
  }

  site_pairs <- utils::combn(site_ids, 2, simplify = FALSE)

  purrr::map_dfr(
    site_pairs,
    \(pair) {
      x <- incidence_matrix[pair[1], ]
      y <- incidence_matrix[pair[2], ]

      richness_x <- sum(x > 0)
      richness_y <- sum(y > 0)
      shared <- sum(x > 0 & y > 0)
      union_richness <- richness_x + richness_y - shared
      unique_richness <- richness_x + richness_y - (2 * shared)

      tibble::tibble(
        site_1 = pair[1],
        site_2 = pair[2],
        union_richness = union_richness,
        unique_richness = unique_richness,
        complementarity = if (union_richness > 0) unique_richness / union_richness else NA_real_
      )
    }
  )
}

#' Whittaker beta diversity
#'
#' Computes Whittaker's beta diversity from site-level richness.
#'
#' @param data A data frame or tibble.
#' @param site Column with site names.
#' @param species Column with species names.
#' @param abundance Optional abundance column.
#'
#' @return A one-row tibble with gamma richness, mean alpha richness and beta.
#' @export
#'
#' @examples
#' beta_whittaker(dune_tidy, site, species, abundance)
beta_whittaker <- function(data, site, species, abundance = NULL) {
  alpha <- alpha_metrics(data, {{ site }}, {{ species }}, {{ abundance }})
  gamma <- gamma_metrics(data, {{ site }}, {{ species }}, {{ abundance }})

  tibble::tibble(
    n_sites = gamma$n_sites,
    gamma_richness = gamma$gamma_richness,
    mean_alpha_richness = mean(alpha$richness),
    beta_whittaker = gamma$gamma_richness / mean(alpha$richness),
    beta_whittaker_minus_one = (gamma$gamma_richness / mean(alpha$richness)) - 1
  )
}
