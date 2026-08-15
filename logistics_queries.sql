-- ============================================================
-- Project: Global Trade & Logistics Analysis
-- Description: Data preparation, carrier evaluation, and 
--              shipment bottleneck queries for Power BI modeling.
-- Database: LogisticsDB
-- ============================================================

USE [LogisticsDB];
GO

-- 1. Carrier Delivery Reliability & On-Time Performance
-- Evaluates total shipments, average custom holds, and estimated freight costs by carrier.
SELECT 
    c.CarrierID,
    c.CarrierName,
    COUNT(s.ShipmentID) AS TotalShipments,
    AVG(s.CustomsHoldDays) AS AvgCustomsHoldDays,
    ROUND(SUM(s.EstimatedFreightCost), 2) AS TotalFreightSpend,
    ROUND(AVG(s.EstimatedFreightCost), 2) AS AvgCostPerShipment
FROM dbo.Fact_Shipments_audit s
JOIN dbo.Dim_Carriers c 
    ON s.CarrierID = c.CarrierID
GROUP BY 
    c.CarrierID, 
    c.CarrierName;
GO

-- 2. Port Bottleneck & Customs Delay Analysis
-- Identifies top trade corridors experiencing customs clearance delays.
SELECT 
    s.OriginPort,
    s.DestinationPort,
    COUNT(s.ShipmentID) AS ShipmentVolume,
    SUM(CASE WHEN s.CustomsHoldDays > 0 THEN 1 ELSE 0 END) AS DelayedShipments,
    ROUND(AVG(s.CustomsHoldDays), 1) AS AvgHoldDays
FROM dbo.Fact_Shipments_audit s
GROUP BY 
    s.OriginPort, 
    s.DestinationPort
HAVING 
    COUNT(s.ShipmentID) > 5
ORDER BY 
    AvgHoldDays DESC;
GO

-- 3. Invoice vs. Freight Cost Variance Check
-- Compares estimated shipment costs against actual billed freight invoices.
SELECT 
    s.ShipmentID,
    s.CarrierID,
    s.EstimatedFreightCost,
    i.ActualInvoiceAmount,
    ROUND(i.ActualInvoiceAmount - s.EstimatedFreightCost, 2) AS SpendVariance
FROM dbo.Fact_Shipments_audit s
INNER JOIN dbo.Fact_FreightInvoices i 
    ON s.ShipmentID = i.ShipmentID
WHERE 
    (i.ActualInvoiceAmount - s.EstimatedFreightCost) > 0;
GO