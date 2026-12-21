# Interview Preparation Guide — BankCorp Credit Risk Dashboard

## 1. 60- to 90-Second Project Pitch

> "I built a five-page Power BI credit-risk and loan-portfolio dashboard for a fictional bank, **BankCorp**, starting from five related CSV files covering 15 branches, 6 products, 2,500 customers, 4,015 raw loans, and 21,566 payment records.
>
> In Power Query, I removed **15 exact duplicate loan rows**, preserved missing income and DTI values instead of zero-imputing, kept supplied `Total_Amount_Paid` where **2,031 payment rows** didn't reconcile to their components, fixed `Text.Proper` mangling branch acronyms like `HITEC` and `MI`, and parameterized the CSV folder path so the model refreshes cleanly anywhere.
>
> I modelled it as a star-schema-style **PBIP/TMDL** project with **6 active single-direction relationships**, separate date roles for disbursement and actual payment dates, zero auto-date bloat, and **44 DAX measures**. During my own QA audit, I caught and fixed real defects — including two borrower-grain DAX measures ignoring loan slicers because they lacked `TREATAS`, a payment chart bound to the wrong date dimension, a silent Top 10 filter hiding high-risk branches, and unsorted risk bands.
>
> The headline finding is that while strict defaults sit at **3.40%**, broader **At-Risk** loans reach **13.43%** and carry **16.03%** of outstanding principal — which drives practical early-DPD, exposure, and data-reconciliation recommendations rather than unsupported causal or ML claims."

---

## 2. High-Impact Technical & Business Q&A

| Interview Question | Strong, Concise Answer |
|---|---|
| **What was the biggest bug you caught in your own QA?** | `Average Credit Score` and `Average Customer Age` were plain `AVERAGE()` calls on `Dim_Customers`, ignoring loan slicers and averaging all 2,500 customers. Wrapping them in `TREATAS(VALUES(Fact_Loans[Customer_ID]), ...)` aligned them to the 1,981 active borrowers (`693.40 → 695.37`; `42.95 → 42.99`) and made branch/product slicing accurate (e.g., `BR001` score `701.46`). I also fixed Page 4's *Scheduled EMI vs Amount Paid* chart from `Dim_Date` to `Dim_Payment_Date`. |
| **Why keep two fact tables instead of joining them?** | Different grains: one loan can have many payment records. Flattening them and summing `Loan_Amount` multiplies loan amounts by payment count. |
| **Why did you remove only 15 rows?** | They were exact full-row duplicates across all 16 columns in `Fact_Loans`, leaving 4,000 unique `Loan_ID`s. Missing income/DTI rows and the 93 loans without repayments are valid business/coverage gaps — never deleted. |
| **Why not rebuild `Total_Amount_Paid` from components?** | 2,031 of 21,566 rows (`9.42%`) differ by `> 0.02` (all 1,238 `Prepayment`, all 584 `Partial`, and 209 `Late` rows). I kept the supplied total and flagged the reconciliation control gap rather than inventing an allocation rule. |
| **Strict Default vs Late vs At-Risk?** | Strict Default = `Default/NPA (90+ DPD)` + `Charged Off` (**136 / 3.40%**). Late = `1–90 DPD` (**401 / 10.03%**). At-Risk = both combined (**537 / 13.43%**), giving early-warning visibility without overstating formal NPAs. |
| **Late Loans vs Late Payments?** | Different denominators: `Late Loans` is **401 / 4,000 loans (10.03%)**; `Late Payments` is **1,072 / 21,566 payment records (4.97%)**. |
| **Why remove the Top 10 filter on Page 3's Branch Risk chart?** | Ranking by loan count hid smaller, high-risk branches — notably **Jaipur MI Road** (#2 At-Risk: `16.06%`) and **Indore Vijay Nagar** (#1 strict default: `5.00%`). Showing all 15 branches avoids survivorship bias. |
| **Why no currency symbol or default-prediction ML?** | No currency/scale metadata exists in the CSVs, and `Loan_Status` is a point-in-time snapshot without `Default_Date`. Adding ₹/$ or training an ML classifier would fabricate assumptions. |
| **Why use `.pbip` / TMDL + `DataFolderPath` parameter?** | Binary `.pbix` files can't be diffed in Git, and hardcoded local paths break on clone. PBIP/TMDL lets reviewers inspect DAX, M, and relationships directly, and one parameter makes refresh portable. |
| **Why use `Customer_ID` instead of `Full_Name`?** | `Dim_Customers` has only **594 distinct `Full_Name` values** across 2,500 rows. `Customer_ID` is the stable unique key. |
| **What would you build next with real bank data?** | Dated status history & `Default_Date` for roll-rate/vintage analysis, explicit currency metadata, reconciled payment allocation, approval outcomes, and full revenue/cost attribution before profitability or ML work. |

---

## 3. Numbers to Know Cold

- **Portfolio:** `4,000` loans · `7.32B` amount · `4.77B` OS principal · `1,981` borrowers / `2,500` master · `21,566` payment records · `978.95M` paid (`98.29%` of `996.02M` scheduled EMI).
- **Risk mix:** `86.58%` Performing (`3,463`) · `13.43%` At-Risk (`537`, `16.03%` OS principal) · `10.03%` Late (`401`) · `3.40%` Strict Default (`136`).
- **Top drivers:** Score `<650` (`23.87%`) vs `750+` (`3.81%`) · DTI `≥30%` (`16.04%`) vs `<30%` (`9.74%`).
- **Product leaders:** Home Loan value (`52.54%`) · Education default (`5.50%`) · Auto At-Risk (`14.74%`) · Personal At-Risk count (`147`).
- **Branch leaders:** Lucknow At-Risk (`18.48%`) · Jaipur At-Risk (`16.06%`) · Indore default (`5.00%`) · Delhi amount (`857.4M`).
- **QA spot-check (`BR001` Mumbai Nariman Point):** `398` loans · `744.3M` amount · `374` borrowers · `701.46` Avg CS · `31.98%` Avg DTI · `2,133` payment records · `100.5M` paid (`99.48%`).
