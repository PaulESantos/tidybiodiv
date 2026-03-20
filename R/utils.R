validate_biodiv_table <- function(data) {
  if (!inherits(data, "data.frame")) {
    rlang::abort("`data` must be a data frame or tibble.")
  }

  if (nrow(data) == 0L) {
    rlang::abort("`data` must contain at least one row.")
  }
}

prepare_biodiv_data <- function(data, site, species, abundance = NULL) {
  validate_biodiv_table(data)

  site_quo <- rlang::enquo(site)
  species_quo <- rlang::enquo(species)
  abundance_quo <- rlang::enquo(abundance)

  out <- tibble::as_tibble(data) |>
    dplyr::transmute(
      site = as.character(!!site_quo),
      species = as.character(!!species_quo),
      abundance = if (rlang::quo_is_null(abundance_quo)) {
        1
      } else {
        as.numeric(!!abundance_quo)
      }
    )

  if (anyNA(out$site) || anyNA(out$species)) {
    rlang::abort("`site` and `species` must not contain missing values.")
  }

  if (any(out$site == "") || any(out$species == "")) {
    rlang::abort("`site` and `species` must not contain empty strings.")
  }

  if (anyNA(out$abundance) || any(!is.finite(out$abundance))) {
    rlang::abort("`abundance` must be numeric, finite, and must not contain missing values.")
  }

  if (any(out$abundance < 0)) {
    rlang::abort("`abundance` must contain non-negative values.")
  }

  out <- out |>
    dplyr::group_by(.data$site, .data$species) |>
    dplyr::summarise(abundance = sum(.data$abundance), .groups = "drop") |>
    dplyr::filter(.data$abundance > 0)

  if (nrow(out) == 0L) {
    rlang::abort("`data` must contain at least one positive abundance after aggregation.")
  }

  out
}

prepare_sample_data <- function(data, sample, species, abundance = NULL) {
  validate_biodiv_table(data)

  sample_quo <- rlang::enquo(sample)
  species_quo <- rlang::enquo(species)
  abundance_quo <- rlang::enquo(abundance)

  out <- tibble::as_tibble(data) |>
    dplyr::transmute(
      sample = as.character(!!sample_quo),
      species = as.character(!!species_quo),
      abundance = if (rlang::quo_is_null(abundance_quo)) {
        1
      } else {
        as.numeric(!!abundance_quo)
      }
    )

  if (anyNA(out$sample) || anyNA(out$species)) {
    rlang::abort("`sample` and `species` must not contain missing values.")
  }

  if (any(out$sample == "") || any(out$species == "")) {
    rlang::abort("`sample` and `species` must not contain empty strings.")
  }

  if (anyNA(out$abundance) || any(!is.finite(out$abundance))) {
    rlang::abort("`abundance` must be numeric, finite, and must not contain missing values.")
  }

  if (any(out$abundance < 0)) {
    rlang::abort("`abundance` must contain non-negative values.")
  }

  out <- out |>
    dplyr::group_by(.data$sample, .data$species) |>
    dplyr::summarise(abundance = sum(.data$abundance), .groups = "drop") |>
    dplyr::filter(.data$abundance > 0)

  if (nrow(out) == 0L) {
    rlang::abort("`data` must contain at least one positive abundance after aggregation.")
  }

  out
}

wide_matrix <- function(data, row_col, presence_absence = FALSE) {
  row_col <- rlang::arg_match(row_col, values = c("site", "sample"))

  value_name <- if (presence_absence) "value" else "abundance"

  wide <- data |>
    dplyr::mutate(value = if (presence_absence) as.numeric(.data$abundance > 0) else .data$abundance) |>
    dplyr::select(dplyr::all_of(c(row_col, "species", value_name))) |>
    tidyr::pivot_wider(
      names_from = "species",
      values_from = tidyselect::all_of(value_name),
      values_fill = 0
    )

  ids <- wide[[row_col]]
  wide[[row_col]] <- NULL

  mat <- as.matrix(wide)
  rownames(mat) <- ids
  storage.mode(mat) <- "double"
  mat
}

fisher_alpha_solver <- function(richness, individuals) {
  if (richness <= 1 || individuals <= 1 || richness >= individuals) {
    return(NA_real_)
  }

  objective <- function(alpha) {
    alpha * log1p(individuals / alpha) - richness
  }

  upper <- 1
  while (objective(upper) < 0 && upper < 1e8) {
    upper <- upper * 2
  }

  stats::uniroot(objective, c(1e-8, upper))$root
}

safe_sd <- function(x) {
  if (length(x) <= 1L) {
    return(0)
  }

  stats::sd(x)
}

rarefaction_expected <- function(counts, sample_size) {
  total <- sum(counts)

  if (sample_size < 0 || sample_size > total) {
    return(NA_real_)
  }

  if (sample_size == 0) {
    return(0)
  }

  if (sample_size == total) {
    return(sum(counts > 0))
  }

  denom <- lchoose(total, sample_size)
  probs_absent <- purrr::map_dbl(
    counts,
    \(n_i) {
      if ((total - n_i) < sample_size) {
        return(0)
      }
      exp(lchoose(total - n_i, sample_size) - denom)
    }
  )

  sum(1 - probs_absent)
}
