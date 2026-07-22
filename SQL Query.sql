--Sample 10 data and look through all columns
select top 10 
	*
from SFSales.dbo.Opportunity O 

where 1=1
and cast(O.close_date as date) between '1/1/2024' and '12/31/2025'

-- Identify Pipeline Stages and total Opportunities per Stage
select 
	O.Stage_Name, 
	count(O.id) as 'Total_per_stage'
	
from SFsales.dbo.Opportunity O

where 1=1
and cast(O.close_date as date) between '1/1/2024' and '12/31/2025'
group by O.Stage_Name


--	Identify Lead sources used by Business and total Opportunities per Lead Source
select 
	O.Lead_Source, 
	count(O.id) as 'Lead_Source_Total'
	
from SFsales.dbo.Opportunity O

where 1=1
and cast(O.close_date as date) between '1/1/2024' and '12/31/2025'
group by O.Lead_Source


--	Created additional field and sampled 10 data for Sales Cycle Length
select top 10
	O.Id,
	L.created_date,
	O.Close_date,
	datediff(day,L.created_date,O.Close_date) as 'Sales_Cycle_Length'
		
from SFsales.dbo.Opportunity O
join SFSales.dbo.Lead_ L on L.converted_opportunity_id = O.id

where 1=1
and cast(O.close_date as date) between '1/1/2024' and '12/31/2025'

-- As observed, deals were closed before being added onto tables

-- 	Top 5 longest-closing deals by Sales Cycle Length
select top 5
	O.Id,
	datediff(day,L.created_date,O.Close_date) as 'Sales_Cycle_Length'
		
from SFsales.dbo.Opportunity O
join SFSales.dbo.Lead_ L on L.converted_opportunity_id = O.id

where 1=1
and cast(O.close_date as date) between '1/1/2024' and '12/31/2025'
order by O.Sales_Cycle_Length desc;

-- Identify distinct titles and total of agents per title
select
	U.Title,
	count(U.id) as 'Total_Headcount'
	
from SFSales.dbo.user_ U
group by U.Title

-- Identify Industry Business Works in and total accounts per Industry
select
	A.industry,
	count(A.id) as 'Industry_Count'

from SFsales.dbo.account A
group by A.industry


-- Generate all opportunities from 2024-2025, excluding outdated deals

-- Generate and Save Datasets in order of Star Schema

-- FactOpp Table
select
	O.id,
	O.account_id,
	O.owner_id,
	O.amount,
	datediff(day,L.created_date,O.Close_date) as 'Sales_Cycle_Length'

from SFsales.dbo.Opportunity O
join SFsales.dbo.lead_ L on L.converted_opportunity_id = O.id

where 1=1
and datediff(day,L.created_date,O.Close_date) >= 0
and cast(O.Close_date as date) between '1/1/2024' and '12/31/2025'

-- FactOrd Table
-- For Generating Net Revenue
select
	O.id,
	sum(convert(float,I.line_total) * (1 - convert(float,I.discount_pct) / 100)) as 'Net Revenue'

from SFsales.dbo.order_ Ord
join SFsales.dbo.order_items I on Ord.id = I.order_id
join SFsales.dbo.opportunity O on Ord.Opportunity_id = O.id
join SFsales.dbo.Lead_ L on L.converted_opportunity_id = O.id

where 1=1
and datediff(day,L.created_date,O.Close_date) >= 0
and cast(O.Close_date as date) between '1/1/2024' and '12/31/2025'
group by O.id

-- DimOpp Table
select
	O.id,
	O.Close_Date,
	O.Lead_Source,
	O.Stage_name

from SFsales.dbo.opportunity O
join SFsales.dbo.lead_ L on O.id = L.converted_opportunity_id

where 1=1
and datediff(day,L.created_date,O.Close_date) >= 0
and cast(O.Close_date as date) between '1/1/2024' and '12/31/2025'

-- DimUser Table
select
	U.id,
	U.name,
	U.title
	
from SFsales.dbo.user_ U

-- DimAcc Table
select
	A.id,
	A.name,
	A.industry,
	CASE
		WHEN A.employee_Count <= 1500 then 'Small'
		WHEN A.employee_Count <= 2000 then 'Medium'
		WHEN A.employee_Count > 2000 then 'Large'
	END AS 'Enterprise_Size'
	
from SFsales.dbo.account A