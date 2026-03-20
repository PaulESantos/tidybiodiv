#' Convert a community matrix to tidy format
#'
#' Converts a site-by-species matrix or data frame to a tidy tibble with
#' `site`, `species`, and `abundance` columns.
#'
#' @param x A matrix or data frame containing community data.
#' @param site Optional site identifier column when `x` is a data frame without
#'   row names.
#' @param drop_zeros Should zero-abundance entries be removed?
#'
#' @return A tibble in long format.
#' @export
#'
#' @examples
#' mat <- community_matrix(dune_tidy, site, species, abundance)
#' community_tibble(mat)
community_tibble <- function(x, site = NULL, drop_zeros = TRUE) {
  if (!inherits(x, c("matrix", "data.frame"))) {
    rlang::abort("`x` must be a matrix or data frame.")
  }

  site_quo <- rlang::enquo(site)

  if (inherits(x, "matrix")) {
    species_data <- x

    if (is.null(colnames(species_data))) {
      colnames(species_data) <- paste0("species_", seq_len(ncol(species_data)))
    }

    site_ids <- rownames(species_data)
    if (is.null(site_ids)) {
      site_ids <- paste0("site_", seq_len(nrow(species_data)))
    }

    species_data <- tibble::as_tibble(species_data, .name_repair = "minimal")
  } else {
    if (!rlang::quo_is_null(site_quo)) {
      site_name <- rlang::as_name(site_quo)

      if (!site_name %in% names(x)) {
        rlang::abort("`site` must refer to an existing column in `x`.")
      }

      site_ids <- x[[site_name]]
      species_data <- dplyr::select(tibble::as_tibble(x), -dplyr::all_of(site_name))
    } else if (tibble::has_rownames(x)) {
      site_ids <- rownames(x)
      species_data <- tibble::as_tibble(x, .name_repair = "minimal")
    } else {
      rlang::abort("Provide `site` when `x` is a data frame without row names.")
    }
  }

  out <- species_data |>
    dplyr::mutate(site = as.character(site_ids), .before = 1) |>
    tidyr::pivot_longer(
      cols = -"site",
      names_to = "species",
      values_to = "abundance"
    ) |>
    dplyr::mutate(
      species = as.character(.data$species),
      abundance = as.numeric(.data$abundance)
    )

  if (anyNA(out$site) || anyNA(out$species) || any(out$site == "") || any(out$species == "")) {
    rlang::abort("Site and species identifiers must be present and non-empty.")
  }

  if (anyNA(out$abundance) || any(!is.finite(out$abundance))) {
    rlang::abort("Community values must be numeric, finite, and non-missing.")
  }

  if (any(out$abundance < 0)) {
    rlang::abort("Community values must be non-negative.")
  }

  if (isTRUE(drop_zeros)) {
    out <- dplyr::filter(out, .data$abundance > 0)
  }

  out
}
