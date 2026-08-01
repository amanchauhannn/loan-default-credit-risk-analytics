/* ==========================================================================
   LOAN DEFAULT & CREDIT RISK ANALYTICS -- BUSINESS QUESTIONS (SQL)
   Table: loans  (255,347 rows, loaded from cleaned/feature-engineered CSV)
   Dialect: SQLite (functions are standard ANSI SQL and portable to
   Postgres/MySQL with minimal changes)
   ========================================================================== */


/* --------------------------------------------------------------------------
   Q1. What is the overall default rate, and how does it vary by loan purpose?
   -------------------------------------------------------------------------- */
SELECT
    loan_purpose,
    COUNT(*)                                   AS total_loans,
    SUM("default")                             AS total_defaults,
    ROUND(100.0 * SUM("default") / COUNT(*), 2) AS default_rate_pct
FROM loans
GROUP BY loan_purpose
ORDER BY default_rate_pct DESC;


/* --------------------------------------------------------------------------
   Q2. Which credit score band has the highest default rate, and what's the
       total exposure (loan amount) at risk in that band?
   -------------------------------------------------------------------------- */
SELECT
    credit_score_band,
    COUNT(*)                                    AS total_loans,
    ROUND(100.0 * SUM("default") / COUNT(*), 2)  AS default_rate_pct,
    SUM(loan_amount)                             AS total_exposure,
    SUM(CASE WHEN "default" = 1 THEN loan_amount ELSE 0 END) AS exposure_at_default
FROM loans
GROUP BY credit_score_band
ORDER BY default_rate_pct DESC;


/* --------------------------------------------------------------------------
   Q3. Do borrowers with a co-signer default less often than those without?
   -------------------------------------------------------------------------- */
SELECT
    has_cosigner,
    COUNT(*)                                    AS total_loans,
    ROUND(100.0 * SUM("default") / COUNT(*), 2)  AS default_rate_pct
FROM loans
GROUP BY has_cosigner
ORDER BY default_rate_pct DESC;


/* --------------------------------------------------------------------------
   Q4. What's the default rate by DTI band -- does it justify a stricter
       underwriting cutoff?
   -------------------------------------------------------------------------- */
SELECT
    dti_band,
    COUNT(*)                                    AS total_loans,
    ROUND(100.0 * SUM("default") / COUNT(*), 2)  AS default_rate_pct
FROM loans
GROUP BY dti_band
ORDER BY
    CASE dti_band WHEN 'Low' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END;


/* --------------------------------------------------------------------------
   Q5. Which combination of employment type + education shows the highest
       default risk? (only segments with meaningful volume, n >= 500)
   -------------------------------------------------------------------------- */
SELECT
    employment_type,
    education,
    COUNT(*)                                    AS total_loans,
    ROUND(100.0 * SUM("default") / COUNT(*), 2)  AS default_rate_pct
FROM loans
GROUP BY employment_type, education
HAVING COUNT(*) >= 500
ORDER BY default_rate_pct DESC
LIMIT 10;


/* --------------------------------------------------------------------------
   Q6. Borrower risk segmentation: count and total exposure per risk segment
       (segment built in Python from a composite of 5 risk flags)
   -------------------------------------------------------------------------- */
SELECT
    risk_segment,
    COUNT(*)                                    AS total_loans,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM loans), 2) AS pct_of_portfolio,
    SUM(loan_amount)                            AS total_exposure,
    ROUND(100.0 * SUM("default") / COUNT(*), 2)  AS default_rate_pct
FROM loans
GROUP BY risk_segment
ORDER BY
    CASE risk_segment WHEN 'Low Risk' THEN 1 WHEN 'Medium Risk' THEN 2 ELSE 3 END;


/* --------------------------------------------------------------------------
   Q7. Among top-quartile loan amounts, what % default vs. the portfolio
       average? (identifies whether "big loans" are disproportionately risky)
   -------------------------------------------------------------------------- */
WITH quartile AS (
    SELECT loan_amount
    FROM loans
    ORDER BY loan_amount
    LIMIT 1
    OFFSET (SELECT CAST(COUNT(*) * 0.75 AS INT) FROM loans)
)
SELECT
    'Top quartile loan amount' AS segment,
    ROUND(100.0 * SUM(CASE WHEN "default" = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS default_rate_pct
FROM loans
WHERE loan_amount >= (SELECT loan_amount FROM quartile)
UNION ALL
SELECT
    'Portfolio average' AS segment,
    ROUND(100.0 * SUM("default") / COUNT(*), 2) AS default_rate_pct
FROM loans;


/* --------------------------------------------------------------------------
   Q8. Default rate trend across age groups -- are younger borrowers riskier?
   -------------------------------------------------------------------------- */
SELECT
    age_group,
    COUNT(*)                                    AS total_loans,
    ROUND(100.0 * SUM("default") / COUNT(*), 2)  AS default_rate_pct
FROM loans
GROUP BY age_group
ORDER BY age_group;


/* --------------------------------------------------------------------------
   Q9. Rank loan purposes by total exposure among DEFAULTED loans only
       (window function -- mirrors the reference project's top-N-per-category
       pattern using ROW_NUMBER)
   -------------------------------------------------------------------------- */
WITH defaulted_exposure AS (
    SELECT
        loan_purpose,
        SUM(loan_amount) AS exposure_at_default,
        ROW_NUMBER() OVER (ORDER BY SUM(loan_amount) DESC) AS exposure_rank
    FROM loans
    WHERE "default" = 1
    GROUP BY loan_purpose
)
SELECT loan_purpose, exposure_at_default, exposure_rank
FROM defaulted_exposure
ORDER BY exposure_rank;


/* --------------------------------------------------------------------------
   Q10. Are borrowers with a mortgage AND dependents more or less likely to
        default than other combinations? (collections prioritization lens)
   -------------------------------------------------------------------------- */
SELECT
    has_mortgage,
    has_dependents,
    COUNT(*)                                    AS total_loans,
    ROUND(100.0 * SUM("default") / COUNT(*), 2)  AS default_rate_pct
FROM loans
GROUP BY has_mortgage, has_dependents
ORDER BY default_rate_pct DESC;
