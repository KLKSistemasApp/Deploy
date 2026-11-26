CREATE TABLE #UsuariosAProcesar (
    Id_Usuario NVARCHAR(64) PRIMARY KEY
);

CREATE TABLE #UsuariosMovilAProcesar (
    CodigoUsuario NVARCHAR(15) PRIMARY KEY
);

-- ============================================================================
-- Deteccion de deltas: usa FechaModificacion si la columna existe en cada tabla
-- (con respaldo a carga completa si aun no se ha ejecutado el script de columna)
-- ============================================================================
IF COL_LENGTH('dbo.KLK_USUARIOS', 'FechaModificacion') IS NOT NULL
BEGIN
    EXEC sp_executesql
        N'INSERT INTO #UsuariosAProcesar (Id_Usuario)
          SELECT DISTINCT Id_Usuario
          FROM [dbo].[KLK_USUARIOS]
          WHERE FechaModificacion > @FechaModificacion
            AND Id_Usuario IS NOT NULL;',
        N'@FechaModificacion NVARCHAR(MAX)',
        @FechaModificacion = @FechaModificacion;
END
ELSE
BEGIN
    INSERT INTO #UsuariosAProcesar (Id_Usuario)
    SELECT DISTINCT Id_Usuario
    FROM [dbo].[KLK_USUARIOS]
    WHERE Id_Usuario IS NOT NULL;
END

IF COL_LENGTH('dbo.KLK_SEGURIDADFRONT', 'FechaModificacion') IS NOT NULL
BEGIN
    EXEC sp_executesql
        N'INSERT INTO #UsuariosAProcesar (Id_Usuario)
          SELECT DISTINCT S.UserID
          FROM [dbo].[KLK_SEGURIDADFRONT] S
          WHERE S.FechaModificacion > @FechaModificacion
            AND S.UserID IS NOT NULL
            AND NOT EXISTS (SELECT 1 FROM #UsuariosAProcesar U WHERE U.Id_Usuario = S.UserID);',
        N'@FechaModificacion NVARCHAR(MAX)',
        @FechaModificacion = @FechaModificacion;
END
ELSE IF COL_LENGTH('dbo.KLK_USUARIOS', 'FechaModificacion') IS NULL
BEGIN
    INSERT INTO #UsuariosAProcesar (Id_Usuario)
    SELECT DISTINCT S.UserID
    FROM [dbo].[KLK_SEGURIDADFRONT] S
    WHERE S.UserID IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM #UsuariosAProcesar U WHERE U.Id_Usuario = S.UserID);
END

IF COL_LENGTH('dbo.KLK_SEGURIDADBACKOFFICE', 'FechaModificacion') IS NOT NULL
BEGIN
    EXEC sp_executesql
        N'INSERT INTO #UsuariosAProcesar (Id_Usuario)
          SELECT DISTINCT S.UserID
          FROM [dbo].[KLK_SEGURIDADBACKOFFICE] S
          WHERE S.FechaModificacion > @FechaModificacion
            AND S.UserID IS NOT NULL
            AND NOT EXISTS (SELECT 1 FROM #UsuariosAProcesar U WHERE U.Id_Usuario = S.UserID);',
        N'@FechaModificacion NVARCHAR(MAX)',
        @FechaModificacion = @FechaModificacion;
END
ELSE IF COL_LENGTH('dbo.KLK_USUARIOS', 'FechaModificacion') IS NULL
BEGIN
    INSERT INTO #UsuariosAProcesar (Id_Usuario)
    SELECT DISTINCT S.UserID
    FROM [dbo].[KLK_SEGURIDADBACKOFFICE] S
    WHERE S.UserID IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM #UsuariosAProcesar U WHERE U.Id_Usuario = S.UserID);
END

IF COL_LENGTH('dbo.KLK_Usuarios_Movil', 'FechaModificacion') IS NOT NULL
BEGIN
    EXEC sp_executesql
        N'INSERT INTO #UsuariosMovilAProcesar (CodigoUsuario)
          SELECT DISTINCT CodigoUsuario
          FROM [dbo].[KLK_Usuarios_Movil]
          WHERE FechaModificacion > @FechaModificacion
            AND CodigoUsuario IS NOT NULL;',
        N'@FechaModificacion NVARCHAR(MAX)',
        @FechaModificacion = @FechaModificacion;
END
ELSE
BEGIN
    INSERT INTO #UsuariosMovilAProcesar (CodigoUsuario)
    SELECT DISTINCT CodigoUsuario
    FROM [dbo].[KLK_Usuarios_Movil]
    WHERE CodigoUsuario IS NOT NULL;
END

IF COL_LENGTH('dbo.KLK_SEGURIDAD_MOVIL', 'FechaModificacion') IS NOT NULL
BEGIN
    EXEC sp_executesql
        N'INSERT INTO #UsuariosMovilAProcesar (CodigoUsuario)
          SELECT DISTINCT S.UserID
          FROM [dbo].[KLK_SEGURIDAD_MOVIL] S
          WHERE S.FechaModificacion > @FechaModificacion
            AND S.UserID IS NOT NULL
            AND NOT EXISTS (SELECT 1 FROM #UsuariosMovilAProcesar U WHERE U.CodigoUsuario = S.UserID);',
        N'@FechaModificacion NVARCHAR(MAX)',
        @FechaModificacion = @FechaModificacion;
END
ELSE IF COL_LENGTH('dbo.KLK_Usuarios_Movil', 'FechaModificacion') IS NULL
BEGIN
    INSERT INTO #UsuariosMovilAProcesar (CodigoUsuario)
    SELECT DISTINCT S.UserID
    FROM [dbo].[KLK_SEGURIDAD_MOVIL] S
    WHERE S.UserID IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM #UsuariosMovilAProcesar U WHERE U.CodigoUsuario = S.UserID);
END

-- Recordset 0: KLK_USUARIOS
SELECT [Id_Usuario]
      ,[Nombre]
      ,[Telefono]
      ,[Correo_Electronico]
      ,[Password1]
      ,[Bloqueado]
      ,[CodVenSap]
      ,[NomVenSap]
      ,[Nivel]
      ,[AutorizaTrans]
      ,[ActivarComision]
      ,[PorcComision]
      ,[Id_Cargo]
      ,[Cargo]
      ,[Encargado]
      ,[ModificaPermiso]
      ,[PermitirEditarCant]
FROM [dbo].[KLK_USUARIOS]
WHERE [Id_Usuario] IN (SELECT Id_Usuario FROM #UsuariosAProcesar);

-- Recordset 1: KLK_Usuarios_Movil
SELECT [CodigoUsuario]
      ,[Password]
      ,[Nombre]
      ,[CodigoUsuarioSAP]
      ,[PermitirEditarCant]
      ,[Email]
      ,[UsuarioCreador]
      ,[FechaCreado]
      ,[UsuarioModificador]
      ,[FechaModificacion]
      ,[Tienda]
      ,[AutorizaTrans]
FROM [dbo].[KLK_Usuarios_Movil]
WHERE [CodigoUsuario] IN (SELECT CodigoUsuario FROM #UsuariosMovilAProcesar);

-- Recordset 2: KLK_SEGURIDADFRONT
SELECT [UserID]
      ,[Mark]
      ,[WindowName]
      ,[ParentID]
      ,[Activo]
FROM [dbo].[KLK_SEGURIDADFRONT]
WHERE [UserID] IN (SELECT Id_Usuario FROM #UsuariosAProcesar);

-- Recordset 3: KLK_SEGURIDADBACKOFFICE
SELECT [UserID]
      ,[Mark]
      ,[WindowName]
      ,[assigned]
      ,[ParentID]
      ,[Activo]
FROM [dbo].[KLK_SEGURIDADBACKOFFICE]
WHERE [UserID] IN (SELECT Id_Usuario FROM #UsuariosAProcesar);

-- Recordset 4: KLK_SEGURIDAD_MOVIL
SELECT [UserID]
      ,[Mark]
      ,[WindowName]
      ,[ParentID]
      ,[Activo]
FROM [dbo].[KLK_SEGURIDAD_MOVIL]
WHERE [UserID] IN (SELECT CodigoUsuario FROM #UsuariosMovilAProcesar);

DROP TABLE IF EXISTS #UsuariosAProcesar;
DROP TABLE IF EXISTS #UsuariosMovilAProcesar;
