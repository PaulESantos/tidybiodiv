<!-- README.md is generated from README.Rmd. Please edit that file. -->



# tidybiodiv

`tidybiodiv` is an R package for species-level biodiversity analysis with a
tidyverse-friendly API.

## Scope

The package provides tools for:

- alpha diversity
- beta diversity
- beta partitioning into turnover and nestedness
- gamma diversity
- individual-based rarefaction
- sample-based accumulation
- incidence-based richness estimation
- community matrix conversion
- rank-abundance summaries
- importance value summaries for vegetation data

## Data structure

Most functions work with long tables that contain at least:

- `site`: site or community identifier
- `species`: species name
- `abundance`: abundance, count, or weight


``` r
library(dplyr)

dune_tidy |>
  dplyr::slice_head(n = 10)
#> # A tibble: 10 × 4
#>    site    sample  species  abundance
#>    <chr>   <chr>   <chr>        <dbl>
#>  1 dune_01 dune_01 Achimill         1
#>  2 dune_01 dune_01 Elymrepe         4
#>  3 dune_01 dune_01 Lolipere         7
#>  4 dune_01 dune_01 Poaprat          4
#>  5 dune_01 dune_01 Poatriv          2
#>  6 dune_02 dune_02 Achimill         3
#>  7 dune_02 dune_02 Alopgeni         2
#>  8 dune_02 dune_02 Bellpere         3
#>  9 dune_02 dune_02 Bromhord         4
#> 10 dune_02 dune_02 Elymrepe         4

bci_tidy |>
  dplyr::slice_head(n = 10)
#> # A tibble: 10 × 4
#>    site   sample species                 abundance
#>    <chr>  <chr>  <chr>                       <dbl>
#>  1 bci_01 bci_01 Alchornea.costaricensis         2
#>  2 bci_01 bci_01 Alseis.blackiana               25
#>  3 bci_01 bci_01 Annona.spraguei                 1
#>  4 bci_01 bci_01 Apeiba.glabra                  13
#>  5 bci_01 bci_01 Apeiba.tibourbou                2
#>  6 bci_01 bci_01 Astronium.graveolens            6
#>  7 bci_01 bci_01 Beilschmiedia.pendula           4
#>  8 bci_01 bci_01 Brosimum.alicastrum             5
#>  9 bci_01 bci_01 Casearia.arborea                1
#> 10 bci_01 bci_01 Casearia.sylvestris             2
```

## Community matrix conversion

`community_matrix()` converts tidy long data to a site-by-species matrix.


``` r
comm <- community_matrix(dune_tidy, site, species, abundance)
comm[1:6, 1:6]
#>         Achimill Elymrepe Lolipere Poaprat Poatriv Alopgeni
#> dune_01        1        4        7       4       2        0
#> dune_02        3        4        5       4       7        2
#> dune_03        0        4        6       5       6        7
#> dune_04        0        4        5       4       5        2
#> dune_05        2        4        2       2       6        0
#> dune_06        2        0        6       3       4        0
```

`community_tibble()` converts a community matrix back to tidy long format.


``` r
community_tibble(comm)
#> # A tibble: 197 × 3
#>    site    species  abundance
#>    <chr>   <chr>        <dbl>
#>  1 dune_01 Achimill         1
#>  2 dune_01 Elymrepe         4
#>  3 dune_01 Lolipere         7
#>  4 dune_01 Poaprat          4
#>  5 dune_01 Poatriv          2
#>  6 dune_02 Achimill         3
#>  7 dune_02 Elymrepe         4
#>  8 dune_02 Lolipere         5
#>  9 dune_02 Poaprat          4
#> 10 dune_02 Poatriv          7
#> # ℹ 187 more rows
```

## Alpha diversity

`alpha_metrics()` computes within-site richness and diversity summaries.


``` r
alpha_metrics(dune_tidy, site, species, abundance)
#> # A tibble: 20 × 15
#>    site    individuals richness margalef menhinick fisher_alpha shannon
#>    <chr>         <dbl>    <int>    <dbl>     <dbl>        <dbl>   <dbl>
#>  1 dune_01          18        5     1.38      1.18         2.29    1.44
#>  2 dune_02          42       10     2.41      1.54         4.15    2.25
#>  3 dune_03          40       10     2.44      1.58         4.28    2.19
#>  4 dune_04          45       13     3.15      1.94         6.13    2.43
#>  5 dune_05          43       14     3.46      2.13         7.22    2.54
#>  6 dune_06          48       11     2.58      1.59         4.46    2.35
#>  7 dune_07          40       13     3.25      2.06         6.69    2.47
#>  8 dune_08          40       12     2.98      1.90         5.81    2.43
#>  9 dune_09          42       13     3.21      2.01         6.44    2.49
#> 10 dune_10          43       12     2.92      1.83         5.52    2.40
#> 11 dune_11          32        9     2.31      1.59         4.16    2.11
#> 12 dune_12          35        9     2.25      1.52         3.92    2.11
#> 13 dune_13          33       10     2.57      1.74         4.88    2.10
#> 14 dune_14          24        7     1.89      1.43         3.32    1.86
#> 15 dune_15          23        8     2.23      1.67         4.35    1.98
#> 16 dune_16          33        8     2.00      1.39         3.36    1.96
#> 17 dune_17          15        7     2.22      1.81         5.11    1.88
#> 18 dune_18          27        9     2.43      1.73         4.73    2.08
#> 19 dune_19          31        9     2.33      1.62         4.26    2.13
#> 20 dune_20          31        8     2.04      1.44         3.49    2.05
#> # ℹ 8 more variables: simpson_dominance <dbl>, simpson_diversity <dbl>,
#> #   inverse_simpson <dbl>, pielou_evenness <dbl>, berger_parker <dbl>,
#> #   hill_q0 <int>, hill_q1 <dbl>, hill_q2 <dbl>
```

## Rarefaction

`rarefy_sites()` computes individual-based rarefaction curves by site.


``` r
rare_curve <- rarefy_sites(
  dune_tidy,
  site,
  species,
  abundance,
  sample_sizes = c(5, 10, 15)
)

rare_curve
#> # A tibble: 60 × 5
#> # Groups:   site [20]
#>    site    sample_size expected_richness observed_richness individuals
#>    <chr>         <int>             <dbl>             <int>       <dbl>
#>  1 dune_01           5              3.25                 5          18
#>  2 dune_01          10              4.33                 5          18
#>  3 dune_01          15              4.81                 5          18
#>  4 dune_02           5              4.18                10          42
#>  5 dune_02          10              6.76                10          42
#>  6 dune_02          15              8.29                10          42
#>  7 dune_03           5              4.10                10          40
#>  8 dune_03          10              6.53                10          40
#>  9 dune_03          15              7.99                10          40
#> 10 dune_04           5              4.28                13          45
#> # ℹ 50 more rows
```

`plot_rarefaction()` plots the rarefaction result.


``` r
plot_rarefaction(rare_curve)
```

![plot of chunk plot-rarefaction](man/figures/README-plot-rarefaction-1.png)

## Accumulation and richness estimation

`accumulate_species()` computes sample-based accumulation curves.


``` r
acc_curve <- accumulate_species(
  dune_tidy,
  sample,
  species,
  abundance,
  permutations = 20,
  seed = 123
)

acc_curve
#> # A tibble: 20 × 5
#>    samples richness_mean richness_sd richness_lower richness_upper
#>      <int>         <dbl>       <dbl>          <dbl>          <dbl>
#>  1       1          10.4       2.33            8.12           12.8
#>  2       2          15.1       1.83           13.3            16.9
#>  3       3          17.5       2.19           15.3            19.7
#>  4       4          20.4       2.26           18.2            22.7
#>  5       5          22.2       1.74           20.5            24.0
#>  6       6          23.1       1.71           21.4            24.8
#>  7       7          24.3       2.05           22.2            26.4
#>  8       8          25.6       1.88           23.7            27.4
#>  9       9          26.6       1.79           24.9            28.4
#> 10      10          27.3       1.69           25.6            29.0
#> 11      11          27.8       1.53           26.3            29.4
#> 12      12          28.5       1.10           27.4            29.6
#> 13      13          28.8       0.967          27.8            29.7
#> 14      14          29.2       0.616          28.6            29.8
#> 15      15          29.4       0.598          28.8            30.0
#> 16      16          29.5       0.513          29.0            30.0
#> 17      17          29.7       0.470          29.2            30.2
#> 18      18          29.8       0.410          29.4            30.2
#> 19      19          29.8       0.366          29.5            30.2
#> 20      20          30         0              30              30
```

`plot_accumulation()` plots the accumulation result.


``` r
plot_accumulation(acc_curve)
```

![plot of chunk plot-accumulation](man/figures/README-plot-accumulation-1.png)

`estimate_incidence_richness()` computes non-parametric richness estimators from incidence data.


``` r
estimate_incidence_richness(
  dune_tidy,
  sample,
  species,
  abundance
)
#> # A tibble: 1 × 8
#>   samples observed uniques duplicates chao2 jackknife1 jackknife2 bootstrap
#>     <int>    <int>   <int>      <int> <dbl>      <dbl>      <dbl>     <dbl>
#> 1      20       30       3          2  32.2       32.8       33.8      31.5
```

## Pairwise beta diversity

`beta_pairwise()` computes pairwise similarity and dissimilarity among sites.


``` r
beta_pairwise(
  dune_tidy,
  site,
  species,
  abundance,
  methods = c("jaccard", "sorensen", "bray_curtis")
)
#> # A tibble: 570 × 8
#>    site_1  site_2  method  similarity dissimilarity shared_species unique_site_1
#>    <chr>   <chr>   <chr>        <dbl>         <dbl>          <int>         <int>
#>  1 dune_01 dune_02 jaccard      0.5           0.5                5             0
#>  2 dune_01 dune_02 sorens…      0.667         0.333              5             0
#>  3 dune_01 dune_02 bray_c…      0.533         0.467              5             0
#>  4 dune_01 dune_03 jaccard      0.364         0.636              4             1
#>  5 dune_01 dune_03 sorens…      0.533         0.467              4             1
#>  6 dune_01 dune_03 bray_c…      0.552         0.448              4             1
#>  7 dune_01 dune_04 jaccard      0.286         0.714              4             1
#>  8 dune_01 dune_04 sorens…      0.444         0.556              4             1
#>  9 dune_01 dune_04 bray_c…      0.476         0.524              4             1
#> 10 dune_01 dune_05 jaccard      0.357         0.643              5             0
#> # ℹ 560 more rows
#> # ℹ 1 more variable: unique_site_2 <int>
```

`beta_partition()` partitions pairwise beta diversity into turnover and nestedness-related components.


``` r
beta_partition(dune_tidy, site, species, abundance)
#> # A tibble: 190 × 11
#>    site_1  site_2  shared_species unique_site_1 unique_site_2
#>    <chr>   <chr>            <int>         <int>         <int>
#>  1 dune_01 dune_02              5             0             5
#>  2 dune_01 dune_03              4             1             6
#>  3 dune_01 dune_04              4             1             9
#>  4 dune_01 dune_05              5             0             9
#>  5 dune_01 dune_06              4             1             7
#>  6 dune_01 dune_07              4             1             9
#>  7 dune_01 dune_08              3             2             9
#>  8 dune_01 dune_09              4             1             9
#>  9 dune_01 dune_10              4             1             8
#> 10 dune_01 dune_11              2             3             7
#> # ℹ 180 more rows
#> # ℹ 6 more variables: jaccard_dissimilarity <dbl>,
#> #   sorensen_dissimilarity <dbl>, turnover_baselga <dbl>,
#> #   nestedness_baselga <dbl>, replacement_legendre <dbl>,
#> #   richness_difference_legendre <dbl>
```

`complementarity()` measures pairwise complementarity between sites.


``` r
complementarity(dune_tidy, site, species, abundance)
#> # A tibble: 190 × 5
#>    site_1  site_2  union_richness unique_richness complementarity
#>    <chr>   <chr>            <int>           <dbl>           <dbl>
#>  1 dune_01 dune_02             10               5           0.5  
#>  2 dune_01 dune_03             11               7           0.636
#>  3 dune_01 dune_04             14              10           0.714
#>  4 dune_01 dune_05             14               9           0.643
#>  5 dune_01 dune_06             12               8           0.667
#>  6 dune_01 dune_07             14              10           0.714
#>  7 dune_01 dune_08             14              11           0.786
#>  8 dune_01 dune_09             14              10           0.714
#>  9 dune_01 dune_10             13               9           0.692
#> 10 dune_01 dune_11             12              10           0.833
#> # ℹ 180 more rows
```

`beta_whittaker()` computes Whittaker beta diversity from alpha and gamma richness.


``` r
beta_whittaker(dune_tidy, site, species, abundance)
#> # A tibble: 1 × 5
#>   n_sites gamma_richness mean_alpha_richness beta_whittaker
#>     <int>          <int>               <dbl>          <dbl>
#> 1      20             30                9.85           3.05
#> # ℹ 1 more variable: beta_whittaker_minus_one <dbl>
```

## Gamma diversity

`gamma_metrics()` summarizes pooled regional richness and diversity.


``` r
gamma_metrics(bci_tidy, site, species, abundance)
#> # A tibble: 1 × 10
#>   n_sites gamma_richness mean_alpha_richness beta_whittaker
#>     <int>          <int>               <dbl>          <dbl>
#> 1      50            225                90.8           2.48
#> # ℹ 6 more variables: beta_additive_richness <dbl>, gamma_shannon <dbl>,
#> #   mean_alpha_shannon <dbl>, beta_additive_shannon <dbl>,
#> #   gamma_simpson_dominance <dbl>, gamma_inverse_simpson <dbl>
```

## Rank-abundance profiles

`rank_abundance()` summarizes species dominance either across all sites or per site.


``` r
rank_pool <- rank_abundance(bci_tidy, site, species, abundance)
dplyr::slice_head(rank_pool, n = 10)
#> # A tibble: 10 × 8
#>    species                rank abundance relative_abundance cumulative_abundance
#>    <chr>                 <int>     <dbl>              <dbl>                <dbl>
#>  1 Faramea.occidentalis      1      1717             0.0800                 1717
#>  2 Trichilia.tuberculata     2      1681             0.0783                 3398
#>  3 Alseis.blackiana          3       983             0.0458                 4381
#>  4 Oenocarpus.mapora         4       788             0.0367                 5169
#>  5 Poulsenia.armata          5       755             0.0352                 5924
#>  6 Quararibea.asterolep…     6       724             0.0337                 6648
#>  7 Hirtella.triandra         7       681             0.0317                 7329
#>  8 Gustavia.superba          8       644             0.0300                 7973
#>  9 Virola.sebifera           9       617             0.0288                 8590
#> 10 Protium.tenuifolium      10       381             0.0178                 8971
#> # ℹ 3 more variables: cumulative_relative_abundance <dbl>,
#> #   log10_abundance <dbl>, n_sites <int>
```


``` r
rank_abundance(
  dune_tidy,
  site,
  species,
  abundance,
  level = "site"
)
#> # A tibble: 197 × 9
#>    site    species   rank abundance relative_abundance cumulative_abundance
#>    <chr>   <chr>    <int>     <dbl>              <dbl>                <dbl>
#>  1 dune_01 Lolipere     1         7             0.389                     7
#>  2 dune_01 Elymrepe     2         4             0.222                    11
#>  3 dune_01 Poaprat      3         4             0.222                    15
#>  4 dune_01 Poatriv      4         2             0.111                    17
#>  5 dune_01 Achimill     5         1             0.0556                   18
#>  6 dune_02 Poatriv      1         7             0.167                     7
#>  7 dune_02 Lolipere     2         5             0.119                    12
#>  8 dune_02 Scorautu     3         5             0.119                    17
#>  9 dune_02 Trifrepe     4         5             0.119                    22
#> 10 dune_02 Bromhord     5         4             0.0952                   26
#> # ℹ 187 more rows
#> # ℹ 3 more variables: cumulative_relative_abundance <dbl>,
#> #   log10_abundance <dbl>, species_richness <int>
```

`plot_rank_abundance()` plots rank-abundance profiles.


``` r
plot_rank_abundance(rank_pool, value = "abundance", label_top_n = 5)
```

![plot of chunk plot-rank-abundance](man/figures/README-plot-rank-abundance-1.png)

## Importance value index

`importance_value()` computes IVI summaries for vegetation census data.


``` r
trees <- tibble::tribble(
  ~plot, ~species, ~basal_area, ~count,
  "A", "sp1", 10, 5,
  "A", "sp2", 3, 2,
  "B", "sp1", 8, 4,
  "B", "sp3", 2, 1,
  "C", "sp2", 4, 3
)

importance_value(trees, plot, species, basal_area, count)
#> # A tibble: 3 × 10
#>   species individuals sample_units_present basal_area absolute_frequency
#>   <chr>         <dbl>                <int>      <dbl>              <dbl>
#> 1 sp1               9                    2         18               66.7
#> 2 sp2               5                    2          7               66.7
#> 3 sp3               1                    1          2               33.3
#> # ℹ 5 more variables: relative_density <dbl>, relative_frequency <dbl>,
#> #   relative_dominance <dbl>, ivi_sum <dbl>, ivi <dbl>
```

## Citation


``` r
citation("tidybiodiv")
```

## Included datasets

- `dune_tidy`: primary tidy example dataset derived from `vegan::dune`
- `bci_tidy`: larger tidy forest dataset derived from `vegan::BCI`
- `bats_jalcomulco`: compact legacy site-level dataset kept for backward compatibility
- `bats_cultivo_samples`: compact legacy sample-level dataset kept for backward compatibility
