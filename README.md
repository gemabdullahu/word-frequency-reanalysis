# Word-frequency effects in naming and lexical decision: a mixed-model reanalysis

A worked example of a research-statistics deliverable: a published psychology dataset reanalysed end to end, with cleaning, mixed-effects models, robustness checks, a publication-ready figure and a short report a researcher could act on.

**Read the report: [REPORT.md](REPORT.md)**

![Figure 1](figures/figure1_frequency_effect.png)

## The question

Do people respond more slowly to low-frequency words, and is that cost larger in lexical decision than in reading aloud?

## Main results

- Low-frequency words were **39 ms slower to name** and **53 ms slower to classify**. Proportionally the cost was the same in both tasks, about **6%**, and the task × frequency interaction was not significant (χ²(1) = 0.01, p = .944).
- In lexical decision, errors were concentrated on low-frequency words (5.2% vs 0.6%).

## What this example demonstrates

- Transparent data cleaning, with every excluded trial counted
- Linear and logistic mixed-effects models (lme4/afex), including handling a singular fit
- Effects reported in interpretable units (ms, %), with confidence intervals
- A robustness check and an honest list of limitations
- Fully reproducible code

## Repository

```
analysis/analysis.R        data cleaning, models, all tables
analysis/make_figure.py    Figure 1
results/                   output tables (CSV)
figures/                   Figure 1
REPORT.md                  the client-style report
```

## Reproduce

```bash
Rscript analysis/analysis.R        # needs R with afex, lme4, emmeans, dplyr, tidyr
python analysis/make_figure.py     # needs pandas, matplotlib
```

## Data

Freeman, E., Heathcote, A., Chalmers, K., & Hockley, W. (2010). Item effects in recognition memory for words. *Journal of Memory and Language, 62*(1), 1–18. https://doi.org/10.1016/j.jml.2009.09.004. Used as distributed in the R package [afex](https://cran.r-project.org/package=afex) (`fhch2010`); the data are loaded from the package, not redistributed here.

This is an independent reanalysis, not affiliated with the original authors.

## License

Code: MIT (see `LICENSE`).
