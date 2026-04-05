-- ============================================================
-- MUSIC PUBLISHING ROYALTIES — MANAGEMENT QUERIES
-- ============================================================
-- Five key queries that management would run regularly.
-- Each query starts from a FACT table and joins outward
-- to DIMENSION tables for context — the fundamental
-- pattern of any warehouse query.
-- ============================================================


-- ─────────────────────────────────────────────────────────────
-- QUERY 1: Top 10 earning songs this quarter
-- ─────────────────────────────────────────────────────────────
-- Purpose:  Which songs are generating the most revenue?
-- Starts:   FACT (usage_line) → DIMENSION (song)
-- Note:     Results are grouped by currency because you can't
--           meaningfully sum GBP and JPY together. To get a
--           single ranking, join to fx_rate and convert first.

SELECT
    s.title,
    s.iswc,
    SUM(u.quantity)  AS total_streams,
    SUM(u.revenue)   AS total_revenue,
    u.currency
FROM usage_line u
JOIN song s ON s.id = u.song_id
WHERE u.period BETWEEN '2026-01-01' AND '2026-03-31'
GROUP BY s.title, s.iswc, u.currency
ORDER BY total_revenue DESC
LIMIT 10;


-- ─────────────────────────────────────────────────────────────
-- QUERY 2: How much do we owe each writer this period?
-- ─────────────────────────────────────────────────────────────
-- Purpose:  Payroll — the amount owed to each writer after
--           deductions, withholding tax, and FX conversion.
-- Starts:   FACT (royalty_calc) → DIM (agreement) → DIM (writer)
-- Note:     This is a snowflake chain — royalty_calc doesn't
--           store writer_id directly, so we hop through
--           agreement to reach the writer.

SELECT
    w.name          AS writer_name,
    w.country       AS writer_country,
    SUM(rc.gross_revenue)    AS total_gross,
    SUM(rc.deductions)       AS total_deductions,
    SUM(rc.withholding_tax)  AS total_tax,
    SUM(rc.net_payable)      AS total_owed,
    rc.payment_currency
FROM royalty_calc rc
JOIN agreement a ON a.id = rc.agreement_id
JOIN writer w    ON w.id = a.writer_id
WHERE rc.territory IS NOT NULL
GROUP BY w.name, w.country, rc.payment_currency
ORDER BY total_owed DESC;


-- ─────────────────────────────────────────────────────────────
-- QUERY 3: Revenue split by platform
-- ─────────────────────────────────────────────────────────────
-- Purpose:  Concentration risk — are we over-dependent on
--           a single platform like Spotify?
-- Starts:   FACT (usage_line) → DIMENSION (platform)
-- Note:     The OVER() window function calculates each
--           platform's share as a percentage of the total.

SELECT
    p.name           AS platform_name,
    p.type           AS platform_type,
    SUM(u.quantity)  AS total_plays,
    SUM(u.revenue)   AS total_revenue,
    ROUND(
        SUM(u.revenue) * 100.0
        / SUM(SUM(u.revenue)) OVER (),
        1
    )                AS revenue_pct
FROM usage_line u
JOIN platform p ON p.id = u.platform_id
WHERE u.period BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY p.name, p.type
ORDER BY total_revenue DESC;


-- ─────────────────────────────────────────────────────────────
-- QUERY 4: Fastest growing territories year-on-year
-- ─────────────────────────────────────────────────────────────
-- Purpose:  Identify emerging markets for sub-publishing deals.
-- Starts:   FACT (usage_line) — no join needed, territory
--           is stored directly on the fact table.
-- Note:     CASE WHEN splits revenue into year buckets.
--           NULLIF prevents division-by-zero errors.
--           HAVING filters out territories with no 2024 baseline.

SELECT
    territory,
    SUM(CASE WHEN period BETWEEN '2024-01-01' AND '2024-12-31'
             THEN revenue ELSE 0 END) AS revenue_2024,
    SUM(CASE WHEN period BETWEEN '2025-01-01' AND '2025-12-31'
             THEN revenue ELSE 0 END) AS revenue_2025,
    ROUND(
        (SUM(CASE WHEN period BETWEEN '2025-01-01' AND '2025-12-31'
                  THEN revenue ELSE 0 END)
       - SUM(CASE WHEN period BETWEEN '2024-01-01' AND '2024-12-31'
                  THEN revenue ELSE 0 END))
       * 100.0
       / NULLIF(SUM(CASE WHEN period BETWEEN '2024-01-01' AND '2024-12-31'
                         THEN revenue ELSE 0 END), 0),
        1
    ) AS growth_pct
FROM usage_line
GROUP BY territory
HAVING SUM(CASE WHEN period BETWEEN '2024-01-01' AND '2024-12-31'
                THEN revenue ELSE 0 END) > 0
ORDER BY growth_pct DESC;


-- ─────────────────────────────────────────────────────────────
-- QUERY 5: FX conversion and withholding tax leakage
-- ─────────────────────────────────────────────────────────────
-- Purpose:  How much revenue is lost between gross earnings
--           and net payment due to currency conversion,
--           withholding tax, and deductions?
-- Starts:   FACT (royalty_calc) — all data on one table.
-- Note:     "Leakage" = gross - net. A high percentage may
--           indicate opportunities to optimise FX timing
--           or renegotiate tax treaties.

SELECT
    rc.territory,
    rc.original_currency,
    rc.payment_currency,
    SUM(rc.gross_revenue)    AS total_gross,
    SUM(rc.withholding_tax)  AS total_tax_lost,
    SUM(rc.gross_revenue - rc.net_payable) AS total_leakage,
    ROUND(
        SUM(rc.gross_revenue - rc.net_payable) * 100.0
        / NULLIF(SUM(rc.gross_revenue), 0),
        1
    ) AS leakage_pct
FROM royalty_calc rc
GROUP BY rc.territory, rc.original_currency, rc.payment_currency
ORDER BY total_leakage DESC;
