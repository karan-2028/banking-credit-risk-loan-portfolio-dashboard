// BankCorp Credit Risk & Loan Portfolio Performance Dashboard
// Extracted directly from powerbi/pbip/BankCorp.SemanticModel/definition/

// --- Parameter: DataFolderPath (expressions.tmdl) ---
// Set this parameter in Power BI Desktop (Home -> Transform data -> Edit parameters) to your local data\raw folder
DataFolderPath = "C:\path\to\data\raw" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]

// --- Query: Dim_Branches ---
let
    Source = Csv.Document(File.Contents(Text.TrimEnd(DataFolderPath, "\") & "\Dim_Branches.csv"),[Delimiter=",", Columns=9, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Branch_ID", type text}, {"Branch_Name", type text}, {"City", type text}, {"State", type text}, {"Region", type text}, {"Branch_Tier", type text}, {"Branch_Manager", type text}, {"Opening_Date", type date}, {"Annual_Disbursement_Target", Int64.Type}}),
    #"Trimmed Text" = Table.TransformColumns(#"Changed Type",{{"Branch_ID", Text.Trim, type text}, {"Branch_Name", Text.Trim, type text}, {"City", Text.Trim, type text}, {"State", Text.Trim, type text}, {"Region", Text.Trim, type text}, {"Branch_Tier", Text.Trim, type text}, {"Branch_Manager", Text.Trim, type text}}),
    #"Normalized Region" = Table.TransformColumns(#"Trimmed Text",{{"Region", Text.Proper, type text}}),
    #"Added Index" = Table.AddIndexColumn(#"Normalized Region", "Index", 0, 1, Int64.Type),
    #"Added Index1" = Table.AddIndexColumn(#"Added Index", "Index.1", 1, 1, Int64.Type)
in
    #"Added Index1"


// --- Query: Dim_Customers ---
let
    Source = Csv.Document(File.Contents(Text.TrimEnd(DataFolderPath, "\") & "\Dim_Customers.csv"),[Delimiter=",", Columns=12, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Customer_ID", type text}, {"Full_Name", type text}, {"Gender", type text}, {"Age", Int64.Type}, {"Employment_Type", type text}, {"Home_Ownership", type text}, {"Annual_Income", Int64.Type}, {"Credit_Score", Int64.Type}, {"DTI_Ratio_Pct", type number}, {"City", type text}, {"State", type text}, {"Customer_Since_Date", type date}}),
    #"Trimmed Text" = Table.TransformColumns(#"Changed Type",{{"Full_Name", Text.Trim, type text}, {"Gender", Text.Trim, type text}, {"Employment_Type", Text.Trim, type text}, {"Home_Ownership", Text.Trim, type text}, {"City", Text.Trim, type text}, {"State", Text.Trim, type text}}),
    #"Capitalized Each Word" = Table.TransformColumns(#"Trimmed Text",{{"Full_Name", Text.Proper, type text}, {"Gender", Text.Proper, type text}, {"Employment_Type", Text.Proper, type text}, {"Home_Ownership", Text.Proper, type text}, {"City", Text.Proper, type text}, {"State", Text.Proper, type text}})
in
    #"Capitalized Each Word"


// --- Query: Dim_LoanProducts ---
let
    Source = Csv.Document(File.Contents(Text.TrimEnd(DataFolderPath, "\") & "\Dim_LoanProducts.csv"),[Delimiter=",", Columns=9, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Product_ID", type text}, {"Product_Name", type text}, {"Collateral_Type", type text}, {"Base_Interest_Rate_Pct", type number}, {"Min_Tenure_Months", Int64.Type}, {"Max_Tenure_Months", Int64.Type}, {"Min_Loan_Amount", Int64.Type}, {"Max_Loan_Amount", Int64.Type}, {"LGD_Pct", type number}})
in
    #"Changed Type"


// --- Query: Fact_Loans ---
let
    Source = Csv.Document(File.Contents(Text.TrimEnd(DataFolderPath, "\") & "\Fact_Loans.csv"),[Delimiter=",", Columns=16, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Loan_ID", type text}, {"Customer_ID", type text}, {"Branch_ID", type text}, {"Product_ID", type text}, {"Application_Date", type date}, {"Disbursal_Date", type date}, {"Turnaround_Time_Days", Int64.Type}, {"Loan_Amount", Int64.Type}, {"Interest_Rate_Pct", type number}, {"Tenure_Months", Int64.Type}, {"Monthly_EMI", type number}, {"Processing_Fee", Int64.Type}, {"Loan_Purpose", type text}, {"Loan_Status", type text}, {"Days_Past_Due", Int64.Type}, {"Outstanding_Principal", type number}}),
    #"Removed Duplicates" = Table.Distinct(#"Changed Type")
in
    #"Removed Duplicates"


// --- Query: Fact_Repayments ---
let
    Source = Csv.Document(File.Contents(Text.TrimEnd(DataFolderPath, "\") & "\Fact_Repayments.csv"),[Delimiter=",", Columns=11, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Payment_ID", type text}, {"Loan_ID", type text}, {"EMI_Due_Date", type date}, {"Actual_Payment_Date", type date}, {"Scheduled_EMI", type number}, {"Principal_Paid", type number}, {"Interest_Paid", type number}, {"Late_Fee_Paid", Int64.Type}, {"Total_Amount_Paid", type number}, {"Payment_Mode", type text}, {"Repayment_Status", type text}}),
    #"Trimmed Text" = Table.TransformColumns(#"Changed Type",{{"Payment_ID", Text.Trim, type text}, {"Loan_ID", Text.Trim, type text}, {"Payment_Mode", Text.Trim, type text}, {"Repayment_Status", Text.Trim, type text}})
in
    #"Trimmed Text"


// --- Query: RefreshInfo ---
let
    RefreshTime = DateTime.FixedLocalNow(),

    Source =
        #table(
            type table [LastRefreshDateTime = datetime],
            {{RefreshTime}}
        )
in
    Source


