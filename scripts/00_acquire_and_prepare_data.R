# Big 12 mid-range shot selection | 2018-19 regular-season conference play
# Acquire historical ESPN/NCAA data and create the ten Parquet inputs/audits
# used by the Python research notebooks.
#
# From the project root:
#   Rscript scripts/00_acquire_and_prepare_data.R
# To write a separate snapshot instead:
#   Rscript scripts/00_acquire_and_prepare_data.R /path/to/snapshot
#
# Install dependencies once in R:
#   install.packages(c("hoopR", "dplyr", "tibble", "arrow"))

# 1. Setup -----------------------------------------------------------------

packages <- c("hoopR", "dplyr", "tibble", "arrow")
missing_packages <- packages[!vapply(packages, requireNamespace,
                                     logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  stop("Install the required R packages: ",
       paste(missing_packages, collapse = ", "), call. = FALSE)
}

suppressPackageStartupMessages(library(dplyr))

args <- commandArgs(trailingOnly = TRUE)
if (length(args) > 1L) {
  stop("Usage: Rscript scripts/00_acquire_and_prepare_data.R [output_directory]",
       call. = FALSE)
}

project_dir <- if (length(args) == 1L) path.expand(args[1]) else getwd()
data_dir <- file.path(project_dir, "data")

season_year <- 2019L
start_date <- as.Date("2019-01-02")
end_date <- as.Date("2019-03-09")

big12_teams <- c(
  "Baylor", "Iowa State", "Kansas", "Kansas State", "Oklahoma",
  "Oklahoma State", "TCU", "Texas", "Texas Tech", "West Virginia"
)

# Counts from the source snapshot used in Notebooks 01-06. Stop if historical
# feeds have changed rather than silently replacing the validated inputs.
expected_rows <- c(
  "raw/espn_pbp.parquet" = 28606L,
  "raw/espn_shots.parquet" = 10062L,
  "raw/ncaa_shots.parquet" = 999L,
  "raw/conference_schedule.parquet" = 90L,
  "raw/team_box_scores.parquet" = 180L,
  "processed/espn_shots_clean.parquet" = 10062L,
  "processed/team_games.parquet" = 180L,
  "processed/conference_standings.parquet" = 10L,
  "processed/espn_coordinate_audit.parquet" = 89L,
  "processed/ncaa_game_comparison.parquet" = 9L
)

output_paths <- file.path(data_dir, names(expected_rows))
if (any(file.exists(output_paths))) {
  stop(
    "One or more output files already exist. To protect the validated snapshot, ",
    "use a new output directory or move the existing files before running.",
    call. = FALSE
  )
}

# 2. Retrieve data and define the conference schedule ----------------------

message("Loading 2018-19 ESPN play-by-play, schedule and box scores...")
big12_pbp <- hoopR::load_mbb_pbp(seasons = season_year) %>%
  tibble::as_tibble() %>%
  filter(
    home_team_name %in% big12_teams,
    away_team_name %in% big12_teams,
    season == season_year,
    season_type == 2,
    as.Date(game_date) >= start_date,
    as.Date(game_date) <= end_date
  )

# Use the schedule independently of play-by-play: one scheduled conference
# game has no ESPN play-by-play in the original snapshot.
big12_schedule <- hoopR::load_mbb_schedule(seasons = season_year) %>%
  tibble::as_tibble() %>%
  filter(
    home_location %in% big12_teams,
    away_location %in% big12_teams,
    as.Date(game_date) >= start_date,
    as.Date(game_date) <= end_date
  ) %>%
  distinct(game_id, .keep_all = TRUE)

big12_team_box <- hoopR::load_mbb_team_box(seasons = season_year) %>%
  tibble::as_tibble() %>%
  filter(as.character(game_id) %in% as.character(big12_schedule$game_id))

message("Loading supplemental NCAA shot locations...")
big12_ncaa_shots <- hoopR::load_ncaa_mbb_shots(seasons = season_year) %>%
  tibble::as_tibble() %>%
  filter(as.character(espn_game_id) %in% as.character(big12_schedule$game_id))

# 3. Extract field goal attempts and flag questionable locations -----------

big12_shots <- big12_pbp %>%
  filter(is_field_goal == TRUE) %>%
  mutate(
    has_coordinates = is.finite(coordinate_x) & is.finite(coordinate_y),
    suspicious_distance = case_when(
      !has_coordinates ~ NA,
      shot_distance < 0 ~ TRUE,
      type_text == "LayUpShot" & shot_distance > 10 ~ TRUE,
      type_text == "DunkShot" & shot_distance > 8 ~ TRUE,
      type_text == "TipShot" & shot_distance > 8 ~ TRUE,
      type_text == "JumpShot" & shot_distance > 25 ~ TRUE,
      TRUE ~ FALSE
    )
  )

# This audit describes raw coordinate availability, not cleaned validity.
game_coordinate_audit <- big12_shots %>%
  group_by(game_id, game_date, home_team_name, away_team_name) %>%
  summarise(
    total_shots = n(),
    located_shots = sum(has_coordinates),
    missing_shots = sum(!has_coordinates),
    coverage_pct = round(mean(has_coordinates) * 100, 2),
    .groups = "drop"
  ) %>%
  arrange(coverage_pct)

# 4. Preliminary shot cleaning and classification --------------------------

# Retain the original fields and flag invalid locations instead of dropping
# attempts. Notebook 01 performs reconciliation, supplemental NCAA recovery,
# and the final research-specific zone and spatial eligibility rules.
big12_shots_clean <- big12_shots %>%
  mutate(
    valid_coordinates = has_coordinates &
      is.finite(shot_distance) &
      !coalesce(suspicious_distance, TRUE),
    shot_x_clean = if_else(valid_coordinates, coordinate_x, NA_real_),
    shot_y_clean = if_else(valid_coordinates, coordinate_y, NA_real_),
    shot_distance_clean = if_else(valid_coordinates, shot_distance, NA_real_),

    shot_value = case_when(
      type_text == "Three Point Jump Shot" ~ 3L,
      type_text %in% c("JumpShot", "LayUpShot", "DunkShot", "TipShot") ~ 2L,
      TRUE ~ NA_integer_
    ),
    points_scored = case_when(
      is_made_shot == TRUE ~ shot_value,
      is_made_shot == FALSE ~ 0L,
      TRUE ~ NA_integer_
    ),

    shot_zone = case_when(
      shot_value == 3 ~ "Three Pointer",
      shot_value == 2 & valid_coordinates & shot_distance_clean <= 5 ~ "Close Range",
      shot_value == 2 & valid_coordinates & shot_distance_clean > 5 ~ "Mid Range",
      type_text %in% c("LayUpShot", "DunkShot", "TipShot") ~ "Close Range",
      TRUE ~ "Unknown"
    ),
    classification_source = case_when(
      shot_value == 3 ~ "Shot Type",
      valid_coordinates & shot_value == 2 ~ "Coordinates",
      type_text %in% c("LayUpShot", "DunkShot", "TipShot") ~ "Shot Type Inference",
      TRUE ~ "Unknown"
    ),
    coordinate_source = case_when(
      valid_coordinates ~ "ESPN",
      suspicious_distance == TRUE ~ "Invalid",
      TRUE ~ "Unavailable"
    ),
    shooting_team = case_when(
      team_id == home_team_id ~ home_team_name,
      team_id == away_team_id ~ away_team_name,
      TRUE ~ NA_character_
    )
  )

# 5. Create team-game records and derive conference standings --------------

big12_team_games <- bind_rows(
  big12_schedule %>%
    transmute(
      game_id, game_date,
      team = home_location,
      opponent = away_location,
      is_home = TRUE,
      points_for = home_score,
      points_against = away_score
    ),
  big12_schedule %>%
    transmute(
      game_id, game_date,
      team = away_location,
      opponent = home_location,
      is_home = FALSE,
      points_for = away_score,
      points_against = home_score
    )
) %>%
  mutate(
    win = as.integer(points_for > points_against),
    loss = as.integer(points_for < points_against),
    point_margin = points_for - points_against
  )

big12_standings <- big12_team_games %>%
  group_by(team) %>%
  summarise(
    games = n(),
    wins = sum(win),
    losses = sum(loss),
    win_pct = round(mean(win), 3),
    ppg = round(mean(points_for), 2),
    opponent_ppg = round(mean(points_against), 2),
    avg_margin = round(mean(point_margin), 2),
    .groups = "drop"
  ) %>%
  arrange(desc(wins), desc(avg_margin))

# 6. Compare source coverage at the game level -----------------------------

# Retain NCAA games even when the matching ESPN play-by-play is unavailable.
ncaa_game_comparison <- big12_ncaa_shots %>%
  mutate(game_id = as.character(espn_game_id)) %>%
  group_by(game_id) %>%
  summarise(
    ncaa_attempts = n(),
    ncaa_coordinates = sum(is.finite(shot_x) & is.finite(shot_y)),
    .groups = "drop"
  ) %>%
  left_join(
    game_coordinate_audit %>% mutate(game_id = as.character(game_id)),
    by = "game_id"
  ) %>%
  select(
    game_id, game_date, home_team_name, away_team_name,
    ncaa_attempts, total_shots, ncaa_coordinates, coverage_pct
  ) %>%
  arrange(coverage_pct)

# 7. Validate and export the original ten datasets -------------------------

datasets <- list(
  "raw/espn_pbp.parquet" = big12_pbp,
  "raw/espn_shots.parquet" = big12_shots,
  "raw/ncaa_shots.parquet" = big12_ncaa_shots,
  "raw/conference_schedule.parquet" = big12_schedule,
  "raw/team_box_scores.parquet" = big12_team_box,
  "processed/espn_shots_clean.parquet" = big12_shots_clean,
  "processed/team_games.parquet" = big12_team_games,
  "processed/conference_standings.parquet" = big12_standings,
  "processed/espn_coordinate_audit.parquet" = game_coordinate_audit,
  "processed/ncaa_game_comparison.parquet" = ncaa_game_comparison
)

actual_rows <- vapply(datasets, nrow, integer(1))
stopifnot(identical(names(actual_rows), names(expected_rows)))
export_audit <- tibble::tibble(
  dataset = names(expected_rows),
  expected_rows = unname(expected_rows),
  actual_rows = unname(actual_rows),
  passed = unname(actual_rows == expected_rows)
)
print(export_audit, n = Inf)

if (!all(export_audit$passed)) {
  stop("Source snapshot differs from the study; no datasets were written.",
       call. = FALSE)
}

stopifnot(
  n_distinct(big12_pbp$game_id) == 89L,
  n_distinct(big12_shots$game_id) == 89L,
  n_distinct(big12_ncaa_shots$espn_game_id) == 9L,
  all(big12_standings$games == 18L),
  sum(big12_standings$wins) == 90L,
  sum(big12_standings$losses) == 90L
)

dir.create(file.path(data_dir, "raw"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(data_dir, "processed"), recursive = TRUE, showWarnings = FALSE)

for (filename in names(datasets)) {
  path <- file.path(data_dir, filename)
  if (file.exists(path)) {
    stop("Refusing to overwrite existing output: ", path, call. = FALSE)
  }
  arrow::write_parquet(tibble::as_tibble(datasets[[filename]]), path)
  stopifnot(nrow(arrow::read_parquet(path)) == expected_rows[[filename]])
  message("Exported ", filename, " | ", expected_rows[[filename]], " rows")
}

message("All 10 datasets exported and row counts validated: ",
        normalizePath(data_dir))
