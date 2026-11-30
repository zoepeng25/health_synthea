# health_synthea
# Health Actuarial Risk & Utilization Analysis (PostgreSQL)

## Project Overview
An end-to-end SQL analysis evaluating **high-cost claimant tail risk**, **specific stop-loss attachment points**, and **preventive care utilization ROI** across a synthetic commercial health plan population. Built in **PostgreSQL** and **DBeaver** using MITRE's [Synthea](https://mitre.org) 1K synthetic electronic health record dataset (977 active members; 61,459 medical encounters).

## Business Objectives
1. **Catastrophic Claimant & Stop-Loss Modeling (Self-Funded Employer Focus):** Quantify Pareto spend concentration across risk tiers and model employer risk-retention trade-offs at **$25,000** and **$50,000** specific stop-loss deductibles.
2. **Preventive Care vs. Acute Utilization (Integrated Care Focus):** Evaluate whether members completing annual preventive `wellness` visits exhibit lower Emergency Room (ER) and inpatient admission rates per 1,000 members compared to non-preventive cohorts.

---

## Key Actuarial Findings

### 1. High-Cost Claimant Concentration & Stop-Loss Sensitivity
Across **$15.86M** in total annual medical claims (977 active members):

| Risk Tier | Member Count | Total Spend | % of Total Spend | Avg Cost / Member | Stop-Loss Reimbursed ($25K) | Stop-Loss Reimbursed ($50K) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Top 1% (Catastrophic)** | 10 | $3,457,457 | 21.8% | $345,746 | $3,207,457 | $2,957,457 |
| **Top 2%–5% (High Cost)** | 39 | $6,000,761 | 37.8% | $153,866 | $5,025,761 | $4,050,761 |
| **Bottom 95% (Standard)** | 928 | $6,405,028 | 40.4% | $6,902 | $1,620,981 | $564,687 |
| **Total Plan** | **977** | **$15,863,247** | **100.0%** | **$16,237** | **$9,854,199** | **$7,572,905** |

* **Severe Tail Risk:** The **top 5% of claimants (49 members)** generated **59.6% ($9.46M)** of total plan spend, with the top 1% averaging nearly **50x** the per-member cost of the bottom 95%.
* **Attachment Point Trade-Off:** Lowering the specific stop-loss deductible from **$50,000 to $25,000** shifts **$2.28M** in catastrophic claim liability from the self-funded employer to the stop-loss carrier (increasing reimbursement coverage from **47.7%** to **62.1%** of total claims).

### 2. Preventive Wellness Visits vs. Acute Utilization

| Cohort | Total Members | Total ER Visits | ER Visits / 1,000 | Inpatient Admits / 1,000 | Avg ER Spend / Member | Avg Total Spend / Member |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Preventive (1+ Wellness Visit)** | 782 | 104 | 133.0 | 108.7 | $682.67 | $13,914.08 |
| **Non-Preventive (0 Wellness Visits)** | 195 | 27 | 138.5 | 87.2 | $660.41 | $25,550.96 |

#### Age-Band Stratification (Follow-Up Deep Dive)
When looking at the overall population results above, the difference in ER utilization between the preventive and non-preventive cohorts was much smaller than expected (**133.0 vs. 138.5 visits per 1,000**—only a ~4% difference), while inpatient admissions were actually slightly higher for the preventive group (**108.7 vs. 87.2**). To see whether age mix was masking a bigger gap within specific life stages, I stratified the cohorts by age band:

| Age Band | Cohort | Members | ER Visits / 1,000 | Inpatient Admits / 1,000 | Avg Total Spend |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **Pediatric (0–17)** | Preventive (1+ Wellness) | 196 | 86.7 | 15.3 | $12,286.19 |
| **Pediatric (0–17)** | Non-Preventive (0 Wellness) | 15 | 200.0 | 0.0 | $22,350.57 |
| **Young Adult (18–44)** | Preventive (1+ Wellness) | 220 | 131.8 | 63.6 | $16,188.67 |
| **Young Adult (18–44)** | Non-Preventive (0 Wellness) | 120 | 133.3 | 25.0 | $28,181.28 |
| **Older Adult (45–64)** | Preventive (1+ Wellness) | 224 | 107.1 | 174.1 | $9,455.58 |
| **Older Adult (45–64)** | Non-Preventive (0 Wellness) | 43 | 116.3 | 279.1 | $8,577.28 |
| **Senior (65+)** | Preventive (1+ Wellness) | 142 | 239.4 | 204.2 | $19,670.14 |
| **Senior (65+)** | Non-Preventive (0 Wellness) | 17 | 176.5 | 117.6 | $52,741.37 |

* **Working-Age Adults Confirm the Small ER Gap:** Within the largest adult age brackets (`18–44` and `45–64`), ER utilization remained nearly identical regardless of wellness visits (**131.8 vs. 133.3** for ages 18–44; **107.1 vs. 116.3** for ages 45–64), confirming that preventive visits alone did not substantially lower ER frequency in this population.
* **Inpatient Savings in Middle Age & Credibility Limits:** Breaking out age bands revealed that for older working adults (`45–64`), preventive care coincided with **37.6% lower inpatient admissions** (**174.1 vs. 279.1 per 1,000**). Meanwhile, the sharp swings in the non-preventive Pediatric (`n=15`) and Senior (`n=17`) groups highlight small-sample credibility limitations where just a few high-cost claimants heavily skew averages.
---

## Repository Structure
* `health_synthea_script.sql` — PostgreSQL queries utilizing CTEs, window functions (`PERCENT_RANK`, `OVER`), conditional aggregation, and cohort flagging.
* `stoploss_results.csv` — Aggregated risk-tier spend and stop-loss reimbursement output table.
* `preventative_results.csv` — Cohort utilization metrics per 1,000 members.
