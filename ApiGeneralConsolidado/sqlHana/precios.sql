SELECT
    OITM."ItemCode",
    IFNULL(ITM1."Price", 0) AS "Price",
    ITM1."PriceList",
    IFNULL(OSTA."Rate", 16) AS "PorcImpueto"
FROM OITM
INNER JOIN ITM1 ON OITM."ItemCode" = ITM1."ItemCode"
INNER JOIN OPLN ON ITM1."PriceList" = OPLN."ListNum"
LEFT JOIN OSTA ON OITM."TaxCodeAR" = OSTA."Code"
WHERE OITM."ItemCode" IN (?)
