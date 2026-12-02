SELECT
    T0."Code" AS "CodLista",
    LEFT(IFNULL(T0."Name", T1."ItemName"), 100) AS "NomLista",
    CASE
        WHEN T0."TreeType" IN ('A', 'S', 'T') THEN 0
        ELSE 1
    END AS "Prefabricada",
    T0."TreeType" AS "TipoLista",
    T0."CreateDate" AS "FechaCreacion",
    NULL AS "FechaModificacion",
    NULL AS "Comentario",
    'SAP' AS "UsuarioCreacion",
    'SAP' AS "UsuarioModificacion"
FROM "OITT" T0
INNER JOIN "OITM" T1 ON T0."Code" = T1."ItemCode"
LEFT JOIN "OUGP" T2 ON T1."UgpEntry" = T2."UgpEntry"
WHERE (
        T0."UpdateDate" IS NOT NULL
        AND ADD_SECONDS(
            TO_TIMESTAMP(TO_VARCHAR(T0."UpdateDate", 'YYYY-MM-DD') || ' 00:00:00', 'YYYY-MM-DD HH24:MI:SS'),
            (FLOOR(IFNULL(T0."UpdateTime", 0) / 100) * 60 + MOD(IFNULL(T0."UpdateTime", 0), 100)) * 60
        ) >= ADD_SECONDS(TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3'), -60)
      )
   OR (
        T0."UpdateDate" IS NULL
        AND T0."CreateDate" >= TO_DATE(SUBSTRING(?, 1, 10), 'YYYY-MM-DD')
      )
   OR (
        T0."UpdateDate" IS NULL
        AND T0."CreateDate" IS NULL
        AND TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3') <= TO_TIMESTAMP('2000-01-02 00:00:00', 'YYYY-MM-DD HH24:MI:SS')
      )
