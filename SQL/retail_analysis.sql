CREATE DATABASE retail_analytics;
USE retail_analytics;

SELECT *
FROM superstore_final
LIMIT 5;

-- Query 1: Overall Business KPIs
SELECT
    ROUND(SUM(Sales),2) AS Total_Sales,
    ROUND(SUM(Profit),2) AS Total_Profit,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    COUNT(DISTINCT Product_ID) AS Total_Products
FROM superstore_final;


-- Query 2: Sales by Category
SELECT
    Category,ROUND(SUM(Sales),2) AS Total_Sales
FROM superstore_final
GROUP BY Category
ORDER BY Total_Sales DESC;


-- Query 3: Profit by Category
SELECT Category,ROUND(SUM(Profit),2) AS Total_Profit
FROM superstore_final
GROUP BY Category	
ORDER BY Total_Profit DESC;


-- Query 4: Top 10 Products by Sales
SELECT Product_Name,ROUND(SUM(Sales),2) AS Total_Sales
FROM superstore_final
GROUP BY Product_Name
ORDER BY Total_Sales DESC LIMIT 10;


-- Query 5: Top 10 Customers
SELECT Customer_Name,ROUND(SUM(Sales),2) AS Total_Sales
FROM superstore_final
GROUP BY Customer_Name
ORDER BY Total_Sales DESC LIMIT 10;


-- Query 6: Monthly Sales Trend
SELECT Order_Month,ROUND(SUM(Sales),2) AS Total_Sales
FROM superstore_final
GROUP BY Order_Month
ORDER BY FIELD(
    Order_Month,
    'January','February','March','April','May','June',
    'July','August','September','October','November','December'
);


-- Query 7: Sales by Region
SELECT Region,ROUND(SUM(Sales),2) AS Total_Sales
FROM superstore_final
GROUP BY Region
ORDER BY Total_Sales DESC;


-- Query 8: Profit by Region
SELECT Region,ROUND(SUM(Profit),2) AS Total_Profit
FROM superstore_final
GROUP BY Region
ORDER BY Total_Profit DESC;


-- Query 9: Sales by Customer Segment
SELECT Segment,ROUND(SUM(Sales),2) AS Total_Sales
FROM superstore_final
GROUP BY Segment
ORDER BY Total_Sales DESC;


-- Query 10: Average Shipping Days
SELECT Ship_Mode,ROUND(AVG(Shipping_Days),2) AS Avg_Shipping_Days
FROM superstore_final
GROUP BY Ship_Mode
ORDER BY Avg_Shipping_Days;


-- Query 11: Profit by Discount Category
SELECT Discount_Category,ROUND(SUM(Profit),2) AS Total_Profit
FROM superstore_final
GROUP BY Discount_Category
ORDER BY Total_Profit DESC;


-- Query 12: Orders by Priority
SELECT Order_Priority,COUNT(*) AS Total_Orders
FROM superstore_final
GROUP BY Order_Priority
ORDER BY Total_Orders DESC;


-- Query 13: Top 10 Most Profitable Products
SELECT Product_Name,ROUND(SUM(Profit),2) AS Total_Profit
FROM superstore_final
GROUP BY Product_Name
ORDER BY Total_Profit DESC
LIMIT 10;


-- Query 14: Year-wise Sales and Profit
SELECT Order_Year,
    ROUND(SUM(Sales),2) AS Total_Sales,
    ROUND(SUM(Profit),2) AS Total_Profit
FROM superstore_final
GROUP BY Order_Year
ORDER BY Order_Year;


-- Query 15: Top 5 Customers using DENSE_RANK()
WITH CustomerSales AS (
    SELECT
        Customer_Name,
        ROUND(SUM(Sales),2) AS Total_Sales
    FROM superstore_final
    GROUP BY Customer_Name
)

SELECT *
FROM (
    SELECT
        Customer_Name,
        Total_Sales,
        DENSE_RANK() OVER(ORDER BY Total_Sales DESC) AS Customer_Rank
    FROM CustomerSales
) ranked
WHERE Customer_Rank <= 5;



-- Query 16: Running Total of Monthly Sales
WITH MonthlySales AS (
    SELECT
        Order_Year,
        Order_Month,
        SUM(Sales) AS Monthly_Sales
    FROM superstore_final
    GROUP BY Order_Year, Order_Month
)

SELECT
    Order_Year,
    Order_Month,
    ROUND(Monthly_Sales,2) AS Monthly_Sales,
    ROUND(
        SUM(Monthly_Sales) OVER(
            PARTITION BY Order_Year
            ORDER BY FIELD(
                Order_Month,
                'January','February','March','April','May','June',
                'July','August','September','October','November','December'
            )
        ),2
    ) AS Running_Total
FROM MonthlySales;



-- Query 17: Product Profit Ranking
SELECT
    Product_Name,
    ROUND(SUM(Profit),2) AS Total_Profit,
    RANK() OVER(
        ORDER BY SUM(Profit) DESC
    ) AS Profit_Rank
FROM superstore_final
GROUP BY Product_Name;


-- Query 18: Top 10 Loss Making Products
SELECT Product_Name,ROUND(SUM(Profit),2) AS Total_Profit
FROM superstore_final
GROUP BY Product_Name
ORDER BY Total_Profit LIMIT 10;


-- Query 19: Repeat Customers
SELECT Customer_Name, COUNT(DISTINCT Order_ID) AS Total_Orders
FROM superstore_final
GROUP BY Customer_Name
HAVING COUNT(DISTINCT Order_ID) > 1
ORDER BY Total_Orders DESC;


-- Query 20: Executive Business Summary
WITH CategorySummary AS (
    SELECT
        Category,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit,
        COUNT(DISTINCT Order_ID) AS Total_Orders
    FROM superstore_final
    GROUP BY Category
)

SELECT
    Category,
    ROUND(Total_Sales,2) AS Total_Sales,
    ROUND(Total_Profit,2) AS Total_Profit,
    Total_Orders,
    ROUND(Total_Profit / Total_Sales * 100,2) AS Profit_Margin_Percentage
FROM CategorySummary
ORDER BY Total_Sales DESC;






