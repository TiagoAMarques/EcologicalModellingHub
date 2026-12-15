set.seed(1901)

# 1. Excess-zero counts: nocturnal moth captures at 36 sites over 8 nights.
n_sites <- 36
n_nights <- 8
moth <- expand.grid(site = sprintf("S%02d", 1:n_sites), night = 1:n_nights)
moth$habitat <- rep(rep(c("forest", "edge", "farmland"), each = 12), each = n_nights)
moth$temperature <- round(rnorm(nrow(moth), 17 + 0.45 * moth$night, 2.2), 1)
site_re <- rep(rnorm(n_sites, 0, 0.45), each = n_nights)
structural_zero <- rbinom(nrow(moth), 1,
                         plogis(0.7 - 0.10 * moth$temperature +
                                 0.9 * (moth$habitat == "farmland")))
mu <- exp(0.25 + 0.08 * moth$temperature +
            0.45 * (moth$habitat == "edge") -
            0.30 * (moth$habitat == "farmland") + site_re)
moth$moths <- ifelse(structural_zero == 1, 0, rnbinom(nrow(moth), mu = mu, size = 1.6))
write.csv(moth, "moth_counts_zero_inflated.csv", row.names = FALSE)

# 2. Zero-truncated counts: parasite load recorded only for infected fish.
n_fish <- 260
fish <- data.frame(
  fish_id = sprintf("F%03d", 1:n_fish),
  length_cm = round(runif(n_fish, 8, 28), 1),
  habitat = factor(sample(c("stream", "lake"), n_fish, TRUE))
)
mu_fish <- exp(-0.45 + 0.085 * fish$length_cm + 0.38 * (fish$habitat == "lake"))
draw_positive <- function(mu, size = 2.2) {
  y <- 0L
  while (y == 0L) y <- rnbinom(1, mu = mu, size = size)
  y
}
fish$parasites <- vapply(mu_fish, draw_positive, numeric(1))
write.csv(fish, "infected_fish_truncated_counts.csv", row.names = FALSE)

# 3. Distributional regression: fledgling mass with changing mean and spread.
n_birds <- 420
birds <- data.frame(
  bird_id = sprintf("B%03d", 1:n_birds),
  food_index = round(runif(n_birds, 0, 10), 2),
  drought = factor(sample(c("no", "yes"), n_birds, TRUE, prob = c(0.62, 0.38)))
)
mean_mass <- 18 + 1.65 * birds$food_index - 2.2 * (birds$drought == "yes")
sd_mass <- exp(0.35 + 0.115 * birds$food_index + 0.22 * (birds$drought == "yes"))
birds$mass_g <- round(rnorm(n_birds, mean_mass, sd_mass), 2)
write.csv(birds, "fledgling_mass_distributional.csv", row.names = FALSE)

# 4. Spatial point pattern: tree locations in a 100 x 100 m plot.
n_parent <- 22
parents <- cbind(runif(n_parent, 5, 95), runif(n_parent, 5, 95))
offspring <- do.call(rbind, lapply(seq_len(n_parent), function(i) {
  n <- rpois(1, 6)
  cbind(rnorm(n, parents[i, 1], 4.5), rnorm(n, parents[i, 2], 4.5))
}))
offspring <- offspring[offspring[, 1] >= 0 & offspring[, 1] <= 100 &
                         offspring[, 2] >= 0 & offspring[, 2] <= 100, , drop = FALSE]
background <- cbind(runif(45, 0, 100), runif(45, 0, 100))
trees <- data.frame(
  tree_id = sprintf("T%03d", seq_len(nrow(offspring) + nrow(background))),
  x_m = c(offspring[, 1], background[, 1]),
  y_m = c(offspring[, 2], background[, 2])
)
trees$x_m <- round(trees$x_m, 2)
trees$y_m <- round(trees$y_m, 2)
write.csv(trees, "tree_point_pattern.csv", row.names = FALSE)

# 5. Time series: daily dissolved oxygen with trend, seasonality and AR(1) noise.
n_days <- 365 * 3
day <- seq_len(n_days)
temp <- 15 + 7 * sin(2 * pi * day / 365 - 0.7) + rnorm(n_days, 0, 1.2)
flow <- exp(0.15 + 0.45 * sin(2 * pi * day / 365 + 1.1) + rnorm(n_days, 0, 0.25))
eps <- as.numeric(arima.sim(model = list(ar = 0.72), n = n_days, sd = 0.45))
oxygen <- 10.8 - 0.16 * temp + 0.28 * log(flow) - 0.0007 * day + eps
river <- data.frame(
  date = seq.Date(as.Date("2024-01-01"), by = "day", length.out = n_days),
  dissolved_oxygen_mg_l = round(oxygen, 2),
  temperature_c = round(temp, 1),
  flow_index = round(flow, 3)
)
write.csv(river, "river_oxygen_time_series.csv", row.names = FALSE)

# 6. Distance sampling: perpendicular distances from line transects.
n_transects <- 24
transect_length_km <- 2
true_n <- 620
sigma <- 85
w <- 200
true_distance <- runif(true_n, 0, w)
detected <- rbinom(true_n, 1, exp(-(true_distance / sigma)^2 / 2)) == 1
distance_dat <- data.frame(
  detection_id = sprintf("D%03d", seq_len(sum(detected))),
  transect = sample(sprintf("L%02d", 1:n_transects), sum(detected), TRUE),
  perpendicular_distance_m = round(true_distance[detected], 1),
  transect_length_km = transect_length_km
)
write.csv(distance_dat, "deer_distance_sampling.csv", row.names = FALSE)

# 7. Movement data: one animal alternating between travelling and foraging.
n_steps <- 420
state <- character(n_steps)
state[1] <- "foraging"
for (i in 2:n_steps) {
  stay <- if (state[i - 1] == "foraging") 0.88 else 0.82
  state[i] <- if (runif(1) < stay) state[i - 1] else
    if (state[i - 1] == "foraging") "travelling" else "foraging"
}
step_length <- ifelse(state == "foraging",
                      rgamma(n_steps, shape = 1.4, scale = 18),
                      rgamma(n_steps, shape = 4.5, scale = 32))
turn_sd <- ifelse(state == "foraging", 1.5, 0.38)
turn_angle <- rnorm(n_steps, 0, turn_sd)
heading <- cumsum(turn_angle)
x <- cumsum(step_length * cos(heading))
y <- cumsum(step_length * sin(heading))
movement <- data.frame(
  time = seq.POSIXt(as.POSIXct("2026-05-01 00:00:00", tz = "UTC"),
                   by = "30 min", length.out = n_steps),
  x_m = round(x, 1), y_m = round(y, 1),
  step_length_m = round(step_length, 1),
  turning_angle_rad = round(turn_angle, 3),
  simulated_state = state
)
write.csv(movement, "animal_movement_track.csv", row.names = FALSE)

