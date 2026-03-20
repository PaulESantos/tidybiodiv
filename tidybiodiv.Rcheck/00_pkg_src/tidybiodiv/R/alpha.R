#' Compute alpha diversity metrics by site
#'
#' Calculates richness and structure metrics for each site using a tidy interface.
#'
#' @param data A data frame or tibble.
#' @param site Column with site names.
#' @param species Column with species names.
#' @param abundance Optional abundance column. If omitted, presence records are
#'   counted as `1`.
#' @param base Logarithm base used for Shannon entropy. Defaults to natural log.
#'
#' @return A tibble with one row per site.
#' @export
#'
#' @examples
#' alpha_metrics(dune_tidy, site, species, abundance)
alpha_metrics <- function(data, site, species, abundance = NULL, base = exp(1)) {
  prepared <- prepare_biodiv_data(
    data = data,
    site = {{ site }},
    species = {{ species }},
    abundance = {{ abundance }}
  )

  prepared |>
    dplyr::group_by(.data$site) |>
    dplyr::group_modify(
      \(x, y) {
        counts <- x$abundance
        individuals <- sum(counts)
        richness <- length(counts)
        p <- counts / individuals
        shannon <- -sum(p * log(p, base = base))
        simpson_dominance <- sum(p^2)
        inverse_simpson <- 1 / simpson_dominance

        tibble::tibble(
          individuals = individuals,
          richness = richness,
          margalef = if (individuals > 1) (richness - 1) / log(individuals) else NA_real_,
          menhinick = richness / sqrt(individuals),
          fisher_alpha = fisher_alpha_solver(richness, individuals),
          shannon = shannon,
          simpson_dominance = simpson_dominance,
          simpson_diversity = 1 - simpson_dominance,
          inverse_simpson = inverse_simpson,
          pielou_evenness = if (richness > 1) shannon / log(richness, base = base) else NA_real_,
          berger_parker = max(counts) / individuals,
          hill_q0 = richness,
          hill_q1 = base^shannon,
          hill_q2 = inverse_simpson
        )
      }
    ) |>
    dplyr::ungroup()
}
