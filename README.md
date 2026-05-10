# Retail Profitability SQL Analysis

## Project Overview

This project analyzes retail order-line data using SQL Server to understand sales, profit, discounts, returns, shipping, geography, and time trends.

The main business question is:

**Why does Furniture have weak profitability despite strong sales?**

The analysis found that the main issue is the **Tables** sub-category. Tables generate meaningful sales, but they become loss-making when discounts reach around 20% and above. Returns and shipping mode do not explain the core profit problem.

## Tools Used

- SQL Server
- SQL Server Management Studio (SSMS)
- Power BI
- Excel / CSV
- Word / PDF reporting

## Dataset

The project uses two tables:

- `retail_orders`: order-line level sales data. One row represents one product inside a customer order.
- `calendar_table`: date dimension used for year, month, quarter, and time analysis.

## Key Analysis Areas

- Data quality checks
- Overall KPI analysis
- Category and sub-category performance
- Customer segment analysis
- Geography analysis
- Time trend analysis
- Discount impact analysis
- Returns analysis
- Shipping mode analysis
- Root cause investigation for Tables losses

## Key Insights

- Technology generated the highest sales and profit.
- Office Supplies sold the highest quantity and maintained a strong profit margin.
- Furniture generated high sales but had a very weak profit margin.
- Tables were the main loss-making sub-category.
- Tables were profitable with no discount, close to break-even around 20% discount, and strongly loss-making at higher discount levels.
- Returns and shipping mode did not explain the main profit issue.
- Some cities generated meaningful sales while still losing money, so geography should be evaluated by both sales and profit.

## Recommendations

- Review discount policy for Furniture, especially Tables.
- Avoid discounts above 20% for Tables unless there is a clear business reason.
- Monitor profit margin, not only sales.
- Investigate loss-making cities by product mix and discount level.
- Fix `ship_date` parsing before using delivery-duration KPIs in dashboards or future reports.

## Project Files

```text
Retail-Profitability-SQL-Analysis/
├── README.md
├── sql/
│   └── Retail_Project_Cleaned_Portfolio.sql
├── report/
│   ├── Retail_Profitability_Analysis_Final_Report.pdf
│   └── Retail_Profitability_Analysis_Final_Report.docx
├── data/
│   ├── retail_orders.csv
│   └── calendar_table.csv
├── dashboard/
│   └── README.md
└── screenshots/
    └── README.md
```

## Project Status

SQL analysis and final report are completed.

Power BI dashboard is currently in progress and will be added after final dashboard polishing.
