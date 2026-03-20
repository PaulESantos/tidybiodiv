#' Build a community matrix from tidy data
#'
#' Converts long biodiversity data into a site-by-species matrix.
#'
#' @param data A data frame or tibble.
#' @param site Column with site names.
#' @param species Column with species names.
#' @param abundance Optional abundance column. If omitted, each record is treated
#'   as a presence.
#' @param presence_absence Should the returned matrix be converted to incidence
#'   values (`0`/`1`)?
#'
#' @return A numeric matrix with sites in rows and species in columns.
#' @export
#'
#' @examples
#' community_matrix(dune_tidy, site, species, abundance)
#' community_matrix(dune_tidy, site, species, abundance, presence_absence = TRUE)
community_matrix <- function(data, site, species, abundance = NULL, presence_absence = FALSE) {
  prepared <- prepare_biodiv_data(
    data = data,
    site = {{ site }},
    species = {{ species }},
    abundance = {{ abundance }}
  )

  wide_matrix(prepared, row_col = "site", presence_absence = presence_absence)
}
