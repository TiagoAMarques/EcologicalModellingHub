# Recreate the simulated datasets used in the Aula 18 slides.

# Forest growth LMM
set.seed(1818)
n_plot <- 36
n_year <- 6
forest <- expand.grid(plot = factor(seq_len(n_plot)), year = 0:(n_year - 1))
forest$treatment <- factor(rep(rep(c("control", "thinned"), each = n_plot / 2),
                               times = n_year))
plot_intercept <- rnorm(n_plot, 0, 1.6)
plot_slope <- rnorm(n_plot, 0, 0.45)
forest$height_gain <- 4.5 + 0.72 * forest$year +
  1.1 * (forest$treatment == "thinned") +
  0.28 * forest$year * (forest$treatment == "thinned") +
  plot_intercept[forest$plot] + plot_slope[forest$plot] * forest$year +
  rnorm(nrow(forest), 0, 0.85)
write.csv(forest, "forest_growth_mixed_model.csv", row.names = FALSE)

# Wetland-amphibian occurrence GLMM
set.seed(1819)
n_wetland <- 42
n_visit <- 8
occurrence <- expand.grid(wetland = factor(seq_len(n_wetland)),
                          visit = seq_len(n_visit))
occurrence$restored <- factor(
  rep(rep(c("no", "yes"), each = n_wetland / 2), times = n_visit)
)
occurrence$water_depth <- runif(nrow(occurrence), 0.05, 0.9)
wetland_re <- rnorm(n_wetland, 0, 0.95)
eta_occurrence <- -1.2 + 1.0 * (occurrence$restored == "yes") +
  2.0 * occurrence$water_depth + wetland_re[occurrence$wetland]
occurrence$present <- rbinom(nrow(occurrence), 1, plogis(eta_occurrence))
write.csv(occurrence, "wetland_amphibian_occurrence.csv", row.names = FALSE)

# Amphibian body-weight Gamma random-slope GLMM
set.seed(1821)
weight <- occurrence[rep(seq_len(nrow(occurrence)), each = 10),
                     c("wetland", "visit", "restored", "water_depth")]
row.names(weight) <- NULL
weight$animal_within_visit <- rep(seq_len(10), times = nrow(occurrence))
gamma_b0 <- rnorm(n_wetland, 0, 0.25)
gamma_b1 <- rnorm(n_wetland, 0, 0.35)
eta_weight <- log(18) + 0.12 * (weight$restored == "yes") +
  1.0 * weight$water_depth + gamma_b0[weight$wetland] +
  gamma_b1[weight$wetland] * weight$water_depth
mu_weight <- exp(eta_weight)
weight$body_weight <- rgamma(nrow(weight), shape = 10, scale = mu_weight / 10)
write.csv(weight, "wetland_amphibian_body_weight.csv", row.names = FALSE)

# Pond chlorophyll GAMM
set.seed(1820)
n_pond <- 18
n_week <- 24
chlorophyll <- expand.grid(pond = factor(seq_len(n_pond)), week = seq_len(n_week))
chlorophyll$nutrient <- factor(
  rep(rep(c("ambient", "enriched"), each = n_pond / 2), times = n_week)
)
pond_re <- rnorm(n_pond, 0, 1.2)
season <- 2.4 * sin((chlorophyll$week - 4) / 24 * 2 * pi) +
  0.8 * cos(chlorophyll$week / 24 * 4 * pi)
chlorophyll$chlorophyll <- 7 + season +
  2.1 * (chlorophyll$nutrient == "enriched") +
  pond_re[chlorophyll$pond] + rnorm(nrow(chlorophyll), 0, 0.9)
write.csv(chlorophyll, "pond_chlorophyll_seasonality.csv", row.names = FALSE)

# Amphibian egg-count GAMM challenge
set.seed(1822)
n_egg_pond <- 42
n_female <- 10
eggs <- expand.grid(pond = factor(seq_len(n_egg_pond)),
                    amphibian = seq_len(n_female))
eggs$restored <- factor(rep(rep(c("no", "yes"), each = n_egg_pond / 2),
                            times = n_female))

# Each female is observed at a different microhabitat depth within her pond.
pond_depth_mean <- runif(n_egg_pond, 0.18, 0.82)
eggs$water_depth_m <- pmin(0.95, pmax(0.05,
  pond_depth_mean[eggs$pond] + rnorm(nrow(eggs), 0, 0.10)
))

# Chlorophyll varies among ponds and females but has no effect on egg counts.
pond_chlorophyll <- rnorm(n_egg_pond, 18, 4)
eggs$chlorophyll_ug_L <- pmax(2,
  pond_chlorophyll[eggs$pond] + rnorm(nrow(eggs), 0, 2.5)
)

# Egg counts increase with depth and then approach a plateau.
egg_pond_intercept <- rnorm(n_egg_pond, 0, 0.45)
depth_effect <- 1.65 * (1 - exp(-4 * eggs$water_depth_m))
eta_eggs <- 0.65 + depth_effect + 0.38 * (eggs$restored == "yes") +
  egg_pond_intercept[eggs$pond]
eggs$eggs <- rpois(nrow(eggs), lambda = exp(eta_eggs))

eggs$water_depth_m <- round(eggs$water_depth_m, 3)
eggs$chlorophyll_ug_L <- round(eggs$chlorophyll_ug_L, 2)
write.csv(eggs, "eggs.csv", row.names = FALSE)
