# Revisiting the Value of the Mid-Range Jumper

**2018–19 Big 12 men's basketball | Baylor case study**

A reconstruction and methodological extension of my award-winning 2023 National Collegiate Sport Analytics Championship research.

**Author:** Jacob Kauffman  
**Tools:** R (hoopR), Python, pandas, NumPy, scikit-learn, SciPy, Matplotlib, Parquet

[Full research report](results/summary/research_summary.md) · [Methods and notebooks](#analysis-workflow) · [Reproduce the analysis](#reproduction)

## Research question

When is a mid-range jumper a worthwhile option, and how much might a college basketball team gain from selectively reallocating those attempts toward the rim or the three-point line?

This project reconstructs historical shot-level and box-score data for the 2018–19 Big 12 conference regular season. It goes beyond a simple comparison of shooting percentages by examining incomplete shot-location coverage, quantifying uncertainty across games, evaluating predictive models on held-out games, and constructing a constrained Baylor shot-selection scenario.

The current implementation is a retrospective reconstruction and extension, not an exact reproduction of the original competition submission.

## Key results

| Finding | Result |
| --- | ---: |
| Conference zone-analysis coverage | 57 of 90 games |
| Classified field goal attempts | 6,324 |
| Conference close-range points per attempt | 1.202 |
| Conference three-point points per attempt | 1.063 |
| Conference mid-range points per attempt | 0.679 |
| Baylor hypothetical replacements | 37 of 185 mid-range jumpers (20%) |
| Baylor modeled scoring gain | **+1.55 field goal points per eligible game** |
| Baylor modeled efficiency gain | **+2.71 field goal points per 100 FGA** |

The Baylor scenario uses 12 eligible games and reallocates 20 mid-range jumpers to close range and 17 to three-point attempts without increasing the number of field goal attempts. Evaluating those same assignments under three probability models yields estimates of **+1.41 to +1.55 field goal points per game**.

These are conditional modeled estimates, not an observed intervention or a causal claim about additional points, possessions or wins.

### Observed scoring efficiency

![Observed scoring efficiency for the Big 12 and Baylor, with game-clustered intervals](figures/summary/01_observed_efficiency.png)

In the primary sample, three-point attempts outperformed mid-range attempts by 0.384 points per attempt across the Big 12 (game-clustered 95% interval: 0.303–0.466). For Baylor, the difference was 0.381 (0.061–0.715).

Points per field goal attempt (PPA) measures field goal scoring only; it is not points per possession and excludes free throws, turnovers and subsequent offensive rebound value.

### Missingness and selection bias

![Coverage varies by home venue; full-season mid-range efficiency bounds depend on shot-zone assumptions](figures/summary/02_coverage_and_bounds.png)

Coverage was uneven: all nine Kansas home games qualified for the primary zone sample, compared with two of nine Oklahoma home games. Baylor went 5–7 in its eligible games and 5–1 in the omitted games.

The same efficiency ordering (close range > three-pointer > mid-range) persisted across six sample definitions, including alternative coverage thresholds and exclusion of NCAA-recovered games. Team-FGA standardization produced a similar ordering.

Under the project's zone-classification rules, worst-case full-season mid-range PPA bounds remained below known three-point efficiency for both the conference and Baylor. Under a stricter distance-only classification, that result was no longer identified. This distinction is why the project does not assume location missingness is random or extrapolate the observed sample to a full-season intervention.

### Baylor counterfactual scenario

![Baylor's hypothetical shot mix and sensitivity to harder replacement shots](figures/summary/03_baylor_scenario.png)

A mixed-integer linear program identifies an illustrative reallocation of attempts while holding total field goal volume and shooter identity fixed. The 20% scenario respects player/game replacement caps, destination-zone volume limits and minimum player-zone training support. The primary scoring benchmark is the transparent zone model; the context and player-zone models are sensitivity checks.

| Fixed scenario evaluation | Additional expected field goal points/game |
| --- | ---: |
| Zone baseline | +1.551 |
| Zone + context | +1.430 |
| Player × zone + context | +1.410 |

The estimated primary-model benefit reaches approximately 1.94 points per game at the capacity-limited 49-replacement scenario. In the main scenario, it falls to zero if the hypothetical replacement attempts lose approximately 0.503 PPA relative to their modeled efficiency. This is a sensitivity parameter, not a measured effect of changes in shot difficulty.

## Analysis workflow

| Step | Notebook | Purpose |
| --- | --- | --- |
| 01 | [Data preparation](notebooks/01_data_preparation.ipynb) | Reconcile ESPN events with box scores, match supplemental NCAA locations, harmonize coordinates and classify shot zones. |
| 02 | [Exploratory analysis](notebooks/02_exploratory_analysis.ipynb) | Describe conference and team shot distributions, shot charts and Baylor's shooting profile. |
| 03 | [Missingness and selection bias](notebooks/03_missingness_and_selection_bias.ipynb) | Audit venue/game coverage, compare included and excluded games, test sample definitions and derive full-season identification bounds. |
| 04 | [Statistical inference and shot modeling](notebooks/04_statistical_inference_and_shot_modeling.ipynb) | Use game-clustered bootstrap intervals, nested game-grouped cross-validation, regularized logistic models and distance splines. |
| 05 | [Counterfactual shot selection](notebooks/05_counterfactual_shot_selection.ipynb) | Solve a constrained binary allocation problem; examine model, support and replacement-difficulty sensitivity. |
| 06 | [Research synthesis](notebooks/06_research_synthesis.ipynb) | Validate evidence across stages and generate the standalone research report and final exhibits. |

## Data and analytical samples

The project uses historical ESPN play-by-play and box-score records, plus supplemental NCAA shot locations accessed through the R package **hoopR**. The complete conference schedule and box scores provide an independent reference for reconciling field goal attempts and outcomes.

| Eligibility stage | Games (both teams) | Team-games |
| --- | ---: | ---: |
| Scheduled | 90 | 180 |
| Play-by-play available | 89 | 178 |
| Box-score reconciled | 81 | 162 |
| Primary zone sample | 57 | 114 |
| Primary spatial sample | 56 | 113 |

The zone sample contains 6,327 recorded attempts, of which 6,324 have a classified zone. The primary zone sample requires a reconciled team-game and at least 95% zone-classification coverage. The spatial sample has separate coordinate-based requirements.

Zones are defined using recorded shot value and available distance: close-range twos (at most 5 feet), short twos (over 5 and under 15 feet), long twos (15 feet or more), and threes. Close range may be inferred for layups, dunks and tip-ins without coordinates; other unlocated twos remain unknown. Mid-range means short and long twos together; tagged mid-range jumpers are the narrower set considered for reallocation.

The repository intentionally omits the underlying source datasets, processed shot-level files, fitted models and detailed optimization outputs. Data availability and redistribution remain subject to the original providers' access conditions. The published report and aggregate exhibits document this study's results.

## Reproduction

The analysis was developed using Python 3.12 and R.

Install the required R packages:

```r
install.packages(c("hoopR", "dplyr", "tibble", "arrow"))
```

From the project root, acquire and prepare the data:

```bash
Rscript scripts/00_acquire_and_prepare_data.R
```

The script retrieves historical ESPN and NCAA data,
performs preliminary cleaning, and exports ten
validated Parquet datasets. Historical source coverage
may change, and the script will not overwrite existing
datasets.

From the project root, create a Python environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

Select that interpreter in PyCharm/Jupyter and run the six notebooks in numeric order. If needed, install JupyterLab separately with `python -m pip install jupyterlab`. The notebooks resolve paths when run either from the project root or from `notebooks/`.

Notebook 01 expects the following acquisitions and preliminary cleaning outputs locally:

```text
data/
├── raw/
│   ├── conference_schedule.parquet       # 90 games
│   ├── team_box_scores.parquet           # 180 team-games
│   ├── espn_pbp.parquet                  # 28,606 events
│   ├── espn_shots.parquet                # 10,062 attempts
│   └── ncaa_shots.parquet                # 999 supplemental records
└── processed/
    ├── espn_shots_clean.parquet
    └── team_games.parquet
```

Notebook 01 builds the master shot and team-game tables; Notebooks 04–05 write model, prediction and optimization artifacts consumed by Notebook 06. The final notebook generates the aggregate report in `results/summary/` and three exhibits in `figures/summary/`.

The requirements specify compatible minimum Python package versions rather than a complete lockfile of the original environment. Exact reproduction also depends on obtaining the same historical source snapshot. The R acquisition/cleaning code should be reviewed for its specific package requirements and configured to run without private credentials or absolute machine-specific paths.

## Limitations and interpretation

- The shot-level sample is incomplete and selected; observed efficiency patterns are not automatically representative of all 90 conference games.
- Game-clustered intervals reflect the eligible games, not all missing-data or classification uncertainty. The full-season bounds address a different question and depend on classification assumptions.
- Predictive performance improves little beyond zone for the full classified sample. Model comparisons do not identify the causal effect of reallocating shots.
- A selected alternative may not actually be available in the original possession. Defensive reactions, shot clock, fouls, turnovers, shot creation and offensive rebounding are not fully observed.
- The player/game/zone volume constraints are analyst-chosen scenario assumptions, not empirically established tactical limits. Player allocations are illustrative rather than rankings of individual ability.
- There is no estimate of additional wins, full-season causal scoring gains or the optimal real-world shot mix.

The practical recommendation is to investigate selective substitutions where comparable close-range or three-point opportunities are available, validate them on film, and test changes prospectively at the possession level rather than imposing a blanket ban on mid-range shots.

Read the [full research report](results/summary/research_summary.md) for the detailed findings and coaching takeaways.
