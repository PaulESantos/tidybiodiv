#' Tidy dune community data
#'
#' A tidy long-format version of `vegan::dune`, prepared as one of the primary
#' example datasets for `tidybiodiv`.
#'
#' @format A tibble with 197 rows and 4 variables:
#' \describe{
#'   \item{site}{Plot identifier used in site-level analyses.}
#'   \item{sample}{Sampling unit identifier used in sample-based analyses.}
#'   \item{species}{Species name from the original `vegan::dune` dataset.}
#'   \item{abundance}{Observed abundance.}
#' }
#' @source `vegan::dune`
"dune_tidy"

#' Tidy BCI forest community data
#'
#' A tidy long-format version of `vegan::BCI`, prepared as a larger community
#' dataset for examples, benchmarks, and documentation.
#'
#' @format A tibble with 4,539 rows and 4 variables:
#' \describe{
#'   \item{site}{Plot identifier used in site-level analyses.}
#'   \item{sample}{Sampling unit identifier used in sample-based analyses.}
#'   \item{species}{Species name from the original `vegan::BCI` dataset.}
#'   \item{abundance}{Observed abundance.}
#' }
#' @source `vegan::BCI`
"bci_tidy"

#' Bat abundances from Jalcomulco
#'
#' A compact site-level bat dataset retained for backward compatibility and
#' lightweight examples.
#'
#' @format A tibble with 18 rows and 3 variables:
#' \describe{
#'   \item{site}{Site or habitat type.}
#'   \item{species}{Species name.}
#'   \item{abundance}{Observed abundance.}
#' }
"bats_jalcomulco"

#' Sample-level pedagogical bat dataset
#'
#' A compact sample-level bat dataset retained for backward compatibility and
#' lightweight incidence examples.
#'
#' @format A tibble with 49 rows and 3 variables:
#' \describe{
#'   \item{sample}{Sampling unit identifier.}
#'   \item{species}{Species name.}
#'   \item{abundance}{Observed abundance.}
#' }
"bats_cultivo_samples"
