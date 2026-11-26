CREATE OR ALTER PROCEDURE [dbo].[KLK_POS_BulkMergeListaMateriales]
    @json NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- ============================================================
    -- 1. KLK_LISTA_MATERIALES_HDR
    -- ============================================================
    SELECT *
    INTO #TMP_LISTA_HDR
    FROM OPENJSON(@json, '$.KLK_LISTA_MATERIALES_HDR')
    WITH (
        CodLista                NVARCHAR(50),
        NomLista                NVARCHAR(100),
        TipoLista               NVARCHAR(1),
        Prefabricada            BIT,
        FechaCreacion           DATETIME2,
        FechaModificacion       DATETIME2,
        Comentario              NVARCHAR(255),
        UsuarioCreacion         NVARCHAR(50),
        UsuarioModificacion     NVARCHAR(50)
    );

    -- ============================================================
    -- 2. KLK_LISTA_MATERIALES_LINE
    -- ============================================================
    SELECT *
    INTO #TMP_LISTA_LINE
    FROM OPENJSON(@json, '$.KLK_LISTA_MATERIALES_LINE')
    WITH (
        CodLista        NVARCHAR(50),
        NumLinea        INT,
        CodArticulo     NVARCHAR(50),
        Cantidad        DECIMAL(19,6),
        UndM            NVARCHAR(25),
        Necesario       BIT,
        CodListaArtAlt  NVARCHAR(50)
    );

    DECLARE @HdrAfectadas TABLE (
        CodLista NVARCHAR(50)
    );

    DECLARE @LineasAfectadas TABLE (
        CodLista            NVARCHAR(50),
        CodArticuloNuevo    NVARCHAR(50),
        CodArticuloPrevio   NVARCHAR(50)
    );

    BEGIN TRY
        BEGIN TRANSACTION;

        -- ============================================================
        -- MERGE: KLK_LISTA_MATERIALES_HDR
        -- Solo actualiza (y refresca FechaModificacion) si hubo cambios
        -- reales o si viene una FechaModificacion mas reciente desde Consolidado.
        -- ============================================================
        MERGE [dbo].[KLK_LISTA_MATERIALES_HDR] AS DESTINO
        USING #TMP_LISTA_HDR AS ORIGEN
            ON DESTINO.CodLista = ORIGEN.CodLista
        WHEN MATCHED AND (
                ISNULL(DESTINO.NomLista, N'')            <> ISNULL(ORIGEN.NomLista, N'')
             OR ISNULL(DESTINO.TipoLista, N'')           <> ISNULL(ORIGEN.TipoLista, N'')
             OR ISNULL(DESTINO.Prefabricada, 0)          <> ISNULL(ORIGEN.Prefabricada, 0)
             OR ISNULL(DESTINO.Comentario, N'')          <> ISNULL(ORIGEN.Comentario, N'')
             OR ISNULL(DESTINO.UsuarioModificacion, N'') <> ISNULL(ORIGEN.UsuarioModificacion, N'')
             OR (ORIGEN.FechaModificacion IS NOT NULL AND (DESTINO.FechaModificacion IS NULL OR CAST(ORIGEN.FechaModificacion AS DATETIME) > DESTINO.FechaModificacion))
        ) THEN
            UPDATE SET
                DESTINO.NomLista            = ORIGEN.NomLista,
                DESTINO.TipoLista           = ORIGEN.TipoLista,
                DESTINO.Prefabricada        = ORIGEN.Prefabricada,
                DESTINO.FechaModificacion   = COALESCE(CAST(ORIGEN.FechaModificacion AS DATETIME), GETDATE()),
                DESTINO.Comentario          = ORIGEN.Comentario,
                DESTINO.UsuarioModificacion = ORIGEN.UsuarioModificacion
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (
                CodLista, NomLista, TipoLista, Prefabricada,
                FechaCreacion, FechaModificacion, Comentario,
                UsuarioCreacion, UsuarioModificacion
            )
            VALUES (
                ORIGEN.CodLista, ORIGEN.NomLista, ORIGEN.TipoLista, ORIGEN.Prefabricada,
                COALESCE(CAST(ORIGEN.FechaCreacion AS DATETIME), GETDATE()),
                COALESCE(CAST(ORIGEN.FechaModificacion AS DATETIME), GETDATE()),
                ORIGEN.Comentario,
                ORIGEN.UsuarioCreacion,
                ORIGEN.UsuarioModificacion
            )
        OUTPUT inserted.CodLista INTO @HdrAfectadas (CodLista);

        -- ============================================================
        -- MERGE: KLK_LISTA_MATERIALES_LINE
        -- Clave: CodLista + NumLinea
        -- Elimina lineas huerfanas solo de listas presentes en el lote
        -- ============================================================
        MERGE [dbo].[KLK_LISTA_MATERIALES_LINE] AS DESTINO
        USING #TMP_LISTA_LINE AS ORIGEN
            ON  DESTINO.CodLista = ORIGEN.CodLista
            AND DESTINO.NumLinea = ORIGEN.NumLinea
        WHEN MATCHED AND (
                ISNULL(DESTINO.CodArticulo, N'')    <> ISNULL(ORIGEN.CodArticulo, N'')
             OR ISNULL(DESTINO.Cantidad, 0)         <> ISNULL(ORIGEN.Cantidad, 0)
             OR ISNULL(DESTINO.UndM, N'')           <> ISNULL(ORIGEN.UndM, N'')
             OR ISNULL(DESTINO.Necesario, 0)        <> ISNULL(ORIGEN.Necesario, 0)
             OR ISNULL(DESTINO.CodListaArtAlt, N'') <> ISNULL(ORIGEN.CodListaArtAlt, N'')
        ) THEN
            UPDATE SET
                DESTINO.CodArticulo    = ORIGEN.CodArticulo,
                DESTINO.Cantidad       = ORIGEN.Cantidad,
                DESTINO.UndM           = ORIGEN.UndM,
                DESTINO.Necesario      = ORIGEN.Necesario,
                DESTINO.CodListaArtAlt = ORIGEN.CodListaArtAlt
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (CodLista, NumLinea, CodArticulo, Cantidad, UndM, Necesario, CodListaArtAlt)
            VALUES (ORIGEN.CodLista, ORIGEN.NumLinea, ORIGEN.CodArticulo, ORIGEN.Cantidad, ORIGEN.UndM, ORIGEN.Necesario, ORIGEN.CodListaArtAlt)
        WHEN NOT MATCHED BY SOURCE
            AND DESTINO.CodLista IN (SELECT CodLista FROM #TMP_LISTA_HDR) THEN
            DELETE
        OUTPUT COALESCE(inserted.CodLista, deleted.CodLista),
               inserted.CodArticulo,
               deleted.CodArticulo
        INTO @LineasAfectadas (CodLista, CodArticuloNuevo, CodArticuloPrevio);

        -- Si solo cambiaron lineas de una lista, refrescar FechaModificacion en cabecera
        -- para que las tiendas reciban el delta en su proximo /sincronizar
        UPDATE H
        SET H.FechaModificacion = COALESCE(CAST(T.FechaModificacion AS DATETIME), GETDATE())
        FROM [dbo].[KLK_LISTA_MATERIALES_HDR] H
        INNER JOIN (SELECT DISTINCT CodLista FROM @LineasAfectadas) L ON L.CodLista = H.CodLista
        LEFT JOIN #TMP_LISTA_HDR T ON T.CodLista = H.CodLista
        WHERE H.CodLista NOT IN (SELECT CodLista FROM @HdrAfectadas);

        -- ============================================================
        -- Actualizacion condicional de TreeType y Tipo en KLK_SAP_ARTICULO
        -- Solo si ambas columnas existen y solo para articulos vinculados
        -- a las listas efectivamente creadas o modificadas en este lote.
        --   TreeType: 'S' para listas, 'N' para no lista
        --   Tipo:     'L' para listas, 'S' para servicios (ArtInv = 0), 'A' para articulos sin lista
        -- ============================================================
        IF COL_LENGTH('dbo.KLK_SAP_ARTICULO', 'TreeType') IS NOT NULL
           AND COL_LENGTH('dbo.KLK_SAP_ARTICULO', 'Tipo') IS NOT NULL
        BEGIN
            SELECT DISTINCT CodArticulo
            INTO #TMP_ARTICULOS_AFECTADOS
            FROM (
                SELECT CodLista AS CodArticulo FROM @HdrAfectadas
                UNION
                SELECT CodLista AS CodArticulo FROM @LineasAfectadas
                UNION
                SELECT L.CodArticulo
                FROM #TMP_LISTA_LINE L
                WHERE L.CodLista IN (
                    SELECT CodLista FROM @HdrAfectadas
                    UNION
                    SELECT CodLista FROM @LineasAfectadas
                )
                UNION
                SELECT CodArticuloNuevo AS CodArticulo FROM @LineasAfectadas WHERE CodArticuloNuevo IS NOT NULL
                UNION
                SELECT CodArticuloPrevio AS CodArticulo FROM @LineasAfectadas WHERE CodArticuloPrevio IS NOT NULL
            ) U
            WHERE CodArticulo IS NOT NULL;

            IF EXISTS (SELECT 1 FROM #TMP_ARTICULOS_AFECTADOS)
            BEGIN
                EXEC sp_executesql N'
                    UPDATE A
                    SET
                        A.TreeType = CASE
                                         WHEN EXISTS (SELECT 1 FROM dbo.KLK_LISTA_MATERIALES_HDR H WHERE H.CodLista = A.CodArticulo) THEN N''S''
                                         ELSE N''N''
                                     END,
                        A.Tipo     = CASE
                                         WHEN EXISTS (SELECT 1 FROM dbo.KLK_LISTA_MATERIALES_HDR H WHERE H.CodLista = A.CodArticulo) THEN N''L''
                                         WHEN ISNULL(A.ArtInv, 0) = 0 THEN N''S''
                                         ELSE N''A''
                                     END
                    FROM dbo.KLK_SAP_ARTICULO A
                    INNER JOIN #TMP_ARTICULOS_AFECTADOS F ON F.CodArticulo = A.CodArticulo;
                ';
            END

            DROP TABLE IF EXISTS #TMP_ARTICULOS_AFECTADOS;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    DROP TABLE IF EXISTS #TMP_LISTA_HDR;
    DROP TABLE IF EXISTS #TMP_LISTA_LINE;

END;
