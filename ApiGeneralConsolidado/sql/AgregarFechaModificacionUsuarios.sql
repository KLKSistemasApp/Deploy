-- ============================================================================
-- Script de preparacion (Consolidado):
-- 1. Verifica si existe el campo FechaModificacion (DATETIME) en las tablas
--    de usuarios y seguridad; si no existe, lo agrega con DEFAULT GETDATE().
-- 2. Crea triggers AFTER INSERT/UPDATE/DELETE para mantener FechaModificacion
--    actualizada automaticamente y habilitar sincronizacion por deltas.
-- ============================================================================

DECLARE @Tablas TABLE (
    NombreTabla NVARCHAR(128) PRIMARY KEY
);

INSERT INTO @Tablas (NombreTabla)
VALUES
    (N'KLK_USUARIOS'),
    (N'KLK_Usuarios_Movil'),
    (N'KLK_SEGURIDADFRONT'),
    (N'KLK_SEGURIDADBACKOFFICE'),
    (N'KLK_SEGURIDAD_MOVIL');

DECLARE @Tabla NVARCHAR(128);
DECLARE @Sql NVARCHAR(MAX);
DECLARE @TipoActual NVARCHAR(128);

DECLARE cur_tablas CURSOR LOCAL FAST_FORWARD FOR
    SELECT NombreTabla FROM @Tablas;

OPEN cur_tablas;
FETCH NEXT FROM cur_tablas INTO @Tabla;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF OBJECT_ID(N'dbo.' + QUOTENAME(@Tabla), N'U') IS NULL
    BEGIN
        PRINT N'[OMITIDA] La tabla dbo.' + @Tabla + N' no existe en esta base de datos.';
    END
    ELSE IF COL_LENGTH(N'dbo.' + @Tabla, N'FechaModificacion') IS NULL
    BEGIN
        SET @Sql = N'ALTER TABLE [dbo].' + QUOTENAME(@Tabla)
                 + N' ADD [FechaModificacion] DATETIME NOT NULL'
                 + N' CONSTRAINT ' + QUOTENAME(N'DF_' + @Tabla + N'_FechaModificacion')
                 + N' DEFAULT (GETDATE());';
        EXEC sp_executesql @Sql;
        PRINT N'[AGREGADO] Columna FechaModificacion (DATETIME) creada en dbo.' + @Tabla + N'.';
    END
    ELSE
    BEGIN
        SELECT @TipoActual = t.name
        FROM sys.columns c
        INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
        WHERE c.object_id = OBJECT_ID(N'dbo.' + QUOTENAME(@Tabla), N'U')
          AND c.name = N'FechaModificacion';

        IF @TipoActual NOT IN (N'datetime', N'datetime2', N'smalldatetime')
        BEGIN
            PRINT N'[ADVERTENCIA] dbo.' + @Tabla + N'.FechaModificacion existe con tipo ' + ISNULL(@TipoActual, N'desconocido') + N' (se esperaba DATETIME).';
        END
        ELSE
        BEGIN
            SET @Sql = N'UPDATE [dbo].' + QUOTENAME(@Tabla) + N' SET [FechaModificacion] = GETDATE() WHERE [FechaModificacion] IS NULL;';
            EXEC sp_executesql @Sql;
            PRINT N'[OK] dbo.' + @Tabla + N'.FechaModificacion ya existe (' + @TipoActual + N'). Valores NULL inicializados.';
        END
    END

    FETCH NEXT FROM cur_tablas INTO @Tabla;
END

CLOSE cur_tablas;
DEALLOCATE cur_tablas;
GO

-- ============================================================================
-- Triggers de mantenimiento automatico de FechaModificacion
-- ============================================================================

IF OBJECT_ID(N'dbo.KLK_USUARIOS', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.KLK_USUARIOS', N'FechaModificacion') IS NOT NULL
BEGIN
    EXEC(N'
    CREATE OR ALTER TRIGGER [dbo].[TR_KLK_USUARIOS_FechaModificacion]
    ON [dbo].[KLK_USUARIOS]
    AFTER INSERT, UPDATE
    AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL() > 1 RETURN;
        IF UPDATE(FechaModificacion) RETURN;

        UPDATE U
        SET U.FechaModificacion = GETDATE()
        FROM [dbo].[KLK_USUARIOS] U
        INNER JOIN inserted I ON U.Id_Usuario = I.Id_Usuario;
    END;');
END
GO

IF OBJECT_ID(N'dbo.KLK_Usuarios_Movil', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.KLK_Usuarios_Movil', N'FechaModificacion') IS NOT NULL
BEGIN
    EXEC(N'
    CREATE OR ALTER TRIGGER [dbo].[TR_KLK_Usuarios_Movil_FechaModificacion]
    ON [dbo].[KLK_Usuarios_Movil]
    AFTER INSERT, UPDATE
    AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL() > 1 RETURN;
        IF UPDATE(FechaModificacion) RETURN;

        UPDATE U
        SET U.FechaModificacion = GETDATE()
        FROM [dbo].[KLK_Usuarios_Movil] U
        INNER JOIN inserted I ON U.CodigoUsuario = I.CodigoUsuario;
    END;');
END
GO

IF OBJECT_ID(N'dbo.KLK_SEGURIDADFRONT', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.KLK_SEGURIDADFRONT', N'FechaModificacion') IS NOT NULL
BEGIN
    EXEC(N'
    CREATE OR ALTER TRIGGER [dbo].[TR_KLK_SEGURIDADFRONT_FechaModificacion]
    ON [dbo].[KLK_SEGURIDADFRONT]
    AFTER INSERT, UPDATE, DELETE
    AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL() > 1 RETURN;

        IF NOT UPDATE(FechaModificacion)
        BEGIN
            UPDATE S
            SET S.FechaModificacion = GETDATE()
            FROM [dbo].[KLK_SEGURIDADFRONT] S
            INNER JOIN inserted I
                ON  S.UserID                    = I.UserID
                AND ISNULL(S.WindowName, N'''') = ISNULL(I.WindowName, N'''')
                AND ISNULL(S.ParentID, N'''')   = ISNULL(I.ParentID, N'''');
        END

        IF COL_LENGTH(N''dbo.KLK_USUARIOS'', N''FechaModificacion'') IS NOT NULL
        BEGIN
            UPDATE U
            SET U.FechaModificacion = GETDATE()
            FROM [dbo].[KLK_USUARIOS] U
            WHERE U.Id_Usuario IN (
                SELECT UserID FROM inserted
                UNION
                SELECT UserID FROM deleted
            );
        END
    END;');
END
GO

IF OBJECT_ID(N'dbo.KLK_SEGURIDADBACKOFFICE', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.KLK_SEGURIDADBACKOFFICE', N'FechaModificacion') IS NOT NULL
BEGIN
    EXEC(N'
    CREATE OR ALTER TRIGGER [dbo].[TR_KLK_SEGURIDADBACKOFFICE_FechaModificacion]
    ON [dbo].[KLK_SEGURIDADBACKOFFICE]
    AFTER INSERT, UPDATE, DELETE
    AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL() > 1 RETURN;

        IF NOT UPDATE(FechaModificacion)
        BEGIN
            UPDATE S
            SET S.FechaModificacion = GETDATE()
            FROM [dbo].[KLK_SEGURIDADBACKOFFICE] S
            INNER JOIN inserted I
                ON  S.UserID                    = I.UserID
                AND ISNULL(S.WindowName, N'''') = ISNULL(I.WindowName, N'''')
                AND ISNULL(S.ParentID, N'''')   = ISNULL(I.ParentID, N'''');
        END

        IF COL_LENGTH(N''dbo.KLK_USUARIOS'', N''FechaModificacion'') IS NOT NULL
        BEGIN
            UPDATE U
            SET U.FechaModificacion = GETDATE()
            FROM [dbo].[KLK_USUARIOS] U
            WHERE U.Id_Usuario IN (
                SELECT UserID FROM inserted
                UNION
                SELECT UserID FROM deleted
            );
        END
    END;');
END
GO

IF OBJECT_ID(N'dbo.KLK_SEGURIDAD_MOVIL', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.KLK_SEGURIDAD_MOVIL', N'FechaModificacion') IS NOT NULL
BEGIN
    EXEC(N'
    CREATE OR ALTER TRIGGER [dbo].[TR_KLK_SEGURIDAD_MOVIL_FechaModificacion]
    ON [dbo].[KLK_SEGURIDAD_MOVIL]
    AFTER INSERT, UPDATE, DELETE
    AS
    BEGIN
        SET NOCOUNT ON;
        IF TRIGGER_NESTLEVEL() > 1 RETURN;

        IF NOT UPDATE(FechaModificacion)
        BEGIN
            UPDATE S
            SET S.FechaModificacion = GETDATE()
            FROM [dbo].[KLK_SEGURIDAD_MOVIL] S
            INNER JOIN inserted I
                ON  S.UserID                    = I.UserID
                AND ISNULL(S.WindowName, N'''') = ISNULL(I.WindowName, N'''')
                AND ISNULL(S.ParentID, N'''')   = ISNULL(I.ParentID, N'''');
        END

        IF COL_LENGTH(N''dbo.KLK_Usuarios_Movil'', N''FechaModificacion'') IS NOT NULL
        BEGIN
            UPDATE U
            SET U.FechaModificacion = GETDATE()
            FROM [dbo].[KLK_Usuarios_Movil] U
            WHERE U.CodigoUsuario IN (
                SELECT UserID FROM inserted
                UNION
                SELECT UserID FROM deleted
            );
        END
    END;');
END
GO
