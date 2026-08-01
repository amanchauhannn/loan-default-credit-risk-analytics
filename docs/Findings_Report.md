# Loan Default & Credit Risk Analytics
### Findings Report

**Analyst:** Aman
**Stack:** SQL (SQLite) · Python (pandas) · Tableau
**Dataset:** 255,347 loan records | Source: Kaggle — Loan Default Prediction Dataset

---

## 1. Business Problem

A consumer lending company (bank/NBFC) wants to reduce losses from loan defaults while
continuing to grow its loan book. Leadership has noticed default rates vary significantly
across borrower demographics, credit profiles, and loan structures, but lacks a clear,
data-driven view of which factors matter most.

**Guiding question:** Which borrower and loan characteristics are most associated with
default, and how can the company use this to improve underwriting criteria, price risk
appropriately, and prioritize collections?

---

## 2. Portfolio Snapshot

| Metric | Value |
|---|---|
| Total loans | 255,347 |
| Total exposure (loan amount outstanding) | $32.58B |
| Overall default rate | 11.61% |
| Average loan amount | $127,579 |
| Average interest rate | 13.49% |
| Average credit score | 574 |

The portfolio's average credit score (574) sits in the "Poor" band by standard bureau
cutoffs, and average interest rate (13.49%) reflects a book that is already priced for
meaningfully elevated risk. Despite this, over 1 in 9 loans still default — the question
is whether pricing and underwriting are targeting the *right* risk factors.

---

## 3. Key Findings

### 3.1 Age is the strongest single driver of default — stronger than credit score

| Age Group | Default Rate |
|---|---|
| 18–30 | **19.15%** |
| 31–43 | 12.88% |
| 44–56 | 8.59% |
| 57–69 | 5.36% |

Default risk falls sharply and almost linearly with age. Borrowers aged 18-30 default at
**more than 3.5x** the rate of borrowers aged 57-69. This is a larger spread than credit
score band produces (below), which is a genuinely useful and slightly counter-intuitive
finding: age/tenure-related factors carry more predictive signal than the credit score
itself in this portfolio.

### 3.2 Credit score band shows a surprisingly weak gradient

| Credit Score Band | Default Rate | Total Exposure |
|---|---|---|
| Poor (<580) | 12.47% | $16.6B |
| Fair (580–669) | 11.43% | $5.4B |
| Good (670–739) | 10.63% | $4.1B |
| Excellent (740+) | 10.18% | $6.5B |

Only a ~2.3 point spread between the riskiest and safest credit bands — far less
discriminating than age. This suggests the company may be over-relying on credit score as
a primary underwriting lever, while under-weighting demographic and structural factors
that matter more in this data. It's also worth noting 51% of the portfolio sits in the
"Poor" band, which is unusually concentrated and worth a data-quality/policy conversation
in its own right.

### 3.3 The composite risk segment (built from 5 factors) outperforms any single factor

| Risk Segment | Default Rate | % of Portfolio | Total Exposure |
|---|---|---|---|
| Low Risk | 8.02% | 31.2% | $9.2B |
| Medium Risk | 12.35% | 63.0% | $20.9B |
| High Risk | **22.87%** | 5.9% | $2.5B |

Combining DTI, credit score, co-signer status, employment tenure, and loan-to-income into
a single composite score produces nearly a **3x gradient** between Low and High Risk —
the strongest segmentation of any single or combined view tested. The High Risk segment
is small (5.9% of loans, $2.5B exposure) but carries a disproportionate share of expected
losses, making it the clearest candidate for tightened underwriting or risk-based pricing.

### 3.4 Co-signers measurably reduce default risk

| Has Co-signer | Default Rate |
|---|---|
| No | 12.87% |
| Yes | 10.36% |

A modest but consistent ~2.5 point reduction. Co-signer requirements could be a
low-friction lever for the Medium/High risk segments identified above.

### 3.5 DTI ratio shows a weaker gradient than expected

| DTI Band | Default Rate |
|---|---|
| Low (<0.36) | 10.83% |
| Medium (0.36–0.49) | 11.51% |
| High (0.50+) | 12.14% |

DTI moves default risk in the expected direction, but the effect is modest on its own
(~1.3 points spread) — its real value shows up only when combined with other factors in
the composite risk segment (3.1 above), not as a standalone underwriting cutoff.

### 3.6 Loan purpose and structure

- **Business loans** carry both the highest default rate (12.33%) and the highest total
  exposure among defaulted loans ($907.7M) — the single largest concentration of realized
  loss by purpose.
- **Home loans** are the safest by purpose (10.23% default rate).
- Loans in the **top quartile of loan amount** default at 15.6%, well above the 11.61%
  portfolio average — larger loans are disproportionately risky and warrant closer
  underwriting scrutiny regardless of other factors.
- Borrowers with **both a mortgage and dependents** default least often (9.79%), while
  those with **neither** default most often (13.48%) — plausibly a stability/rootedness
  signal worth incorporating into scoring.

---

## 4. Recommendations

1. **Re-weight underwriting models to give age/tenure-based factors more influence.**
   Credit score alone is a weak differentiator in this portfolio; age and employment
   stability carry more signal and are currently likely under-utilized.

2. **Adopt the composite risk segment as a formal underwriting/pricing tier.** The
   High Risk segment (5.9% of loans) shows a 22.87% default rate — nearly 3x the
   portfolio average — and is a natural candidate for stricter approval thresholds,
   mandatory co-signers, or risk-adjusted interest rates.

3. **Add friction (co-signer requirement, lower approval limits) for young, first-time
   borrowers (18-30) without an existing credit relationship.** This single segment
   drives a disproportionate share of defaults.

4. **Apply enhanced scrutiny to large loan requests** (top quartile of loan amount),
   independent of the borrower's other risk indicators — size alone is predictive here.

5. **Prioritize collections resources toward Business-purpose loans**, which combine a
   high default rate with the largest total dollar exposure among defaults.

---

## 5. Methodology Notes & Limitations

- Data cleaning confirmed zero nulls, zero duplicates, and a unique loan ID for all
  255,347 records — no imputation was required.
- Risk bands (credit score, DTI, loan-to-income) were built using standard industry
  cutoffs rather than data-driven thresholds; a production model would likely tune these
  against actual loss curves.
- The composite risk segment is a simple additive flag count (0-5), not a weighted or
  regression-based score — it was designed for interpretability and business
  communication, not maximum predictive accuracy. A logistic regression or gradient-
  boosted model would likely outperform it, but at the cost of explainability.
- This dataset is a single snapshot with no time dimension (no origination date or
  vintage), so recommendations are based on cross-sectional patterns, not trend analysis.
  A production deployment should validate these findings against a time-based holdout.

---

## 6. Deliverables

| File | Purpose |
|---|---|
| `Loan_Default_Credit_Risk_Analysis.ipynb` | Data cleaning, feature engineering, SQL load |
| `loan_risk_business_questions.sql` | 10 business questions, SQL |
| `loan_default_clean.csv` | Feature-engineered dataset, feeds Tableau |
| `Tableau_Dashboard_Build_Guide.md` | Field-by-field dashboard build spec |
| `Findings_Report.md` | This document |
