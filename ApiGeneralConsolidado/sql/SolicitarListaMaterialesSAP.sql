DECLARE @FechaServidorSAP DATETIME = GETDATE();
DECLARE @FechaDesdeDT DATETIME = CONVERT(DATETIME, @FechaDesde, 120);
DECLARE @FechaCorte DATETIME = DATEADD(MINUTE, -1, @FechaDesdeDT);

DECLARE @ListasDelta TABLE (
    CodLista NVARCHAR(50) PRIMARY KEY
);

INSERT INTO @ListasDelta (CodLista)
SELECT T0.Code
FROM OITT T0
WHERE (
        T0.UpdateDate IS NOT NULL
        AND DATEADD(
            MINUTE,
            (ISNULL(T0.UpdateTime, 0) / 100) * 60 + (ISNULL(T0.UpdateTime, 0) % 100),
            CAST(CAST(T0.UpdateDate AS DATE) AS DATETIME)
        ) >= @FechaCorte
      )
   OR (
        T0.UpdateDate IS NULL
        AND T0.CreateDate >= CAST(@FechaDesdeDT AS DATE)
      )
   OR (
        T0.UpdateDate IS NULL
        AND T0.CreateDate IS NULL
        AND @FechaDesdeDT <= '2000-01-02'
      );

-- Recordset 0: Cabeceras (KLK_LISTA_MATERIALES_HDR)
SELECT
    T0.Code AS CodLista,
    LEFT(ISNULL(T0.[Name], T1.ItemName), 100) AS NomLista,
    CASE
        WHEN T0.TreeType IN ('A', 'S', 'T') THEN CAST(0 AS BIT)
        ELSE CAST(1 AS BIT)
    END AS Prefabricada,
    T0.TreeType AS TipoLista,
    T0.CreateDate AS FechaCreacion,
    CAST(NULL AS DATETIME) AS FechaModificacion,
    CAST(NULL AS NVARCHAR(255)) AS Comentario,
    N'SAP' AS UsuarioCreacion,
    N'SAP' AS UsuarioModificacion
FROM OITT T0
INNER JOIN OITM T1 ON T0.Code = T1.ItemCode
LEFT JOIN OUGP T2 ON T1.UgpEntry = T2.UgpEntry
WHERE T0.Code IN (SELECT CodLista FROM @ListasDelta);

-- Recordset 1: Lineas (KLK_LISTA_MATERIALES_LINE)
SELECT
    T0.Father AS CodLista,
    CAST(ROW_NUMBER() OVER (PARTITION BY T0.Father ORDER BY T0.ChildNum) AS INT) AS NumLinea,
    T0.Code AS CodArticulo,
    T0.Quantity AS Cantidad,
    LEFT(
        CASE
            WHEN LTRIM(RTRIM(COALESCE(T0.Uom, T1.SalUnitMsr, T1.InvntryUom, N''))) = N'' THEN N'Manual'
            ELSE COALESCE(T0.Uom, T1.SalUnitMsr, T1.InvntryUom)
        END,
        25
    ) AS UndM,
    CAST(1 AS BIT) AS Necesario,
    CAST(NULL AS NVARCHAR(50)) AS CodListaArtAlt
FROM ITT1 T0
INNER JOIN OITM T1 ON T0.Code = T1.ItemCode
LEFT JOIN OUGP T2 ON T1.UgpEntry = T2.UgpEntry
WHERE T0.Type = 4
  AND T0.Father IN (SELECT CodLista FROM @ListasDelta);

-- Recordset 2: Fecha actual del servidor SAP para guardar watermark sin desfase horario
SELECT CONVERT(VARCHAR(19), @FechaServidorSAP, 120) AS FechaServidorSAP;
