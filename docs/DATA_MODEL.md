# Data Model & Technical Architecture

> **Source of truth:** `powerbi/pbip/BankCorp.SemanticModel/definition/` (Power Query M extracted verbatim in [`powerbi/power_query/queries.m`](../powerbi/power_query/queries.m)).  
> **Pending verification:** Structural checks passed (0 errors); live refresh and visual verification in Power BI Desktop are still required before marking complete.

## 1. Star-Schema-Style Relational Model

- **8 visible tables** (auto date/time disabled — **0** hidden `LocalDateTable_*` / `DateTableTemplate_*` tables).
- **6 active, single-direction, one-to-many (`1:*`) relationships** (no bidirectional or ambiguous date relationships):

| One-Side (`1`) | Many-Side (`*`) | Purpose / Role |
|---|---|---|
| `Dim_Branches[Branch_ID]` | `Fact_Loans[Branch_ID]` | Branch, city, state, region, tier |
| `Dim_Customers[Customer_ID]` | `Fact_Loans[Customer_ID]` | Borrower attributes & risk bands (stable key; `Full_Name` repeats) |
| `Dim_LoanProducts[Product_ID]` | `Fact_Loans[Product_ID]` | Product name, collateral, rate/tenure/amount bounds |
| `Fact_Loans[Loan_ID]` | `Fact_Repayments[Loan_ID]` | Links each unique loan (`4,000`) to its payment records (`21,566`) |
| `Dim_Date[Date]` | `Fact_Loans[Disbursal_Date]` | Active disbursement date role (`2024-01-01` to `2026-12-31`) |
| `Dim_Payment_Date[Date]` | `Fact_Repayments[Actual_Payment_Date]` | Active actual payment date role (`2024-01-01` to `2026-12-31`) |

*Disconnected metadata table:* `RefreshInfo` (single-row refresh timestamp).  
*Unlinked date columns:* `Fact_Loans[Application_Date]`, `Dim_Branches[Opening_Date]`, `Dim_Customers[Customer_Since_Date]`, `Fact_Repayments[EMI_Due_Date]` (kept unlinked to avoid ambiguous date filtering).

### Grain Discipline
- **Loan grain (`Fact_Loans`):** 1 row per unique `Loan_ID` (**4,000** rows after removing 15 exact duplicates). Never aggregate loan amounts across a 1:* expansion to `Fact_Repayments`.
- **Borrower grain (`Dim_Customers`):** 1 row per `Customer_ID` (**2,500** master records; **1,981** linked borrowers; **519** without loans). Borrower averages use `TREATAS(VALUES(Fact_Loans[Customer_ID]), Dim_Customers[Customer_ID])`.
- **Payment-record grain (`Fact_Repayments`):** 1 row per `Payment_ID` (**21,566** rows; **3,907** loans have repayments; **93** loans have none).

## 2. Table Inventory (57 Source Columns + Derived Fields)

| Table | Role | Raw Rows | Model Rows | Source Cols | Added Derived / Helper Columns |
|---|---|---:|---:|---:|---|
| `Dim_Branches` | Dimension | 15 | 15 | 9 | `Index` *(hidden)*, `Index.1` *(hidden)* |
| `Dim_LoanProducts` | Dimension | 6 | 6 | 9 | — |
| `Dim_Customers` | Dimension | 2,500 | 2,500 | 12 | `Age Group`, `Credit Score Band`, `Income Band`, `DTI Band` + 4 hidden `* Sort` integer keys |
| `Fact_Loans` | Fact | 4,015 | 4,000 | 16 | `Loan Performance Group` (`Performing` / `At-Risk`), `Loan Status Dot` *(renamed from `o`)* |
| `Fact_Repayments` | Fact | 21,566 | 21,566 | 11 | `Repayment Status Dot` *(renamed from `0`)*, `Payment Mode Color` *(renamed from `payment mode colour`)*, `Repayment Status Color` |
| `Dim_Date` | Calculated date dim | — | 1,096 | — | `Date`, `Year`, `Month Number`, `Month Name`, `Year-Month` (`MMM yyyy`), `Year-Month Sort` |
| `Dim_Payment_Date` | Calculated date dim | — | 1,096 | — | `Date`, `Year`, `Month Number`, `Month Name` *(sorted)*, `Year-Month` (`MMM yyyy`), `Year-Month Sort` |
| `RefreshInfo` | Metadata | — | 1 | — | `LastRefreshDateTime` |

## 3. Power Query (M) Cleaning & Portability

- **Parameterization:** All 5 CSV queries read from the shared `DataFolderPath` parameter (`expressions.tmdl`) using `Text.TrimEnd(DataFolderPath, "\") & "\*.csv"`.
- **Source encoding:** Pure ASCII, no BOM across all 5 CSV files.
- **Deduplication (`Fact_Loans`):** `Table.Distinct(#"Changed Type")` removes **15 exact full-row duplicates** (4,015 → 4,000 rows; 4,000 unique `Loan_ID`s).
- **Whitespace & casing normalization:**
  - `Dim_Branches`: `Text.Trim` on all 7 text columns; `Text.Proper` applied **only to `Region`** (standardizing `north` → `North`, `east` → `East`) while preserving branch acronyms (`HITEC`, `MI`, `MG`, `SG`).
  - `Dim_Customers`: `Text.Trim` + `Text.Proper` on text columns (fixing `salaried ` → `Salaried`).
  - `Fact_Repayments`: `Text.Trim` on `Payment_ID`, `Loan_ID`, `Payment_Mode`, `Repayment_Status`; removed dead no-op `RenameColumns` step.
- **Null preservation:** `Annual_Income` (`60` master / `49` borrower nulls) and `DTI_Ratio_Pct` (`50` master / `41` borrower nulls) are **never** zero-imputed.

## 4. Verified Source Date Spans & Data-Quality Caveats

| Check | Verified Value (from `data/raw/*.csv`) | Reporting Treatment |
|---|---|---|
| Application dates | `2024-01-01` to `2026-09-14` | Not proof of approval (no approval-decision field) |
| Disbursal dates | `2024-01-02` to `2026-09-23` | Active `Dim_Date` role; Sep 2026 is a partial month |
| EMI due dates | `2024-02-01` to `2026-09-30` | Unlinked to avoid ambiguous date filtering |
| Actual payment dates | `2024-02-02` to `2026-11-06` | Active `Dim_Payment_Date` role; Oct–Nov 2026 incomplete |
| Orphan foreign keys | `0` in `Fact_Loans`, `0` in `Fact_Repayments` | Clean referential integrity |
| Loans without repayments | `93` (out of `4,000`; `3,907` linked) | Retained; missing rows ≠ non-payment |
| Repayment component mismatches (`> 0.02`) | `2,031` / `21,566` (`9.42%`) | Retained source `Total_Amount_Paid`; never reconstructed |
| Same-day `Prepayment` records | `1,238` / `1,238` (`Actual_Payment_Date = EMI_Due_Date`) | Not described as earlier calendar payments |
| Currency metadata | None supplied | All monetary figures remain neutral source units |
| Synthetic provenance | Fictional bank demo data | Never presented as real operating results; `data/raw/` gitignored |

## 5. Natural Band Sort Keys (`Dim_Customers`)

| Band Column | Sort Order (`1..N`, `99` = Unknown) |
|---|---|
| `Age Group` | `1`: 20-29 · `2`: 30-39 · `3`: 40-49 · `4`: 50-59 · `5`: 60-69 · `98`: Outside defined bands · `99`: Unknown / Missing |
| `Credit Score Band` | `1`: Below 600 · `2`: 600-649 · `3`: 650-699 · `4`: 700-749 · `5`: 750-799 · `6`: 800+ · `99`: Unknown / Missing |
| `Income Band` | `1`: Below 450,000 · `2`: 450,000-649,999 · `3`: 650,000-999,999 · `4`: 1,000,000-1,499,999 · `5`: 1,500,000+ · `99`: Unknown / Missing |
| `DTI Band` | `1`: Below 20% · `2`: 20%-<30% · `3`: 30%-<40% · `4`: 40%-<50% · `5`: 50%+ · `99`: Unknown / Missing |
