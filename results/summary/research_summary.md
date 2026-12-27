# Revisiting the Value of the Mid-Range Jumper
**2018–19 Big 12 men's basketball | Baylor case study**

Jacob Kauffman

## Executive summary

This retrospective analysis investigates shot selection, scoring efficiency and the potential value of selectively reallocating mid-range jumpers. We reconstructed the conference regular-season dataset using ESPN play-by-play/shot records, NCAA shot-location recovery and independent box scores, rather than assuming every shot location was observed.

- The primary zone sample covers **57 of 90 games** and 6,324 classified attempts; Baylor contributes 688 classified attempts over 12 games.
- Observed Big 12 PPA was **1.202 close range, 1.063 from three, and 0.679 from mid-range**. Close-range attempts led threes, and threes led mid-range attempts, under all six sample definitions.
- A constrained Baylor scenario replaces 37 of 185 observed mid-range jumpers (20.0%) and estimates **+1.55 field goal points per eligible game** using zone-only probabilities. Evaluating the same assignments under all model specifications yields +1.41 to +1.55 points per game.
- These are descriptive and conditional model-based findings, not evidence that reallocating shots causes additional points or wins.

## Research design and sample

The unit of analysis is a field goal attempt. Points per attempt (PPA) is field goal points divided by field goal attempts; it excludes free throws and does not capture full possession value. Recorded threes are classified by their shot value. Twos are classified by distance: close range at most 5 feet, short two greater than 5 and less than 15 feet, and long two at least 15 feet. Short and long twos together form mid-range. Where coordinates are absent, layups, dunks and tip-ins can be classified as close range; other unknown twos remain unclassified. The reconstruction's zone definitions are not asserted to reproduce the original competition geometry exactly.

A team-game must reconcile to its independent box score and meet the 95% zone-coverage requirement for the primary zone analysis. Unknown-zone attempts are retained in Notebook 03's sample accounting and excluded from Notebook 04's classified-shot models.

| Stage | Games (both teams) | Team-games | Game coverage (%) |
| --- | --- | --- | --- |
| Scheduled | 90 | 180 | 100.000 |
| Play-by-play (both teams) | 89 | 178 | 98.889 |
| Reconciled (both teams) | 81 | 162 | 90.000 |
| Primary zone (both teams) | 57 | 114 | 63.333 |
| Primary spatial (both teams) | 56 | 113 | 62.222 |

## 1. Observed scoring efficiency

![Observed efficiency](../../figures/summary/01_observed_efficiency.png)

| Group | Zone | Attempts | PPA | Game-clustered 95% interval |
| --- | --- | --- | --- | --- |
| Big 12 | Close Range | 2113 | 1.202 | 1.160–1.246 |
| Big 12 | Mid Range | 1674 | 0.679 | 0.634–0.722 |
| Big 12 | Three Pointer | 2537 | 1.063 | 1.003–1.123 |
| Big 12 | Mid-range jumpers | 1640 | 0.680 | 0.637–0.724 |
| Baylor | Close Range | 204 | 1.157 | 0.962–1.359 |
| Baylor | Mid Range | 189 | 0.656 | 0.471–0.838 |
| Baylor | Three Pointer | 295 | 1.037 | 0.873–1.234 |
| Baylor | Mid-range jumpers | 185 | 0.670 | 0.486–0.849 |

Game-clustered percentile intervals use 5,000 resamples of entire eligible games. Direct contrasts preserve the joint dependence between zones. For Big 12 three-pointers versus mid-range attempts, the direct difference is +0.384 PPA (95% interval +0.303 to +0.466; excludes zero). The corresponding Baylor contrast is +0.381 PPA (95% interval +0.061 to +0.715; excludes zero). Comparing three-pointers specifically against tagged mid-range jumpers gives +0.383 PPA (95% interval +0.302 to +0.462; excludes zero) across the conference and +0.367 PPA (95% interval +0.053 to +0.689; excludes zero) for Baylor. Long-versus-short two differences: +0.064 PPA (95% interval -0.038 to +0.161; includes zero) (conference), and +0.012 PPA (95% interval -0.537 to +0.627; includes zero) (Baylor).

Close range versus mid-range: +0.523 PPA (95% interval +0.459 to +0.589; excludes zero) for the conference and +0.501 PPA (95% interval +0.230 to +0.780; excludes zero) for Baylor.

The intervals are individual, unadjusted intervals for the eligible sample, not guarantees about the broader season. Mid-range and mid-range jumper rows overlap the component categories and should not be summed. The Big 12 aggregate includes Baylor; for a non-overlapping reference, compare Baylor with the other nine teams below.

| Group | Zone | Attempts | Share of classified FGA (%) | PPA |
| --- | --- | --- | --- | --- |
| Baylor | Close Range | 204 | 29.651 | 1.157 |
| Baylor | Mid Range | 189 | 27.471 | 0.656 |
| Baylor | Three Pointer | 295 | 42.878 | 1.037 |
| Rest of Big 12 | Close Range | 1909 | 33.872 | 1.207 |
| Rest of Big 12 | Mid Range | 1485 | 26.348 | 0.681 |
| Rest of Big 12 | Three Pointer | 2242 | 39.780 | 1.066 |

## 2. Missingness, selection and full-season identification

![Coverage and season bounds](../../figures/summary/02_coverage_and_bounds.png)

The eligible games averaged 136.53 combined points and 111.00 field goal attempts, compared with 144.52 points and 116.39 attempts in excluded games. Baylor won 5 of 12 included games, compared with 5 of 6 omitted games. Among reconciled two-point attempts, known-zone shots were made at 51.34% and unknown-zone shots at 35.08%. Location availability therefore merits explicit scrutiny; neither these comparisons nor similar observed efficiencies establish randomness.

### Alternative eligibility rules
| Sample | Games | FGA | Unknown (%) | Close Range | Mid Range | Three Pointer |
| --- | --- | --- | --- | --- | --- | --- |
| All recorded | 89 | 10062 | 8.159 | 1.210 | 0.687 | 1.057 |
| All reconciled | 81 | 9114 | 9.008 | 1.219 | 0.679 | 1.056 |
| 90% coverage | 58 | 6388 | 0.141 | 1.201 | 0.679 | 1.065 |
| 95% coverage (primary) | 57 | 6327 | 0.047 | 1.202 | 0.679 | 1.063 |
| 100% coverage | 57 | 6176 | 0.000 | 1.204 | 0.678 | 1.053 |
| Primary without NCAA recovery games | 53 | 5876 | 0.017 | 1.224 | 0.682 | 1.031 |

The low-coverage samples have substantial ambiguity in shot shares. The 95%/100% thresholds and the NCAA-recovery exclusion help assess sensitivity but do not fix selection from unobserved games. Reweighting the observed shots so each team's total weight matches its full-season box-score FGA gives 1.191 close-range PPA, 0.668 mid-range PPA and 1.056 three-point PPA. This addresses unequal team representation, not selection of games within teams.

### Full-season bounds
- Big 12, Notebook 01 zone rules: 0.448–1.026 PPA, below the known three-point efficiency throughout the interval (1.056).
- Baylor, Notebook 01 zone rules: 0.454–0.984 PPA, below the known three-point efficiency throughout the interval (1.118).
- Big 12, distance-only twos: 0.394–1.224 PPA, not strictly below the known three-point efficiency throughout the interval (1.056).
- Baylor, distance-only twos: 0.416–1.164 PPA, not strictly below the known three-point efficiency throughout the interval (1.118).

These worst-case identification intervals exploit known two-point makes and misses from box scores and classified shots from reconciled games. They do not assume that missing locations are random. Under the zone-rule assumption inferred close-range shots are accepted as known; the distance-only alternative treats those as uncertain. The full-season comparison is conditional on the assumed classifications being correct. The bounds are marginal for a single zone, not simultaneous confidence intervals, and should not be read as showing that a complete three-zone ordering necessarily holds over all 90 games.

## 3. Predictive modeling

The four shot-make models use five outer game-grouped validation folds. The context and player-interaction models use regularized logistic regression and inner grouped tuning. All probability evaluations are held-out; the optimization itself uses the realized sample's shot contexts and is not a prospective policy evaluation.

| Model | Log loss | Brier score | AUC |
| --- | --- | --- | --- |
| Overall baseline | 0.6842 | 0.2455 | 0.4898 |
| Zone baseline | 0.6555 | 0.2314 | 0.6149 |
| Zone + context | 0.6554 | 0.2314 | 0.6264 |
| Player × zone + context | 0.6547 | 0.2310 | 0.6300 |

Lower log loss and Brier score are better; higher AUC is better. The conference zone baseline has held-out log loss 0.6555, compared with 0.6842 for the overall baseline. For Baylor the zone-only model has log loss 0.6530 versus 0.6586 for the player-interaction model. The zone baseline serves as a transparent main scenario benchmark, with context and player models used as sensitivity checks rather than selecting a model solely on the held-out metrics.

Distance splines were also evaluated on the smaller, valid-coordinate sample. The change in log loss (zone baseline minus spline, positive favors spline) was +0.0101 for two-point shots and -0.0001 for three-point shots. Neither nonlinear distance nor player interactions resolve the unmeasured quality of alternative shot opportunities.

## 4. Baylor: a constrained shot-selection scenario

![Baylor scenario and sensitivity](../../figures/summary/03_baylor_scenario.png)

Baylor attempted 185 tagged mid-range jumpers in 12 eligible games (15.42 per game). The mixed-integer optimization considers the same shooter and game context, retaining shot volume. The 20% scenario selects 37 substitutions, including 20 additional close-range attempts and 17 additional threes. The estimated incremental gain is +18.61 total field goal points, or +1.55 per game and +2.71 per 100 classified FGA.

The primary constraints are a minimum of 10 training-fold attempts by the player in the proposed destination zone, at most 35% of a player's and 35% of a game's observed mid-range jumpers replaced, at most 50% additional player-zone volume and at most 10% additional team-zone volume. These are analyst-chosen scenario restrictions, not observed tactical or physical feasibility constraints.

| Scenario | Budget | Replaced | To close | To three | Gain/game |
| --- | --- | --- | --- | --- | --- |
| Observed mix | 0 | 0 | 0 | 0 | 0.000 |
| Mixed \| 10% budget | 18 | 18 | 18 | 0 | 0.855 |
| Mixed \| 20% budget | 37 | 37 | 20 | 17 | 1.551 |
| Mixed \| 30% budget | 55 | 49 | 20 | 29 | 1.939 |
| Mixed \| Capacity-limited ceiling | 185 | 49 | 20 | 29 | 1.939 |
| Close only \| 20% budget | 37 | 20 | 20 | 0 | 0.950 |
| Three only \| 20% budget | 37 | 29 | 0 | 29 | 1.041 |

The capacity-limited scenario selects 49 replacements (26.5% of tagged mid-range jumpers) under these assumptions. This is not an estimate of Baylor's real-world maximum ability to create such looks.

### Model and support sensitivity
| Model | Total gain | Gain/game | Gain/100 FGA |
| --- | --- | --- | --- |
| Zone baseline | 18.614 | 1.551 | 2.706 |
| Zone + context | 17.164 | 1.430 | 2.495 |
| Player × zone + context | 16.921 | 1.410 | 2.459 |

With the selected assignments fixed, the zone model breaks even at a uniform loss of 0.503 PPA on the hypothetical replacement shots. This is a sensitivity parameter, not a measured decline in shot quality. Reoptimizing at a minimum training support of 20 attempts results in 37 replacements and +1.49 points per game.

Resampling the observed games with model estimates and assignments held fixed yields a percentile interval of 0.72–2.55 expected points per eligible game. This depicts game-to-game variation, not uncertainty in model fitting, optimization or causal effects.

### Illustrative player allocations
| Player | Mid-range jumpers | Replaced | To close range | To three |
| --- | --- | --- | --- | --- |
| Jared Butler | 25 | 7 | 5 | 2 |
| Makai Mason | 38 | 6 | 1 | 5 |
| Mario Kegler | 25 | 6 | 1 | 5 |
| Mark Vital | 16 | 5 | 5 | 0 |
| King McClure | 13 | 4 | 2 | 2 |
| Freddie Gillespie | 19 | 3 | 3 | 0 |
| Matthew Mayer | 16 | 3 | 2 | 1 |
| Devonte Bandoo | 23 | 2 | 0 | 2 |
| Flo Thamba | 4 | 1 | 1 | 0 |
| Tristan Clark | 6 | 0 | 0 | 0 |

These are allocations generated by a zone-level objective and training-support/volume restrictions, not rankings of player ability or instructions to change specific recorded shots.

## 5. Coaching implications

1. **Prioritize alternative opportunities, not an arbitrary ban on mid-range shots.** Where a comparable high-quality close-range look or three is available, use video review to identify whether a mid-range jumper could have been avoided.
2. **Start with a small, monitored adjustment.** Use the 20% scenario as a discussion benchmark, not a mandatory quota. Preserve player roles and review the quality of incremental close-range and perimeter attempts.
3. **Adapt to game context.** Mid-range shots can be rational when the defense takes away the rim and the three-point line, when the clock is low, or when the available alternatives are worse. The observed shot may already have been the best attainable option.
4. **Validate prospectively at the possession level.** Code video for defender proximity, alternative looks, shot clock, fouls, turnovers and offensive rebounding; then track changes in points per possession, not only PPA. Evaluate a pre-specified adjustment on future games with reliable coverage.

## Limitations and conclusion

Unequal game coverage, venue-dependent location availability, possible classification errors, small player-zone samples and unobserved shot quality restrict interpretation. Shot creation and defensive responses are endogenous; holding the original shooter, game context and attempt count fixed is a hypothetical simplification. The bootstrap and model sensitivity checks cannot establish causal effects. The sample is limited to one historical conference regular season, and the 12-game Baylor results should not be extrapolated to the full season, future teams or changes in wins.

The evidence supports studying selective substitutions toward close range and the three-point line. It does not establish that every mid-range attempt is a mistake or that a specific scoring gain could actually be realized.

## Reproducibility

- `01_data_preparation.ipynb`: source reconciliation, coordinate recovery and zone classification.
- `02_exploratory_analysis.ipynb`: conference and Baylor shot-selection profiles.
- `03_missingness_and_selection_bias.ipynb`: coverage audits, eligibility sensitivity and identification bounds.
- `04_statistical_inference_and_shot_modeling.ipynb`: clustered intervals, grouped validation and predictive estimates.
- `05_counterfactual_shot_selection.ipynb`: constrained allocation and sensitivity analysis.
- `06_research_synthesis.ipynb`: validated summary, exhibits and report.

Run notebooks in order against the same local data snapshot. The report is generated from local analytical outputs; it does not redistribute the source shot-level data.
