# Paper comparison

The public author manuscript is at [`ms/main.pdf`](../ms/main.pdf). Its MD5 is
`3e80da54bdfaba3d5c7f9fa3a4303b4a`; the source was
<https://gsood.com/research/papers/guess.pdf>.

`scripts/02_estimate.R` combines values transcribed from pages 16--24,
the results produced by the deposited workflow, and the maintained analysis.
The transcribed paper and deposit values live in `data/benchmarks.csv`.
The complete generated comparison is `tabs/paper_comparison.csv`, with an
HTML rendering in `tabs/paper_comparison.html`.

The paper's mean T1/T2 alpha values (.495/.561), 18 of 23 increases, and mean
raw/LCA/standard learning (.158/.210/.182) across items reproduce after rounding.

## Gender gaps

The [deposited analysis](https://github.com/finite-sample/know_guess_forget/blob/dataverse-original/README.md)
fits a common male-minus-female difference across participants, allowing the
baseline to vary by poll. Among 6,633 participants with recorded gender,
the deposited and current models both reproduce the paper's four gaps to
three decimals. The raw and LCA gaps are .067 and .039 for initial knowledge
and −.022 and −.007 for learning. A small estimated gap alone cannot establish
that the groups learned equally.

Averaging the 23 poll-specific gaps equally gives .070 and −.006 for the
current raw knowledge and LCA learning gaps, respectively. Those averages
give small polls as much weight as large ones. The separate
[poll estimates](../tabs/gender_gaps.csv) use female minus male.

## Item diagnostics

Two item-level diagnostics have larger discrepancies:

- The paper says LCA learning exceeds raw learning for 78.5% of items. The
  deposited code produces 80.8%; current `guess` produces 80.2%.
- The paper/deposit reports acceptable LCA fit for 83.1% of items. Current
  `guess`, using its present goodness-of-fit implementation and optimizer,
  gives 75.1%. The deposited chi-square test divides squared residuals by
  observed counts and uses eight degrees of freedom. The current test uses
  fitted counts and one degree of freedom after estimating the model.
  Passing the cutoff means the test did not reject the model.

## Poll-level learning

Page 22 reports .140 raw and .171 LCA learning. The difference is 3.1
percentage points, or 22.1% of .140. The abstract reports about 13% more
learning. We could not reproduce that figure. With equal weight on each
item the current increase is 33.1%, and with equal weight on each poll
it is 30.7%.

The [deposited weighting script](https://github.com/finite-sample/know_guess_forget/blob/dataverse-original/scripts/08_weighting.R)
weights each poll by the inverse of its squared standard error for that
method. The [transcription](../data/table_f1.csv) preserves the printed
order of Table F1 on page 62. The [test](../tests/testthat/test-pooling.R)
recalculates the means before and after exchanging the last two columns
of standard errors.

| Source | Raw | LCA | Standard |
|---|---:|---:|---:|
| Printed footer | .14 | .17 | .168 |
| Printed rows | .14010 | .19642 | .14305 |
| Printed rows with LCA and standard errors exchanged | .14010 | .16832 | .16808 |
| Deposited workflow, before rounding | .14004 | .16987 | .16778 |

The [bootstrap rerun](../data/deposit_f1.csv) reproduces all 69 printed
point estimates after rounding. It reproduces all 69 standard errors when
the two adjusted columns are exchanged. In Australia, for example, the
bootstrap gives .023 for LCA and .018 for the standard correction. Table F1
prints .018 and .023. The two errors coincide after rounding in UK BGE.

Using the unrounded values reproduces the footer. The pooled standard errors
are .00270, .00378 and .00352, respectively. Page 22 gives .171 for LCA and
.003 for the standard correction's standard error, versus .170 and .004
from the rerun. The pooled LCA estimate is 21.3% above raw. Each method
weights the polls differently, so the comparison reflects both the change
in scores and the change in weights.

To reconstruct the benchmark, use the
[original functions](https://github.com/finite-sample/know_guess_forget/blob/dataverse-original/scripts/00_base_functions.R)
with Rsolnp 1.16 and set `RNGversion("3.2.3")` before resampling. The rerun
used R 4.6.0. For each poll, use its original raw, LCA and standard item
means and the three outputs of `guess_stnderr(pre_test, pst_test, lucky)$stnderrs.effects`
in that order. The function resets seed 31415 and resamples participants
100 times per poll. The routine tests use the saved estimates to avoid
refitting the historical model for every bootstrap sample.
