CREATE DATABASE ev_analytics;
USE ev_analytics;

CREATE TABLE ev_charging (
    Session_ID VARCHAR(20) PRIMARY KEY,
    Session_Date DATE,
    City VARCHAR(50),
    Station_ID VARCHAR(20),
    Charger_Type VARCHAR(20),
    Vehicle_Type VARCHAR(50),
    Start_Time DATETIME,
    End_Time DATETIME,
    Energy_kWh DECIMAL(10,2),
    Charging_Cost_INR DECIMAL(10,2),
    Duration_Min INT,
    Payment_Mode VARCHAR(20),
    Tariff_INR_per_kWh DECIMAL(10,2)
    
    
);

select count(*) from ev_charging;

-- 1.- CITY-WISE TOTAL REVENUE

SELECT
    City,
    SUM(Charging_Cost_INR) AS Total_Revenue
FROM ev_charging
GROUP BY City
ORDER BY Total_Revenue DESC;


-- 2- CHARGER TYPE-WISE SESSION COUNT

SELECT
    Charger_Type,
    COUNT(*) AS Total_Sessions
FROM ev_charging
GROUP BY Charger_Type;


-- 3- MONTHLY ENERGY CONSUMPTION

SELECT
    MONTH(Session_Date) AS Month_Number,
    SUM(Energy_kWh) AS Total_Energy
FROM ev_charging
GROUP BY MONTH(Session_Date)
ORDER BY Month_Number;


-- 4- RANK TOP 3 STATIONS IN EACH CITY

WITH Station_Revenue AS (
    SELECT
        City,
        Station_ID,
        SUM(Charging_Cost_INR) AS Total_Revenue
    FROM ev_charging
    GROUP BY City, Station_ID
)
SELECT
    City,
    Station_ID,
    Total_Revenue,
    DENSE_RANK() OVER (
        PARTITION BY City
        ORDER BY Total_Revenue DESC
    ) AS Station_Rank
FROM Station_Revenue;


-- 5- MONTHLY REVENUE COMPARISON

WITH Monthly_Revenue AS (
    SELECT
        MONTH(Session_Date) AS Month_Number,
        SUM(Charging_Cost_INR) AS Revenue
    FROM ev_charging
    GROUP BY MONTH(Session_Date)
)
SELECT
    Month_Number,
    Revenue,
    LAG(Revenue) OVER (
        ORDER BY Month_Number
    ) AS Previous_Month_Revenue
FROM Monthly_Revenue;