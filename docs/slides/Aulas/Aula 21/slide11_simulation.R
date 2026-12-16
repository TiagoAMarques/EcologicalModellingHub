# Reproducible simulation for the slide on statistical and ecological importance.
# Both panels use the same response scale. The displayed estimates, intervals and
# p-values are calculated from the data written to slide11_simulated_data.csv.

set.seed(2101)

large_effect <- data.frame(
  scenario = "Larger effect, limited precision",
  x = runif(35)
)
large_effect$y <- 0.65 * large_effect$x + rnorm(nrow(large_effect), sd = 0.75)

tiny_effect <- data.frame(
  scenario = "Tiny effect, high precision",
  x = runif(800)
)
tiny_effect$y <- 0.08 * tiny_effect$x + rnorm(nrow(tiny_effect), sd = 0.12)

simulated_data <- rbind(large_effect, tiny_effect)
write.csv(simulated_data, "slide11_simulated_data.csv", row.names = FALSE)

models <- lapply(split(simulated_data, simulated_data$scenario), function(d) lm(y ~ x, data = d))

format_results <- function(model) {
  interval <- confint(model)["x", ]
  c(
    slope = unname(coef(model)["x"]),
    lower = unname(interval[1]),
    upper = unname(interval[2]),
    p_value = unname(coef(summary(model))["x", "Pr(>|t|)"])
  )
}

results <- lapply(models, format_results)

svg("significance_vs_relevance.svg", width = 12.6, height = 4.7,
    pointsize = 15, bg = "transparent")
par(mfrow = c(1, 2), mar = c(4.1, 4.2, 3.2, 0.8), oma = c(0, 0, 0, 0),
    bty = "l", las = 1, col.axis = "#17324D", col.lab = "#17324D",
    col.main = "#17324D", family = "sans")

common_ylim <- range(simulated_data$y)
panel_order <- c("Larger effect, limited precision", "Tiny effect, high precision")

for (scenario_name in panel_order) {
  dat <- simulated_data[simulated_data$scenario == scenario_name, ]
  fit <- lm(y ~ x, data = dat)
  estimate <- format_results(fit)

  plot(dat$x, dat$y,
       xlim = c(0, 1), ylim = common_ylim,
       pch = 16,
       cex = if (nrow(dat) < 100) 1.05 else 0.48,
       col = grDevices::adjustcolor("#0B7285", alpha.f = if (nrow(dat) < 100) 0.52 else 0.25),
       xlab = "Environmental gradient", ylab = "Ecological response",
       main = scenario_name)
  abline(fit, col = "#C95C54", lwd = 4)

  p_text <- if (estimate["p_value"] < 0.001) {
    format.pval(estimate["p_value"], digits = 2, eps = 0.001)
  } else {
    sprintf("%.3f", estimate["p_value"])
  }
  annotation <- sprintf(
    "n = %d   slope = %.2f\n95%% CI: %.2f to %.2f   p %s",
    nrow(dat), estimate["slope"], estimate["lower"], estimate["upper"],
    if (startsWith(p_text, "<")) p_text else paste0("= ", p_text)
  )
  legend("topleft", legend = annotation, bty = "n", text.col = "#17324D", cex = 0.92)
}

dev.off()

print(do.call(rbind, results))
