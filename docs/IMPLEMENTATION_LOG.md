# Implementation & Audit Log (Owner-Verified in Power BI Desktop)

> **Status:** All model, Power Query, PBIR visual, icon, and documentation updates applied, validated with **0 structural errors**, and confirmed working by the project owner in Power BI Desktop (21 December 2026).  
> **Release action remaining:** Export a fresh `.pbix` copy from `powerbi/pbip/BankCorp.pbip` (overwriting `powerbi/Banking_Credit_Risk_Loan_Portfolio_Dashboard.pbix`, which still carries the pre-fix 20 Dec 2026 timestamp) and save 6 PNG exports into `assets/screenshots/` before pushing to GitHub.

## 1. Summary of Scope

- **Active single source of truth:** `powerbi/pbip/BankCorp.pbip` (`BankCorp.SemanticModel` + `BankCorp.Report`), backed by `powerbi/Banking_Credit_Risk_Loan_Portfolio_Dashboard.pbix`.
- **Pre-fix backups (gitignored):**
  - `_reference/pbix_backup_original/Banking Credit Risk & Loan Portfolio Performance Dashboard.pbix`
  - `_reference/pbip_backup_before_fixes/` (full 277-file PBIP snapshot)
  - `_reference/Banking_Credit_Risk_Loan_Portfolio_Project_Report_DRAFT.pdf`
- **Source CSVs copied locally (gitignored):** All 5 CSVs copied from `BankCorp_Credit_Risk_Dataset` into `data/raw/` with SHA-256 verification (pure ASCII, no BOM).
- **Business logic preserved:** Zero source rows altered; `Performing`, `At-Risk`, `Late`, and `Strict Default` definitions remain intact. Only `Average Credit Score` and `Average Customer Age` changed numerically — fixing a genuine filter-context bug so they match their documented borrower-grain definition.

## 2. Semantic Model (TMDL) Changes

| Area | File(s) | Before | After | Reason / Impact |
|---|---|---|---|---|
| **M Path Parameterization** | `expressions.tmdl` + 5 table M partitions | Hardcoded local path (`C:\Users\<user>\OneDrive\...\BankCorp_Credit_Risk_Dataset\*.csv`) | Single `DataFolderPath` parameter pointing to `data\raw` via `Text.TrimEnd(DataFolderPath, "\") & "\*.csv"` | Portable refresh for reviewers/interviewers (change once in Transform data → Edit parameters). |
| **Auto Date/Time Removal** | `model.tmdl`, `relationships.tmdl`, 5 tables, deleted 6 `.tmdl` files | `__PBI_TimeIntelligenceEnabled = 1`; `DateTableTemplate_*` + 5 `LocalDateTable_*` + 5 variation relationships | `__PBI_TimeIntelligenceEnabled = 0`; only the **6 business relationships** remain | Eliminates hidden bloat; model already has `Dim_Date` and `Dim_Payment_Date`. |
| **Borrower-Grain Filter Fix** | `Dim_Customers.tmdl` | `Average Credit Score` = `AVERAGE(Dim_Customers[Credit_Score])` (**693.40**); `Average Customer Age` = `AVERAGE(Dim_Customers[Age])` (**42.95**) — ignored all loan slicers | Wrapped with `TREATAS(VALUES(Fact_Loans[Customer_ID]), Dim_Customers[Customer_ID])` (**695.37** and **42.99**) | Matches `Average Annual Income` & `Average DTI Ratio` pattern; now respects Branch, Product & Date slicers. |
| **At-Risk Loans DAX Cleanup** | `Fact_Loans.tmdl` | `FILTER(Fact_Loans, NOT(Loan_Status IN {"Current","Fully Paid"}))` | Explicit predicate `Loan_Status IN {"Late (1-30 DPD)","Late (31-60 DPD)","Late (61-90 DPD)","Default / NPA (90+ DPD)","Charged Off"}` | Identical count (**537**); avoids full-table iterator and prevents any future unknown status from being miscounted as At-Risk. |
| **Default Summarization Fix** | `Dim_Customers.tmdl`, `Fact_Loans.tmdl`, `Dim_Branches.tmdl` | `summarizeBy: sum` on `Age`, `Annual_Income`, `Credit_Score`, `DTI_Ratio_Pct`, `Interest_Rate_Pct`, `Tenure_Months`, `Days_Past_Due`, `Turnaround_Time_Days`, `Index`, `Index.1` | `summarizeBy: none` on all listed columns (`Index` & `Index.1` also hidden) | Prevents accidental summing of non-additive attributes in future visuals. |
| **Safe Single-Customer Measures** | `Dim_Customers.tmdl` | Page 5 cards used `Sum(Age)`, `Sum(Annual_Income)`, `Sum(Credit_Score)` | Added 3 `SELECTEDVALUE` measures matching `Selected Customer DTI` | Returns exact single-customer value (`CUST10004`: Age 51, Income 350,000, Score 532), or Blank instead of bogus sums if cleared. |
| **Explicit Branch Count Measure** | `Dim_Branches.tmdl` | Page 3 card used implicit `Count` of `Branch_ID` | Added `Total Branches = DISTINCTCOUNT(Dim_Branches[Branch_ID])` | Explicit, reusable DAX measure (`15`). |
| **Natural Risk-Band Sorting** | `Dim_Customers.tmdl` | No `sortByColumn` on `Age Group`, `Credit Score Band`, `Income Band`, `DTI Band` | Added 4 hidden integer sort columns (`* Sort`) + `sortByColumn` wiring (`Unknown / Missing` = `99`) | Enables true ascending band order on Page 2 visuals and slicers. |
| **Date Dimension Consistency** | `Dim_Payment_Date.tmdl` | `Month Name` unsorted; `Year-Month` formatted `"MMMM, yyyy"` (`January, 2024`) | Added `sortByColumn: 'Month Number'`; `Year-Month` formatted `"MMM yyyy"` (`Jan 2024`) | Matches `Dim_Date` formatting and sorting across Page 4 charts. |
| **Branch Acronym Fix & Trim** | `Dim_Branches.tmdl` | `Text.Proper` applied to `Branch_Name`, `State`, `Branch_Manager`, `Region` with no `Text.Trim` | `Text.Trim` on all 7 text columns; `Text.Proper` applied **only to `Region`** (`north`→`North`, `east`→`East`) | Preserves `HITEC`, `MI`, `MG`, `SG` acronyms in branch names (`Hyderabad HITEC City`, `Jaipur MI Road`, `Kochi MG Road`, `Ahmedabad SG Highway`). |
| **Dead Power Query Step Removed** | `Fact_Repayments.tmdl` | No-op `Table.RenameColumns(..., {{"Total_Amount_Paid","Total_Amount_Paid"}})` | Removed dead step | Cleaner M script. |
| **Number Formatting Cleanup** | `Dim_Customers`, `Fact_Loans`, `Fact_Repayments`, `Dim_LoanProducts` | `Average DTI Ratio` = `0%` (`32%`); many monetary/average measures used `isGeneralNumber` or `0` | `Average DTI Ratio` = `0.00%` (`31.86%`); counts = `#,0`; amounts/averages = `#,0.00` (currency-neutral) | Restores precision and readable thousands separators with zero currency symbols. |

## 3. Renamed Fields & Values Log (All References Synced)

| Table | Old Name / Value | New Name / Value | Report Visuals / Files Synced |
|---|---|---|---|
| `Fact_Loans` | Column `o` | Column `Loan Status Dot` | Page 2 table `0cc05b05` + `cultures/en-GB.tmdl` |
| `Fact_Repayments` | Column `0` | Column `Repayment Status Dot` | Page 2 table `3b3363df` + `cultures/en-GB.tmdl` |
| `Fact_Repayments` | Column `payment mode colour` | Column `Payment Mode Color` | `cultures/en-GB.tmdl` (unused in visuals) |
| `Fact_Loans` | `Loan Performance Group` value `"Good / Performing"` | `"Performing"` | Page 1 donut `17dedb8d` (`dataPoint` selector) & card `bd742a63` (filter) |
| `Fact_Loans` | `Loan Performance Group` value `"Bad / At-Risk"` | `"At-Risk"` | Page 1 donut `17dedb8d` (`dataPoint` selector) & card `dc237f3b` (filter) |

*All 40 original measure names were intentionally preserved unchanged so no external references break.*

## 4. Report Layer (PBIR) & Asset Changes

### Global
- **`pages.json`:** Default `activePageName` set to **`Executive Overview`** (`9a737ca0f876c7f469b6`) instead of Page 4 / Page 5.
- **Sidebar standardization (Pages 1–5):** Page 1 sidebar normalized to `241 px` (matching Pages 2–5); nav buttons aligned (`x=8, w=226`); `Reset Filters` aligned (`x=21, y=836, w=200, h=50`); `Last Refresh Display` aligned (`x=32, y=920`).
- **Nav label consistency:** `'Loan & Repayment Trends'` → `'Loan & Payment Trends'` on all 5 pages.
- **Page 2 broken nav link fixed:** Active `Credit Risk & Repayment` button (`092cf751`) `navigationSection` updated from `""` → `'1f31846c482ace935a20'`.
- **Consistent SVG icon set & neutral avatar:** Created 18 currency-neutral KPI SVGs + 1 neutral customer SVG avatar in `assets/icons/` (zero `$`/`₹`/`€`/`£` glyphs). Removed **21 unused/mismatched/bloated/duplicate** resources from `RegisteredResources/`, saving **1,345,659 bytes (~1.35 MB)** — led by replacing the **1.18 MB** male PNG avatar with a **~300-byte** neutral SVG and removing the duplicate `credit_score_gauge` PNG and teal `$` teardrop icon.

### Page-by-Page Fixes
- **Page 1 — Executive Overview:**
  - Even 6-card KPI grid (`x=264..1904`, 0 overlaps) with new neutral SVGs + concise grain subtitles (`Customer master (2,500)`, `NPA + Charged Off / Loans`, `Known borrowers (excl. 49)`).
  - Converted `Loan Amount by Product` (`10b1a7cf`) from 6-slice donut → horizontal `clusteredBarChart` (teal `#0E9AA7`, data labels in millions, `Total Loans` tooltip).
  - Renamed cards `'Good Loans'` / `'Bad Loans'` → `'Performing Loans'` / `'At-Risk Loans'`, donut `'Good vs At-Risk Loans'` → `'Performing vs At-Risk Loans'` with subtitle defining At-Risk.
  - Slicer titles clarified: `'Date Range'` → `'Disbursal Date'`, `'Customer Segment'` → `'Income Band'`.
  - Subtitle added to `Monthly Loan Disbursement Trend` noting Disbursal Date cohort (not default events).
- **Page 2 — Credit Risk & Repayment:**
  - Even 6-card KPI grid (eliminates 6–11 px overlaps) + replaced all 5 mismatched copy-pasted icons (including the `$` teardrop on `Default Rate`).
  - Fixed all 4 ordered risk-band charts (`Age Group`, `Credit Score Band`, `Income Band`, `DTI Band`) from `Default Rate Descending` → **natural Ascending band order** (backed by `* Sort` columns).
  - Added denominator tooltips (`Total Loans`, `Defaulted Loans`, `At-Risk Loans`) to all 5 risk charts (including `Loan Product`).
  - Clarified grain header: `Loan Status (4,000 Loans) | Repayment Status (21,566 Records)`.
  - Synced renamed dot columns (`Loan Status Dot`, `Repayment Status Dot`).
- **Page 3 — Branch Performance:**
  - Even 6-card KPI grid; `Total Branches` card bound to explicit `Dim_Branches[Total Branches]` measure; replaced green people icon on `Total Loans`.
  - **Removed silent Top 10 filter** on `Default Rate vs At-Risk Rate by Branch` (`926e9e35`) → now displays **all 15 branches**, sorted by `At-Risk Loan Rate` Descending (exposing Jaipur MI Road at 16.06% and Indore Vijay Nagar at 5.00% strict default).
  - **Removed redundant `TopN=15` filter and static `Index.1` (`#`) column** from Branch Summary Table (`fd0b21c7`), **added `Total Outstanding Principal` (`Outstanding Principal`)**, and sorted by `Total Loan Amount` Descending.
  - Clarified slicer title `'Date Range'` → `'Disbursal Date'`.
- **Page 4 — Loan & Payment Trends:**
  - Inspected both payment charts separately:
    - `d3579ebd` (`Monthly Payment Trend (Actual Payment Date)`): **Already bound to `Dim_Payment_Date[Year-Month]`** — preserved (subtitle added for clarity).
    - `942d2605` (`Scheduled EMI vs Amount Paid | Actual Payment Date`): **Confirmed incorrect** (`Dim_Date[Year-Month]`) — **fixed to `Dim_Payment_Date[Year-Month]`**.
  - Zero ambiguous/inactive date relationships added.
  - Even 6-card KPI grid + replaced mismatched copy-pasted icons (bank building on `Payment Records`, red warning triangle on `Scheduled EMI`, red `%` circle on `Amount Paid`).
  - Added cross-grain subtitle note on `Monthly Loan Disbursement Trend` stating that the `Disbursal Date` slicer also filters linked payments via loan cohort.
- **Page 5 — Customer Explorer:**
  - Even 6-card KPI grid (**eliminates 25.9 px overlap** on `Total Amount Paid` / `On-Time Payment Rate`) + cohesive neutral SVGs.
  - Replaced 1.18 MB male avatar with neutral SVG avatar (`Fit` scaling); deduplicated `credit_score_gauge`.
  - Replaced `Sum(Age)`, `Sum(Annual_Income)`, `Sum(Credit_Score)` with safe `SELECTEDVALUE` measures (`Selected Customer Age`, `Selected Customer Annual Income`, `Selected Customer Credit Score`).
  - Clarified Loan Portfolio table header `'Interest Rate'` → `'Interest Rate (%)'`.

## 5. Before-and-After Measure Verification (Unfiltered & `BR001`)

Computed independently from `data/raw/*.csv` (after removing 15 exact full-row duplicates in `Fact_Loans`):

- **Changed values (bug fix):**
  - `Average Credit Score`: **693.40** (2,500 master) → **695.37** (1,981 borrowers); `BR001` = **701.46** (previously ignored filter!)
  - `Average Customer Age`: **42.95** (2,500 master) → **42.99** (1,981 borrowers); `BR001` = **42.90** (previously ignored filter!)
- **Display-only precision fix:**
  - `Average DTI Ratio`: `31.86%` value unchanged; format updated `0%` (`32%`) → `0.00%` (`31.86%`); `BR001` = **31.98%**
- **Refactored with identical output:**
  - `At-Risk Loans`: `537` before → `537` after (`13.43%`)
- **All 15 branches & totals verified:** `4,000` loans, `7,324,230,000` loan amount, `4,770,992,716.10` outstanding principal (`At-Risk` = `765,006,001.10` = **16.03%**, correcting the draft PDF's `16.04%` typo!), `1,981` borrowers (`2,500` master), `21,566` payment records, `996,015,381.14` scheduled EMI, `978,949,159.25` amount paid (`98.29%`).

See [`KPI_DICTIONARY.md`](KPI_DICTIONARY.md) for all 44 measures and [`DATA_MODEL.md`](DATA_MODEL.md) for full schema details.

## 6. Automated Pre-Desktop Structural Checks (0 Errors)

- `212 / 212` JSON files parse cleanly.
- Longest Windows path in `powerbi/pbip/`: **239 chars** (< 256 limit).
- All visual field references resolve to real TMDL columns/measures.
- All `RegisteredResources` exist and are registered in `report.json` (`38` active items).
- `6` active business relationships confirmed; `0` auto-date tables remain.
- `0` hardcoded CSV paths, `0` stale column/label references, `0` empty nav links, `0` currency symbols (JSON & SVG), `0` out-of-bounds visuals, `0` KPI card overlaps.

## 7. Required Power BI Desktop Verification Checklist

Open `powerbi/pbip/BankCorp.pbip` in Power BI Desktop and confirm each item before marking the project complete:

- [x] Owner confirmed `BankCorp.pbip` updates look correct in Power BI Desktop (21 December 2026).
- [ ] **Final release packaging:** Save updated `.pbix` from `powerbi/pbip/BankCorp.pbip` over `powerbi/Banking_Credit_Risk_Loan_Portfolio_Dashboard.pbix` and export 6 PNG screenshots (5 pages + Model view) into `assets/screenshots/`.
