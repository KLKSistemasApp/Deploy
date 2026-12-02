SELECT
    T0."Father" AS "CodLista",
    CAST(ROW_NUMBER() OVER (PARTITION BY T0."Father" ORDER BY T0."ChildNum") AS INTEGER) AS "NumLinea",
    T0."Code" AS "CodArticulo",
    T0."Quantity" AS "Cantidad",
    LEFT(
        CASE
            WHEN TRIM(COALESCE(T0."Uom", T1."SalUnitMsr", T1."InvntryUom", '')) = '' THEN 'Manual'
            ELSE COALESCE(T0."Uom", T1."SalUnitMsr", T1."InvntryUom")
        END,
        25
    ) AS "UndM",
    1 AS "Necesario",
    NULL AS "CodListaArtAlt"
FROM "ITT1" T0
INNER JOIN "OITM" T1 ON T0."Code" = T1."ItemCode"
LEFT JOIN "OUGP" T2 ON T1."UgpEntry" = T2."UgpEntry"
WHERE T0."Type" = 4
  AND T0."Father" IN (?)
