-- create database working_capital_analysis
-- use working_capital_analysis
/* 
- =========================================================================================================
 Working Capital and Cash Analysis Indian Consumer Durable Companies (FY23 to FY26)

BUSINESS PROBLEM:
A company can report profit and still have its cash stuck with customers or in inventory. 
This analysis identifies where cash is blocked and which companies show the highest working capital risk.
============================================================================================================
*/

--============================================================================================================
-- Q1. Which company had the longest Cash Conversion Cycle in FY26?
select Company,
	   CCC,
	   Debtor_Days, 
	   Inventory_Days, 
	   Creditor_Days
from financial_data 
where FY = 'FY26'
order by CCC desc

/*
Finding: 
Symphony had the longest CCC in FY26 (162 days), mainly due to high inventory days (193).
Crompton had a negative CCC (-26).
*/

--============================================================================================================

-- Q2. How did each company's Cash Conversion Cycle change from the previous year?
select Company,
	   FY,
	   CCC as current_CCC,
	   CCC-lag(CCC) over(partition by Company order by Fy) as CCC_Change
from financial_data

/*
Finding: 
Symphony's CCC rose by 81 days in FY26, the sharpest  deterioration, followed by Blue Star (+25).
Crompton and V-Guard reduced their CCC every year from FY24 to FY26.
*/

--============================================================================================================

-- Q3. How many working capital weaknesses does each company have compared with the FY26 average
select Company, 
	   Debtor_Days, 
	   Inventory_Days, 
	   Creditor_Days,
	   case when Debtor_Days > (select avg(Debtor_Days) from financial_data where FY = 'FY26')
         then 1 else 0 end + 
	   case when Inventory_Days > (select avg(Inventory_Days) from financial_data where FY = 'FY26')
         then 1 else 0 end +
	   case when Creditor_Days < (select avg(Creditor_Days) from financial_data where FY = 'FY26')
         then 1 else 0 end
    as Risk_Count

from financial_data
where FY = 'FY26'
order by Risk_Count desc

/*
Finding: 
Symphony was weaker than the FY26 average on all three measures. 
Voltas was weaker on two, and Havells on two, although its inventory days were only marginally above average.
*/
--============================================================================================================

-- Q4. In which years did a company's operating cash flow fall short of its net profit, or did it report a loss?
select Company, 
	   FY, 
	   Net_Profit, 
	   Operating_Cash_Flow , 
	   case when Net_Profit < 0 then 'Loss' else 'Cash Below Profit' end as Status
from financial_data
where Net_Profit<0  or Operating_Cash_Flow<Net_Profit
order by Company, FY

/*
Finding: 
Blue Star had operating cash flow below net profit in three of four years, and Voltas in FY25 and FY26 (negative cash
flow in FY25). Crompton reported a loss in FY26 despite positive cash flow. Symphony had both a loss and negative cash flow.
*/

--============================================================================================================


-- Q5. What percentage of each company's receivables is more than 6 months past due, year by year?
select Company,
	   FY,
	  round((sum(case when Age_bucket in('6 months-1 year', '1-2 years', '2-3 years', 'More than 3 years')
		   then Amount_Cr else 0 end)*100) /sum(Amount_Cr),2) as Overdue_Pct
from ageing_data 
where Type = 'Receivable'
group by Company,FY
order by Company, FY

/*
Finding: 
Voltas had the highest share of receivables more than 6 months past due in all four years (32% to 40%). Blue Star
improved every year, from 21% to 13%. V-Guard stayed stable at around 5% to 6%.
*/

--============================================================================================================

-- Q6. What share of FY26 receivables is disputed or credit impaired?
select Company,
	   round((sum(case when category like 'Disputed%' or category like '%impaired' then Amount_cr else 0 end)*100)
	   /sum(Amount_cr),2) as Risky_Pct
from ageing_data
where FY = 'FY26' and Type = 'Receivable'
group by Company
order by Risky_Pct desc

/*
Finding: 
About 20.61% of Voltas FY26 receivables were disputed or credit impaired, far higher than the other five companies (all
below 5%). Symphony had the lowest share at 1.8%.
*/

--============================================================================================================

-- Q7. How much is overdue to MSME suppliers, by company and year?
select Company,
	   Fy,
	   round(sum(case when Age_Bucket not in ('Not due','Unbilled') then Amount_Cr else 0 end),2)
		 as MSME_Overdue_Cr
from ageing_data
where Type = 'Payable' and Category like '%MSME'
group by Company,FY
order by Company,FY

/*
Finding: 
Voltas had the highest overdue MSME payables in all four years, rising from 157.86 Cr (FY23) to 492.77 Cr (FY26), which is
about two thirds of its FY26 MSME dues. Crompton also rose sharply in FY26 (127.22 Cr). Havells had none in FY25 and FY26.
*/

--============================================================================================================

-- Q8. How many risk signals does each company show in FY26?
select Company,
       round(CCC, 1) as CCC,
       Overdue_6M_Pct,
       case when CCC > (select avg(CCC) from financial_data where FY = 'FY26') then 1 else 0 end
     + case when Net_Profit < 0 OR Operating_Cash_Flow < Net_Profit then 1 else 0 end
     + case when Overdue_6M_Pct > (select avg(Overdue_6M_Pct) from financial_data where FY = 'FY26') then 1 else 0 end
       as Risk_Signals

from financial_data
where FY = 'FY26'
order by Risk_Signals desc

/*
Finding: 
Voltas, Symphony and Havells showed two of three risk signals in FY26. Voltas: weak cash conversion and old receivables.
Symphony: long CCC and a loss. Havells: cash flow below profit and a CCC only marginally above average, so it is a borderline case.
*/
--============================================================================================================