# Customer Segmentation, Retention and a $1 Million Marketing Plan

## [Read the final report (5-page PDF)](docs/customer_segmentation_project.pdf)

[Download the PDF directly](https://github.com/babaJaan01/project-3/raw/refs/heads/main/docs/customer_segmentation_project.pdf) · [Full HTML report with all code (download to view)](docs/customer_segmentation_project.html) · [Quarto source](customer_segmentation_project.qmd)

**Business question:** What kinds of customers do we have, which ones will return, and how should a retailer spend a $1,000,000 marketing budget on them?

Shayaan Tanveer · MATH 167R Project 3 · R + Quarto + dunnhumby Complete Journey

The PDF is my summary argument: the budget, the segments and how I got there. The HTML report holds every step with its code, and this README is the quick version.

| In the PDF | Page |
|---|---:|
| Executive summary and $1M allocation table | 1–2 |
| Segments: profiles, labels and actions | 2 |
| Features, PCA, choosing k | 3 |
| Logistic regression, multicollinearity, limitations | 3–4 |
| AI prompts | 4–5 |

The full HTML report adds the feature code, the PCA loadings table, cluster stability, coefficients, the ROC curve, the confusion matrix and the VIF table.

## Answer in brief

- **2,446 households**, features from Jan–Sep 2017, outcome = shopped again in Oct–Dec. **94.2% returned**, so the real differences are in value and in how households respond to marketing, not in whether they come back.
- **PCA:** 4 components explain 70% of the variance. PC1 is engagement/value, and PC2 is deal-driven grocery vs. full-price drug/GM shopping.
- **K-means (k = 4)** on those components gives four segments, stable across 10 reruns.
- **Logistic regression:** test AUC **0.91**. Recency and trip frequency carry the signal, and adding clusters or using PCA scores did not help.
- **Budget:** unequal, with the most going where marketing can *change* behavior.

## $1,000,000 allocation

| Segment | Customers | Predicted return | Avg spend (Jan–Sep) | Share of sales | Marketing action | Allocation | % |
|---|--:|--:|--:|--:|---|--:|--:|
| Deal-Driven Shoppers | 610 | 95.9% | $664 | 12% | Targeted fresh/meat promotions and coupons | $350,000 | 35% |
| Core Loyal Households | 892 | 99.3% | $2,824 | 74% | Loyalty rewards and personalized offers | $325,000 | 32.5% |
| Full-Price Convenience Shoppers | 563 | 96.6% | $776 | 13% | Cross-sell grocery/produce to pharmacy/GM shoppers | $250,000 | 25% |
| Lapsing Light Shoppers | 381 | 77.8% | $104 | 1% | Low-cost win-back emails + one return offer | $75,000 | 7.5% |
| **Total** | **2,446** | | | | | **$1,000,000** | **100%** |

Core Loyal has the highest return rate but does not get the most money: those households come back anyway. The campaign is judged on incremental sales per household against a randomly held-out 10% control in each segment.

![Households on PC1 and PC2, colored by cluster](figures/clusters_pca.png)

## My decisions and the reasons behind them

| Decision | Choice | Why | Reservation |
|---|---|---|---|
| Data | Full `get_transactions()` (1.47M rows) | `transactions_sample` is too sparse: households look like non-returners by chance. | One year only, so Q4 holiday seasonality is mixed into the holdout. |
| Product rollup | Department and brand (national vs. private) | Readable signals: breadth of shopping and price sensitivity. | Manufacturer was dropped as too granular. |
| Transform | Log of skewed counts/dollars, then scale | Otherwise PCA describes a few $15K households. | Log scale makes coefficients less direct to read. |
| k | 4 | Smallest k that separates *how* people shop, not only how much. | Silhouette ≈ 0.2: slices of a continuum, not sharp types. |
| Regression features | Dropped total spend | Spend ≈ trips × basket, so VIFs were 73–270. Without it, all are < 5 with the same AUC. | Spend still shows up indirectly through trips and basket. |
| Demographics | Profiling only | Only 801 households have them, and 99.8% returned. | They describe the core segment, not the at-risk one. |

![PCA loadings](figures/pca_loadings.png)

![Choosing k](figures/choose_k.png)

## Reproduce it

The data is not in the repo. `R/import.R` downloads the full transactions from the `completejourney` package's GitHub source (about 13 MB as RDS).

```sh
Rscript R/import.R
quarto render customer_segmentation_project.qmd --output-dir docs
quarto render summary.qmd --to typst && mv customer_segmentation_project.pdf docs/
```

Needs `completejourney`, `tidyverse`, `tidymodels`, `factoextra`, `cluster` and `car`. The seed is fixed at 167.

## Files

- [R/import.R](R/import.R): downloads full transactions, demographics and products into `data/`
- [customer_segmentation_project.qmd](customer_segmentation_project.qmd): the full analysis and HTML report
- [summary.qmd](summary.qmd) and [report-style.typ](report-style.typ): the short PDF report (reads tables from `results/`)
- [results/](results/): tables the analysis saves for the PDF
- [figures/](figures/): saved plots
- [docs/](docs/): rendered PDF and HTML reports
- [project_3_customer_segmentation_retention-1.qmd](project_3_customer_segmentation_retention-1.qmd): the assignment
- [kmeans_segmentation.qmd](kmeans_segmentation.qmd), [a-b-testing.qmd](a-b-testing.qmd): class lessons this project builds on

## Git structure

Everything is on `main`, with one commit per stage:

1. Setup and data import (`R/import.R`, styles, assignment files)
2. Full analysis: features, PCA, k-means, segments, logistic regression, budget (HTML report, figures, results)
3. PDF summary and this README

## AI assistance

I used AI to help me interpret the PCA, justify k, and check my logistic regression. These are the prompts I used (also in the PDF). Each one maps to a part of the report.

#### 1. Interpreting the PCA loadings (Part 3)

> Explain PCA loadings for 12 customer-behavior variables. Can you help me interpret PC1 and PC2 in business terms? Why does recency load opposite to spend?

**Follow-up I asked:** "High-value customers have negative PC1 scores. Is something wrong?"

**What changed:** Nothing was wrong: the sign of a principal component is arbitrary. I described PC1 as an engagement/value axis and added a note that a low PC1 score means high value. I also log-transformed spend and the count variables before PCA, so a few $15K households don't dominate the components.

#### 2. Choosing k (Part 4)

> My silhouette score is highest at k = 2 (0.33) but flat around 0.2 for k = 3 to 8. How do I justify choosing k = 4?

**Follow-up I asked:** "Does a silhouette of 0.2 mean my clusters aren't real? How can I show they're at least stable?"

**What changed:** I justified k = 4 by business usefulness: it is the smallest k that separates *how* people shop, not just *how much*. I added a stability check that reruns k-means with 10 different seeds, and it gave the same groups every time. The report calls the clusters "slices of a continuum," not natural types.

#### 3. Multicollinearity in the logistic regression (Part 6)

> logistic regression includes log spend, log trips and log average basket. None of them are significant, but spend obviously matters. Is this all good?

**Follow-up I asked:** "Should I add the clusters or the PCA scores to the model to improve it?"

**What changed:** The VIFs were 73–270, because spend ≈ trips × basket. Dropping spend brought every VIF under 5 with the same AUC. Adding the clusters made AIC worse, and the PCA scores alone lowered the AUC to 0.89, so my final model uses only the behavior features.

#### 4. The recency coefficient (Part 6)

> Why is my recency coefficient positive? Shouldn't longer since the last visit lower the chance of returning?

**Follow-up I asked:** "Please fix"

**What changed:** It turned out `glm` was modeling *not* returning, because of how I ordered the factor levels. I added a note explaining that the coefficients are for the odds of leaving, so a positive recency coefficient means a longer gap raises the risk of leaving.
