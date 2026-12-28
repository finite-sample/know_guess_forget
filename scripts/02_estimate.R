prepared <- readRDS(prepared_data_file)
results <- purrr::pmap(
  list(prepared$polls, poll_manifest$file, poll_manifest$poll), analyze_poll
)

write_result <- function(component, filename) {
  results |>
    purrr::map(component) |>
    purrr::list_rbind() |>
    readr::write_csv(file.path(table_dir, filename))
}

write_result("item", "item_level.csv")
write_result("poll", "poll_level.csv")
write_result("gender", "gender_gaps.csv")
write_result("reliability", "reliability.csv")

modern_items <- read_tab("item_level.csv")
modern_reliability <- read_tab("reliability.csv")
# The deposited model fits one common gap with a separate random intercept per poll.
people <- purrr::list_rbind(purrr::map(results, "people"))
people <- dplyr::filter(people, !is.na(female))
stopifnot(all(people$female %in% 0:1))
people$male <- 1 - people$female
pooled_gap <- function(score) {
  people$score <- score
  model <- lme4::lmer(score ~ male + (1 | poll), data = people)
  unname(lme4::fixef(model)["male"])
}

current <- c(
  "Mean alpha, T1" = mean(modern_reliability$alpha_t1),
  "Mean alpha, T2" = mean(modern_reliability$alpha_t2),
  "Polls with alpha increase" = sum(modern_reliability$alpha_t2 > modern_reliability$alpha_t1),
  "Mean raw learning" = mean(modern_items$raw),
  "Mean LCA learning" = mean(modern_items$lca),
  "Mean standard-correction learning" = mean(modern_items$standard),
  "Items where LCA exceeds raw" = mean(modern_items$lca > modern_items$raw),
  "Items where standard correction exceeds raw" = mean(modern_items$standard > modern_items$raw),
  "Items fitting LCA" = mean(modern_items$gof_p_value >= .05),
  "Male-minus-female T1 raw knowledge gap" = pooled_gap(people$raw_knowledge),
  "Male-minus-female T1 LCA knowledge gap" = pooled_gap(people$lca_knowledge),
  "Male-minus-female raw learning gap" = pooled_gap(people$raw_learning),
  "Male-minus-female LCA learning gap" = pooled_gap(people$lca_learning)
)

comparison <- compare_benchmarks(prepared$benchmarks, current)
readr::write_csv(comparison, file.path(table_dir, "paper_comparison.csv"))
