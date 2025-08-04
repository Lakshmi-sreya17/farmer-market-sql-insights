CREATE DATABASE FarmerMarketDB;
USE FarmerMarketDB;
SELECT * FROM FarmerAdvisor;
SELECT * FROM MarketResearcher;
SELECT Crop_Type, COUNT(DISTINCT Farm_ID) AS FarmerCount
FROM FarmerAdvisor
GROUP BY Crop_Type
ORDER BY FarmerCount DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
SELECT Product, AVG(Market_Price_per_ton) AS AvgMarketPrice
FROM MarketResearcher
GROUP BY Product
ORDER BY AvgMarketPrice DESC;
SELECT Farm_ID, COUNT(DISTINCT Crop_Type) AS UniqueCrops
FROM FarmerAdvisor
GROUP BY Farm_ID;
SELECT Farm_ID
FROM FarmerAdvisor
GROUP BY Farm_ID
HAVING COUNT(DISTINCT Crop_Type) > 3;
SELECT Product, 
       MAX(Market_Price_per_ton) - MIN(Market_Price_per_ton) AS PriceDiff
FROM MarketResearcher
GROUP BY Product
HAVING MAX(Market_Price_per_ton) - MIN(Market_Price_per_ton) > 10;
SELECT Crop_Type, 
       COUNT(DISTINCT CASE 
                        WHEN Rainfall_mm < 500 THEN 'Low'
                        WHEN Rainfall_mm BETWEEN 500 AND 1000 THEN 'Medium'
                        ELSE 'High' 
                      END) AS RainfallZones
FROM FarmerAdvisor
GROUP BY Crop_Type
HAVING COUNT(DISTINCT CASE 
                        WHEN Rainfall_mm < 500 THEN 'Low'
                        WHEN Rainfall_mm BETWEEN 500 AND 1000 THEN 'Medium'
                        ELSE 'High' 
                      END) > 1;
SELECT 
    fa.Crop_Type,
    AVG(mr.Market_Price_per_ton - (fa.Fertilizer_Usage_kg + fa.Pesticide_Usage_kg)) AS ProfitPerUnit,
    RANK() OVER (ORDER BY AVG(mr.Market_Price_per_ton - (fa.Fertilizer_Usage_kg + fa.Pesticide_Usage_kg)) DESC) AS ProfitRank
FROM FarmerAdvisor fa
JOIN MarketResearcher mr 
    ON fa.Crop_Type = mr.Product
GROUP BY fa.Crop_Type;
WITH AvgPrices AS (
  SELECT Product AS CropType, AVG(Market_Price_per_ton) AS AvgPrice
  FROM [MarketResearcher]  -- or the correct name from step 1
  GROUP BY Product
)
SELECT mr.*
FROM [MarketResearcher] mr
JOIN AvgPrices ap ON mr.Product = ap.CropType
WHERE mr.Market_Price_per_ton > 1.2 * ap.AvgPrice;
SELECT Farm_ID
FROM FarmerAdvisor
GROUP BY Farm_ID
HAVING COUNT(DISTINCT Crop_Type) = 1;
WITH ProfitCTE AS (
  SELECT 
    fa.Farm_ID,
    fa.Crop_Type,
    AVG(mr.Market_Price_per_ton - (fa.Fertilizer_Usage_kg + fa.Pesticide_Usage_kg)) AS Profit
  FROM FarmerAdvisor fa
  JOIN MarketResearcher mr ON fa.Crop_Type = mr.Product
  GROUP BY fa.Farm_ID, fa.Crop_Type
),
AvgProfit AS (
  SELECT Crop_Type, AVG(Profit) AS AvgCropProfit
  FROM ProfitCTE
  GROUP BY Crop_Type
)
SELECT p.*
FROM ProfitCTE p
JOIN AvgProfit a ON p.Crop_Type = a.Crop_Type
WHERE p.Profit < a.AvgCropProfit;
SELECT 
  Product, 
  Market_ID,
  Market_Price_per_ton,
  Market_Price_per_ton - LAG(Market_Price_per_ton, 1) OVER (
    PARTITION BY Product ORDER BY Market_ID
  ) AS Change1,
  Market_Price_per_ton - LAG(Market_Price_per_ton, 2) OVER (
    PARTITION BY Product ORDER BY Market_ID
  ) AS Change2
FROM MarketResearcher;
SELECT 
  CASE 
    WHEN (Crop_Yield_ton / NULLIF((Fertilizer_Usage_kg + Pesticide_Usage_kg), 0)) * 100 < 20 THEN 'Low'
    WHEN (Crop_Yield_ton / NULLIF((Fertilizer_Usage_kg + Pesticide_Usage_kg), 0)) * 100 BETWEEN 20 AND 50 THEN 'Medium'
    ELSE 'High'
  END AS GrowthCategory,
  COUNT(*) AS CropCount
FROM FarmerAdvisor
WHERE (Fertilizer_Usage_kg + Pesticide_Usage_kg) IS NOT NULL
GROUP BY 
  CASE 
    WHEN (Crop_Yield_ton / NULLIF((Fertilizer_Usage_kg + Pesticide_Usage_kg), 0)) * 100 < 20 THEN 'Low'
    WHEN (Crop_Yield_ton / NULLIF((Fertilizer_Usage_kg + Pesticide_Usage_kg), 0)) * 100 BETWEEN 20 AND 50 THEN 'Medium'
    ELSE 'High'
  END;
WITH MaxPrice AS (
  SELECT Product, MAX(Market_Price_per_ton) AS MaxPrice
  FROM MarketResearcher
  GROUP BY Product
)
SELECT DISTINCT fa.*
FROM FarmerAdvisor fa
JOIN MaxPrice mp 
  ON fa.Crop_Type = mp.Product
JOIN MarketResearcher mr 
  ON mr.Product = mp.Product AND mr.Market_Price_per_ton = mp.MaxPrice;
WITH HighGrowthFarms AS (
  SELECT Crop_Type, COUNT(*) AS HighGrowthFarmCount
  FROM FarmerAdvisor
  WHERE Crop_Yield_ton > 50
  GROUP BY Crop_Type
)
SELECT * FROM HighGrowthFarms;
SELECT Farm_ID, Crop_Type, COUNT(*) AS EntryCount
FROM FarmerAdvisor
GROUP BY Farm_ID, Crop_Type
HAVING COUNT(*) > 1;
SELECT DISTINCT fa.Crop_Type
FROM FarmerAdvisor fa
LEFT JOIN MarketResearcher mr 
    ON fa.Crop_Type = mr.Product
WHERE mr.Product IS NULL;
WITH ProfitData AS (
    SELECT 
        fa.Crop_Type,
        mr.Product AS Product,
        AVG(mr.Market_Price_per_ton - fa.Fertilizer_Usage_kg) AS AvgProfit,
        RANK() OVER (
            PARTITION BY fa.Crop_Type
            ORDER BY AVG(mr.Market_Price_per_ton - fa.Fertilizer_Usage_kg) DESC
        ) AS ProfitRank
    FROM FarmerAdvisor fa
    JOIN MarketResearcher mr ON fa.Crop_Type = mr.Product
    GROUP BY fa.Crop_Type, mr.Product
)

SELECT *
FROM ProfitData
WHERE ProfitRank = 1;
SELECT *
FROM (
  SELECT *, 
         DENSE_RANK() OVER (PARTITION BY Product ORDER BY Market_Price_per_ton DESC) AS PriceRank
  FROM MarketResearcher
) ranked
WHERE PriceRank = 2;
SELECT Farm_ID, COUNT(DISTINCT Crop_Type) AS CropTypes
FROM FarmerAdvisor
GROUP BY Farm_ID
HAVING COUNT(DISTINCT Crop_Type) > 5;
SELECT Farm_ID
FROM FarmerAdvisor
GROUP BY Farm_ID
HAVING COUNT(DISTINCT Crop_Type) = 1;