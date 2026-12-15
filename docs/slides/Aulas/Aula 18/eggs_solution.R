# Worked solution for the Aula 18 applied modelling challenge

library(mgcv)

# 1. Read and prepare the student dataset.
eggs <- read.csv("eggs.csv")
eggs$pond <- factor(eggs$pond)
eggs$restored <- factor(eggs$restored, levels = c("no", "yes"))

# Check the sampling structure and response.
str(eggs)
table(eggs$pond)
table(eggs$restored)
summary(eggs[c("eggs", "water_depth_m", "chlorophyll_ug_L")])

# 2. Explore the raw data. The relationship with depth appears nonlinear.
if (interactive()) {
  cols <- c(no = "#0B7285", yes = "#E07A2D")
  plot(eggs ~ water_depth_m, data = eggs, pch = 19,
       col = adjustcolor(cols[restored], 0.28),
       xlab = "Water depth (m)", ylab = "Number of eggs")
  legend("bottomright", c("Unrestored", "Restored"),
         col = cols, pch = 19, bty = "n")
}

# 3. Candidate Poisson GAMMs.
# The core model follows the survey design with a pond random intercept.
m_intercept <- gam(
  eggs ~ restored + s(water_depth_m, k = 7) + s(pond, bs = "re"),
  family = poisson(link = "log"), method = "REML", data = eggs
)

# Chlorophyll was measured and is a plausible ecological covariate.
m_chlorophyll <- gam(
  eggs ~ restored + s(water_depth_m, k = 7) + chlorophyll_ug_L +
    s(pond, bs = "re"),
  family = poisson(link = "log"), method = "REML", data = eggs
)

# This extension asks whether the depth relationship also needs a random
# linear coefficient among ponds. The data contain depth replication within
# every pond, so the comparison is estimable.
m_random_slope <- gam(
  eggs ~ restored + s(water_depth_m, k = 7) + s(pond, bs = "re") +
    s(pond, water_depth_m, bs = "re"),
  family = poisson(link = "log"), method = "REML", data = eggs
)

# Compare the supported candidate models. Lower AIC is preferred.
model_comparison <- AIC(m_intercept, m_chlorophyll, m_random_slope)
model_comparison[order(model_comparison$AIC), ]

# Inspect the extra terms. The simulation contains neither a chlorophyll
# effect nor random variation in the water-depth coefficient.
summary(m_chlorophyll)
summary(m_random_slope)
gam.vcomp(m_random_slope)

# The random-intercept model is the intended final model.
final_model <- m_intercept
summary(final_model)
gam.vcomp(final_model)

# 4. Check whether a negative-binomial family materially improves fit.
m_negative_binomial <- update(final_model, family = nb(link = "log"))
AIC(final_model, m_negative_binomial)

# 5. Model validation.
# gam.check() reports residual diagnostics and the basis-dimension check.
if (interactive()) {
  gam.check(final_model)
}

# Randomized quantile residuals are appropriate for a discrete count response.
set.seed(1822)
mu_hat <- fitted(final_model)
lower_probability <- ppois(eggs$eggs - 1, lambda = mu_hat)
upper_probability <- ppois(eggs$eggs, lambda = mu_hat)
uniform_residual <- runif(nrow(eggs), lower_probability, upper_probability)
quantile_residual <- qnorm(uniform_residual)

# Uniform residuals support the fitted conditional count distribution.
uniformity_test <- ks.test(uniform_residual, "punif")
uniformity_test

# A Pearson ratio near one supports the Poisson conditional variance.
pearson_ratio <- sum(residuals(final_model, type = "pearson")^2) /
  df.residual(final_model)
pearson_ratio

# Compare observed zeros with their fitted Poisson expectation.
zero_check <- c(observed = sum(eggs$eggs == 0),
                expected = sum(exp(-mu_hat)))
zero_check

if (interactive()) {
  par(mfrow = c(1, 2))
  qqnorm(quantile_residual, main = "Randomized quantile residuals")
  qqline(quantile_residual)
  plot(mu_hat, quantile_residual,
       xlab = "Predicted egg count", ylab = "Quantile residual")
  abline(h = 0, lty = 2)
  par(mfrow = c(1, 1))
}

# Check whether model terms are difficult to distinguish from one another.
concurvity(final_model, full = TRUE)

# 6. Plot fixed-effect fitted relationships on the response scale.
# Excluding s(pond) sets the pond deviation to zero. These curves describe an
# otherwise typical pond rather than a population average over pond effects.
depth_grid <- seq(min(eggs$water_depth_m), max(eggs$water_depth_m),
                  length.out = 200)

new_no <- data.frame(
  restored = factor("no", levels = levels(eggs$restored)),
  water_depth_m = depth_grid,
  pond = factor(levels(eggs$pond)[1], levels = levels(eggs$pond))
)
new_yes <- new_no
new_yes$restored <- factor("yes", levels = levels(eggs$restored))

new_no$fit <- predict(final_model, new_no, type = "response",
                      exclude = "s(pond)")
new_yes$fit <- predict(final_model, new_yes, type = "response",
                       exclude = "s(pond)")

if (interactive()) {
  cols <- c(no = "#0B7285", yes = "#E07A2D")
  plot(eggs ~ water_depth_m, data = eggs, pch = 19,
       col = adjustcolor(cols[restored], 0.18),
       xlab = "Water depth (m)", ylab = "Number of eggs")
  lines(depth_grid, new_no$fit, col = cols["no"], lwd = 4)
  lines(depth_grid, new_yes$fit, col = cols["yes"], lwd = 4, lty = 2)
  legend("bottomright", c("Unrestored fitted relationship",
                           "Restored fitted relationship"),
         col = cols, lwd = 4, lty = c(1, 2), bty = "n")
}

# 7. Interpret the restoration effect as a conditional count ratio.
restoration_ratio <- exp(coef(final_model)["restoredyes"])
restoration_ratio

# The water-depth effect is smooth, so interpret it from fitted contrasts or
# the plotted response curve rather than as one constant rate ratio.
