# Business Insights & Recommendations

> **Data disclosure:** Fictional bank (**BankCorp**) using synthetic demonstration data. All monetary amounts are in **neutral source units** (no currency symbol). Findings are **descriptive and diagnostic** — not causal claims, profitability estimates, or default predictions.

## Executive Snapshot

| Indicator | Verified Value | Context |
|---|---:|---|
| Unique loans | **4,000** | After removing 15 exact full-row duplicates |
| Total loan amount | **7,324,230,000** | Average **1,831,057.50** per loan |
| Outstanding principal | **4,770,992,716.10** | At-Risk holds **765,006,001.10 (16.03%)** |
| Active borrowers / master | **1,981 / 2,500** | 519 customer-master records unlinked |
| Performing loans | **3,463 (86.58%)** | Current (2,837) + Fully Paid (626) |
| Late loans (1–90 DPD) | **401 (10.03%)** | 1–30 (204), 31–60 (136), 61–90 (61) |
| Strict defaults / charge-offs | **136 (3.40%)** | Default/NPA (100) + Charged Off (36) |
| **At-Risk loans (total)** | **537 (13.43%)** | Late + strict defaults (**nearly 4× NPA count**) |
| Payment records | **21,566** | 3,907 linked loans; 93 unlinked (Sep 2026) |
| Scheduled EMI / amount paid | **996.02M / 978.95M** | Paid-to-Scheduled ratio: **98.29%** (arithmetic) |

---

## Core Findings

1. **Early delinquency dwarfs formal defaults:** Monitoring only strict defaults (`3.40%`) misses **401 Late loans (`10.03%`)**. Combined At-Risk loans (`13.43%`) hold **16.03%** of outstanding principal (~1.425M avg balance vs ~1.157M Performing, **+23.15%**).
2. **Credit score shows the strongest separation:** Below 650 carries **23.87% At-Risk** (`248 / 1,039`) vs **3.81%** for 750+ (`35 / 919`). Strict default drops from **8.92%** (`<600`) to **0.59%** (`800+`). Note `800+` At-Risk (`4.73%`) is slightly above `750–799` (`3.27%`) on a smaller base (`n = 338`).
3. **DTI ≥30% carries higher observed delinquency:** Known DTI `<30%` is **9.74% At-Risk** (`160 / 1,642`) vs **16.04%** at `≥30%` (`365 / 2,276`). The `30%–<40%` band holds the most At-Risk loans (`246`) and defaults (`70`). Missing DTI (`82` loans / `41` borrowers) stays visible as `Unknown / Missing`.
4. **Income and age are weak stand-alone signals:** Known income bands sit between **12.82% and 14.98%** (non-monotonic). Age `40–49` peaks at **16.05%** (`148 / 922`) vs `12.17%–12.89%` elsewhere — neither justifies single-factor credit rules.
5. **Products differ by lens:** **Home Loan** dominates value concentration (**52.54%**, `3.85B` on `855` loans), **Education Loan** has the highest strict default rate (**5.50%**, `16 / 291`), **Auto Loan** has the highest At-Risk rate (**14.74%**, `124 / 841`), and **Personal Loan** has the largest At-Risk count (**147**).
6. **Branch rates need count + exposure context (all 15 shown):** **Lucknow Hazratganj** leads At-Risk rate (**18.48%**, `39 / 211`), **Jaipur MI Road** is #2 (**16.06%**, `31 / 193`), **Indore Vijay Nagar** leads strict default rate (**5.00%**, `8 / 160`, `14.38%` At-Risk), and **Hyderabad HITEC City** is close behind (**4.98%**, `16 / 321`). **Delhi Connaught Place** holds the largest book (**857.4M**, `468` loans, `58` At-Risk at `12.39%`). Branch sizes vary 3× (`153–468`), reflecting portfolio mix rather than manager performance.
7. **Repayment exceptions & channels:** **1,926 payment records (`8.93%`)** are exceptions (`1,072` Late, `584` Partial, `270` Missed/Bounced). Channel exception rates cluster tightly (**NACH 8.80%**, **UPI 9.10%**, **Net Banking 9.06%**, **Cheque/Cash 9.04%**) — no meaningful channel winner.
8. **Like-for-like time trends (partial months excluded):**
   - **Disbursements (Jan–Aug YoY, `Dim_Date`):** 2025 → 2026 loans **+10.87%** (`994 → 1,102`), amount **+21.42%** (`1.71B → 2.08B`).
   - **Payments (Feb–Sep YoY, `Dim_Payment_Date`):** 2025 → 2026 records **+17.14%** (`5,783 → 6,774`), paid amount **+20.00%** (`257.8M → 309.3M`), ratio `98.21% → 98.38%`.

---

## Prioritized Monitoring & Control Actions

1. **Wave 1 — Visibility & Exposure:** Tiered DPD queues (`1–30` reminders vs `31–90` escalation); prioritize high-balance At-Risk accounts (`16.03%` OS principal share).
2. **Wave 2 — Data Trust & Controls:** Add source ETL checks for the **2,031 component mismatches (`9.42%`)**; run separate exception queues by payment status; close metadata gaps (currency, dated status history, repayment link reasons for the **93 Sep-2026 loans**, prepayment semantics).
3. **Wave 3 — Mix-Adjusted Diagnostics:** Combine credit score + DTI + product + repayment history in cohort reviews; monitor Home Loan concentration separately from product risk rates; adjust branch reviews for size and product mix.

## Key Guardrails

- No causal or predictive ML claims (`Loan_Status` is a snapshot without `Default_Date`).
- No approval-rate, profitability, or IFRS 9 ECL claims (required outcome/cost/governance fields are absent).
- Full 15-page beginner-friendly report (with screenshots of all 5 dashboard pages + model view): [`reports/BankCorp_Credit_Risk_Loan_Portfolio_Project_Report.pdf`](../reports/BankCorp_Credit_Risk_Loan_Portfolio_Project_Report.pdf).
