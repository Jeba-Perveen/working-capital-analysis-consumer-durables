# Working Capital Analysis: Indian Consumer Durables (FY23–FY26)

## Business Problem
A company can report profit and still have its cash stuck with customers or in inventory. This project finds where cash is blocked and which companies show the most working capital risk.

## Project Structure
```
working-capital-analysis/
├── data/
│   ├── financial_data.csv
│   └── ageing_data.csv
├── sql/
│   └── working_capital_analysis.sql
├── dashboard/
│   ├── working_capital_analysis.pbix
│   ├── 1_overview.png
│   ├── 2_cash_receivables.png
│   └── 3_risk_suppliers.png
└── README.md
```

## Data
- **Companies:** Havells, Voltas, Blue Star, Crompton, V-Guard, Symphony
- **Source:** Consolidated annual reports (₹ crore)
- **Tables:** financial data (24 rows), receivable and payable ageing (528 rows)

## Tools
- **Excel:** data preparation
- **SQL Server:** 8 business questions
- **Power BI:** data model, DAX measures and a 3-page dashboard

## Process
1. Built the dataset from annual reports.
2. Calculated debtor, inventory and creditor days, and CCC.
3. Analysed the data with SQL.
4. Built a star schema and dashboard in Power BI.

## Key Metrics
- **CCC:** Debtor Days + Inventory Days − Creditor Days
- **Cash Conversion %:** Operating cash flow ÷ Net profit (not shown for loss years)
- **Overdue 6M %:** Receivables more than 6 months past due ÷ Total receivables

## Key Findings (FY26)
- **Voltas:** 34.4% of receivables were over 6 months overdue, 20.6% were disputed or credit impaired, and overdue MSME payables reached ₹492.8 Cr.
- **Symphony:** longest CCC (162 days), driven by 193 inventory days, with negative operating cash flow.
- **Low CCC can mislead:** Voltas had a CCC of only 19 days, supported by 172 creditor days.

## Recommendations
- **Voltas:** follow up old receivables and clear MSME dues.
- **Symphony:** review stock planning.
- **Blue Star:** investigate why cash conversion was only 29%.

## Limitations
- Ratios use year-end balances, not averages.
- COGS includes material cost only.
- Voltas and Blue Star also run project businesses, so comparisons are not fully like-for-like.


## Dashboard
![Overview](dashboard/1_overview.png)
![Cash and Receivables](dashboard/2_cash_receivables.png)
![Risk and Suppliers](dashboard/3_risk_suppliers.png)

## Author
### Jeba Perveen
