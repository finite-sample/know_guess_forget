test_that("Table F1 distinguishes printed and transposed standard errors", {
  rows <- read.csv(project_file("data", "table_f1.csv"))
  expect_setequal(rows$file, poll_manifest$file)
  expect_equal(nrow(rows), 23)
  polls <- read_tab("poll_level.csv")
  polls <- polls[match(poll_manifest$poll[match(rows$file, poll_manifest$file)], polls$poll), ]
  expect_equal(round(polls$raw, 3), rows$raw)
  expect_equal(round(polls$standard, 3), rows$standard)

  pool <- function(method, se_method = method) {
    se <- rows[[paste0(se_method, "_se")]]
    expect_true(all(is.finite(se) & se > 0))
    weighted.mean(rows[[method]], 1 / se^2)
  }
  printed <- c(pool("raw"), pool("lca"), pool("standard"))
  expect_equal(round(printed, 5), c(.14010, .19642, .14305))
  swapped <- c(pool("lca", "standard"), pool("standard", "lca"))
  expect_equal(round(swapped, 5), c(.16832, .16808))
})

test_that("the deposited bootstrap reproduces the footer and locates the transposition", {
  printed <- read.csv(project_file("data", "table_f1.csv"))
  deposit <- read.csv(project_file("data", "deposit_f1.csv"))
  expect_equal(nrow(deposit), 23)
  deposit <- deposit[match(printed$file, deposit$file), ]
  expect_equal(round(deposit$raw_se, 3), printed$raw_se)
  expect_equal(round(deposit$lca_se, 3), printed$standard_se)
  expect_equal(round(deposit$standard_se, 3), printed$lca_se)
  for (method in c("raw", "lca", "standard")) {
    expect_equal(round(deposit[[method]], 3), printed[[method]])
  }
  means <- with(deposit, c(
    weighted.mean(raw, raw_se^-2),
    weighted.mean(lca, lca_se^-2),
    weighted.mean(standard, standard_se^-2)
  ))
  expect_equal(round(means, 3), c(.140, .170, .168))
  expect_equal(round(100 * (means[2] / means[1] - 1), 1), 21.3)
})
