SELECT DISTINCT
    OITM."ItemCode",
    OITM."ItemName",
    OITM."ItmsGrpCod",
    ITM1."PriceList",
    IFNULL(OITM."CodeBars", OITM."ItemCode") AS "CodBarra",
    IFNULL(ITM1."Price", 0) AS "Price",
    IFNULL(OITM."TaxCodeAR", 'IVA') AS "TaxCodeAR",
    IFNULL(OSTA."Rate", 16) AS "PorcImpueto",
    IFNULL(OITM."U_tipo_umv", 0) AS "U_Tipo_umv",
    '01' AS "CodigoAlmacenDefault",
    OITM."InvntItem",
    OITB."ItmsGrpNam",
    OITM."OnHand",
    OITM."SellItem",
    OITM."PrchseItem",
    OITM."frozenFor",
    (CASE WHEN "U_Pesable" IS NULL OR LENGTH("U_Pesable") = 0 THEN 'NO' ELSE "U_Pesable" END) AS "Pesable",
    (CASE WHEN "U_Pesable" IS NULL OR LENGTH("U_Pesable") = 0 THEN IFNULL(OITM."SalUnitMsr", 'PZA') ELSE OITM."SalUnitMsr" END) AS "SalUnitMsr",
    (CASE WHEN "U_Pesable" IS NULL OR LENGTH("U_Pesable") = 0 THEN IFNULL(OITM."NumInSale", 1) ELSE OITM."NumInSale" END) AS "NumInSale",
    (CASE WHEN "U_CAT" IS NULL OR LENGTH("U_CAT") = 0 THEN 'N/A' ELSE "U_CAT" END) AS "Categoria",
    (CASE WHEN "U_CAT" IS NULL OR LENGTH("U_CAT") = 0 THEN 'N/A' ELSE CAT."Name" END) AS "NomCategoria",
    (CASE WHEN "U_NIV_I" IS NULL OR LENGTH("U_NIV_I") = 0 THEN 'N/A' ELSE "U_NIV_I" END) AS "Tipo",
    (CASE WHEN "U_NIV_I" IS NULL OR LENGTH("U_NIV_I") = 0 THEN 'N/A' ELSE TIP."Name" END) AS "NomTipo",
    (CASE WHEN "U_NIV_II" IS NULL OR LENGTH("U_NIV_II") = 0 THEN 'N/A' ELSE "U_NIV_II" END) AS "Composicion",
    (CASE WHEN "U_NIV_II" IS NULL OR LENGTH("U_NIV_II") = 0 THEN 'N/A' ELSE COMP."Name" END) AS "NomComposicion",
    (CASE WHEN "U_NIV_III" IS NULL OR LENGTH("U_NIV_III") = 0 THEN 'N/A' ELSE "U_NIV_III" END) AS "FormGeom",
    (CASE WHEN "U_NIV_III" IS NULL OR LENGTH("U_NIV_III") = 0 THEN 'N/A' ELSE FORMG."Name" END) AS "NomFormGeom",
    (CASE WHEN "U_NIV_IV" IS NULL OR LENGTH("U_NIV_IV") = 0 THEN 'N/A' ELSE "U_NIV_IV" END) AS "Textura",
    (CASE WHEN "U_NIV_IV" IS NULL OR LENGTH("U_NIV_IV") = 0 THEN 'N/A' ELSE TEX."Name" END) AS "NomTextura",
    (CASE WHEN "U_NIV_V" IS NULL OR LENGTH("U_NIV_V") = 0 THEN 'N/A' ELSE "U_NIV_V" END) AS "DescAdicional",
    (CASE WHEN "U_NIV_VI" IS NULL OR LENGTH("U_NIV_VI") = 0 THEN 'N/A' ELSE "U_NIV_VI" END) AS "Color",
    (CASE WHEN "U_NIV_VI" IS NULL OR LENGTH("U_NIV_VI") = 0 THEN 'N/A' ELSE COL."Name" END) AS "NomColor",
    (CASE WHEN "U_MED" IS NULL OR LENGTH("U_MED") = 0 THEN 'N/A' ELSE "U_MED" END) AS "Medida",
    (CASE WHEN "U_UNMED" IS NULL OR LENGTH("U_UNMED") = 0 THEN 'N/A' ELSE "U_UNMED" END) AS "UNMED",
    (CASE WHEN "U_CBM" IS NULL OR LENGTH("U_CBM") = 0 THEN 'N/A' ELSE "U_CBM" END) AS "CBM",
    (CASE WHEN "U_Pesable" IS NULL OR LENGTH("U_Pesable") = 0 THEN 'N' ELSE OITM."ManSerNum" END) AS "ManSerNum",
    (CASE WHEN "U_Pesable" IS NULL OR LENGTH("U_Pesable") = 0 THEN IFNULL(OITM."BuyUnitMsr", 'PZA') ELSE OITM."BuyUnitMsr" END) AS "BuyUnitMsr",
    (CASE WHEN "U_Pesable" IS NULL OR LENGTH("U_Pesable") = 0 THEN IFNULL(OITM."NumInBuy", 1) ELSE OITM."NumInBuy" END) AS "NumInBuy",
    OUGP."UgpCode",
    OITM."FirmCode",
    OMRC."FirmName",
    ITM1."Currency",
    OPLN."PrimCurr",
    'N' AS "U_PRECIOFIJO",
    '' AS "SubGrupo",
    '' AS "NomSubGrupo",
    '' AS "Departamento",
    'N/A' AS "NomDepartamento",
    'USD' AS "LastPurCur",
    0 AS "LastPurPrc"
FROM OITM
INNER JOIN ITM1 ON OITM."ItemCode" = ITM1."ItemCode"
INNER JOIN OITB ON OITM."ItmsGrpCod" = OITB."ItmsGrpCod"
INNER JOIN OUGP ON OITM."UgpEntry" = OUGP."UgpEntry"
INNER JOIN OPLN ON ITM1."PriceList" = OPLN."ListNum"
LEFT JOIN OSTA ON OITM."TaxCodeAR" = OSTA."Code"
LEFT JOIN OMRC ON OITM."FirmCode" = OMRC."FirmCode"
LEFT JOIN "@CATEGORIA" AS CAT ON OITM."U_CAT" = CAT."Code"
LEFT JOIN "@NIVI" AS TIP ON OITM."U_NIV_I" = TIP."Code"
LEFT JOIN "@NIVII" AS COMP ON OITM."U_NIV_II" = COMP."Code"
LEFT JOIN "@NIVIII" AS FORMG ON OITM."U_NIV_III" = FORMG."Code"
LEFT JOIN "@NIVIV" AS TEX ON OITM."U_NIV_IV" = TEX."Code"
LEFT JOIN "@NIVVI" AS COL ON OITM."U_NIV_VI" = COL."Code"
WHERE
    ITM1."PriceList" IN (?)
    AND TO_TIMESTAMP(
            TO_VARCHAR(COALESCE(OITM."UpdateDate", OITM."CreateDate"), 'YYYYMMDD') || LPAD(COALESCE(OITM."UpdateTS", OITM."CreateTS", 0), 6, '0'),
            'YYYYMMDDHH24MISS'
        ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')
