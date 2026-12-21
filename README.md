# Banking Credit Risk & Loan Portfolio Performance Dashboard

![Platform](https://img.shields.io/badge/Power%20BI-PBIP%20%7C%20TMDL%20%7C%20PBIR-F2C811?logo=powerbi&logoColor=000)
![Analytics](https://img.shields.io/badge/Analytics-Descriptive%20%26%20Diagnostic-0E9AA7)
![Data](https://img.shields.io/badge/Data-Synthetic%20Demo-64748B)

An end-to-end **Power BI portfolio case study** analysing the fictional **BankCorp** loan portfolio across **15 branches** and **6 loan products** — built with modern source-controlled **PBIP / TMDL / PBIR**, parameterized Power Query (M), grain-safe DAX, full technical QA, and a **15-page beginner-friendly business analytics report** featuring screenshots of every dashboard page.

> **Important Disclosure:** BankCorp is fictional and the dataset is treated as **synthetic demonstration data** (reported as AI-generated; provenance and public redistribution rights have not been independently verified). All monetary values are in **neutral source units** with no currency symbol. Findings are descriptive and diagnostic — not real-bank results, causal claims, or default predictions.

---

## Executive Snapshot

| Metric | Verified Baseline | Meaning |
|---|---:|---|
| **Unique Loans** | `4,000` | Cleaned `Loan_ID` count after removing **15 exact duplicate rows** |
| **Total Loan Amount** | `7,324,230,000` | Average `1,831,057.50` per loan (neutral source units) |
| **Outstanding Principal** | `4,770,992,716.10` | At-Risk holds `765,006,001.10` (**`16.03%`** vs `13.43%` count share) |
| **Borrowers / Customer Master** | `1,981 / 2,500` | `519` customer-master records have no linked loan |
| **Performing Loans** | `3,463 (86.58%)` | `Current` (`2,837`) + `Fully Paid` (`626`) |
| **At-Risk Loans** | `537 (13.43%)` | Early Late 1–90 DPD (`401`) + Strict Default (`136`) |
| **Strict Default Rate** | `136 (3.40%)` | `Default / NPA (90+ DPD)` (`100`) + `Charged Off` (`36`) |
| **Payment Records** | `21,566` | Paid `978,949,159.25` vs Scheduled EMI `996,015,381.14` (`98.29%`) |

### Key Analytical Takeaways
- **Early-warning gap:** Monitoring strict defaults alone (`3.40%`) misses **401 Late loans (`10.03%`)**; At-Risk loans carry **+23.15% higher average outstanding principal** than Performing loans.
- **Strongest risk separation:** Credit score `<650` (**23.87%** At-Risk) vs `750+` (**3.81%**); known DTI `≥30%` (**16.04%**) vs `<30%` (**9.74%**). Income and age are weak stand-alone signals.
- **Different product leaders:** Home Loan leads value (**52.54%**), Education leads strict default (**5.50%**), Auto leads At-Risk rate (**14.74%**), and Personal leads At-Risk count (**147**).
- **All 15 branches visible:** Removing a silent Top 10 filter surfaces **Jaipur MI Road** (**16.06%** At-Risk) and **Indore Vijay Nagar** (**5.00%** strict default) alongside **Lucknow Hazratganj** (**18.48%** At-Risk) and **Delhi Connaught Place** (`857.4M` loan amount).

---

## Dashboard Screenshots & Page Guide

### 1. Executive Overview *(default landing page)*
6 KPI cards with clear grain subtitles, Performing vs At-Risk split, horizontal Product bar chart, and Monthly Disbursement Trend.

![Executive Overview](assets/screenshots/01_executive_overview.png)

### 2. Credit Risk & Repayment
Naturally sorted Credit Score, DTI, Income, Age & Product risk charts with denominator tooltips (`Total Loans`, `Defaulted`, `At-Risk`), plus separated Loan Status (`4,000`) and Repayment Status (`21,566`) views.

![Credit Risk & Repayment](assets/screenshots/02_credit_risk_repayment.png)

### 3. Branch Performance
All 15 branches on both the risk chart and summary table (including **Outstanding Principal**), Top-10 quick-scan volume bars, and explicit `Total Branches` measure.

![Branch Performance](assets/screenshots/03_branch_performance.png)

### 4. Loan & Payment Trends
Role-playing dates separating `Disbursal_Date` (`Dim_Date`) and `Actual_Payment_Date` (`Dim_Payment_Date`) with clear cross-grain notes and payment-mode mix.

![Loan & Payment Trends](assets/screenshots/04_loan_payment_trends.png)

### 5. Customer Explorer
Single-select `Customer_ID` drill-down (example shown: `CUST10004 — Deepak Gupta`; 4 loans across Current, Fully Paid, and Late statuses; names repeat across 2,500 rows with only 594 distinct names), neutral avatar, and safe `SELECTEDVALUE` profile cards.

![Customer Explorer](assets/screenshots/05_customer_explorer.png)

### Data Model (Star-Schema-Style Design)
8 clean visible tables connected by 6 active single-direction `1:*` relationships, two separate date roles, and zero hidden auto-date bloat.

![Data Model View](assets/screenshots/06_data_model.png)

---

## Engineering Rigor: What Was Audited & Fixed

Full before-and-after details live in [`docs/IMPLEMENTATION_LOG.md`](docs/IMPLEMENTATION_LOG.md):
- **Fixed DAX filter-context bugs:** Added `TREATAS` to `Average Credit Score` (`693.40 → 695.37`) and `Average Customer Age` (`42.95 → 42.99`) so both reflect selected borrowers rather than ignoring loan slicers.
- **Fixed Page 4 date axis:** Rebound *Scheduled EMI vs Amount Paid | Actual Payment Date* from `Dim_Date` (disbursement month) to `Dim_Payment_Date`.
- **Fixed Page 3 hidden risk:** Removed silent Top 10 filter and added `Total Outstanding Principal` across all 15 branches.
- **Portable Power Query:** Replaced 5 hardcoded paths with a single `DataFolderPath` parameter; preserved `HITEC` / `MI` / `MG` / `SG` branch acronyms; removed dead M rename step.
- **Model & asset hygiene:** Disabled Auto Date/Time (removed 6 hidden auto-date tables), added natural sort keys for all 4 risk bands, replaced unsafe Page 5 `Sum` cards with `SELECTEDVALUE`, built 18 currency-neutral SVGs + ~300-byte neutral avatar (**1.35 MB saved**), and corrected the draft `16.04%` rounding typo to **`16.03%`**.

---

## Documentation & Deliverables

| Deliverable | Link |
|---|---|
| **Project Report (15-page beginner-friendly PDF)** | [`reports/BankCorp_Credit_Risk_Loan_Portfolio_Project_Report.pdf`](reports/BankCorp_Credit_Risk_Loan_Portfolio_Project_Report.pdf) |
| **Business Insights & Recommendations** | [`docs/BUSINESS_INSIGHTS.md`](docs/BUSINESS_INSIGHTS.md) |
| **KPI & Measure Dictionary (44 measures)** | [`docs/KPI_DICTIONARY.md`](docs/KPI_DICTIONARY.md) |
| **Data Model & Cleaning Architecture** | [`docs/DATA_MODEL.md`](docs/DATA_MODEL.md) |
| **Implementation & QA Audit Log** | [`docs/IMPLEMENTATION_LOG.md`](docs/IMPLEMENTATION_LOG.md) |
| **Interview Pitch & Q&A Guide** | [`docs/INTERVIEW_GUIDE.md`](docs/INTERVIEW_GUIDE.md) |
| **Power BI Source (PBIP / TMDL / PBIR)** | [`powerbi/pbip/BankCorp.pbip`](powerbi/pbip/BankCorp.pbip) |
| **Extracted DAX & Power Query (M)** | [`powerbi/dax/measures.dax`](powerbi/dax/measures.dax) · [`powerbi/power_query/queries.m`](powerbi/power_query/queries.m) |
| **Data Governance Note** | [`data/README.md`](data/README.md) |

---

## How to Open & Refresh Locally

1. Clone this repository.
2. Place the five BankCorp CSV files (`Dim_Branches.csv`, `Dim_LoanProducts.csv`, `Dim_Customers.csv`, `Fact_Loans.csv`, `Fact_Repayments.csv`) in `data/raw/` *(excluded from Git tracking until redistribution rights are confirmed)*.
3. Open [`powerbi/pbip/BankCorp.pbip`](powerbi/pbip/BankCorp.pbip) in Power BI Desktop.
4. Go to **Home → Transform data → Edit parameters**, point **`DataFolderPath`** to your local `data/raw` folder, and click **Refresh**.

---

## License

Released under the [MIT License](LICENSE) for original project code, documentation, custom SVG icons, and report content. Raw synthetic CSV files in `data/raw/` are excluded from Git tracking until redistribution rights are confirmed.
