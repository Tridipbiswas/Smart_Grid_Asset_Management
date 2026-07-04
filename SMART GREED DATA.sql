DROP TABLE IF EXISTS smart_greed;

CREATE TABLE smart_greed(
Asset_ID	TEXT,
Asset_Type	VARCHAR(100),
Installation_Year	INT,
Manufacturer	VARCHAR(100),
Capacity_kVA	NUMERIC(10,2),
Health_Score	NUMERIC(10,2),
Failure_Risk	VARCHAR(100),
Temperature	NUMERIC(10,2),
Load_Percentage	NUMERIC(10,2),
Weather_Condition	VARCHAR(100),
Region	VARCHAR(100),
City	VARCHAR(100),
Maintenance_Cost	NUMERIC(10,2),
Last_Maintenance	DATE,
Outage_ID	VARCHAR(50),
Outage_Date	DATE,
Outage_Duration_Minutes	NUMERIC(10,2),
Outage_Cause	VARCHAR(100),
Customers_Affected	NUMERIC(10,2),
Failure_Probability	NUMERIC(10,2),
Maintenance_Required	VARCHAR(100),
Predicted_Outage	VARCHAR(100)
);

SELECT *FROM smart_greed;

COPY smart_greed
FROM 'E:\\SMART GREED\\Smart_Grid_Asset_Management_50000.csv'
DELIMITER ','
CSV HEADER;

-- 1. Asset Performance

-- # Which asset type has the highest failure rate?

WITH CTE AS(
SELECT Asset_Type,COUNT(Predicted_Outage)AS FAILURE FROM smart_greed WHERE Predicted_Outage='Yes' GROUP BY Asset_Type
)

SELECT B.Asset_Type, COUNT(*) AS TOTAL, C.FAILURE,ROUND(C.FAILURE*100.0/COUNT(*),2) AS FAILURE_RATE
FROM smart_greed B JOIN CTE C ON C.Asset_Type=B.Asset_Type
GROUP BY B.Asset_Type,C.FAILURE ORDER BY FAILURE_RATE DESC LIMIT 1;



-- # What is the average health score by asset type?

SELECT Asset_Type,ROUND(AVG(Health_Score),2)AS AVG_HEALTH_SCORE FROM smart_greed 
GROUP BY Asset_Type ORDER BY AVG_HEALTH_SCORE DESC LIMIT 1 


-- # Which manufacturer has the lowest average failure probability?

SELECT Manufacturer,ROUND(AVG(Failure_Probability ),4) AS AVG_FAILURE_probability FROM smart_greed 
GROUP BY Manufacturer ORDER BY AVG_FAILURE_probability ASC LIMIT 1 ;

SELECT *FROM smart_greed;

-- 2. Predictive Maintenance

-- # Which assets should be prioritized for maintenance in the next 30 days?

SELECT Asset_ID,Asset_Type,Health_Score,Region,City,Failure_Probability,Load_Percentage,
RANK() OVER(ORDER BY Health_Score asc,Failure_Probability DESC, Load_Percentage DESC) 
FROM smart_greed WHERE Maintenance_Required='Yes'AND Health_Score>50 AND Failure_Risk='High';

-- # Which assets have a failure probability greater than 50%?
SELECT Asset_Type, Failure_Probability FROM smart_greed WHERE Failure_Probability>.5

-- # How many high-risk assets exist in each region?
SELECT Asset_Type,Region,City,Failure_Risk FROM smart_greed WHERE Failure_Risk='High'

-- 3. Outage Analysis
SELECT *FROM smart_greed;
-- #Which regions experience the highest outage frequency?

SELECT Region, COUNT(*) AS Outage_Frequency FROM smart_greed WHERE Predicted_Outage = 'Yes'
GROUP BY Region ORDER BY Outage_Frequency DESC LIMIT 1;

-- #Which outage causes result in the longest restoration times?

SELECT Asset_Type,Region,Outage_Cause,MAX(Outage_Duration_Minutes) AS LONGEST_DETRIOTIN_TIME 
FROM smart_greed GROUP BY Outage_Cause,Asset_Type,Region ORDER BY LONGEST_DETRIOTIN_TIME  DESC;

-- #Which outage affects the largest number of customers?

SELECT Asset_Type,Region,Outage_Cause,MAX(Customers_Affected) AS LONGEST_DETRIOTIN_TIME 
FROM smart_greed GROUP BY Outage_Cause,Asset_Type,Region ORDER BY LONGEST_DETRIOTIN_TIME DESC;


-- 4. Cost Optimization
SELECT *FROM smart_greed;
-- #Which assets incur the highest maintenance costs?
SELECT Asset_Type, SUM(Maintenance_Cost) AS highest_maintenance  FROM smart_greed GROUP BY Asset_Type ORDER BY Asset_Type DESC;

-- #Which regions spend the most on maintenance?

SELECT Region, SUM(Maintenance_Cost) AS most_on_maintenance FROM smart_greed GROUP BY Region ORDER BY most_on_maintenance DESC;

-- #Is higher maintenance spending associated with fewer outages?
SELECT Region, SUM(Maintenance_Cost) AS Total_Maintenance_Cost, COUNT(*) FILTER (WHERE Predicted_Outage='Yes') AS OUTER_RANGE
FROM smart_greed GROUP BY Region ORDER BY Total_Maintenance_Cost DESC;

WITH CTE AS(
SELECT Region, SUM(Maintenance_Cost) AS Total_Maintenance_Cost, COUNT(*) FILTER (WHERE Predicted_Outage='Yes') AS OUTER_RANGE
FROM smart_greed GROUP BY Region ORDER BY Total_Maintenance_Cost DESC
)
SELECT Region,Total_Maintenance_Cost,OUTER_RANGE,CORR(Total_Maintenance_Cost,OUTER_RANGE)  OVER() AS CORRELATION FROM  CTE


-- 5. Asset Age Analysis

SELECT *FROM smart_greed;

-- #Does older infrastructure fail more often?

SELECT Asset_Type, EXTRACT(YEAR FROM CURRENT_DATE)-Installation_Year  AS DURATION,
COUNT(*) FILTER (WHERE Predicted_Outage = 'Yes') AS Failure_Count
FROM smart_greed GROUP BY DURATION,Asset_Type  ORDER BY DURATION  DESC;

-- #Which assets are more than 20 years old?

SELECT Asset_Type, EXTRACT(YEAR FROM CURRENT_DATE)-Installation_Year  AS DURATION,
COUNT(*) FILTER (WHERE Predicted_Outage = 'Yes') AS Failure_Count
FROM smart_greed WHERE (EXTRACT(YEAR FROM CURRENT_DATE)-Installation_Year)>20  
GROUP BY DURATION,Asset_Type  ORDER BY DURATION  DESC;


-- #What is the average age of assets by region?

SELECT Asset_Type,ROUND(AVG(EXTRACT(YEAR FROM CURRENT_DATE)-Installation_Year),2) AS AVG_DURATION,
COUNT(*) FILTER (WHERE Predicted_Outage = 'Yes') AS Failure_Count
FROM smart_greed GROUP BY Asset_Type  ORDER BY AVG_DURATION  DESC;

-- 6. Weather Impact
SELECT *FROM smart_greed;
-- Which weather conditions lead to the highest failure probability?

SELECT Weather_Condition,ROUND(AVG(Failure_Probability ),3) AS HIGHEST_FAILURE_PROBABILITY FROM smart_greed 
GROUP BY Weather_Condition ORDER BY HIGHEST_FAILURE_PROBABILITY  DESC;

-- Which weather condition causes the longest outages?

SELECT Weather_Condition,ROUND(AVG(Outage_Duration_Minutes ),3) AS longest_outages_MINUTE FROM smart_greed 
GROUP BY Weather_Condition ORDER BY longest_outages_MINUTE  DESC;

-- Does temperature affect outage duration?
SELECT Temperature, ROUND(AVG(Outage_Duration_Minutes), 2) AS Avg_Outage_Duration
FROM smart_greed  GROUP BY Temperature ORDER BY Temperature;

SELECT CASE WHEN Temperature <=20 THEN 'Low (<20°C)' 
WHEN Temperature BETWEEN 20 AND 30 THEN 'Moderate (20-30°C)'
ELSE 'High (>30°C)' END AS Temperature_contition,
ROUND(AVG(Outage_Duration_Minutes), 2) AS Avg_Outage_Duration,
COUNT (*) AS outagenumber
FROM smart_greed
GROUP BY Temperature_contition
ORDER BY Avg_Outage_Duration DESC;

-- 7. Operational Efficiency
SELECT *FROM smart_greed;
-- Which city has the fastest restoration time?

SELECT City, ROUND(AVG(Outage_Duration_Minutes ),2) AS restoration_time FROM smart_greed GROUP BY City 
ORDER BY restoration_time ASC LIMIT 1;

-- Which maintenance team (if included) performs best?

SELECT Manufacturer AS MAINTENACE_TEAM, ROUND(AVG(Outage_Duration_Minutes ),2) AS restoration_time FROM smart_greed GROUP BY Manufacturer 
ORDER BY restoration_time ASC LIMIT 1;

-- Which assets have never experienced an outage?
SELECT Asset_ID, Asset_Type,Predicted_Outage FROM smart_greed WHERE Predicted_Outage = 'No';


-- 8. Ranking
SELECT *FROM smart_greed;
-- Top 10 highest-risk assets.
SELECT Asset_ID, Asset_Type,Failure_Probability ,ROW_NUMBER() OVER(ORDER BY Failure_Probability DESC ) AS RISK_RANK 
FROM smart_greed ORDER BY Failure_Probability DESC LIMIT 10;

-- Top 10 most expensive assets.
SELECT Asset_ID, Asset_Type,Maintenance_Cost ,ROW_NUMBER() OVER(ORDER BY Maintenance_Cost DESC ) AS RISK_RANK 
FROM smart_greed ORDER BY Maintenance_Cost DESC LIMIT 10;

-- Top 10 regions by outage frequency.

SELECT Region,COUNT(*) AS OUTAGE_FREQUENCY FROM smart_greed WHERE Predicted_Outage='Yes'  GROUP BY Region
ORDER BY OUTAGE_FREQUENCY DESC LIMIT 10;

-- 9. Time-Series Analysis
SELECT *FROM smart_greed;
-- Monthly outage trends.

SELECT TO_CHAR(Outage_Date,'FMMONTH') AS MONTH ,COUNT(*) AS MONTHLT_OUTAGE_TREND FROM smart_greed  
WHERE Predicted_Outage='Yes' GROUP BY MONTH,EXTRACT(MONTH FROM Outage_Date )  ORDER BY EXTRACT(MONTH FROM Outage_Date ) ASC;

-- Yearly maintenance cost trends.

SELECT TO_CHAR(Last_Maintenance,'YYYY') AS year ,SUM(Maintenance_Cost) as Yearly_maintenance_cost_trends FROM smart_greed  
GROUP BY YEAR,EXTRACT(YEAR FROM Last_Maintenance )  ORDER BY EXTRACT(YEAR FROM Last_Maintenance ) ASC;
 
-- Quarterly failure trends.
SELECT EXTRACT(QUARTER FROM Outage_Date ) AS QUARTER  ,COUNT(*) AS QUARTER_TREND FROM smart_greed  
WHERE Predicted_Outage='Yes' GROUP BY EXTRACT(QUARTER FROM Outage_Date )  ORDER BY EXTRACT(QUARTER FROM Outage_Date ) ASC;






















