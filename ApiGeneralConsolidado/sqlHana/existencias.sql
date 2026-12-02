-- FACTURA PROVEEDOR
SELECT
    'FP' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "OPCH"
WHERE "DocSubType" <> 'DM'
  AND TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- NOTA DEBITO PROVEEDOR
SELECT
    'NDP' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "OPCH"
WHERE "DocSubType" = 'DM'
  AND TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- NOTA CREDITO PROVEEDOR
SELECT
    'NCP' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "ORPC"
WHERE TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- ENTRADA DE COMPRA
SELECT
    'EMC' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "OPDN"
WHERE TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- DEVOLUCION DE COMPRA
SELECT
    'DVC' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "ORPD"
WHERE TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- ENTRADA DE MERCANCIA POR INVENTARIO
SELECT
    'EMI' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "OIGN"
WHERE TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- SALIDA INVENTARIO
SELECT
    'SPI' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "OIGE"
WHERE TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- TRANSFERENCIA
SELECT
    'TM' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "OWTR"
WHERE TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')

UNION ALL

-- CONTABILIZACION
SELECT
    'CONT' AS "Tipo",
    "DocEntry",
    "DocNum",
    "BPLId",
    "DocDate",
    "DocTime",
    TO_SECONDDATE(
        TO_VARCHAR("DocDate", 'YYYY-MM-DD') || ' ' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 1, 2) || ':' ||
        SUBSTRING(LPAD(IFNULL("DocTime", '0000'), 4, '0'), 3, 2) || ':00'
    ) AS "FechaHoraCompleta"
FROM "OIQR"
WHERE TO_TIMESTAMP(
          TO_VARCHAR(COALESCE("UpdateDate", "CreateDate"), 'YYYYMMDD') || LPAD(COALESCE("UpdateTS", "CreateTS", 0), 6, '0'),
          'YYYYMMDDHH24MISS'
      ) > TO_TIMESTAMP(?, 'YYYY-MM-DD HH24:MI:SS.FF3')
