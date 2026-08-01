# Tableau Dashboard Build Guide
## Loan Default & Credit Risk Analytics

**Data source:** `loan_default_clean.csv` (255,347 rows, 26 columns)
**Tool:** Tableau Public (or Desktop)

Connect the CSV as a text file data source. Confirm these field types on import:
`default`, `age`, `income`, `loan_amount`, `credit_score`, `months_employed`, `num_credit_lines`,
`interest_rate`, `loan_term`, `dti_ratio`, `loan_to_income`, `risk_flag_count` → **Number**.
Everything else (`loan_purpose`, `education`, `risk_segment`, `credit_score_band`, etc.) → **String/Dimension**.

---

## Step 0: Create These Calculated Fields First

You'll reuse these across all 4 pages, so build them once before starting on sheets.

| Name | Formula | Format |
|---|---|---|
| `Default Rate` | `SUM([default]) / COUNT([loan_id])` | Percentage, 1 decimal |
| `Total Loans` | `COUNT([loan_id])` | Number |
| `Total Exposure` | `SUM([loan_amount])` | Currency, abbreviated (e.g. $2.1B) |
| `Exposure at Default` | `SUM(IF [default] = 1 THEN [loan_amount] ELSE 0 END)` | Currency, abbreviated |
| `Overall Default Rate` (fixed LOD, for reference lines) | `{FIXED : SUM([default])/COUNT([loan_id])}` | Percentage |

Set `default` itself to an **Aggregation of SUM**, format as percentage where used directly, since it's a 0/1 flag.

---

## Page 1 — Portfolio Overview

**Purpose:** land the big numbers first — what's the book size, and what's the baseline risk.

**Layout:** 4 KPI cards across the top, one chart below.

| Element | Type | Fields / Shelves |
|---|---|---|
| KPI: Total Loans | Text/Big Number sheet | `Total Loans` on Text |
| KPI: Total Exposure | Text/Big Number sheet | `Total Exposure` on Text |
| KPI: Overall Default Rate | Text/Big Number sheet | `Default Rate` on Text (expect ~11.6%) |
| KPI: Avg Loan Amount | Text/Big Number sheet | `AVG([loan_amount])` on Text |
| Default Rate by Risk Segment | Horizontal bar chart | Rows: `risk_segment` (sort: Low → Medium → High manually) · Columns: `Default Rate` · Color: `risk_segment` (Low = green, Medium = amber, High = red) · Label: `Default Rate` |

**Build tip for the 4 KPI cards:** create each as its own worksheet with no axes, just the number
on the Text shelf, large font (36–48pt), then arrange as tiles in the dashboard using a
horizontal container. Add a caption/subtitle text under each (e.g. "Total Loans", "Portfolio
Default Rate").

---

## Page 2 — Risk Drivers

**Purpose:** show *which* factors move the default rate — this is the analytical core of the dashboard.

| Element | Type | Fields / Shelves |
|---|---|---|
| Default Rate by Credit Score Band | Bar chart | Rows: `credit_score_band` (sort manually: Poor, Fair, Good, Excellent) · Columns: `Default Rate` · Color: `Default Rate` (diverging red-green) |
| Default Rate by DTI Band | Bar chart | Rows: `dti_band` (sort: Low, Medium, High) · Columns: `Default Rate` |
| Default Rate by Age Group | Line or bar chart | Columns: `age_group` (sort ascending) · Rows: `Default Rate` — **this is your strongest finding (19.1% → 5.4%), make it visually prominent, maybe full-width** |
| Default Rate by Employment Type | Bar chart | Rows: `employment_type` · Columns: `Default Rate` |
| Reference line | Add to each bar chart | Analytics pane → Reference Line → `Overall Default Rate` (dashed line), so every chart shows deviation from baseline |

**Layout suggestion:** 2x2 grid, with the Age Group chart given a full-width row on its own
since it's the headline insight — don't bury it in a small tile.

---

## Page 3 — Borrower Segments

**Purpose:** show portfolio composition through the risk-segment lens — this is what underwriting/collections teams would actually act on.

| Element | Type | Fields / Shelves |
|---|---|---|
| Portfolio Composition by Risk Segment | Donut or Treemap | Angle/Size: `Total Loans` · Color: `risk_segment` · Label: `risk_segment` + `Total Loans` |
| Exposure by Risk Segment | Bar chart | Rows: `risk_segment` · Columns: `Total Exposure` · Color: `risk_segment` |
| Risk Segment × Co-signer | Stacked/grouped bar | Columns: `has_cosigner` · Rows: `Total Loans` · Color: `risk_segment` |
| Risk Flag Distribution | Histogram | Columns: `risk_flag_count` (as discrete bins 0-5) · Rows: `Total Loans` · Color: `Default Rate` |

**Filter to add on this page:** a Quick Filter on `risk_segment` (multi-select) so a reviewer can
isolate "High Risk" and see how the other charts respond — nice interactive touch for a portfolio demo.

---

## Page 4 — Loan Purpose & Structure

**Purpose:** the loan-structure lens — what's being lent for what, and does structure (term, rate) matter.

| Element | Type | Fields / Shelves |
|---|---|---|
| Default Rate & Exposure by Loan Purpose | Dual-axis bar + line | Columns: `loan_purpose` · Bars: `Total Exposure` · Line (dual axis): `Default Rate` |
| Default Rate by Loan Term | Bar chart | Rows: `loan_term` (12/24/36/48/60) · Columns: `Default Rate` |
| Interest Rate vs Default | Scatter or binned bar | Bin `interest_rate` into 5 buckets (right-click field → Create → Bins, size 5) · Columns: interest rate bins · Rows: `Default Rate` |
| Loan-to-Income Band vs Default | Bar chart | Rows: `lti_band` (sort: Low, Medium, High) · Columns: `Default Rate` |

---

## Global Dashboard Settings

- **Color palette:** keep it consistent across all 4 pages — use a single sequential/diverging
  palette for "Default Rate" everywhere (e.g., green → amber → red), and a fixed 3-color palette
  for `risk_segment` (Low = #2E7D32, Medium = #F9A825, High = #C62828) applied via a custom
  color legend so it's identical on every page.
- **Filters:** add a global filter action — clicking any `loan_purpose` or `risk_segment` mark on
  one page filters the others (Dashboard → Actions → Filter, target all sheets).
- **Titles:** name each dashboard page tab clearly: "Portfolio Overview," "Risk Drivers,"
  "Borrower Segments," "Loan Structure" — this is what shows in the published Tableau Public
  tab bar and in your portfolio/resume screenshots.
- **Tooltips:** customize tooltips on every mark to show `Total Loans`, `Default Rate`, and
  `Total Exposure` together — makes the dashboard feel finished, not just a default export.

---

## Suggested Story Points (optional but strong for a portfolio)

If you want to go a step further, add a **Story** tab in Tableau that walks through:
1. "Here's the portfolio" (Page 1)
2. "Age is the strongest driver of default" (zoom into the age chart)
3. "Our risk segment captures this well — 3x gradient" (Page 3)
4. "Recommendation: tighten underwriting for 18-30 age group without a co-signer"

This turns the dashboard from "a bunch of charts" into a narrative — exactly what a business
analyst / consulting interviewer wants to see you can do.
