#' Compute the importance value index (IVI)
#'
#' Calculates relative density, relative frequency, and relative dominance by
#' species, returning both the summed IVI (`0` to `300`) and the mean IVI (`0`
#' to `100`).
#'
#' @param data A data frame or tibble.
#' @param sample_unit Column identifying sampling units such as plots or
#'   subplots.
#' @param species Column with species names.
#' @param basal_area Column with basal area values.
#' @param abundance Optional abundance column. If omitted, each row is treated
#'   as one individual.
#'
#' @return A tibble ordered from highest to lowest IVI.
#' @export
#'
#' @examples
#' trees <- tibble::tribble(
#'   ~plot, ~species, ~basal_area,
#'   "A", "sp1", 10,
#'   "A", "sp2", 3,
#'   "B", "sp1", 8,
#'   "B", "sp3", 2
#' )
#'
#' importance_value(trees, plot, species, basal_area)
importance_value <- function(data, sample_unit, species, basal_area, abundance = NULL) {
  validate_biodiv_table(data)

  sample_unit_quo <- rlang::enquo(sample_unit)
  species_quo <- rlang::enquo(species)
  basal_area_quo <- rlang::enquo(basal_area)
  abundance_quo <- rlang::enquo(abundance)

  prepared <- tibble::as_tibble(data) |>
    dplyr::transmute(
      sample_unit = as.character(!!sample_unit_quo),
      species = as.character(!!species_quo),
      basal_area = as.numeric(!!basal_area_quo),
      abundance = if (rlang::quo_is_null(abundance_quo)) {
        1
      } else {
        as.numeric(!!abundance_quo)
      }
    )

  if (anyNA(prepared$sample_unit) || anyNA(prepared$species) || any(prepared$sample_unit == "") || any(prepared$species == "")) {
    rlang::abort("`sample_unit` and `species` must be present and non-empty.")
  }

  if (anyNA(prepared$abundance) || any(!is.finite(prepared$abundance))) {
    rlang::abort("`abundance` must be numeric, finite, and non-missing.")
  }

  if (anyNA(prepared$basal_area) || any(!is.finite(prepared$basal_area))) {
    rlang::abort("`basal_area` must be numeric, finite, and non-missing.")
  }

  if (any(prepared$abundance < 0)) {
    rlang::abort("`abundance` must contain non-negative values.")
  }

  if (any(prepared$basal_area < 0)) {
    rlang::abort("`basal_area` must contain non-negative values.")
  }

  prepared <- dplyr::filter(prepared, .data$abundance > 0)

  if (nrow(prepared) == 0L) {
    rlang::abort("`data` must contain at least one positive abundance.")
  }

  total_basal_area <- sum(prepared$basal_area)
  if (total_basal_area <= 0) {
    rlang::abort("`basal_area` must contain at least one positive value.")
  }

  n_sample_units <- dplyr::n_distinct(prepared$sample_unit)

  prepared |>
    dplyr::group_by(.data$species) |>
    dplyr::summarise(
      individuals = sum(.data$abundance),
      sample_units_present = dplyr::n_distinct(.data$sample_unit),
      basal_area = sum(.data$basal_area),
      .groups = "drop"
    ) |>
    dplyr::mutate(
      absolute_frequency = (.data$sample_units_present / n_sample_units) * 100,
      relative_density = (.data$individuals / sum(.data$individuals)) * 100,
      relative_frequency = (.data$sample_units_present / sum(.data$sample_units_present)) * 100,
      relative_dominance = (.data$basal_area / sum(.data$basal_area)) * 100,
      ivi_sum = .data$relative_density + .data$relative_frequency + .data$relative_dominance,
      ivi = .data$ivi_sum / 3
    ) |>
    dplyr::arrange(dplyr::desc(.data$ivi), dplyr::desc(.data$relative_dominance), .data$species)
}
