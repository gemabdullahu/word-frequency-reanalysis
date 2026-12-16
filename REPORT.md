# Statistical report: word-frequency effects in word naming and lexical decision

*Portfolio reanalysis of openly available data. Prepared as a client-style deliverable; not affiliated with the original authors.*

## Summary

- **Question.** Are people slower to respond to low-frequency words than to high-frequency words, and is that cost larger when the task is lexical decision ("is this a word?") than when it is reading the word aloud?
- **Answer.** Yes to the first, no clear evidence for the second. Low-frequency words were **39 ms slower to name** (95% CI 24 to 54 ms) and **53 ms slower to classify** (95% CI 33 to 72 ms). In relative terms the cost was the same in both tasks, about **6% longer responses** (ratios 1.057 and 1.056), and the task × frequency interaction was nowhere near significant (χ²(1) = 0.01, p = .944).
- **Accuracy.** In lexical decision, errors were concentrated on low-frequency words (5.2% vs 0.6% of trials; χ²(1) = 55.20, p < .001).

![Word-frequency effect in naming and lexical decision](figures/figure1_frequency_effect.png)

**Figure 1.** Mean response time to low- and high-frequency words. Grey lines: each participant's mean (correct trials after trimming). Black points and bars: mixed-model estimates (back-transformed from log RT, averaged over neighbourhood density) with 95% confidence intervals. Naming: n = 20 participants; lexical decision: n = 25.

## 1. Data

Freeman, Heathcote, Chalmers & Hockley (2010), *Journal of Memory and Language*, 62, 1–18 (doi:10.1016/j.jml.2009.09.004), as distributed in the R package **afex** (dataset `fhch2010`). Forty-five participants performed either word naming (n = 20) or lexical decision (n = 25) on 300 words and 300 nonwords; words varied factorially in frequency (low/high) and orthographic neighbourhood density (low/high).

This analysis uses **word trials only**, since the frequency manipulation is defined for words.

| Step | Trials |
|---|---|
| Word trials | 6,636 |
| Errors removed (all lexical decision; naming errors are not in the source data) | 107 |
| Correct RTs below 250 ms removed | 9 |
| Correct RTs above 2.5 s removed | 105 |
| **Analysed** | **6,415** (98.3% of correct trials): 2,951 naming, 3,464 lexical decision |

## 2. Methods

**Response times.** Linear mixed-effects model of log RT (raw RTs are right-skewed: residual skewness 1.61 on the raw scale vs 0.68 on the log scale) with fixed effects task × frequency × density (sum-to-zero contrasts). Random effects: by-participant intercepts and slopes for frequency and density, by-item intercepts and slopes for task, without correlations. The maximal structure, which added a by-participant frequency × density slope, was singular (that variance was estimated at zero), so that term was removed. Fixed effects were tested with likelihood-ratio tests (Type 3). Condition estimates and frequency effects were back-transformed to milliseconds with asymptotic 95% confidence intervals.

**Accuracy.** Logistic mixed model of correct/incorrect for lexical-decision word trials (3,679 trials, 107 errors), frequency × density with by-participant and by-item intercepts, likelihood-ratio tests.

**Software.** R 4.5.3, lme4 1.1.38, afex 1.5.1, emmeans 2.0.5; figure in Python/matplotlib.

## 3. Results

### Response times

| Effect | χ²(1) | p |
|---|---|---|
| Task | 26.55 | < .001 |
| Frequency | 35.95 | < .001 |
| Density | 2.54 | .111 |
| Task × frequency | 0.01 | .944 |
| Task × density | 0.01 | .905 |
| Frequency × density | 1.22 | .270 |
| Task × frequency × density | 0.19 | .665 |

| Task | Low frequency (ms) | High frequency (ms) | Difference (ms) | Ratio |
|---|---|---|---|---|
| Naming | 722 [666, 779] | 683 [630, 737] | 39 [24, 54] | 1.057 [1.035, 1.080] |
| Lexical decision | 992 [923, 1061] | 939 [874, 1005] | 53 [33, 72] | 1.056 [1.035, 1.078] |

*Model estimates with 95% CIs, averaged over density.*

The frequency effect appeared in almost every participant: 19 of 20 in naming and 21 of 25 in lexical decision were slower on low-frequency words. Lexical decision was slower overall than naming. The millisecond effect was 14 ms larger in lexical decision, but this difference was not reliable (95% CI −10 to 37 ms, p = .25), and on the proportional scale the two effects were essentially identical. Neighbourhood density had no detectable effect on RT, alone or in interaction.

### Accuracy (lexical decision)

Observed error rates were 5.2% for low-frequency and 0.6% for high-frequency words. The model gives error probabilities for a typical participant and item of 2.5% [1.4, 4.3] and 0.2% [0.1, 0.6] (lower than the raw percentages because the model describes a typical participant and item, and error rates vary between participants and items). Frequency had a strong effect (χ²(1) = 55.20, p < .001), density did not (χ²(1) = 0.50, p = .478). A small frequency × density interaction (χ²(1) = 3.98, p = .046) reflects density changing errors in opposite directions for low-frequency words (6.0% low density vs 4.5% high density) and high-frequency words (0.3% vs 0.9%). With only 107 errors in total, this interaction should be treated as tentative.

## 4. Robustness and limitations

- **Random-effects structure.** Removing the small by-participant frequency slope as well changes the frequency test to χ²(1) = 45.78 and leaves every other test unchanged; the conclusions do not depend on this choice.
- **"Same relative effect" vs "larger effect in ms".** Whether the frequency effect is "bigger" in lexical decision depends on the scale. In milliseconds it is somewhat larger; proportionally it is the same. The log-RT model was chosen because its residuals are far less skewed, so the report leads with the proportional result.
- **Trimming.** Fixed cut-offs (250 ms, 2.5 s) removed 1.7% of correct trials. Other reasonable rules (participant-wise SD cut-offs) would be worth checking if the client needs the conclusions to hold under several rules.
- **Accuracy in naming** could not be analysed, because the source data contain only correct naming trials.
- **Between-subjects task.** Task differences are between different groups of participants, so the comparison is less precise than the within-participant frequency effect.

## 5. Reproducibility

All numbers in this report come from `analysis/analysis.R`. The figure comes from `analysis/make_figure.py`. Running both from a clean session reproduces every table in `results/`.
