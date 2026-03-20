library(dplyr)
library(tibble)
library(tidyr)
library(vegan)

load("data/tidybiodiv-data.rda")

make_tidy_comm <- function(x, prefix) {
  x <- as.data.frame(x)

  tibble::rownames_to_column(x, var = "plot_id") |>
    mutate(plot_id = sprintf("%s_%02d", prefix, seq_len(n()))) |>
    tidyr::pivot_longer(
      cols = -"plot_id",
      names_to = "species",
      values_to = "abundance"
    ) |>
    dplyr::filter(.data$abundance > 0) |>
    dplyr::transmute(
      site = .data$plot_id,
      sample = .data$plot_id,
      species = trimws(as.character(.data$species)),
      abundance = as.numeric(.data$abundance)
    )
}

data("dune", package = "vegan")
data("BCI", package = "vegan")

dune_tidy <- make_tidy_comm(dune, "dune")
bci_tidy <- make_tidy_comm(BCI, "bci")

save(
  bats_jalcomulco,
  bats_cultivo_samples,
  dune_tidy,
  bci_tidy,
  file = "data/tidybiodiv-data.rda",
  compress = "bzip2"
)
