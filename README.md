# Loan Default & Credit Risk Analytics

**SQL · Python · Tableau** | End-to-end credit risk analysis on a 255K-loan portfolio, from raw
data to underwriting recommendations.

---

## Business Problem

A consumer lending company (bank/NBFC) wants to reduce losses from loan defaults while
continuing to grow its loan book. Default rates vary significantly across borrower
demographics, credit profiles, and loan structures, but leadership lacks a clear,
data-driven view of which factors matter most.

**Guiding question:** Which borrower and loan characteristics are most associated with
default, and how can the company use this to improve underwriting criteria, price risk
appropriately, and prioritize collections?

---

## Key Finding

The composite risk segment built in this project (combining DTI, credit score, co-signer
status, employment tenure, and loan-to-income) separates default risk nearly **3x better**
than credit score alone — and **age turns out to be a stronger single predictor of default
than credit score**, a genuinely counter-intuitive result. Full findings in
[`docs/Findings_Report.md`](docs/Findings_Report.md).

| Risk Segment | Default Rate | % of Portfolio |
|---|---|---|
| Low Risk | 8.02% | 31.2% |
| Medium Risk | 12.35% | 63.0% |
| High Risk | 22.87% | 5.9% |

---

## Project Structure

```
├── data/
│   ├── Loan_default_raw.csv          # original Kaggle dataset (255,347 rows)
│   └── loan_default_clean.csv        # cleaned + feature-engineered (feeds Tableau)
├── notebooks/
│   └── Loan_Default_Credit_Risk_Analysis.ipynb   # cleaning + feature engineering + SQL load
├── sql/
│   └── loan_risk_business_questions.sql          # 10 business questions, tested against the data
├── dashboard/
│   └── Tableau_Dashboard_Build_Guide.md           # field-by-field build spec for the Tableau dashboard
├── docs/
│   └── Findings_Report.md            # full findings + recommendations
└── README.md
```

---

## Dataset

- **Source:** [Kaggle — Loan Default Prediction Dataset](https://www.kaggle.com/datasets/nikhil1e9/loan-default)
- **Size:** 255,347 rows, 18 original columns (26 after feature engineering)
- **Fields:** borrower demographics (age, income, education, employment), credit profile
  (credit score, DTI ratio, credit lines), loan terms (amount, interest rate, term, purpose),
  and a binary default flag.

---

## Methodology

1. **Data Cleaning (Python/pandas)** — validated zero nulls, zero duplicates, unique loan
   IDs; IQR outlier scan on income, loan amount, and interest rate.
2. **Feature Engineering** — built credit score bands, DTI risk bands, age quartiles,
   loan-to-income ratio and bands, employment stability bands, and a composite 0-5 risk
   flag count rolled up into a Low/Medium/High risk segment.
3. **SQL Analysis** — 10 business questions answered against the cleaned data (loaded into
   SQLite; queries are portable to Postgres/MySQL with minor syntax changes), covering
   default drivers, exposure concentration, and risk segmentation.
4. **Visualization (Tableau)** — 4-page interactive dashboard: Portfolio Overview, Risk
   Drivers, Borrower Segments, and Loan Structure. Build spec in `dashboard/`.
5. **Reporting** — findings translated into concrete underwriting and collections
   recommendations in `docs/Findings_Report.md`.

---

## How to Reproduce

```bash
# 1. Clone the repo
git clone <this-repo-url>
cd loan-default-credit-risk-analytics

# 2. Install dependencies
pip install pandas numpy jupyter nbformat

# 3. Run the notebook (cleans data, engineers features, loads to SQLite)
jupyter nbconvert --to notebook --execute --inplace notebooks/Loan_Default_Credit_Risk_Analysis.ipynb

# 4. Run the SQL business questions against the generated loan_risk.db
#    (or connect loan_default_clean.csv directly to Tableau)
```

---

## Tech Stack

- **Python** (pandas, numpy) — cleaning, feature engineering
- **SQL** (SQLite, portable to Postgres/MySQL) — business-question analysis, window functions
- **Tableau Public** — interactive dashboard

---

## Note on Data Files

`data/loan_default_clean.csv` (~40MB) and `data/Loan_default_raw.csv` (~25MB) are included
directly for reproducibility. If cloning becomes slow, consider migrating these to
[Git LFS](https://git-lfs.github.com/).

---

## License

MIT — see [LICENSE](LICENSE).
