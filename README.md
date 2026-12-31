# Lexical Processing Efficiency in Early Language Acquisition

Secondary longitudinal re-analysis of developmental convergence in early word recognition (19 to 31 months) based on data from the **Language 0-5 Project** (Rowland et al., 2018) and **Peter et al. (2019)**. Originally written as a term paper for the *Quantitative Data Using R* seminar (Methods module, M.A. Linguistics, Heinrich Heine University Düsseldorf, Summer Term 2024; submitted April 2026)[cite: 3, 5, 28].

## Overview
This repository contains the R analysis script for evaluating whether infants with lower baseline lexical processing accuracy at 19 months exhibit catch-up growth relative to higher-performing peers by 31 months (Convergence Hypothesis vs. Matthew Effect)[cite: 4, 5, 37].

## Key Findings (Summary)
* **Sample:** $N = 67$ infants with valid Look-While-Listening (LWL) accuracy scores (`PropToTarget`) at both 19 and 31 months[cite: 4, 14, 16].
* **Group Growth (Median Split at 19m):** Lower-accuracy infants showed a mean gain of $\Delta \approx 0.12$ compared to $\Delta \approx 0.04$ in the higher-accuracy group[cite: 17, 19, 25].
* **Inference:** Significant group difference in growth scores (Welch's $t$-test) and a significant `Time × Group` interaction in a linear mixed-effects model with a random intercept for participant[cite: 17, 18, 19, 41].
* **Caveats:** Median splits, bounded `PropToTarget` scores (ceiling/saturation effects), and regression to the mean constrain causal claims about biological catch-up[cite: 10, 11, 23, 24].

## Repository Structure
* `analysis.R` — Data preparation, descriptive stats, Welch's $t$-test, correlation, LMM (`lme4`/`lmerTest`), and plots (cleaned version of the submitted script)[cite: 37, 38, 39, 40, 41].
* `data/` — *Not included by default.* Place an authorized copy of `Accuracy.csv` here if permitted by data-access terms[cite: 28, 37].

## Data & Original Source
* **Original study:** Peter, M. S., Durrant, S., Jessop, A., Bidgood, A., Pine, J. M., & Rowland, C. F. (2019). Does speed of processing or vocabulary size predict later language growth in toddlers? *Cognitive Psychology*, 115, 101238. https://doi.org/10.1016/j.cogpsych.2019.101238[cite: 28]
* **Project / OSF:** Rowland, C. F., Bidgood, A., Durrant, S., Peter, M., & Pine, J. M. (2018). *The Language 0-5 Project*. OSF: https://osf.io/kau5f/ (DOI: `10.17605/OSF.IO/KAU5F`)[cite: 28]

## Requirements
* **R** (tested around R 4.5.x; check exact version in your environment)[cite: 14]
* Packages: `tidyverse`, `lme4`, `lmerTest`, `psych`, `dplyr`, `effectsize`, `ggdist`, `ggplot2`, `ggeffects`, `Hmisc`[cite: 37]

## How to Run
1. Clone or download this repository.
2. Add the authorized dataset to `data/Accuracy.csv` (or adapt the script to a synthetic test table) and replace any machine-specific paths[cite: 37].
3. Run `analysis.R` in RStudio or via `Rscript analysis.R`.

## Notes on Academic & AI Disclosure
This repo shares analytical code only—not the full term paper PDF unless you choose to attach a final version. In the original coursework declaration, AI tools were noted for grammar/spelling checks, code debugging assistance, and drafting support on the abstract[cite: 36].
