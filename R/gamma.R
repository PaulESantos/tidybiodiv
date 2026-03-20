#' Compute gamma diversity metrics
#'
#' Summarises regional richness by combining pooled species richness with mean
#' within-site diversity.
#'
#' @param data A data frame or tibble.
#' @param site Column with site names.
#' @param species Column with species names.
#' @param abundance Optional abundance column.
#' @param base Logarithm base used for Shannon entropy.
#'
#' @return A one-row tibble.
#' @export
#'
#' @examples
#' gamma_metrics(dune_tidy, site, species, abundance)
gamma_metrics <- function(data, site, species, abundance = NULL, base = exp(1)) {
  prepared <- prepare_biodiv_data(
    data = data,
    site = {{ site }},
    species = {{ species }},
    abundance = {{ abundance }}
  )

  alpha <- alpha_metrics(prepared, site, species, abundance, base = base)

  pooled <- prepared |>
    dplyr::group_by(.data$species) |>
    dplyr::summarise(abundance = sum(.data$abundance), .groups = "drop")

  p <- pooled$abundance / sum(pooled$abundance)
  gamma_shannon <- -sum(p * log(p, base = base))
  gamma_simpson_dominance <- sum(p^2)
  gamma_inverse_simpson <- 1 / gamma_simpson_dominance
  gamma_richness <- nrow(pooled)
  mean_alpha_richness <- mean(alpha$richness)
  mean_alpha_shannon <- mean(alpha$shannon)

  tibble::tibble(
    n_sites = dplyr::n_distinct(prepared$site),
    gamma_richness = gamma_richness,
    mean_alpha_richness = mean_alpha_richness,
    beta_whittaker = gamma_richness / mean_alpha_richness,
    beta_additive_richness = gamma_richness - mean_alpha_richness,
    gamma_shannon = gamma_shannon,
    mean_alpha_shannon = mean_alpha_shannon,
    beta_additive_shannon = gamma_shannon - mean_alpha_shannon,
    gamma_simpson_dominance = gamma_simpson_dominance,
    gamma_inverse_simpson = gamma_inverse_simpson
  )
}
