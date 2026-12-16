# Word-frequency effects in naming and lexical decision
# Reanalysis of Freeman, Heathcote, Chalmers & Hockley (2010), data as shipped in the afex package.
# Run from the repository's top folder:  Rscript analysis/analysis.R
# Writes tables to results/.

suppressPackageStartupMessages({
  library(afex)      # mixed(), dataset fhch2010
  library(lme4)
  library(emmeans)
  library(dplyr)
  library(tidyr)
})
dir.create("results", showWarnings = FALSE)
afex_options(lmer_function = "lme4")
emm_options(lmer.df = "asymptotic")
ctrl <- lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))

# ---------------------------------------------------------------- 1. Data
data("fhch2010", package = "afex")
w  <- fhch2010 %>% filter(stimulus == "word") %>% droplevels()   # the frequency manipulation concerns words
wc <- w %>% filter(correct)                                         # naming errors are not in the source data
d  <- wc %>% filter(rt >= 0.25, rt <= 2.5)                          # remove anticipations and very slow responses
cat(sprintf("Word trials: %d | errors: %d | RT < 250 ms: %d | RT > 2.5 s: %d | analysed: %d (%.1f%% of correct trials)\n",
            nrow(w), sum(!w$correct), sum(wc$rt < 0.25), sum(wc$rt > 2.5), nrow(d), 100 * nrow(d) / nrow(wc)))

pm <- d %>% group_by(task, id, frequency) %>%
  summarise(mean_rt_ms = 1000 * mean(rt), .groups = "drop")
write.csv(pm, "results/participant_means.csv", row.names = FALSE)
pw <- pm %>% pivot_wider(names_from = frequency, values_from = mean_rt_ms)
print(pw %>% group_by(task) %>% summarise(n = n(), low_slower = sum(low > high)))

# ---------------------------------------------------------------- 2. Response-time model
# log RT (raw RTs are right-skewed); sum-to-zero contrasts; likelihood-ratio tests (Type 3).
# Random effects: the maximal uncorrelated structure, (frequency * density || id) + (task || item),
# gave a singular fit (by-participant frequency x density variance estimated at 0), so that term is dropped.
m_rt <- mixed(log_rt ~ task * frequency * density + (frequency + density || id) + (task || item),
              data = d, method = "LRT", expand_re = TRUE, control = ctrl)
print(m_rt); cat("singular fit:", isSingular(m_rt$full_model), "\n")
write.csv(as.data.frame(nice(m_rt)), "results/table_rt_lrt.csv", row.names = FALSE)

# Sensitivity: also drop the (small) by-participant frequency slope
m_rt2 <- mixed(log_rt ~ task * frequency * density + (density || id) + (task || item),
               data = d, method = "LRT", expand_re = TRUE, control = ctrl)
print(m_rt2)

# Estimates back-transformed to milliseconds (geometric means), averaged over density
em  <- update(emmeans(m_rt, ~ frequency | task), tran = "log")
emr <- regrid(em)
s   <- as.data.frame(summary(emr))
est <- data.frame(task = s$task, frequency = s$frequency, rt_ms = 1000 * s$emmean,
                  lo_ms = 1000 * s$asymp.LCL, hi_ms = 1000 * s$asymp.UCL)
print(est, digits = 4); write.csv(est, "results/model_estimates_ms.csv", row.names = FALSE)

cf  <- as.data.frame(summary(contrast(emr, list(low_minus_high = c(1, -1))), infer = TRUE))
rat <- as.data.frame(summary(contrast(em,  list(low_vs_high    = c(1, -1))), infer = TRUE, type = "response"))
eff <- data.frame(task = cf$task, diff_ms = 1000 * cf$estimate, lo_ms = 1000 * cf$asymp.LCL, hi_ms = 1000 * cf$asymp.UCL,
                  ratio = rat$ratio, ratio_lo = rat$asymp.LCL, ratio_hi = rat$asymp.UCL)
print(eff, digits = 4); write.csv(eff, "results/frequency_effect_by_task.csv", row.names = FALSE)
print(summary(contrast(contrast(emr, list(lmh = c(1, -1))), "revpairwise", by = NULL), infer = TRUE))

skew <- function(r) mean((r - mean(r))^3) / sd(r)^3
m_raw <- lmer(rt ~ task * frequency * density + (frequency + density || id) + (task || item), data = d, control = ctrl)
cat(sprintf("Residual skewness: log-RT model %.2f, raw-RT model %.2f\n", skew(residuals(m_rt$full_model)), skew(residuals(m_raw))))

# ---------------------------------------------------------------- 3. Accuracy (lexical decision only)
a <- w %>% filter(task == "lexdec") %>% droplevels()
print(a %>% group_by(frequency, density) %>% summarise(error_pct = 100 * mean(!correct), n = n(), .groups = "drop"))
m_acc <- mixed(correct ~ frequency * density + (1 | id) + (1 | item), data = a, family = binomial,
               method = "LRT", control = glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5)))
print(m_acc)
write.csv(as.data.frame(nice(m_acc)), "results/table_accuracy_lrt.csv", row.names = FALSE)
ea <- as.data.frame(summary(emmeans(m_acc, ~ frequency, type = "response")))
acc <- data.frame(frequency = ea$frequency, error_pct = 100 * (1 - ea$prob),
                  lo_pct = 100 * (1 - ea$asymp.UCL), hi_pct = 100 * (1 - ea$asymp.LCL))
print(acc, digits = 3); write.csv(acc, "results/accuracy_estimates.csv", row.names = FALSE)

cat("\nR", as.character(getRversion()), "| lme4", as.character(packageVersion("lme4")),
    "| afex", as.character(packageVersion("afex")), "| emmeans", as.character(packageVersion("emmeans")), "\n")
