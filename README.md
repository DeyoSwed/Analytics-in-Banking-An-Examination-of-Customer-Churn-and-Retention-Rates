# Analytics in Banking: Customer Churn and Retention

Why do bank customers leave, and can we tell in advance who will? This project analyses 9,980 retail-bank customers in France, Germany and Spain, then builds a model that ranks customers by churn risk so a retention team knows who to contact first.

Originally submitted in 2023 as the final assessment for Statistical Analysis (UC2SAT102) in the BSc Applied Data Science at Noroff University College. The modelling was revised in December 2026; the original submission is kept unchanged.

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
| [`UC2SAT102_KRISTOFER_DEYOUNG_V1.pdf`](UC2SAT102_KRISTOFER_DEYOUNG_V1.pdf) | The report (2023): research questions, statistical tests, findings |
| [`Assessment_3_Final.ipynb`](Assessment_3_Final.ipynb) | The original analysis notebook (2023): descriptive statistics, t-tests, Pearson/Spearman/Kendall correlation, first models |
| [`churn_model_revisited.ipynb`](churn_model_revisited.ipynb) | The revised model (2026): leakage removed, class imbalance handled, models compared by ROC-AUC and PR-AUC, lift table |
| [`paper/`](paper/) | LaTeX source of the report (ACM format), edited in Overleaf; see [Editing the paper](#editing-the-paper) |
| `Dataset/` | The customer sample used in both notebooks |
| `figures/` | Charts from the revised notebook; the 2023 charts sit in the repo root |

## What the revision changed

The 2023 logistic regression scored 67.6% accuracy. With a 20% exit rate, simply predicting "stays" for everyone scores 79.7%, so that model was worse than no model. The revision:

- **Removes target leakage.** `Complain` mirrors `Exited` almost perfectly, so it is excluded from the features.
- **Handles class imbalance** with class weights, and judges models by ROC-AUC, PR-AUC and recall on churners instead of accuracy.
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

## Editing the paper

The report's LaTeX source in `paper/` is edited in Overleaf. Overleaf syncs it to a separate private repo, which is included here with `git subtree`, so the files in `paper/` are ordinary files and need nothing special to read or clone.

| To... | Do this |
| --- | --- |
| Bring Overleaf edits here | In Overleaf: Menu → GitHub → **Push changes**. Then run `./sync-paper.sh pull` |
| Send edits made here to Overleaf | Commit them, run `./sync-paper.sh push`, then in Overleaf: Menu → GitHub → **Pull changes** |

Sync before switching sides, so the same file isn't edited in both places at once. Never force-push to the paper repo: rewriting its history breaks Overleaf's sync.

## Limits

One public sample, no time dimension and no cost data: the model ranks customers by risk but does not set a profit-optimal contact threshold.
