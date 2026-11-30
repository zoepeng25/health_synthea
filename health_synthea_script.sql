WITH target_year AS (
    SELECT EXTRACT(YEAR FROM start)::INT AS yr
    FROM encounters
    GROUP BY 1
    HAVING COUNT(*) > 500
    ORDER BY 1 DESC
    LIMIT 1
),
patient_annual_spend AS (
    SELECT 
        p."Id" AS patient_id,
        COALESCE(SUM(e.total_claim_cost), 0) AS annual_claim_cost,
        COUNT(e.id) AS total_encounters
    FROM patients p
    JOIN encounters e ON p."Id" = e.patient
    JOIN target_year ty ON EXTRACT(YEAR FROM e.start)::INT = ty.yr
    GROUP BY p."Id"
),
ranked_claimants AS (
    SELECT 
        patient_id,
        annual_claim_cost,
        total_encounters,
        PERCENT_RANK() OVER (ORDER BY annual_claim_cost DESC) AS spend_percentile_rank,
        GREATEST(0, annual_claim_cost - 25000) AS stoploss_recovery_25k,
        GREATEST(0, annual_claim_cost - 50000) AS stoploss_recovery_50k
    FROM patient_annual_spend
),
tiered_summary AS (
    SELECT 
        CASE 
            WHEN spend_percentile_rank <= 0.01 THEN '1. Top 1% (Catastrophic)'
            WHEN spend_percentile_rank <= 0.05 THEN '2. Top 2% - 5% (High Cost)'
            ELSE '3. Bottom 95% (Standard)'
        END AS risk_tier,
        COUNT(patient_id) AS member_count,
        SUM(annual_claim_cost) AS total_tier_spend,
        SUM(stoploss_recovery_25k) AS total_recovery_25k,
        SUM(stoploss_recovery_50k) AS total_recovery_50k
    FROM ranked_claimants
    GROUP BY 1
)
SELECT 
    risk_tier,
    member_count,
    ROUND(total_tier_spend, 2) AS total_spend,
    ROUND(total_tier_spend * 100.0 / SUM(total_tier_spend) OVER (), 1) AS pct_of_total_spend,
    ROUND(total_tier_spend / member_count, 2) AS avg_cost_per_member,
    ROUND(total_recovery_25k, 2) AS stoploss_reimbursed_25k,
    ROUND(total_recovery_50k, 2) AS stoploss_reimbursed_50k
FROM tiered_summary
ORDER BY risk_tier;

WITH target_year AS (
    SELECT EXTRACT(YEAR FROM start)::INT AS yr
    FROM encounters
    GROUP BY 1
    HAVING COUNT(*) > 500
    ORDER BY 1 DESC
    LIMIT 1
),
member_utilization AS (
    SELECT 
        e.patient AS patient_id,
        MAX(CASE WHEN LOWER(e.encounterclass) = 'wellness' THEN 1 ELSE 0 END) AS had_wellness_visit,
        SUM(CASE WHEN LOWER(e.encounterclass) = 'emergency' THEN 1 ELSE 0 END) AS er_visits,
        SUM(CASE WHEN LOWER(e.encounterclass) = 'inpatient' THEN 1 ELSE 0 END) AS inpatient_admits,
        SUM(e.total_claim_cost) AS total_annual_cost,
        SUM(CASE WHEN LOWER(e.encounterclass) = 'emergency' THEN e.total_claim_cost ELSE 0 END) AS er_cost
    FROM encounters e
    JOIN target_year ty ON EXTRACT(YEAR FROM e.start)::INT = ty.yr
    GROUP BY e.patient
)
SELECT 
    CASE 
        WHEN had_wellness_visit = 1 THEN 'Preventive Cohort (1+ Wellness Visit)'
        ELSE 'Non-Preventive Cohort (0 Wellness Visits)'
    END AS cohort,
    COUNT(patient_id) AS total_members,
    SUM(er_visits) AS total_er_visits,
    ROUND(SUM(er_visits) * 1000.0 / COUNT(patient_id), 1) AS er_visits_per_1000,
    ROUND(SUM(inpatient_admits) * 1000.0 / COUNT(patient_id), 1) AS inpatient_admits_per_1000,
    ROUND(AVG(er_cost), 2) AS avg_er_spend_per_member,
    ROUND(AVG(total_annual_cost), 2) AS avg_total_spend_per_member
FROM member_utilization
GROUP BY 1
ORDER BY 1 DESC;