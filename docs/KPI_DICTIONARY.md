# KPI & Measure Dictionary

> **Source of truth:** `powerbi/pbip/BankCorp.SemanticModel/definition/tables/*.tmdl` (extracted verbatim in [`powerbi/dax/measures.dax`](../powerbi/dax/measures.dax)).  
> **Validation baseline:** Independently calculated from `data/raw/*.csv` after removing 15 exact duplicate rows from `Fact_Loans`; owner-verified in Power BI Desktop (21 December 2026).  
> **Monetary units:** Neutral source units (no currency metadata exists in source CSVs; no currency symbol is applied).

Total model measures: **44** = **40 original measures** (36 core KPIs + 4 UI/helper measures) + **4 added hygiene/UI measures** (`Total Branches`, `Selected Customer Age`, `Selected Customer Annual Income`, `Selected Customer Credit Score`).

---

## 1. Original Core Portfolio & Loan Measures (`Fact_Loans` — 19 KPIs + 1 UI Helper)

| # | Measure | Grain | Format | Unfiltered Baseline | `BR001` Baseline | Definition / Notes |
|---:|---|---|---|---:|---:|---|
| 1 | `Total Loan Amount` | Loan | `#,0` | 7,324,230,000 | 744,275,000 | `SUM(Fact_Loans[Loan_Amount])` |
| 2 | `Total Loans` | Loan | `#,0` | 4,000 | 398 | `DISTINCTCOUNT(Fact_Loans[Loan_ID])` |
| 3 | `Average Loan Amount` | Loan | `#,0.00` | 1,831,057.50 | 1,870,037.69 | `AVERAGE(Fact_Loans[Loan_Amount])` |
| 4 | `Defaulted Loans` | Loan | `#,0` | 136 | 13 | Strict default: `Default / NPA (90+ DPD)` + `Charged Off` |
| 5 | `Default Rate` | Loan | `0.00%` | 3.40% | 3.27% | `[Defaulted Loans] / [Total Loans]` |
| 6 | `At-Risk Loans` | Loan | `#,0` | 537 | 45 | Refactored to explicit 5-status `IN` predicate (Late 1-90 DPD + NPA + Charged Off); identical output (`537`) |
| 7 | `Good/Performing Loans` | Loan | `#,0` | 3,463 | 353 | `Current` + `Fully Paid` |
| 8 | `Good / Performing Loan Rate` | Loan | `0.00%` | 86.58% | 88.69% | `[Good/Performing Loans] / [Total Loans]` |
| 9 | `At-Risk Loan Rate` | Loan | `0.00%` | 13.43% | 11.31% | `[At-Risk Loans] / [Total Loans]` |
| 10 | `Late Loans` | Loan | `#,0` | 401 | 32 | `Late (1-30 DPD)` + `Late (31-60 DPD)` + `Late (61-90 DPD)` |
| 11 | `Late Loan Rate` | Loan | `0.00%` | 10.03% | 8.04% | `[Late Loans] / [Total Loans]` |
| 12 | `Current Loans` | Loan | `#,0` | 2,837 | — | `Loan_Status = "Current"` |
| 13 | `Fully Paid Loans` | Loan | `#,0` | 626 | — | `Loan_Status = "Fully Paid"` |
| 14 | `Customers with Loans` | Borrower | `#,0` | 1,981 | 374 | `DISTINCTCOUNT(Fact_Loans[Customer_ID])` |
| 15 | `Average Interest Rate` | Loan | `0.00%` | 10.83% | — | `AVERAGE(Interest_Rate_Pct) / 100` (source stores percentage points) |
| 16 | `Average Loan Tenure (Months)` | Loan | `#,0.00` | 62.43 | — | `AVERAGE(Fact_Loans[Tenure_Months])` |
| 17 | `Total Outstanding Principal` | Loan | `#,0.00` | 4,770,992,716.10 | 486,028,638.49 | `SUM(Fact_Loans[Outstanding_Principal])`; **now surfaced on Page 3 table** |
| 18 | `Total Processing Fees` | Loan | `#,0` | 72,362,125 | — | `SUM(Fact_Loans[Processing_Fee])` |
| 19 | `Average Turnaround Days` | Loan | `#,0.00` | 4.16 | — | `AVERAGE(Fact_Loans[Turnaround_Time_Days])` |
| 20 | `Loan Status Color` *(UI helper)* | Loan | Text (hex) | — | — | `SWITCH` returning status dot color on Page 2 |

> **Exposure check (reference note):** At-Risk loans hold `765,006,001.10` in outstanding principal = **16.03%** (`16.0345%`) of `4,770,992,716.10` total outstanding principal (corrects the draft PDF's `16.04%` rounding typo).

---

## 2. Customer & Borrower Measures (`Dim_Customers` — 5 Original KPIs + 1 Original UI + 3 New UI)

| # | Measure | Grain | Format | Before (Original TMDL) | After (Fixed TMDL) | `BR001` Baseline | Notes |
|---:|---|---|---|---:|---:|---:|---|
| 21 | `Total Customers` | Customer master | `#,0` | 2,500 | 2,500 | 2,500 *(ignores loan filters)* | Full `Dim_Customers` count (`519` have no linked loan) |
| 22 | `Average Annual Income` | Borrower (known) | `#,0.00` | 763,925.47 | 763,925.47 | 768,745.90 | `TREATAS` to selected borrowers; excludes 49 missing |
| 23 | `Average DTI Ratio` | Borrower (known) | `0.00%` | 31.86% *(shown `32%`)* | **31.86%** | 31.98% | `TREATAS` + `/100`; format improved `0%` → `0.00%`; excludes 41 missing |
| 24 | `Average Credit Score` | Borrower | `#,0.00` | **693.40** *(2,500 master; ignored slicers!)* | **695.37** *(1,981 borrowers)* | **701.46** | **Bug fix:** wrapped with `TREATAS(VALUES(Fact_Loans[Customer_ID]), ...)` |
| 25 | `Average Customer Age` | Borrower | `#,0.00` | **42.95** *(2,500 master; ignored slicers!)* | **42.99** *(1,981 borrowers)* | **42.90** | **Bug fix:** wrapped with `TREATAS(VALUES(Fact_Loans[Customer_ID]), ...)` |
| 26 | `Selected Customer DTI` *(UI helper)* | Single customer | Text (`0.00%`) | `62.16%` (`CUST10004`) | `62.16%` | — | Returns Blank if >1 customer selected |
| 27 | `Selected Customer Age` *(NEW UI)* | Single customer | `0` | *(was `Sum(Age)`)* | `51` (`CUST10004`) | — | Replaces unsafe `Sum` on Page 5 |
| 28 | `Selected Customer Annual Income` *(NEW UI)* | Single customer | `#,0.00` | *(was `Sum(Annual_Income)`)* | `350,000.00` (`CUST10004`) | — | Replaces unsafe `Sum` on Page 5 |
| 29 | `Selected Customer Credit Score` *(NEW UI)* | Single customer | `0` | *(was `Sum(Credit_Score)`)* | `532` (`CUST10004`) | — | Replaces unsafe `Sum` on Page 5 |

---

## 3. Repayment Measures (`Fact_Repayments` — 12 Original KPIs + 1 Original UI Helper)

| # | Measure | Grain | Format | Unfiltered Baseline | `BR001` Baseline | Definition / Notes |
|---:|---|---|---|---:|---:|---|
| 30 | `Total Payment Records` | Payment record | `#,0` | 21,566 | 2,133 | `DISTINCTCOUNT(Fact_Repayments[Payment_ID])` |
| 31 | `Total Scheduled EMI` | Payment record | `#,0.00` | 996,015,381.14 | 101,035,915.42 | `SUM(Fact_Repayments[Scheduled_EMI])` |
| 32 | `Total Amount Paid` | Payment record | `#,0.00` | 978,949,159.25 | 100,508,213.08 | Source `Total_Amount_Paid` retained as supplied (not rebuilt from components) |
| 33 | `Paid-to-Scheduled Ratio` | Payment record | `0.00%` | 98.29% | 99.48% | `[Total Amount Paid] / [Total Scheduled EMI]` (arithmetic ratio, not certified collection efficiency) |
| 34 | `On-Time Payments` | Payment record | `#,0` | 18,402 | 1,817 | `Repayment_Status = "On-Time"` |
| 35 | `On-Time Payment Rate` | Payment record | `0.00%` | 85.33% | 85.19% | `[On-Time Payments] / [Total Payment Records]` |
| 36 | `Late Payments` | Payment record | `#,0` | 1,072 | — | `Repayment_Status = "Late"` (not equivalent to `Late Loans`!) |
| 37 | `Late Payment Rate` | Payment record | `0.00%` | 4.97% | — | `[Late Payments] / [Total Payment Records]` |
| 38 | `Partial Payments` | Payment record | `#,0` | 584 | — | `Repayment_Status = "Partial"` |
| 39 | `Missed/Bounced Payments` | Payment record | `#,0` | 270 | — | `Repayment_Status = "Missed / Bounced"` |
| 40 | `Prepayment Status Records` | Payment record | `#,0` | 1,238 | — | `Repayment_Status = "Prepayment"` (all 1,238 share `Actual_Payment_Date = EMI_Due_Date`) |
| 41 | `Total Late Fees Paid` | Payment record | `#,0` | 796,000 | — | `SUM(Fact_Repayments[Late_Fee_Paid])` |
| 42 | `Repayment Status Badge` *(UI helper)* | Payment record | Data URI SVG | — | — | Unused SVG pill badge measure retained cleanly |

---

## 4. Branch & Metadata Measures (`Dim_Branches` & `RefreshInfo` — 2 Measures)

| # | Measure | Grain | Format | Unfiltered Baseline | Definition / Notes |
|---:|---|---|---|---:|---|
| 43 | `Total Branches` *(NEW)* | Branch | `#,0` | 15 | `DISTINCTCOUNT(Dim_Branches[Branch_ID])` — replaces implicit Count on Page 3 |
| 44 | `Last Refresh Display` *(Original UI)* | Metadata | Text | Refresh timestamp | Formatted `dd MMM yyyy hh:mm AM/PM` from `RefreshInfo[LastRefreshDateTime]` |

---

## 5. Key Rate Denominator Rules

- **Loan-level rates** (`Default Rate`, `At-Risk Loan Rate`, `Late Loan Rate`, `Good / Performing Loan Rate`) always use **`Total Loans` (`4,000` unfiltered)** as denominator.
- **Payment-record rates** (`On-Time Payment Rate`, `Late Payment Rate`) always use **`Total Payment Records` (`21,566` unfiltered)** as denominator.
- **Never confuse `Late Loans` (401 / 4,000 = 10.03%) with `Late Payments` (1,072 / 21,566 = 4.97%).**
- *Note:* 19 of the 36 core KPIs are surfaced directly in visuals; the remaining 17 exist in the semantic model for ad-hoc exploration and complete reconciliation coverage.
