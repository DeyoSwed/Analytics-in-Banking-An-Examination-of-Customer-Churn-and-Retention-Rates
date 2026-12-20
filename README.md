# Analytics in Banking: Customer Churn and Retention

Why do bank customers leave, and can we tell in advance who will? This project analyses 9,980 retail-bank customers in France, Germany and Spain, then builds a model that ranks customers by churn risk so a retention team knows who to contact first.

Originally submitted in 2023 as the final assessment for Statistical Analysis (UC2SAT102) in the BSc Applied Data Science at Noroff University College. The modelling was extended in December 2026; the original submission is kept unchanged. [Read the 2023 report (PDF)](https://www.kristoferdeyoung.com/portfolio/UC2SAT102_KRISTOFER_DEYOUNG_V1.pdf).

![ROC curves](figures/roc_curves_revisited.png)

## Key findings

| Finding | Result |
| --- | --- |
| Overall exit rate | 20.35% |
| Complaints vs exits | r = 0.996: a complaint is effectively the exit itself in this data |
| Highest-risk branch | Germany, flagged for a revised retention approach |
| Best model (random forest) | Test ROC-AUC 0.86; catches 70% of churners at 56% precision |
| Riskiest 20% of customers | Contains 62% of all churners, a 3.1× lift over random outreach |
| Main churn drivers | Age and number of products, then activity, balance and country |

## What's in the repo

| File | What it is |
| --- | --- |
| [`Assessment_3_Final.ipynb`](Assessment_3_Final.ipynb) | The original analysis notebook (2023): descriptive statistics, t-tests, Pearson/Spearman/Kendall correlation, first models |
| [`churn_model_revisited.ipynb`](churn_model_revisited.ipynb) | The 2026 extension: predicts exits directly, compares models by ROC-AUC and PR-AUC, lift table |
| [`sync-figures.sh`](sync-figures.sh) | Copies the charts the report uses into its private repo; see [The report](#the-report) |
| `Dataset/` | The customer sample used in both notebooks |
| `figures/` | Charts from the revised notebook; the 2023 charts sit in the repo root |

## What the revision adds

The 2023 model predicted **complaints**: a logistic regression on an undersampled, balanced sample (2,037 complainers and 2,037 non-complainers) reached 68% accuracy against a 50% chance baseline, with `Exited` kept out of the features. Since complaints and exits coincide almost perfectly (r = 0.996), the 2026 notebook asks the follow-on question directly: which customers are most likely to **leave**?

- **Predicts exits on the full data**, where about 20% of customers leave, so results reflect the real customer mix.
- **Excludes `Complain`**, which mirrors the outcome and would make any model look near-perfect.
- **Judges models by ROC-AUC, PR-AUC and recall on churners**, since on imbalanced data predicting "stays" for everyone already scores about 80% accuracy.
- **Compares models properly:** a naive baseline, logistic regression, random forest and gradient boosting, each with 5-fold stratified cross-validation and one held-out test set.
- **Frames the result for the business:** how many churners a retention team reaches by contacting the top 10%, 20% or 30% of customers by risk.

| Model | Test ROC-AUC | Test PR-AUC | Recall (churners) | Precision (churners) |
| --- | --- | --- | --- | --- |
| Baseline ("always stays") | 0.500 | 0.203 | 0.00 | 0.00 |
| Logistic regression | 0.777 | 0.474 | 0.71 | 0.38 |
| Random forest | 0.863 | 0.683 | 0.70 | 0.56 |
| Gradient boosting | 0.858 | 0.706 | 0.70 | 0.54 |

A known leftover in the original notebook: one cell near the end refers to an undefined `X_new_sample` and fails. It was an unfinished scoring step and is replaced by the revised notebook.

## Run it

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
jupyter notebook churn_model_revisited.ipynb
```

Tested with Python 3.12, pandas 3.1 and scikit-learn 1.10.

## The report

The report's LaTeX source is kept in a separate private repository, linked to Overleaf. After re-running a notebook, `./sync-figures.sh` copies the charts the report uses into a clone of that repository and pushes them; then in Overleaf choose Menu → GitHub → **Pull changes**.

## Limits

One public sample, no time dimension and no cost data: the model ranks customers by risk but does not set a profit-optimal contact threshold.
